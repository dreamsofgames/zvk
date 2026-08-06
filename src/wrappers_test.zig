//! Compile-time coverage test for Layer 1: forces analysis of every generated
//! wrapper under the full `Config`, with explicit call sites for the `inline`
//! wrappers that declaration reflection alone cannot reach.

const std = @import("std");
const raw = @import("generated/raw.zig");
const features = @import("generated/features.zig");
const wrappers = @import("generated/wrappers.zig");

const Config = features.Config;

test "every wrapper analyzes under the full config" {
    @setEvalBranchQuota(2_000_000);
    std.testing.refAllDecls(wrappers.BaseWrapper(Config.everything));
    std.testing.refAllDecls(wrappers.Instance(Config.everything));
    std.testing.refAllDecls(wrappers.PhysicalDevice(Config.everything));
    std.testing.refAllDecls(wrappers.Device(Config.everything));
    std.testing.refAllDecls(wrappers.Queue(Config.everything));
    std.testing.refAllDecls(wrappers.CommandBuffer(Config.everything));
    std.testing.refAllDecls(wrappers.ExternalComputeQueueNV(Config.everything));
}

test "a restricted config compiles the methods it selects" {
    @setEvalBranchQuota(2_000_000);
    const cfg: Config = .{ .api_version = .@"1_0", .extensions = &.{ .khr_surface, .khr_swapchain } };
    const D = wrappers.Device(cfg);
    const I = wrappers.Instance(cfg);
    _ = &D.createBuffer;
    _ = &D.createSwapchainKHR;
    _ = &D.destroySwapchainKHR;
    _ = &I.destroySurfaceKHR;
    const T = @FieldType(features.DeviceDispatch(cfg), "table");
    try std.testing.expect(@hasField(T, "createSwapchainKHR"));
    try std.testing.expect(!@hasField(T, "createRayTracingPipelinesKHR"));
}

test "error sets are derived from registry errorcodes" {
    const D = wrappers.Device(Config.everything);
    const E = @typeInfo(@typeInfo(@TypeOf(D.createBuffer)).@"fn".return_type.?).error_union.error_set;
    const names = @typeInfo(E).error_set.?;
    var has_oom = false;
    for (names) |n| {
        if (std.mem.eql(u8, n.name, "OutOfHostMemory")) has_oom = true;
    }
    try std.testing.expect(has_oom);
}

test "commands with non-trivial success codes return a status" {
    const D = wrappers.Device(Config.everything);
    const Ret = @typeInfo(@TypeOf(D.waitForFences)).@"fn".return_type.?;
    const Payload = @typeInfo(Ret).error_union.payload;
    try std.testing.expect(@typeInfo(Payload) == .@"enum");

    const Ret2 = @typeInfo(@TypeOf(D.getEventStatus)).@"fn".return_type.?;
    const P2 = @typeInfo(Ret2).error_union.payload;
    try std.testing.expect(@typeInfo(P2) == .@"enum");
    const fields = @typeInfo(P2).@"enum".fields;
    try std.testing.expectEqual(@as(usize, 2), fields.len);
}

test "plain VK_SUCCESS commands return the payload directly" {
    const D = wrappers.Device(Config.everything);
    const Ret = @typeInfo(@TypeOf(D.createBuffer)).@"fn".return_type.?;
    try std.testing.expectEqual(raw.Buffer, @typeInfo(Ret).error_union.payload);
}

test "void commands stay void" {
    const C = wrappers.CommandBuffer(Config.everything);
    try std.testing.expectEqual(void, @typeInfo(@TypeOf(C.cmdDraw)).@"fn".return_type.?);
}

test "proxies are two words and copy freely" {
    const D = wrappers.Device(Config.everything);
    try std.testing.expectEqual(2 * @sizeOf(usize), @sizeOf(D));
}

test "every registry error code is mapped to a named error" {
    const names = @typeInfo(wrappers.Error).error_set.?;

    const expected = [_][]const u8{
        "OutOfHostMemory",
        "OutOfDeviceMemory",
        "DeviceLost",
        "FormatNotSupported",
        "Unknown",
        "SurfaceLostKHR",
        "OutOfDateKHR",
        "FullScreenExclusiveModeLostEXT",
        "NotEnoughSpaceKHR",
        "Timeout",
        "CommandNotLoaded",
    };
    for (expected) |want| {
        var found = false;
        for (names) |n| {
            if (std.mem.eql(u8, n.name, want)) found = true;
        }
        if (!found) {
            std.debug.print("missing error: {s}\n", .{want});
            return error.TestUnexpectedResult;
        }
    }

    try std.testing.expectEqual(@as(usize, 38), names.len);
}

