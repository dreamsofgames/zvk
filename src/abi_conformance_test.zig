//! Thorough C-ABI conformance test for Layer 0: sizes, offsets, and alignments
//! for a broad sample of generated structures, checked against the x86_64 System
//! V layout of their C declarations, plus sweeps over handles and bitmasks.

const std = @import("std");
const builtin = @import("builtin");
const testing = std.testing;
const vk = @import("generated/raw.zig");

const lp64 = @sizeOf(usize) == 8 and @alignOf(usize) == 8;

const little_endian = builtin.cpu.arch.endian() == .little;

const uninstantiable = [_][]const u8{};

fn isUninstantiable(comptime name: []const u8) bool {
    inline for (uninstantiable) |bad| {
        if (comptime std.mem.eql(u8, name, bad)) return true;
    }
    return false;
}

fn expectLayout(
    comptime T: type,
    comptime expected_size: comptime_int,
    comptime expected_align: comptime_int,
) !void {
    errdefer std.debug.print(
        "layout mismatch for {s}: size {d} (want {d}), align {d} (want {d})\n",
        .{ @typeName(T), @sizeOf(T), expected_size, @alignOf(T), expected_align },
    );
    try testing.expectEqual(expected_size, @sizeOf(T));
    try testing.expectEqual(expected_align, @alignOf(T));
}

test "abi_conformance: small POD structs" {
    try expectLayout(vk.Extent2D, 8, 4);
    try testing.expectEqual(0, @offsetOf(vk.Extent2D, "width"));
    try testing.expectEqual(4, @offsetOf(vk.Extent2D, "height"));

    try expectLayout(vk.Extent3D, 12, 4);
    try testing.expectEqual(8, @offsetOf(vk.Extent3D, "depth"));

    try expectLayout(vk.Offset2D, 8, 4);
    try expectLayout(vk.Offset3D, 12, 4);
    try testing.expectEqual(0, @offsetOf(vk.Offset3D, "x"));
    try testing.expectEqual(4, @offsetOf(vk.Offset3D, "y"));
    try testing.expectEqual(8, @offsetOf(vk.Offset3D, "z"));

    try expectLayout(vk.Rect2D, 16, 4);
    try testing.expectEqual(0, @offsetOf(vk.Rect2D, "offset"));
    try testing.expectEqual(8, @offsetOf(vk.Rect2D, "extent"));

    try expectLayout(vk.Viewport, 24, 4);
    try testing.expectEqual(16, @offsetOf(vk.Viewport, "min_depth"));
    try testing.expectEqual(20, @offsetOf(vk.Viewport, "max_depth"));

    try expectLayout(vk.ClearDepthStencilValue, 8, 4);

    try expectLayout(vk.DrawIndirectCommand, 16, 4);
    try testing.expectEqual(12, @offsetOf(vk.DrawIndirectCommand, "first_instance"));

    try expectLayout(vk.DispatchIndirectCommand, 12, 4);

    try expectLayout(vk.ComponentMapping, 16, 4);
    try testing.expectEqual(12, @offsetOf(vk.ComponentMapping, "a"));

    try expectLayout(vk.ImageSubresourceRange, 20, 4);
    try testing.expectEqual(16, @offsetOf(vk.ImageSubresourceRange, "layer_count"));

    try expectLayout(vk.MemoryType, 8, 4);
    try expectLayout(vk.MemoryHeap, 16, 8);
    try testing.expectEqual(8, @offsetOf(vk.MemoryHeap, "flags"));
}

test "abi_conformance: size_t member forces 8-byte alignment" {
    try testing.expectEqual(@alignOf(usize), @alignOf(vk.SpecializationMapEntry));
    try testing.expectEqual(8 + @sizeOf(usize), @sizeOf(vk.SpecializationMapEntry));
    try testing.expectEqual(0, @offsetOf(vk.SpecializationMapEntry, "constant_id"));
    try testing.expectEqual(4, @offsetOf(vk.SpecializationMapEntry, "offset"));
    try testing.expectEqual(8, @offsetOf(vk.SpecializationMapEntry, "size"));
}

test "abi_conformance: sType/pNext prefixed create-infos" {
    if (!lp64) return error.SkipZigTest;

    try expectLayout(vk.ApplicationInfo, 48, 8);
    try testing.expectEqual(16, @offsetOf(vk.ApplicationInfo, "p_application_name"));
    try testing.expectEqual(24, @offsetOf(vk.ApplicationInfo, "application_version"));
    try testing.expectEqual(32, @offsetOf(vk.ApplicationInfo, "p_engine_name"));
    try testing.expectEqual(40, @offsetOf(vk.ApplicationInfo, "engine_version"));
    try testing.expectEqual(44, @offsetOf(vk.ApplicationInfo, "api_version"));

    try expectLayout(vk.InstanceCreateInfo, 64, 8);
    try testing.expectEqual(16, @offsetOf(vk.InstanceCreateInfo, "flags"));
    try testing.expectEqual(24, @offsetOf(vk.InstanceCreateInfo, "p_application_info"));
    try testing.expectEqual(32, @offsetOf(vk.InstanceCreateInfo, "enabled_layer_count"));
    try testing.expectEqual(40, @offsetOf(vk.InstanceCreateInfo, "pp_enabled_layer_names"));
    try testing.expectEqual(48, @offsetOf(vk.InstanceCreateInfo, "enabled_extension_count"));
    try testing.expectEqual(56, @offsetOf(vk.InstanceCreateInfo, "pp_enabled_extension_names"));

    try expectLayout(vk.PipelineShaderStageCreateInfo, 48, 8);
    try testing.expectEqual(20, @offsetOf(vk.PipelineShaderStageCreateInfo, "stage"));
    try testing.expectEqual(24, @offsetOf(vk.PipelineShaderStageCreateInfo, "module"));
    try testing.expectEqual(40, @offsetOf(vk.PipelineShaderStageCreateInfo, "p_specialization_info"));

    try expectLayout(vk.SamplerCreateInfo, 80, 8);
    try testing.expectEqual(16, @offsetOf(vk.SamplerCreateInfo, "flags"));
    try testing.expectEqual(44, @offsetOf(vk.SamplerCreateInfo, "mip_lod_bias"));
    try testing.expectEqual(76, @offsetOf(vk.SamplerCreateInfo, "unnormalized_coordinates"));
}

