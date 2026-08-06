//! Example 01: opening the platform Vulkan loader at run time, building a base
//! dispatch table from it, enumerating instance layers and extensions through
//! both halves of the two-call idiom, and creating and destroying an instance.

const std = @import("std");
const zvk = @import("zvk");

const raw = zvk.raw;
const wrappers = zvk.wrappers;

const cfg: zvk.Config = .{
    .api_version = .@"1_1",
    .strict_load = false,
};

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    var stdout_buffer: [4096]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    const out = &stdout_writer.interface;
    defer out.flush() catch {};

    try out.writeAll(
        \\zvk example 01 — instance
        \\=========================
        \\
        \\
    );

    var loader = zvk.Loader.init() catch |err| {
        try out.print("No Vulkan loader could be opened ({t}).\n\n", .{err});
        try out.writeAll("zvk looked for these names, in order: ");
        try printNameList(out, zvk.default_loader_names);
        try out.writeAll(
            \\
            \\
            \\That is not a bug in this example — it means this machine has no
            \\Vulkan runtime installed. Install your GPU vendor's driver, or a
            \\software implementation such as Mesa's lavapipe
            \\(`vulkan-lavapipe` / `mesa-vulkan-drivers`), and run it again.
            \\
            \\Exiting successfully; there is nothing further to demonstrate.
            \\
        );
        return;
    };
    defer loader.deinit();

    try out.writeAll("1. Loader opened. Candidates tried, in order: ");
    try printNameList(out, zvk.default_loader_names);
    try out.writeAll(
        \\
        \\   Exactly one symbol was resolved from it: vkGetInstanceProcAddr.
        \\   Nothing was linked at build time and there are no global function
        \\   pointers — everything below flows from that single pointer.
        \\
        \\
    );

    const base_dispatch = try zvk.BaseDispatch(cfg).load(loader.get_instance_proc_addr);
    const base = wrappers.BaseWrapper(cfg).init(&base_dispatch);

    try out.print(
        \\2. Base dispatch table loaded: {d} command pointers.
        \\   These are the commands callable before any instance exists. The
        \\   table's *type* was built at comptime from `cfg`, so it contains
        \\   these and nothing else.
        \\
        \\
    , .{@typeInfo(@TypeOf(base_dispatch.table)).@"struct".fields.len});

    const loader_version: ?u32 = base.enumerateInstanceVersion() catch |err| switch (err) {
        error.CommandNotLoaded => null,
        else => return err,
    };

    if (loader_version) |v| {
        try out.print(
            \\3. Loader reports Vulkan {d}.{d}.{d} (variant {d}).
            \\   A Vulkan version is a packed u32, not three fields; decode it
            \\   with zvk.apiVersionMajor / Minor / Patch / Variant.
            \\
            \\
        , .{
            zvk.apiVersionMajor(v),
            zvk.apiVersionMinor(v),
            zvk.apiVersionPatch(v),
            zvk.apiVersionVariant(v),
        });
    } else {
        try out.writeAll(
            \\3. vkEnumerateInstanceVersion is not present.
            \\   That command is Vulkan 1.1+, so its absence *is* the answer:
            \\   this loader supports Vulkan 1.0 only.
            \\
            \\
        );
    }

    const layers = try base.enumerateInstanceLayerPropertiesAlloc(gpa);
    defer gpa.free(layers);

    try out.print(
        \\4a. Instance layers, via the allocating wrapper
        \\    (enumerateInstanceLayerPropertiesAlloc): {d} found.
        \\
    , .{layers.len});
    for (layers) |l| {
        try out.print("      {s}\n          {s}\n", .{
            cstr(&l.layer_name),
            cstr(&l.description),
        });
    }
    if (layers.len == 0) {
        try out.writeAll("      (none installed — normal without the Vulkan SDK)\n");
    }
    try out.writeByte('\n');

    var ext_buf: [8]raw.ExtensionProperties = undefined;
    const exts = try base.enumerateInstanceExtensionProperties(null, &ext_buf);

    try out.print(
        \\4b. Instance extensions, via the fixed-buffer wrapper
        \\    (enumerateInstanceExtensionProperties — no allocation; it fills a
        \\    buffer you own): {d} written, status .{t}.
        \\
    , .{ exts.value.len, exts.status });
    for (exts.value) |e| {
        try out.print("      {s} (spec version {d})\n", .{
            cstr(&e.extension_name),
            e.spec_version,
        });
    }
    switch (exts.status) {
        .success => try out.writeAll(
            \\    Status .success: the buffer held everything the driver had.
            \\
        ),
        .incomplete => try out.writeAll(
            \\    Status .incomplete: there are more than 8. The 8 was our
            \\    limit, not the driver's. The …Alloc form would have returned
            \\    all of them and never surfaced this status at all.
            \\
        ),
    }
    try out.writeByte('\n');

    const requested: zvk.ApiVersion = if (loader_version) |v|
        (if (zvk.apiVersionMajor(v) > 1 or zvk.apiVersionMinor(v) >= 1) .@"1_1" else .@"1_0")
    else
        .@"1_0";

    const app: raw.ApplicationInfo = .{
        .p_application_name = "zvk-example-01",
        .application_version = zvk.makeApiVersion(0, 1, 0, 0),
        .p_engine_name = "zvk",
        .engine_version = zvk.makeApiVersion(0, 1, 0, 0),
        .api_version = requested.apiVersion(),
    };
    const instance_info: raw.InstanceCreateInfo = .{
        .p_application_info = &app,
    };

    const instance_handle = base.createInstance(&instance_info, null) catch |err| switch (err) {
        error.IncompatibleDriver => {
            try out.writeAll(
                \\5. vkCreateInstance reported VK_ERROR_INCOMPATIBLE_DRIVER.
                \\   A loader is installed, but no driver (ICD) behind it can
                \\   serve the requested API version. Exiting cleanly.
                \\
            );
            return;
        },
        error.InitializationFailed => {
            try out.writeAll(
                \\5. vkCreateInstance reported VK_ERROR_INITIALIZATION_FAILED.
                \\   A driver is present but could not start. Exiting cleanly.
                \\
            );
            return;
        },
        else => return err,
    };

    var instance_dispatch = try zvk.InstanceDispatch(cfg).load(instance_handle, loader.get_instance_proc_addr);
    const instance = wrappers.Instance(cfg).init(instance_handle, &instance_dispatch);

    defer instance.destroyInstance(null);

    try out.print(
        \\5. Instance created, promising API {d}.{d} to the driver.
        \\   Its own dispatch table holds {d} command pointers, loaded through
        \\   the same vkGetInstanceProcAddr, now with a real instance.
        \\
        \\   `defer instance.destroyInstance(null)` was registered immediately
        \\   after creation, and `defer loader.deinit()` back in step 1. Zig
        \\   runs defers in reverse, so the instance dies before the library it
        \\   came from is unloaded. Teardown order falls out of declaration
        \\   order; there is nothing to remember.
        \\
        \\Done. The instance is destroyed and the loader closed as this
        \\function returns. Example 02 picks up from here with physical
        \\devices and queues.
        \\
    , .{
        zvk.apiVersionMajor(requested.apiVersion()),
        zvk.apiVersionMinor(requested.apiVersion()),
        @typeInfo(@TypeOf(instance_dispatch.table)).@"struct".fields.len,
    });
}

fn cstr(buf: []const u8) []const u8 {
    return std.mem.sliceTo(buf, 0);
}

fn printNameList(out: *std.Io.Writer, names: []const []const u8) !void {
    for (names, 0..) |n, i| {
        if (i != 0) try out.writeAll(", ");
        try out.writeAll(n);
    }
}
