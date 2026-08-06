//! Example 02: enumerating physical devices and their queue families, reporting
//! properties and limits, selecting a device and a graphics-capable family, and
//! creating a logical device with one queue.

const std = @import("std");
const zvk = @import("zvk");

const raw = zvk.raw;
const wrappers = zvk.wrappers;

const cfg: zvk.Config = .{ .api_version = .@"1_0" };

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    var stdout_buffer: [8192]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    const out = &stdout_writer.interface;
    defer out.flush() catch {};

    try out.writeAll(
        \\zvk example 02 — physical devices and queues
        \\============================================
        \\
        \\
    );

    var loader = zvk.Loader.init() catch |err| {
        try out.print(
            \\No Vulkan loader could be opened ({t}).
            \\
            \\This machine has no Vulkan runtime installed, so there are no
            \\physical devices to enumerate. Install a GPU driver or a software
            \\implementation such as Mesa's lavapipe and run it again.
            \\
            \\Exiting successfully.
            \\
        , .{err});
        return;
    };
    defer loader.deinit();

    const base_dispatch = try zvk.BaseDispatch(cfg).load(loader.get_instance_proc_addr);
    const base = wrappers.BaseWrapper(cfg).init(&base_dispatch);

    const app: raw.ApplicationInfo = .{
        .p_application_name = "zvk-example-02",
        .application_version = zvk.makeApiVersion(0, 1, 0, 0),
        .p_engine_name = "zvk",
        .engine_version = zvk.makeApiVersion(0, 1, 0, 0),
        .api_version = zvk.ApiVersion.@"1_0".apiVersion(),
    };
    const instance_info: raw.InstanceCreateInfo = .{ .p_application_info = &app };

    const instance_handle = base.createInstance(&instance_info, null) catch |err| switch (err) {
        error.IncompatibleDriver, error.InitializationFailed => {
            try out.print(
                \\A Vulkan loader is installed but no usable driver is behind
                \\it (vkCreateInstance: {t}). Exiting cleanly.
                \\
            , .{err});
            return;
        },
        else => return err,
    };

    var instance_dispatch = try zvk.InstanceDispatch(cfg).load(instance_handle, loader.get_instance_proc_addr);
    const instance = wrappers.Instance(cfg).init(instance_handle, &instance_dispatch);
    defer instance.destroyInstance(null);

    try out.writeAll("0. Loader opened and instance created (see example 01).\n\n");

    const phys_handles = try instance.enumeratePhysicalDevicesAlloc(gpa);
    defer gpa.free(phys_handles);

    try out.print("1. Physical devices reported by this instance: {d}\n\n", .{phys_handles.len});
    if (phys_handles.len == 0) {
        try out.writeAll(
            \\   The loader is installed and an instance was created, but no
            \\   driver enumerated a device. Nothing further to demonstrate;
            \\   exiting cleanly.
            \\
        );
        return;
    }

    for (phys_handles, 0..) |handle, i| {
        const pd = instance.physicalDeviceProxy(handle);

        const props = pd.getPhysicalDeviceProperties();

        try out.print("   #{d}  {s}\n", .{ i, cstr(&props.device_name) });
        try out.print("       type            {s}\n", .{deviceTypeName(props.device_type)});
        try out.print("       API version     {d}.{d}.{d}\n", .{
            zvk.apiVersionMajor(props.api_version),
            zvk.apiVersionMinor(props.api_version),
            zvk.apiVersionPatch(props.api_version),
        });
        try out.print("       driver version  0x{x:0>8} (decoded as {d}.{d}.{d}, but the\n", .{
            props.driver_version,
            zvk.apiVersionMajor(props.driver_version),
            zvk.apiVersionMinor(props.driver_version),
            zvk.apiVersionPatch(props.driver_version),
        });
        try out.writeAll("                       encoding is vendor-defined, so treat it as opaque)\n");
        try out.print("       vendor / device 0x{x:0>4} / 0x{x:0>4}\n", .{ props.vendor_id, props.device_id });

        const families = try pd.getPhysicalDeviceQueueFamilyPropertiesAlloc(gpa);
        defer gpa.free(families);

        try out.print("       queue families  {d}\n", .{families.len});
        for (families, 0..) |f, fi| {
            try out.print("         family {d}: {d:>2} queue(s)  ", .{ fi, f.queue_count });
            try printQueueFlags(out, f.queue_flags);
            try out.writeByte('\n');
        }
        try out.writeByte('\n');
    }

    try out.writeAll(
        \\2. About those capability flags: `raw.QueueFlags` is a
        \\   `packed struct(u32)` with one `bool` field per bit, so you write
        \\
        \\       if (f.queue_flags.graphics) …
        \\
        \\   instead of `if (flags & VK_QUEUE_GRAPHICS_BIT)`. There is no
        \\   masking, no shifting, and no way to test a bit that does not
        \\   exist — a typo is a compile error naming the field. The layout is
        \\   still exactly the C bitmask: @bitCast to u32 gives back the same
        \\   integer Vulkan sent, and it is passed by value in a register like
        \\   the C flags word it is.
        \\
        \\
    );

    var chosen_index: usize = 0;
    for (phys_handles, 0..) |handle, i| {
        const pd = instance.physicalDeviceProxy(handle);
        if (pd.getPhysicalDeviceProperties().device_type == .discrete_gpu) {
            chosen_index = i;
            break;
        }
    }

    const chosen = instance.physicalDeviceProxy(phys_handles[chosen_index]);
    const chosen_props = chosen.getPhysicalDeviceProperties();

    try out.print(
        \\3. Chosen device: #{d} — {s}
        \\   Policy: first .discrete_gpu, else device 0. Result was a {s}.
        \\
        \\
    , .{ chosen_index, cstr(&chosen_props.device_name), deviceTypeName(chosen_props.device_type) });

    const families = try chosen.getPhysicalDeviceQueueFamilyPropertiesAlloc(gpa);
    defer gpa.free(families);

    var chosen_family: ?u32 = null;
    for (families, 0..) |f, i| {
        if (f.queue_flags.graphics) {
            chosen_family = @intCast(i);
            break;
        }
    }
    const family_index = chosen_family orelse {
        try out.writeAll(
            \\   This device exposes no graphics-capable queue family, so there
            \\   is nothing to demonstrate on it. Exiting cleanly.
            \\
        );
        return;
    };

    const priorities = [_]f32{1.0};
    const queue_infos = [_]raw.DeviceQueueCreateInfo{.{
        .queue_family_index = family_index,
        .queue_count = priorities.len,
        .p_queue_priorities = &priorities,
    }};
    const device_info: raw.DeviceCreateInfo = .{
        .queue_create_info_count = queue_infos.len,
        .p_queue_create_infos = &queue_infos,
    };

    const device_handle = try chosen.createDevice(&device_info, null);

    var device_dispatch = try zvk.DeviceDispatch(cfg).load(
        device_handle,
        instance_dispatch.table.getDeviceProcAddr.?,
    );
    const device = wrappers.Device(cfg).init(device_handle, &device_dispatch);

    defer device.destroyDevice(null);

    const queue_handle = device.getDeviceQueue(family_index, 0);
    std.debug.assert(queue_handle != .null_handle);

    try out.print(
        \\4. Logical device created on queue family {d}, with 1 queue at
        \\   priority {d}. Retrieved queue 0 of that family; its handle is
        \\   non-null.
        \\
        \\   Queues are neither created nor destroyed — they exist for as long
        \\   as the device does, so there is no destroyQueue to call.
        \\
        \\   Device-level commands live in their own dispatch table ({d}
        \\   pointers here) resolved via vkGetDeviceProcAddr, which bypasses the
        \\   loader's per-call dispatch trampoline.
        \\
        \\
    , .{
        family_index,
        priorities[0],
        @typeInfo(@TypeOf(device_dispatch.table)).@"struct".fields.len,
    });

    const limits = chosen_props.limits;
    try out.print(
        \\5. A few values from VkPhysicalDeviceLimits ({d} bytes, nested inside
        \\   the properties struct we already have — no second query):
        \\
        \\       max_image_dimension2d               {d}
        \\       max_bound_descriptor_sets           {d}
        \\       max_memory_allocation_count         {d}
        \\       max_compute_work_group_invocations  {d}
        \\       max_compute_work_group_size         {d} x {d} x {d}
        \\       buffer_image_granularity            {d} byte(s)
        \\
        \\Done. The device, instance and loader are torn down in that order as
        \\this function returns.
        \\
    , .{
        @sizeOf(raw.PhysicalDeviceLimits),
        limits.max_image_dimension2d,
        limits.max_bound_descriptor_sets,
        limits.max_memory_allocation_count,
        limits.max_compute_work_group_invocations,
        limits.max_compute_work_group_size[0],
        limits.max_compute_work_group_size[1],
        limits.max_compute_work_group_size[2],
        limits.buffer_image_granularity,
    });
}