test "abi_conformance: pointer + count create-infos" {
    if (!lp64) return error.SkipZigTest;

    try expectLayout(vk.SubmitInfo, 72, 8);
    try testing.expectEqual(16, @offsetOf(vk.SubmitInfo, "wait_semaphore_count"));
    try testing.expectEqual(24, @offsetOf(vk.SubmitInfo, "p_wait_semaphores"));
    try testing.expectEqual(32, @offsetOf(vk.SubmitInfo, "p_wait_dst_stage_mask"));
    try testing.expectEqual(40, @offsetOf(vk.SubmitInfo, "command_buffer_count"));
    try testing.expectEqual(64, @offsetOf(vk.SubmitInfo, "p_signal_semaphores"));

    try expectLayout(vk.WriteDescriptorSet, 64, 8);
    try testing.expectEqual(16, @offsetOf(vk.WriteDescriptorSet, "dst_set"));
    try testing.expectEqual(28, @offsetOf(vk.WriteDescriptorSet, "dst_array_element"));
    try testing.expectEqual(36, @offsetOf(vk.WriteDescriptorSet, "descriptor_type"));
    try testing.expectEqual(40, @offsetOf(vk.WriteDescriptorSet, "p_image_info"));
    try testing.expectEqual(56, @offsetOf(vk.WriteDescriptorSet, "p_texel_buffer_view"));

    try expectLayout(vk.DescriptorSetLayoutBinding, 24, 8);
    try testing.expectEqual(12, @offsetOf(vk.DescriptorSetLayoutBinding, "stage_flags"));
    try testing.expectEqual(16, @offsetOf(vk.DescriptorSetLayoutBinding, "p_immutable_samplers"));

    try expectLayout(vk.GraphicsPipelineCreateInfo, 144, 8);
    try testing.expectEqual(20, @offsetOf(vk.GraphicsPipelineCreateInfo, "stage_count"));
    try testing.expectEqual(24, @offsetOf(vk.GraphicsPipelineCreateInfo, "p_stages"));
    try testing.expectEqual(96, @offsetOf(vk.GraphicsPipelineCreateInfo, "p_dynamic_state"));
    try testing.expectEqual(104, @offsetOf(vk.GraphicsPipelineCreateInfo, "layout"));
    try testing.expectEqual(120, @offsetOf(vk.GraphicsPipelineCreateInfo, "subpass"));
    try testing.expectEqual(128, @offsetOf(vk.GraphicsPipelineCreateInfo, "base_pipeline_handle"));
    try testing.expectEqual(136, @offsetOf(vk.GraphicsPipelineCreateInfo, "base_pipeline_index"));

    try expectLayout(vk.DependencyInfo, 64, 8);
    try testing.expectEqual(20, @offsetOf(vk.DependencyInfo, "memory_barrier_count"));
    try testing.expectEqual(24, @offsetOf(vk.DependencyInfo, "p_memory_barriers"));
    try testing.expectEqual(56, @offsetOf(vk.DependencyInfo, "p_image_memory_barriers"));
}

test "abi_conformance: nested structs embedded by value" {
    if (!lp64) return error.SkipZigTest;

    try expectLayout(vk.ImageCreateInfo, 88, 8);
    try testing.expectEqual(24, @offsetOf(vk.ImageCreateInfo, "format"));
    try testing.expectEqual(28, @offsetOf(vk.ImageCreateInfo, "extent"));
    try testing.expectEqual(40, @offsetOf(vk.ImageCreateInfo, "mip_levels"));
    try testing.expectEqual(64, @offsetOf(vk.ImageCreateInfo, "queue_family_index_count"));
    try testing.expectEqual(72, @offsetOf(vk.ImageCreateInfo, "p_queue_family_indices"));
    try testing.expectEqual(80, @offsetOf(vk.ImageCreateInfo, "initial_layout"));

    try expectLayout(vk.BufferCreateInfo, 56, 8);
    try testing.expectEqual(24, @offsetOf(vk.BufferCreateInfo, "size"));
    try testing.expectEqual(36, @offsetOf(vk.BufferCreateInfo, "sharing_mode"));
    try testing.expectEqual(48, @offsetOf(vk.BufferCreateInfo, "p_queue_family_indices"));

    try expectLayout(vk.ImageViewCreateInfo, 80, 8);
    try testing.expectEqual(24, @offsetOf(vk.ImageViewCreateInfo, "image"));
    try testing.expectEqual(40, @offsetOf(vk.ImageViewCreateInfo, "components"));
    try testing.expectEqual(56, @offsetOf(vk.ImageViewCreateInfo, "subresource_range"));

    try expectLayout(vk.RenderPassBeginInfo, 64, 8);
    try testing.expectEqual(32, @offsetOf(vk.RenderPassBeginInfo, "render_area"));
    try testing.expectEqual(48, @offsetOf(vk.RenderPassBeginInfo, "clear_value_count"));
    try testing.expectEqual(56, @offsetOf(vk.RenderPassBeginInfo, "p_clear_values"));
}

