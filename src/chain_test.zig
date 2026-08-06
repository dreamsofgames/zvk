//! Live test that Layers 1 and 2 compose against a real driver, reading Vulkan
//! 1.3 feature bits through a `pNext` chain built by the Layer 2 builder.

const std = @import("std");
const zvk = @import("zvk.zig");
const raw = zvk.raw;

test "read Vulkan 1.3 features through a pNext chain" {
    const cfg: zvk.Config = .{ .api_version = .@"1_3" };
    var loader = zvk.Loader.init() catch return error.SkipZigTest;
    defer loader.deinit();
    const base = zvk.BaseDispatch(cfg).load(loader.get_instance_proc_addr) catch return error.SkipZigTest;
    const bw = zvk.wrappers.BaseWrapper(cfg).init(&base);
    const h = bw.createInstance(&.{ .p_application_info = &.{
        .application_version = 0,
        .engine_version = 0,
        .api_version = zvk.ApiVersion.@"1_3".apiVersion(),
    } }, null) catch return error.SkipZigTest;
    var id = try zvk.InstanceDispatch(cfg).load(h, loader.get_instance_proc_addr);
    const instance = zvk.wrappers.Instance(cfg).init(h, &id);
    defer instance.destroyInstance(null);

    const devices = try instance.enumeratePhysicalDevicesAlloc(std.testing.allocator);
    defer std.testing.allocator.free(devices);
    if (devices.len == 0) return error.SkipZigTest;

    const pd = instance.physicalDeviceProxy(devices[0]);
    var v13: raw.PhysicalDeviceVulkan13Features = .{};
    var f2: raw.PhysicalDeviceFeatures2 = .{ .features = .{} };
    zvk.util.pnext.chain(&f2, .{&v13});
    pd.getPhysicalDeviceFeatures2Into(&f2);

    try std.testing.expectEqual(raw.StructureType.physical_device_vulkan_1_3_features, v13.s_type);
    try std.testing.expect(f2.p_next != null);
    std.debug.print("\n  synchronization2={d} dynamicRendering={d}\n", .{ v13.synchronization2, v13.dynamic_rendering });
}