fn deviceTypeName(t: raw.PhysicalDeviceType) []const u8 {
    return switch (t) {
        .other => "other",
        .integrated_gpu => "integrated GPU",
        .discrete_gpu => "discrete GPU",
        .virtual_gpu => "virtual GPU",
        .cpu => "CPU (software)",
        else => "unknown (newer than these bindings)",
    };
}

fn printQueueFlags(out: *std.Io.Writer, flags: raw.QueueFlags) !void {
    var first = true;
    inline for (.{
        .{ "graphics", flags.graphics },
        .{ "compute", flags.compute },
        .{ "transfer", flags.transfer },
        .{ "sparse_binding", flags.sparse_binding },
        .{ "protected", flags.protected },
        .{ "video_decode_khr", flags.video_decode_khr },
        .{ "video_encode_khr", flags.video_encode_khr },
        .{ "optical_flow_nv", flags.optical_flow_nv },
        .{ "data_graph_arm", flags.data_graph_arm },
    }) |entry| {
        if (entry[1]) {
            if (!first) try out.writeByte(' ');
            try out.writeAll(entry[0]);
            first = false;
        }
    }
    if (first) try out.writeAll("(no capabilities)");
    try out.print("  [raw bits 0x{x:0>8}]", .{@as(u32, @bitCast(flags))});
}

fn cstr(buf: []const u8) []const u8 {
    return std.mem.sliceTo(buf, 0);
}