test "abi_conformance: structs with fixed-size arrays" {
    try expectLayout(vk.ExtensionProperties, 260, 4);
    try testing.expectEqual(0, @offsetOf(vk.ExtensionProperties, "extension_name"));
    try testing.expectEqual(256, @offsetOf(vk.ExtensionProperties, "spec_version"));
    try testing.expectEqual(256, @sizeOf(@FieldType(vk.ExtensionProperties, "extension_name")));

    try expectLayout(vk.LayerProperties, 520, 4);
    try testing.expectEqual(256, @offsetOf(vk.LayerProperties, "spec_version"));
    try testing.expectEqual(260, @offsetOf(vk.LayerProperties, "implementation_version"));
    try testing.expectEqual(264, @offsetOf(vk.LayerProperties, "description"));

    if (lp64) {
        try expectLayout(vk.PhysicalDeviceIDProperties, 64, 8);
        try testing.expectEqual(16, @offsetOf(vk.PhysicalDeviceIDProperties, "device_uuid"));
        try testing.expectEqual(32, @offsetOf(vk.PhysicalDeviceIDProperties, "driver_uuid"));
        try testing.expectEqual(48, @offsetOf(vk.PhysicalDeviceIDProperties, "device_luid"));
        try testing.expectEqual(56, @offsetOf(vk.PhysicalDeviceIDProperties, "device_node_mask"));
        try testing.expectEqual(60, @offsetOf(vk.PhysicalDeviceIDProperties, "device_luid_valid"));
    }
    try testing.expectEqual(vk.UUID_SIZE, @sizeOf(@FieldType(vk.PhysicalDeviceIDProperties, "device_uuid")));
    try testing.expectEqual(vk.LUID_SIZE, @sizeOf(@FieldType(vk.PhysicalDeviceIDProperties, "device_luid")));

    try expectLayout(vk.PhysicalDeviceMemoryProperties, 520, 8);
    try testing.expectEqual(4, @offsetOf(vk.PhysicalDeviceMemoryProperties, "memory_types"));
    try testing.expectEqual(260, @offsetOf(vk.PhysicalDeviceMemoryProperties, "memory_heap_count"));
    try testing.expectEqual(264, @offsetOf(vk.PhysicalDeviceMemoryProperties, "memory_heaps"));

    try expectLayout(vk.TransformMatrixKHR, 48, 4);
    var tm: vk.TransformMatrixKHR = .{ .matrix = .{ .{ 0, 0, 0, 0 }, .{ 0, 0, 0, 0 }, .{ 0, 0, 0, 0 } } };
    tm.matrix[1][0] = 1.0;
    const flat: *const [12]f32 = @ptrCast(&tm.matrix);
    try testing.expectEqual(@as(f32, 1.0), flat[4]);

    try expectLayout(vk.SRTDataNV, 64, 4);
    try testing.expectEqual(48, @offsetOf(vk.SRTDataNV, "qw"));
    try testing.expectEqual(60, @offsetOf(vk.SRTDataNV, "tz"));
}

test "abi_conformance: unions and structs embedding them" {
    try expectLayout(vk.ClearColorValue, 16, 4);

    try expectLayout(vk.ClearValue, 16, 4);

    var cv: vk.ClearValue = .{ .color = .{ .uint32 = .{ 0xAABBCCDD, 0, 0, 0 } } };
    try testing.expectEqual(@as(u32, 0xAABBCCDD), cv.color.uint32[0]);
    try testing.expectEqual(@as(i32, @bitCast(@as(u32, 0xAABBCCDD))), cv.color.int32[0]);
    cv.depth_stencil.stencil = 7;
    try testing.expectEqual(@as(u32, 7), cv.color.uint32[1]);

    try expectLayout(vk.ClearAttachment, 24, 4);
    try testing.expectEqual(4, @offsetOf(vk.ClearAttachment, "color_attachment"));
    try testing.expectEqual(8, @offsetOf(vk.ClearAttachment, "clear_value"));

    try expectLayout(vk.PerformanceCounterResultKHR, 8, 8);

    try testing.expectEqual(@max(8, @sizeOf(usize)), @sizeOf(vk.DeviceOrHostAddressConstKHR));
    try testing.expectEqual(@max(8, @alignOf(usize)), @alignOf(vk.DeviceOrHostAddressConstKHR));

    try expectLayout(vk.StridedDeviceAddressNV, 16, 8);
}

