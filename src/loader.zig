//! Runtime discovery and opening of the platform's Vulkan loader, resolving the
//! single `vkGetInstanceProcAddr` entry point that every dispatch table in the
//! library is built from. Nothing is linked at build time.

const std = @import("std");
const builtin = @import("builtin");
const raw = @import("generated/raw.zig");

pub const default_names: []const []const u8 = switch (builtin.os.tag) {
    .windows => &.{"vulkan-1.dll"},
    .macos, .ios, .tvos, .watchos, .visionos => &.{
        "libvulkan.1.dylib",
        "libvulkan.dylib",
        "libMoltenVK.dylib",
    },
    else => &.{ "libvulkan.so.1", "libvulkan.so" },
};

pub const Error = error{
    VulkanLoaderNotFound,
    VulkanLoaderNotLoadable,
    GetInstanceProcAddrNotFound,
};

pub const Loader = struct {
    lib: Lib,
    owns_lib: bool = true,
    get_instance_proc_addr: raw.PfnGetInstanceProcAddr,

    const Lib = switch (builtin.os.tag) {
        .windows => struct {
            module: std.os.windows.HMODULE,

            fn open(name: []const u8) anyerror!?@This() {
                var buf: [std.fs.max_path_bytes]u16 = undefined;
                const len = std.unicode.wtf8ToWtf16Le(&buf, name) catch return null;
                if (len >= buf.len) return null;
                buf[len] = 0;
                const module = LoadLibraryW(buf[0..len :0].ptr) orelse return null;
                return .{ .module = module };
            }

            fn lookup(self: *@This(), comptime T: type, sym: [:0]const u8) ?T {
                const proc = GetProcAddress(self.module, sym.ptr) orelse return null;
                return @ptrCast(proc);
            }

            fn close(self: *@This()) void {
                _ = FreeLibrary(self.module);
            }
        },
        else => struct {
            comptime {
                if (!@hasDecl(std.DynLib, "open")) @compileError(
                    "zvk: no dynamic-library loading on this target (" ++ @tagName(builtin.os.tag) ++
                        "), so the Vulkan loader cannot be opened. Vulkan is not available here.",
                );
            }

            dyn: std.DynLib,

            fn open(name: []const u8) anyerror!?@This() {
                return .{ .dyn = std.DynLib.open(name) catch |err| switch (err) {
                    error.FileNotFound => return null,
                    else => return err,
                } };
            }

            fn lookup(self: *@This(), comptime T: type, sym: [:0]const u8) ?T {
                return self.dyn.lookup(T, sym);
            }

            fn close(self: *@This()) void {
                self.dyn.close();
            }
        },
    };

    pub fn init() Error!Loader {
        return initFromNames(default_names);
    }

    pub fn initFromPath(path: []const u8) Error!Loader {
        return initFromNames(&.{path});
    }

    pub fn initFromNames(names: []const []const u8) Error!Loader {
        var unloadable = false;
        for (names) |name| {
            var lib = (Lib.open(name) catch |err| {
                std.log.scoped(.zvk).warn(
                    "{s} exists but could not be loaded: {t}{s}",
                    .{ name, err, libcHint() },
                );
                unloadable = true;
                continue;
            }) orelse continue;
            if (lib.lookup(raw.PfnGetInstanceProcAddr, "vkGetInstanceProcAddr")) |pfn| {
                return .{ .lib = lib, .get_instance_proc_addr = pfn };
            }
            lib.close();
        }
        return if (unloadable) error.VulkanLoaderNotLoadable else error.VulkanLoaderNotFound;
    }

    fn libcHint() []const u8 {
        return if (builtin.os.tag == .linux and !builtin.link_libc)
            " — this build does not link libc; Vulkan on Linux requires it (see src/loader.zig)"
        else
            "";
    }

    pub fn initFromProcAddr(pfn: raw.PfnGetInstanceProcAddr) Loader {
        return .{ .lib = undefined, .get_instance_proc_addr = pfn, .owns_lib = false };
    }

    pub fn deinit(self: *Loader) void {
        if (self.owns_lib) self.lib.close();
        self.* = undefined;
    }

    pub fn instanceVersion(self: Loader) ?u32 {
        const pfn = self.getProcAddr(raw.PfnEnumerateInstanceVersion, "vkEnumerateInstanceVersion") orelse
            return null;
        var v: u32 = 0;
        if (pfn(&v) != .success) return null;
        return v;
    }

    pub fn getProcAddr(self: Loader, comptime T: type, name: [:0]const u8) ?T {
        const p = self.get_instance_proc_addr(.null_handle, name.ptr) orelse return null;
        return @ptrCast(p);
    }
};

extern "kernel32" fn LoadLibraryW(lpLibFileName: [*:0]const u16) callconv(.winapi) ?std.os.windows.HMODULE;
extern "kernel32" fn GetProcAddress(hModule: std.os.windows.HMODULE, lpProcName: [*:0]const u8) callconv(.winapi) ?std.os.windows.FARPROC;
extern "kernel32" fn FreeLibrary(hLibModule: std.os.windows.HMODULE) callconv(.winapi) std.os.windows.BOOL;

test "default names are plausible for the host" {
    try std.testing.expect(default_names.len >= 1);
    for (default_names) |n| try std.testing.expect(n.len > 0);

    if (builtin.os.tag != .windows and builtin.os.tag != .macos) {
        try std.testing.expectEqualStrings("libvulkan.so.1", default_names[0]);
    }
}

test "opening a nonexistent loader fails cleanly" {
    try std.testing.expectError(
        error.VulkanLoaderNotFound,
        Loader.initFromNames(&.{"libdefinitely-not-vulkan-zvk-test.so.999"}),
    );
}

test "a library without the entry point is rejected, not accepted" {
    if (builtin.os.tag == .windows) return error.SkipZigTest;
    if (!builtin.link_libc) return error.SkipZigTest;
    const names: []const []const u8 = &.{ "libc.so.6", "libSystem.B.dylib" };
    try std.testing.expectError(error.VulkanLoaderNotFound, Loader.initFromNames(names));
}

test "the real loader, when one is installed" {
    if (!builtin.link_libc) return error.SkipZigTest;
    var loader = Loader.init() catch |err| switch (err) {
        error.VulkanLoaderNotFound => return error.SkipZigTest,
        else => return err,
    };
    defer loader.deinit();

    if (loader.getProcAddr(raw.PfnEnumerateInstanceVersion, "vkEnumerateInstanceVersion")) |pfn| {
        var version: u32 = 0;
        _ = pfn(&version);
        try std.testing.expect(version != 0);
    }

    try std.testing.expect(
        loader.getProcAddr(raw.PfnCreateInstance, "vkCreateInstance") != null,
    );

    try std.testing.expect(
        loader.getProcAddr(raw.PfnCreateInstance, "vkDefinitelyNotACommand") == null,
    );
}
