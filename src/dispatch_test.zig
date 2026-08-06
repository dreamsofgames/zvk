//! Tests that the comptime `Config` really trims the generated dispatch tables,
//! that commands classify into the right table, and that loading reports missing
//! commands as declared.

const std = @import("std");
const raw = @import("generated/raw.zig");
const features = @import("generated/features.zig");

const Config = features.Config;

test "comptime config trims the dispatch tables" {
    const Min = features.DeviceDispatch(.{});
    const WithSwap = features.DeviceDispatch(.{ .extensions = &.{.khr_swapchain} });
    const All = features.DeviceDispatch(Config.everything);

    const n_min = @typeInfo(@FieldType(Min, "table")).@"struct".fields.len;
    const n_swap = @typeInfo(@FieldType(WithSwap, "table")).@"struct".fields.len;
    const n_all = @typeInfo(@FieldType(All, "table")).@"struct".fields.len;

    try std.testing.expect(n_swap > n_min);
    try std.testing.expect(n_all > n_swap);

    try std.testing.expectEqual(@as(usize, 8), n_swap - n_min);

    try std.testing.expect(!@hasField(@FieldType(Min, "table"), "createSwapchainKHR"));
    try std.testing.expect(@hasField(@FieldType(WithSwap, "table"), "createSwapchainKHR"));
}

test "core version gates commands" {
    const v10 = @typeInfo(@FieldType(features.DeviceDispatch(.{ .api_version = .@"1_0" }), "table")).@"struct".fields.len;
    const v14 = @typeInfo(@FieldType(features.DeviceDispatch(.{ .api_version = .@"1_4" }), "table")).@"struct".fields.len;
    try std.testing.expect(v14 > v10);
}

test "dispatch levels hold the right commands" {
    const Base = @FieldType(features.BaseDispatch(Config.everything), "table");
    const Inst = @FieldType(features.InstanceDispatch(Config.everything), "table");
    const Dev = @FieldType(features.DeviceDispatch(Config.everything), "table");

    try std.testing.expectEqual(@as(usize, 4), @typeInfo(Base).@"struct".fields.len);
    try std.testing.expect(@hasField(Base, "createInstance"));
    try std.testing.expect(@hasField(Base, "enumerateInstanceVersion"));

    try std.testing.expect(@hasField(Inst, "createDevice"));
    try std.testing.expect(@hasField(Inst, "getPhysicalDeviceFeatures"));
    try std.testing.expect(@hasField(Inst, "getDeviceProcAddr"));

    try std.testing.expect(@hasField(Dev, "createBuffer"));
    try std.testing.expect(@hasField(Dev, "cmdDraw"));
    try std.testing.expect(@hasField(Dev, "getExternalComputeQueueDataNV"));
}

test "extension metadata round-trips" {
    try std.testing.expectEqualStrings("VK_KHR_swapchain", features.Extension.khr_swapchain.name());
    try std.testing.expectEqual(features.ExtensionKind.device, features.Extension.khr_swapchain.info().kind);
    try std.testing.expectEqual(features.ExtensionKind.instance, features.Extension.khr_surface.info().kind);
    try std.testing.expectEqual(@as(u32, 2), features.Extension.khr_swapchain.info().number);
}

test "api version encoding matches VK_MAKE_API_VERSION" {
    try std.testing.expectEqual(@as(u32, 1 << 22), features.ApiVersion.@"1_0".apiVersion());
    try std.testing.expectEqual(@as(u32, (1 << 22) | (3 << 12)), features.ApiVersion.@"1_3".apiVersion());
    try std.testing.expect(features.ApiVersion.@"1_4".atLeast(.@"1_2"));
    try std.testing.expect(!features.ApiVersion.@"1_1".atLeast(.@"1_3"));
}