test "abi_conformance: C bitfield runs are 32-bit packed structs" {
    const with_bits = .{
        vk.AccelerationStructureInstanceKHR,
        vk.AccelerationStructureSRTMotionInstanceNV,
        vk.AccelerationStructureMatrixMotionInstanceNV,
        vk.ClusterAccelerationStructureGeometryIndexAndGeometryFlagsNV,
        vk.ClusterAccelerationStructureBuildTriangleClusterInfoNV,
        vk.ClusterAccelerationStructureBuildTriangleClusterTemplateInfoNV,
        vk.ClusterAccelerationStructureInstantiateClusterInfoNV,
    };
    var runs: usize = 0;
    inline for (with_bits) |T| {
        inline for (@typeInfo(T).@"struct".fields) |f| {
            if (comptime std.mem.startsWith(u8, f.name, "bits_")) {
                runs += 1;
                const info = @typeInfo(f.type).@"struct";
                try testing.expectEqual(std.builtin.Type.ContainerLayout.@"packed", info.layout);
                try testing.expectEqual(u32, info.backing_integer.?);
                try testing.expectEqual(4, @sizeOf(f.type));
                try testing.expectEqual(4, @alignOf(f.type));
                try testing.expectEqual(32, @bitSizeOf(f.type));
                comptime var bits: u16 = 0;
                inline for (info.fields) |sub| bits += @bitSizeOf(sub.type);
                try testing.expectEqual(32, bits);
            }
        }
    }
    try testing.expectEqual(@as(usize, 10), runs);
}

test "abi_conformance: VkAccelerationStructureInstanceKHR family layout" {
    if (!lp64) return error.SkipZigTest;

    try expectLayout(vk.AccelerationStructureInstanceKHR, 64, 8);
    try testing.expectEqual(0, @offsetOf(vk.AccelerationStructureInstanceKHR, "transform"));
    try testing.expectEqual(48, @offsetOf(vk.AccelerationStructureInstanceKHR, "bits_0"));
    try testing.expectEqual(52, @offsetOf(vk.AccelerationStructureInstanceKHR, "bits_1"));
    try testing.expectEqual(56, @offsetOf(vk.AccelerationStructureInstanceKHR, "acceleration_structure_reference"));

    try expectLayout(vk.AccelerationStructureMatrixMotionInstanceNV, 112, 8);
    try testing.expectEqual(48, @offsetOf(vk.AccelerationStructureMatrixMotionInstanceNV, "transform_t1"));
    try testing.expectEqual(96, @offsetOf(vk.AccelerationStructureMatrixMotionInstanceNV, "bits_0"));
    try testing.expectEqual(104, @offsetOf(vk.AccelerationStructureMatrixMotionInstanceNV, "acceleration_structure_reference"));

    try expectLayout(vk.AccelerationStructureSRTMotionInstanceNV, 144, 8);
    try testing.expectEqual(64, @offsetOf(vk.AccelerationStructureSRTMotionInstanceNV, "transform_t1"));
    try testing.expectEqual(128, @offsetOf(vk.AccelerationStructureSRTMotionInstanceNV, "bits_0"));
    try testing.expectEqual(132, @offsetOf(vk.AccelerationStructureSRTMotionInstanceNV, "bits_1"));
    try testing.expectEqual(136, @offsetOf(vk.AccelerationStructureSRTMotionInstanceNV, "acceleration_structure_reference"));

    if (!little_endian) return;
    const inst: vk.AccelerationStructureInstanceKHR = .{
        .transform = .{ .matrix = .{ .{ 0, 0, 0, 0 }, .{ 0, 0, 0, 0 }, .{ 0, 0, 0, 0 } } },
        .bits_0 = .{ .instance_custom_index = 0x123456, .mask = 0xFF },
        .bits_1 = .{ .instance_shader_binding_table_record_offset = 1, .flags = 0x02 },
        .acceleration_structure_reference = 0,
    };
    try testing.expectEqual(@as(u32, 0xFF123456), @as(u32, @bitCast(inst.bits_0)));
    try testing.expectEqual(@as(u32, 0x02000001), @as(u32, @bitCast(inst.bits_1)));
}

test "abi_conformance: VkClusterAccelerationStructure* bitfield structs" {
    if (!lp64) return error.SkipZigTest;

    const GeomIdx = vk.ClusterAccelerationStructureGeometryIndexAndGeometryFlagsNV;
    try expectLayout(GeomIdx, 4, 4);
    try testing.expectEqual(0, @offsetOf(GeomIdx, "bits_0"));
    if (little_endian) {
        const g: GeomIdx = .{ .bits_0 = .{ .geometry_index = 0xABCDEF, .reserved = 0, .geometry_flags = 0x5 } };
        try testing.expectEqual(@as(u32, 0xA0ABCDEF), @as(u32, @bitCast(g.bits_0)));
    }

    const Tri = vk.ClusterAccelerationStructureBuildTriangleClusterInfoNV;
    try expectLayout(Tri, 64, 8);
    try testing.expectEqual(4, @offsetOf(Tri, "cluster_flags"));
    try testing.expectEqual(8, @offsetOf(Tri, "bits_0"));
    try testing.expectEqual(12, @offsetOf(Tri, "base_geometry_index_and_geometry_flags"));
    try testing.expectEqual(16, @offsetOf(Tri, "index_buffer_stride"));
    try testing.expectEqual(22, @offsetOf(Tri, "opacity_micromap_index_buffer_stride"));
    try testing.expectEqual(24, @offsetOf(Tri, "index_buffer"));
    try testing.expectEqual(56, @offsetOf(Tri, "opacity_micromap_index_buffer"));

    const TriTpl = vk.ClusterAccelerationStructureBuildTriangleClusterTemplateInfoNV;
    try expectLayout(TriTpl, 72, 8);
    try testing.expectEqual(8, @offsetOf(TriTpl, "bits_0"));
    try testing.expectEqual(64, @offsetOf(TriTpl, "instantiation_bounding_box_limit"));

    const Inst = vk.ClusterAccelerationStructureInstantiateClusterInfoNV;
    try expectLayout(Inst, 32, 8);
    try testing.expectEqual(4, @offsetOf(Inst, "bits_0"));
    try testing.expectEqual(8, @offsetOf(Inst, "cluster_template_address"));
    try testing.expectEqual(16, @offsetOf(Inst, "vertex_buffer"));

    if (little_endian) {
        const t: @FieldType(Tri, "bits_0") = .{
            .triangle_count = 1,
            .vertex_count = 1,
            .position_truncate_bit_count = 0,
            .index_type = 0,
            .opacity_micromap_index_type = 0,
        };
        try testing.expectEqual(@as(u32, 1 | (1 << 9)), @as(u32, @bitCast(t)));
    }
}

