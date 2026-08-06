//! End-to-end smoke test against a real driver: loader, base/instance/device
//! dispatch tables, the generated proxies, and the allocating enumeration
//! wrappers. Skips cleanly when no ICD is installed.

const std = @import("std");
const zvk = @import("zvk.zig");
const raw = zvk.raw;
const wrappers = zvk.wrappers;

const cfg: zvk.Config = .{ .api_version = .@"1_0" };

test "loader -> instance -> physical devices -> device -> queue" {
    const gpa = std.testing.allocator;

    var loader = zvk.Loader.init() catch return error.SkipZigTest;
    defer loader.deinit();

    const base = zvk.BaseDispatch(cfg).load(loader.get_instance_proc_addr) catch
        return error.SkipZigTest;
    const bw = wrappers.BaseWrapper(cfg).init(&base);

    const app: raw.ApplicationInfo = .{
        .p_application_name = "zvk-smoke",
        .application_version = 0,
        .p_engine_name = "zvk",
        .engine_version = 0,
        .api_version = zvk.ApiVersion.@"1_0".apiVersion(),
    };
    const ici: raw.InstanceCreateInfo = .{ .p_application_info = &app };

    const instance_handle = bw.createInstance(&ici, null) catch |err| switch (err) {
        error.IncompatibleDriver,
        error.InitializationFailed,
        error.ExtensionNotPresent,
        error.LayerNotPresent,
        => return error.SkipZigTest,
        else => return err,
    };

    var inst_dispatch = try zvk.InstanceDispatch(cfg).load(instance_handle, loader.get_instance_proc_addr);
    const instance = wrappers.Instance(cfg).init(instance_handle, &inst_dispatch);
    defer instance.destroyInstance(null);

    const phys = try instance.enumeratePhysicalDevicesAlloc(gpa);
    defer gpa.free(phys);
    std.debug.print("\n  physical devices: {d}\n", .{phys.len});
    if (phys.len == 0) return error.SkipZigTest;

    const pd = wrappers.PhysicalDevice(cfg).init(phys[0], &inst_dispatch);
    const props = pd.getPhysicalDeviceProperties();
    const name_z: [*:0]const u8 = @ptrCast(&props.device_name);
    std.debug.print("  device 0: {s} (api {d}.{d})\n", .{
        name_z,
        zvk.apiVersionMajor(props.api_version),
        zvk.apiVersionMinor(props.api_version),
    });

    const families = try pd.getPhysicalDeviceQueueFamilyPropertiesAlloc(gpa);
    defer gpa.free(families);
    std.debug.print("  queue families: {d}\n", .{families.len});

    var gfx: ?u32 = null;
    for (families, 0..) |f, i| {
        if (f.queue_flags.graphics or f.queue_flags.compute) {
            gfx = @intCast(i);
            break;
        }
    }
    const qf = gfx orelse return error.SkipZigTest;

    const prio = [_]f32{1.0};
    const qci = [_]raw.DeviceQueueCreateInfo{.{
        .queue_family_index = qf,
        .queue_count = 1,
        .p_queue_priorities = &prio,
    }};
    const dci: raw.DeviceCreateInfo = .{
        .queue_create_info_count = 1,
        .p_queue_create_infos = &qci,
    };
    const device_handle = try pd.createDevice(&dci, null);

    var dev_dispatch = try zvk.DeviceDispatch(cfg).load(device_handle, inst_dispatch.table.getDeviceProcAddr.?);
    const device = wrappers.Device(cfg).init(device_handle, &dev_dispatch);
    defer device.destroyDevice(null);

    const q = device.getDeviceQueue(qf, 0);
    try std.testing.expect(q != .null_handle);
    std.debug.print("  device + queue created OK\n", .{});
}