test "every per-command error set is a subset of Error" {
    const D = wrappers.Device(Config.everything);
    const E = @typeInfo(@typeInfo(@TypeOf(D.createBuffer)).@"fn".return_type.?).error_union.error_set;
    const e: E = error.OutOfHostMemory;
    const widened: wrappers.Error = e;
    try std.testing.expectEqual(wrappers.Error.OutOfHostMemory, widened);
}

test "promoted output structs arrive with a correct sType" {
    const P = wrappers.PhysicalDevice(Config.everything);
    const src = @embedFile("generated/wrappers.zig");
    _ = P;
    try std.testing.expect(std.mem.indexOf(
        u8,
        src,
        "var out: raw.FormatProperties2 = undefined;\n            out.s_type = .format_properties_2;",
    ) != null);
}

var never: bool = false;

test "inline wrapper bodies typecheck at a call site" {
    const cfg2: Config = Config.everything;
    var idisp: features.InstanceDispatch(cfg2) = .{};
    var ddisp: features.DeviceDispatch(cfg2) = .{};
    const inst = wrappers.Instance(cfg2).init(.null_handle, &idisp);
    const dev = wrappers.Device(cfg2).init(.null_handle, &ddisp);
    const cmd = wrappers.CommandBuffer(cfg2).init(.null_handle, &ddisp);

    if (never) {
        const a: ?raw.PfnVoidFunction = inst.getInstanceProcAddr("vkCreateInstance");
        const b: ?raw.PfnVoidFunction = inst.getDeviceProcAddr(.null_handle, "vkCreateBuffer");
        std.mem.doNotOptimizeAway(a);
        std.mem.doNotOptimizeAway(b);

        cmd.cmdDraw(3, 1, 0, 0);
        cmd.cmdSetViewport(0, &.{});
        dev.destroyBuffer(.null_handle, null);
        const addr = dev.getBufferDeviceAddress(&.{ .buffer = .null_handle });
        std.mem.doNotOptimizeAway(addr);
        const q = dev.getDeviceQueue(0, 0);
        std.mem.doNotOptimizeAway(q);
    }
}

test "a sole scalar output is promoted to the return value" {
    const D = wrappers.Device(Config.everything);

    const Acq = @typeInfo(@typeInfo(@TypeOf(D.acquireNextImageKHR)).@"fn".return_type.?).error_union.payload;
    try std.testing.expectEqual(u32, @FieldType(Acq, "value"));
    try std.testing.expect(@typeInfo(@FieldType(Acq, "status")) == .@"enum");
    try std.testing.expectEqual(5, @typeInfo(@TypeOf(D.acquireNextImageKHR)).@"fn".params.len);

    const Sem = @typeInfo(@TypeOf(D.getSemaphoreCounterValue)).@"fn".return_type.?;
    try std.testing.expectEqual(u64, @typeInfo(Sem).error_union.payload);

    const Buf = @typeInfo(@TypeOf(D.createBuffer)).@"fn".return_type.?;
    try std.testing.expectEqual(raw.Buffer, @typeInfo(Buf).error_union.payload);
}

test "chained pNext queries work through Layer 1" {
    const P = wrappers.PhysicalDevice(Config.everything);

    try std.testing.expectEqual(
        raw.PhysicalDeviceFeatures2,
        @typeInfo(@TypeOf(P.getPhysicalDeviceFeatures2)).@"fn".return_type.?,
    );

    const into = @typeInfo(@TypeOf(P.getPhysicalDeviceFeatures2Into)).@"fn";
    try std.testing.expectEqual(void, into.return_type.?);
    try std.testing.expectEqual(*raw.PhysicalDeviceFeatures2, into.params[1].type.?);

    try std.testing.expect(@hasDecl(P, "getPhysicalDeviceProperties2Into"));
    try std.testing.expect(@hasDecl(P, "getPhysicalDeviceMemoryProperties2Into"));
    try std.testing.expect(@hasDecl(wrappers.Device(Config.everything), "getBufferMemoryRequirements2Into"));
}