test "abi_conformance: structs with 64-bit (VkFlags64) members" {
    if (!lp64) return error.SkipZigTest;

    try expectLayout(vk.MemoryBarrier2, 48, 8);
    try testing.expectEqual(16, @offsetOf(vk.MemoryBarrier2, "src_stage_mask"));
    try testing.expectEqual(24, @offsetOf(vk.MemoryBarrier2, "src_access_mask"));
    try testing.expectEqual(32, @offsetOf(vk.MemoryBarrier2, "dst_stage_mask"));
    try testing.expectEqual(40, @offsetOf(vk.MemoryBarrier2, "dst_access_mask"));
    try testing.expectEqual(8, @sizeOf(vk.PipelineStageFlags2));
    try testing.expectEqual(8, @sizeOf(vk.AccessFlags2));

    try expectLayout(vk.FormatProperties3, 40, 8);
    try testing.expectEqual(16, @offsetOf(vk.FormatProperties3, "linear_tiling_features"));
    try testing.expectEqual(32, @offsetOf(vk.FormatProperties3, "buffer_features"));
    try testing.expectEqual(8, @sizeOf(vk.FormatFeatureFlags2));
}

test "abi_conformance: VkPhysicalDeviceFeatures and VkPhysicalDeviceSparseProperties" {
    try expectLayout(vk.PhysicalDeviceFeatures, 220, 4);
    try testing.expectEqual(55, @typeInfo(vk.PhysicalDeviceFeatures).@"struct".fields.len);
    try testing.expectEqual(0, @offsetOf(vk.PhysicalDeviceFeatures, "robust_buffer_access"));
    try testing.expectEqual(4, @offsetOf(vk.PhysicalDeviceFeatures, "full_draw_index_uint32"));
    try testing.expectEqual(216, @offsetOf(vk.PhysicalDeviceFeatures, "inherited_queries"));

    try expectLayout(vk.PhysicalDeviceSparseProperties, 20, 4);
    try testing.expectEqual(16, @offsetOf(vk.PhysicalDeviceSparseProperties, "residency_non_resident_strict"));
}

test "abi_conformance: VkPhysicalDeviceLimits" {
    if (!lp64) return error.SkipZigTest;

    try expectLayout(vk.PhysicalDeviceLimits, 504, 8);
    try testing.expectEqual(0, @offsetOf(vk.PhysicalDeviceLimits, "max_image_dimension1d"));
    try testing.expectEqual(48, @offsetOf(vk.PhysicalDeviceLimits, "buffer_image_granularity"));
    try testing.expectEqual(56, @offsetOf(vk.PhysicalDeviceLimits, "sparse_address_space_size"));
    try testing.expectEqual(64, @offsetOf(vk.PhysicalDeviceLimits, "max_bound_descriptor_sets"));
    try testing.expectEqual(220, @offsetOf(vk.PhysicalDeviceLimits, "max_compute_work_group_count"));
    try testing.expectEqual(288, @offsetOf(vk.PhysicalDeviceLimits, "viewport_bounds_range"));
    try testing.expectEqual(304, @offsetOf(vk.PhysicalDeviceLimits, "min_memory_map_alignment"));
    try testing.expectEqual(312, @offsetOf(vk.PhysicalDeviceLimits, "min_texel_buffer_offset_alignment"));
    try testing.expectEqual(424, @offsetOf(vk.PhysicalDeviceLimits, "timestamp_period"));
    try testing.expectEqual(444, @offsetOf(vk.PhysicalDeviceLimits, "point_size_range"));
    try testing.expectEqual(496, @offsetOf(vk.PhysicalDeviceLimits, "non_coherent_atom_size"));
    try testing.expectEqual(12, @sizeOf(@FieldType(vk.PhysicalDeviceLimits, "max_compute_work_group_count")));
    try testing.expectEqual(8, @sizeOf(@FieldType(vk.PhysicalDeviceLimits, "viewport_bounds_range")));
}

