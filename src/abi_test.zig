//! Fast C-ABI smoke test for Layer 0: sizes, member offsets, and alignments of
//! the core Vulkan handles, structs, enums, and flag bitmasks.

const std = @import("std");
const vk = @import("generated/raw.zig");

test "core struct ABI" {
    try std.testing.expectEqual(@sizeOf(usize), @sizeOf(vk.Instance));
    try std.testing.expectEqual(8, @sizeOf(vk.Buffer));

    try std.testing.expectEqual(8, @sizeOf(vk.Extent2D));
    try std.testing.expectEqual(12, @sizeOf(vk.Extent3D));
    try std.testing.expectEqual(8, @sizeOf(vk.Offset2D));
    try std.testing.expectEqual(16, @sizeOf(vk.Rect2D));
    try std.testing.expectEqual(24, @sizeOf(vk.Viewport));

    try std.testing.expectEqual(0, @offsetOf(vk.ApplicationInfo, "s_type"));
    try std.testing.expectEqual(8, @offsetOf(vk.ApplicationInfo, "p_next"));
    try std.testing.expectEqual(48, @sizeOf(vk.ApplicationInfo));
    try std.testing.expectEqual(64, @sizeOf(vk.InstanceCreateInfo));

    try std.testing.expectEqual(16, @sizeOf(vk.ClearColorValue));
    try std.testing.expectEqual(16, @sizeOf(vk.ClearValue));
    try std.testing.expectEqual(8, @sizeOf(vk.ClearDepthStencilValue));

    try std.testing.expectEqual(256, @sizeOf(@FieldType(vk.PhysicalDeviceProperties, "device_name")));
    try std.testing.expectEqual(16, @sizeOf(@FieldType(vk.PhysicalDeviceProperties, "pipeline_cache_uuid")));

    try std.testing.expectEqual(64, @sizeOf(vk.AccelerationStructureInstanceKHR));
    try std.testing.expectEqual(4, @sizeOf(@FieldType(vk.AccelerationStructureInstanceKHR, "bits_0")));
    try std.testing.expectEqual(48, @sizeOf(vk.TransformMatrixKHR));

    try std.testing.expectEqual(4, @sizeOf(vk.ImageUsageFlags));
    try std.testing.expectEqual(8, @sizeOf(vk.PipelineStageFlags2));
    try std.testing.expectEqual(8, @sizeOf(vk.AccessFlags2));

    try std.testing.expectEqual(4, @sizeOf(vk.Format));
    try std.testing.expectEqual(4, @sizeOf(vk.Result));
}

test "known enum values match the C headers" {
    try std.testing.expectEqual(@as(i32, 0), @intFromEnum(vk.Result.success));
    try std.testing.expectEqual(@as(i32, -1), @intFromEnum(vk.Result.error_out_of_host_memory));
    try std.testing.expectEqual(@as(i32, 1000001003), @intFromEnum(vk.Result.suboptimal_khr));
    try std.testing.expectEqual(@as(i32, -1000001004), @intFromEnum(vk.Result.error_out_of_date_khr));
    try std.testing.expectEqual(@as(i32, 37), @intFromEnum(vk.Format.r8g8b8a8_unorm));
    try std.testing.expectEqual(@as(i32, 1000001000), @intFromEnum(vk.StructureType.swapchain_create_info_khr));
    try std.testing.expectEqual(@as(i32, 1), @intFromEnum(vk.ImageLayout.general));
}

test "flag bit positions match the C headers" {
    try std.testing.expectEqual(@as(u32, 0x00000001), @as(u32, @bitCast(vk.ImageUsageFlags{ .transfer_src = true })));
    try std.testing.expectEqual(@as(u32, 0x00000010), @as(u32, @bitCast(vk.ImageUsageFlags{ .color_attachment = true })));
    try std.testing.expectEqual(@as(u32, 0x00000002), @as(u32, @bitCast(vk.QueueFlags{ .compute = true })));
    try std.testing.expectEqual(@as(u64, 0x100000000), @as(u64, @bitCast(vk.PipelineStageFlags2{ .copy = true })));
}

test "sType defaults are pre-filled" {
    const ai: vk.ApplicationInfo = .{
        .application_version = 0,
        .engine_version = 0,
        .api_version = 0,
    };
    try std.testing.expectEqual(vk.StructureType.application_info, ai.s_type);
    try std.testing.expectEqual(@as(?[*:0]const u8, null), ai.p_application_name);
    const ici: vk.InstanceCreateInfo = .{};
    try std.testing.expectEqual(vk.StructureType.instance_create_info, ici.s_type);
    try std.testing.expectEqual(@as(?*const anyopaque, null), ici.p_next);
}

test "FlagBits is the Flags type, not an empty enum" {
    try std.testing.expectEqual(vk.SurfaceTransformFlagsKHR, vk.SurfaceTransformFlagBitsKHR);
    try std.testing.expectEqual(vk.CompositeAlphaFlagsKHR, vk.CompositeAlphaFlagBitsKHR);
    try std.testing.expectEqual(vk.ImageUsageFlags, vk.ImageUsageFlagBits);

    const t: vk.SurfaceTransformFlagBitsKHR = .{ .identity_khr = true };
    try std.testing.expectEqual(@as(u32, 0x1), @as(u32, @bitCast(t)));
    const c: vk.CompositeAlphaFlagBitsKHR = .{ .inherit_khr = true };
    try std.testing.expectEqual(@as(u32, 0x8), @as(u32, @bitCast(c)));
}

test "aliases of zero- and multi-bit flag values resolve" {
    try std.testing.expectEqual(@as(u32, 0), @as(u32, @bitCast(vk.ImageAspectFlags.none_khr)));
    try std.testing.expectEqual(vk.ImageAspectFlags.none, vk.ImageAspectFlags.none_khr);
}

test "function pointers are nullable where C permits null" {
    const Ret = @typeInfo(@typeInfo(vk.PfnGetInstanceProcAddr).pointer.child).@"fn".return_type.?;
    try std.testing.expect(@typeInfo(Ret) == .optional);

    const params = @typeInfo(@typeInfo(vk.PfnDebugUtilsMessengerCallbackEXT).pointer.child).@"fn".params;
    try std.testing.expect(@typeInfo(params[2].type.?) == .optional);
    try std.testing.expect(@typeInfo(params[3].type.?) == .optional);
}

test "VkBool32 members default to FALSE" {
    const f: vk.PhysicalDeviceVulkan13Features = .{};
    try std.testing.expectEqual(vk.StructureType.physical_device_vulkan_1_3_features, f.s_type);
    try std.testing.expectEqual(vk.FALSE, f.synchronization2);
    const enabled: vk.PhysicalDeviceVulkan13Features = .{ .synchronization2 = vk.TRUE };
    try std.testing.expectEqual(vk.TRUE, enabled.synchronization2);
    try std.testing.expectEqual(vk.FALSE, enabled.dynamic_rendering);
}

test "optional platform-pointer members get no bogus zero default" {
    const F = @FieldType(vk.ImportMetalIOSurfaceInfoEXT, "io_surface");
    try std.testing.expectEqual(?*anyopaque, F);
    var s: vk.ImportMetalIOSurfaceInfoEXT = .{ .io_surface = null };
    try std.testing.expectEqual(vk.StructureType.import_metal_io_surface_info_ext, s.s_type);
    s.io_surface = null;

    const dev: vk.MemoryAllocateInfo = .{ .allocation_size = 0, .memory_type_index = 0 };
    try std.testing.expectEqual(vk.StructureType.memory_allocate_info, dev.s_type);
}