test "abi_conformance: VkPhysicalDeviceProperties" {
    if (!lp64) return error.SkipZigTest;

    try expectLayout(vk.PhysicalDeviceProperties, 824, 8);
    try testing.expectEqual(16, @offsetOf(vk.PhysicalDeviceProperties, "device_type"));
    try testing.expectEqual(20, @offsetOf(vk.PhysicalDeviceProperties, "device_name"));
    try testing.expectEqual(276, @offsetOf(vk.PhysicalDeviceProperties, "pipeline_cache_uuid"));
    try testing.expectEqual(296, @offsetOf(vk.PhysicalDeviceProperties, "limits"));
    try testing.expectEqual(800, @offsetOf(vk.PhysicalDeviceProperties, "sparse_properties"));
    try testing.expectEqual(vk.MAX_PHYSICAL_DEVICE_NAME_SIZE, @sizeOf(@FieldType(vk.PhysicalDeviceProperties, "device_name")));
}

test "abi_conformance: returned-only output structs" {
    try expectLayout(vk.MemoryRequirements, 24, 8);
    try testing.expectEqual(8, @offsetOf(vk.MemoryRequirements, "alignment"));
    try testing.expectEqual(16, @offsetOf(vk.MemoryRequirements, "memory_type_bits"));

    try expectLayout(vk.FormatProperties, 12, 4);
    try testing.expectEqual(8, @offsetOf(vk.FormatProperties, "buffer_features"));

    try expectLayout(vk.SurfaceCapabilitiesKHR, 52, 4);
    try testing.expectEqual(8, @offsetOf(vk.SurfaceCapabilitiesKHR, "current_extent"));
    try testing.expectEqual(24, @offsetOf(vk.SurfaceCapabilitiesKHR, "max_image_extent"));
    try testing.expectEqual(32, @offsetOf(vk.SurfaceCapabilitiesKHR, "max_image_array_layers"));
    try testing.expectEqual(36, @offsetOf(vk.SurfaceCapabilitiesKHR, "supported_transforms"));
    try testing.expectEqual(48, @offsetOf(vk.SurfaceCapabilitiesKHR, "supported_usage_flags"));
}

test "abi_conformance: VkAllocationCallbacks is six pointers" {
    try testing.expectEqual(6 * @sizeOf(usize), @sizeOf(vk.AllocationCallbacks));
    try testing.expectEqual(@alignOf(usize), @alignOf(vk.AllocationCallbacks));
    try testing.expectEqual(0, @offsetOf(vk.AllocationCallbacks, "p_user_data"));
    try testing.expectEqual(1 * @sizeOf(usize), @offsetOf(vk.AllocationCallbacks, "pfn_allocation"));
    try testing.expectEqual(2 * @sizeOf(usize), @offsetOf(vk.AllocationCallbacks, "pfn_reallocation"));
    try testing.expectEqual(3 * @sizeOf(usize), @offsetOf(vk.AllocationCallbacks, "pfn_free"));
    try testing.expectEqual(4 * @sizeOf(usize), @offsetOf(vk.AllocationCallbacks, "pfn_internal_allocation"));
    try testing.expectEqual(5 * @sizeOf(usize), @offsetOf(vk.AllocationCallbacks, "pfn_internal_free"));

    inline for (@typeInfo(vk.AllocationCallbacks).@"struct".fields) |f| {
        if (comptime std.mem.startsWith(u8, f.name, "pfn_")) {
            const Ptr = switch (@typeInfo(f.type)) {
                .optional => |o| o.child,
                else => f.type,
            };
            const p = @typeInfo(Ptr).pointer;
            try testing.expectEqual(@sizeOf(usize), @sizeOf(Ptr));
            const cc = @typeInfo(p.child).@"fn".calling_convention;
            try testing.expect(std.meta.eql(cc, std.builtin.CallingConvention.c));
        }
    }
}

test "abi_conformance: every handle is pointer- or 64-bit-wide" {
    @setEvalBranchQuota(200_000);
    var dispatchable: usize = 0;
    var non_dispatchable: usize = 0;
    inline for (@typeInfo(vk).@"struct".decls) |d| {
        if (comptime isUninstantiable(d.name)) continue;
        const decl = @field(vk, d.name);
        if (@TypeOf(decl) == type and @typeInfo(decl) == .@"enum") {
            const e = @typeInfo(decl).@"enum";
            if (e.tag_type == usize) {
                try testing.expectEqual(@sizeOf(usize), @sizeOf(decl));
                try testing.expect(comptime hasField(decl, "null_handle"));
                dispatchable += 1;
            } else if (e.tag_type == u64) {
                try testing.expectEqual(8, @sizeOf(decl));
                try testing.expect(comptime hasField(decl, "null_handle"));
                non_dispatchable += 1;
            }
        }
    }
    try testing.expect(dispatchable >= 6);
    try testing.expect(non_dispatchable >= 54);
    try testing.expectEqual(@as(u64, 0), @intFromEnum(vk.Buffer.null_handle));
    try testing.expectEqual(@as(usize, 0), @intFromEnum(vk.Instance.null_handle));
}

fn hasField(comptime E: type, comptime name: []const u8) bool {
    inline for (@typeInfo(E).@"enum".fields) |f| {
        if (comptime std.mem.eql(u8, f.name, name)) return true;
    }
    return false;
}

fn auditBitmask(comptime T: type) ?[]const u8 {
    const st = @typeInfo(T).@"struct";
    const Backing = st.backing_integer orelse return "packed struct has no backing integer";

    if (Backing != u32 and Backing != u64)
        return "backing integer is neither u32 (VkFlags) nor u64 (VkFlags64)";
    if (@bitSizeOf(T) != @bitSizeOf(Backing))
        return "@bitSizeOf does not equal the backing integer width";
    if (@sizeOf(T) != @sizeOf(Backing))
        return "@sizeOf does not equal @sizeOf of the backing integer";
    if (@alignOf(T) != @alignOf(Backing))
        return "@alignOf does not equal @alignOf of the backing integer";

    if (@as(Backing, @bitCast(T{})) != 0)
        return "the default value does not bitcast to 0";

    var seen: Backing = 0;
    var covered: u16 = 0;
    inline for (st.fields) |f| {
        if (f.type == bool) {
            if (@bitSizeOf(f.type) != 1)
                return "bool field " ++ f.name ++ " is not exactly one bit";
            if (f.defaultValue()) |dv| {
                if (dv) return "bool field " ++ f.name ++ " defaults to true";
            } else return "bool field " ++ f.name ++ " has no default";

            var one: T = .{};
            @field(one, f.name) = true;
            const mask: Backing = @bitCast(one);
            if (@popCount(mask) != 1)
                return "setting only " ++ f.name ++ " did not yield a power of two";
            if (seen & mask != 0)
                return "field " ++ f.name ++ " collides with an earlier field's bit";
            seen |= mask;

            const back: T = @bitCast(mask);
            if (!@field(back, f.name))
                return "round-trip through the backing integer lost " ++ f.name;
            if (@as(Backing, @bitCast(back)) != mask)
                return "round-trip through the backing integer changed " ++ f.name;
        } else {
            if (!std.mem.startsWith(u8, f.name, "_reserved_"))
                return "non-bool field " ++ f.name ++ " is not reserved padding";
            const ti = @typeInfo(f.type);
            if (ti != .int or ti.int.signedness != .unsigned)
                return "reserved field " ++ f.name ++ " is not an unsigned integer";
            if (f.defaultValue()) |dv| {
                if (dv != 0) return "reserved field " ++ f.name ++ " does not default to 0";
            } else return "reserved field " ++ f.name ++ " has no default";
        }
        covered += @bitSizeOf(f.type);
    }
    if (covered != @bitSizeOf(Backing))
        return "fields do not cover the backing integer exactly";

    var all: T = .{};
    inline for (st.fields) |f| {
        if (f.type == bool) @field(all, f.name) = true;
    }
    if (@as(Backing, @bitCast(all)) != seen)
        return "OR of all named bits does not equal the all-set value";
    const all_back: T = @bitCast(seen);
    if (@as(Backing, @bitCast(all_back)) != seen)
        return "the all-set value does not round-trip";

    return null;
}

fn isBitmask(comptime T: type) bool {
    const ti = @typeInfo(T);
    return ti == .@"struct" and ti.@"struct".layout == .@"packed" and
        ti.@"struct".backing_integer != null;
}

test "abi_conformance: every generated bitmask round-trips through its backing integer" {
    @setEvalBranchQuota(10_000_000);

    var total: usize = 0;
    var u32_backed: usize = 0;
    var u64_backed: usize = 0;
    inline for (@typeInfo(vk).@"struct".decls) |d| {
        if (comptime isUninstantiable(d.name)) continue;
        const decl = @field(vk, d.name);
        if (@TypeOf(decl) == type and comptime isBitmask(decl)) {
            if (comptime auditBitmask(decl)) |why| {
                std.debug.print("bitmask ABI violation in {s}: {s}\n", .{ d.name, why });
                return error.BitmaskAbiViolation;
            }
            total += 1;
            if (@typeInfo(decl).@"struct".backing_integer.? == u32) u32_backed += 1 else u64_backed += 1;
        }
    }

    try testing.expect(total >= 234);
    try testing.expect(u64_backed >= 16);
    try testing.expect(u32_backed >= 218);
}

test "abi_conformance: known flag bit positions match the C headers" {
    try testing.expectEqual(@as(u32, 0x20), @as(u32, @bitCast(vk.ShaderStageFlags{ .compute = true })));
    try testing.expectEqual(
        @as(u64, 0x0000000000010000),
        @as(u64, @bitCast(vk.PipelineStageFlags2{ .all_commands = true })),
    );
    try testing.expectEqual(
        @as(u64, 0x0000000100000000),
        @as(u64, @bitCast(vk.AccessFlags2{ .shader_sampled_read = true })),
    );
    try testing.expectEqual(
        @as(u64, 0x0000000080000000),
        @as(u64, @bitCast(vk.FormatFeatureFlags2{ .storage_read_without_format = true })),
    );
    try testing.expectEqual(@as(u32, 0x4), @as(u32, @bitCast(vk.SampleCountFlags{ .@"4" = true })));
}

test "abi_conformance: every generated enum is a non-exhaustive i32" {
    @setEvalBranchQuota(1_000_000);

    var checked: usize = 0;
    inline for (@typeInfo(vk).@"struct".decls) |d| {
        if (comptime isUninstantiable(d.name)) continue;
        const decl = @field(vk, d.name);
        if (@TypeOf(decl) == type and @typeInfo(decl) == .@"enum") {
            const e = @typeInfo(decl).@"enum";
            if (e.tag_type == usize or e.tag_type == u64) continue;
            errdefer std.debug.print("enum {s} is not a non-exhaustive i32\n", .{d.name});
            try testing.expectEqual(i32, e.tag_type);
            try testing.expectEqual(4, @sizeOf(decl));
            try testing.expectEqual(4, @alignOf(decl));
            try testing.expect(!e.is_exhaustive);
            checked += 1;
        }
    }
    try testing.expect(checked >= 163);
}

test "abi_conformance: enum round-trips through i32 including unknown values" {
    const unknown: vk.Result = @enumFromInt(@as(i32, -1000999999));
    try testing.expectEqual(@as(i32, -1000999999), @intFromEnum(unknown));
    const unknown_fmt: vk.Format = @enumFromInt(@as(i32, 1000999999));
    try testing.expectEqual(@as(i32, 1000999999), @intFromEnum(unknown_fmt));
    const rt: vk.ImageLayout = @enumFromInt(@intFromEnum(vk.ImageLayout.present_src_khr));
    try testing.expectEqual(vk.ImageLayout.present_src_khr, rt);
}

test "abi_conformance: enum values spot-checked against the registry" {
    try testing.expectEqual(@as(i32, 126), @intFromEnum(vk.Format.d32_sfloat));
    try testing.expectEqual(@as(i32, 184), @intFromEnum(vk.Format.astc_12x12_srgb_block));
    try testing.expectEqual(@as(i32, 9), @intFromEnum(vk.DescriptorType.storage_buffer_dynamic));
    try testing.expectEqual(@as(i32, 25), @intFromEnum(vk.ObjectType.command_pool));
    try testing.expectEqual(@as(i32, 6), @intFromEnum(vk.BlendFactor.src_alpha));
    try testing.expectEqual(@as(i32, 1), @intFromEnum(vk.DynamicState.scissor));
    try testing.expectEqual(@as(i32, 3), @intFromEnum(vk.DriverId.mesa_radv));
    try testing.expectEqual(@as(i32, 0x10005), @intFromEnum(vk.VendorId.mesa));
    try testing.expectEqual(@as(i32, 0), @intFromEnum(vk.StructureType.application_info));
    try testing.expectEqual(@as(i32, 14), @intFromEnum(vk.StructureType.image_create_info));
    try testing.expectEqual(
        @as(i32, 53),
        @intFromEnum(vk.StructureType.physical_device_vulkan_1_3_features),
    );

    try testing.expectEqual(@as(i32, 1000001002), @intFromEnum(vk.ImageLayout.present_src_khr));
    try testing.expectEqual(@as(i32, 1000165000), @intFromEnum(vk.PipelineBindPoint.ray_tracing_khr));
    try testing.expectEqual(
        @as(i32, 1000150000),
        @intFromEnum(vk.DescriptorType.acceleration_structure_khr),
    );
    try testing.expectEqual(
        @as(i32, 1000128004),
        @intFromEnum(vk.StructureType.debug_utils_messenger_create_info_ext),
    );
    try testing.expectEqual(@as(i32, 1000314000), @intFromEnum(vk.StructureType.memory_barrier_2));
    try testing.expectEqual(@as(i32, 1000265000), @intFromEnum(vk.IndexType.uint8));
    try testing.expectEqual(vk.IndexType.uint8, vk.IndexType.uint8_khr);

    try testing.expectEqual(@as(i32, -2), @intFromEnum(vk.Result.error_out_of_device_memory));
    try testing.expectEqual(@as(i32, -12), @intFromEnum(vk.Result.error_fragmented_pool));
    try testing.expectEqual(@as(i32, -13), @intFromEnum(vk.Result.error_unknown));
    try testing.expectEqual(@as(i32, -1000011001), @intFromEnum(vk.Result.error_validation_failed));
    try testing.expectEqual(vk.Result.error_validation_failed, vk.Result.error_validation_failed_ext);
    try testing.expectEqual(@as(i32, -1000000000), @intFromEnum(vk.Result.error_surface_lost_khr));
}

test "structs once excluded as uninstantiable now compile" {
    _ = vk.VideoEncodeH264SessionParametersAddInfoKHR{};
    _ = vk.VideoEncodeH265SessionParametersAddInfoKHR{};
    _ = vk.VideoDecodeH264SessionParametersAddInfoKHR{};
    _ = vk.VideoDecodeH265SessionParametersAddInfoKHR{};
    _ = vk.VideoEncodeAV1SessionParametersCreateInfoKHR{ .p_std_sequence_header = undefined };
    _ = vk.ImportMetalIOSurfaceInfoEXT{ .io_surface = null };

    try testing.expectEqual(@as(usize, 0), uninstantiable.len);

    try testing.expectEqual(?*anyopaque, vk.RemoteAddressNV);

    try testing.expectEqual(
        ?vk.PfnInternalAllocationNotification,
        @FieldType(vk.AllocationCallbacks, "pfn_internal_allocation"),
    );
    const cb: vk.AllocationCallbacks = .{
        .p_user_data = null,
        .pfn_allocation = undefined,
        .pfn_reallocation = undefined,
        .pfn_free = undefined,
    };
    try testing.expectEqual(@as(?vk.PfnInternalFreeNotification, null), cb.pfn_internal_free);
}
