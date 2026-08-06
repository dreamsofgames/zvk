//! Comptime API-surface selection for zvk: the core versions, the
//! extension enum and its registry metadata, the `Config` selector, and
//! the three dispatch tables, generated from `vk.xml` 1.4.358 on 2026-08-05.
//! Regenerate with `zig build generate` rather than editing this file.

const std = @import("std");
const raw = @import("raw.zig");

pub const ApiVersion = enum(u32) {
    /// `VK_VERSION_1_0`
    @"1_0" = (@as(u32, 1) << 22) | (@as(u32, 0) << 12),
    /// `VK_VERSION_1_1`
    @"1_1" = (@as(u32, 1) << 22) | (@as(u32, 1) << 12),
    /// `VK_VERSION_1_2`
    @"1_2" = (@as(u32, 1) << 22) | (@as(u32, 2) << 12),
    /// `VK_VERSION_1_3`
    @"1_3" = (@as(u32, 1) << 22) | (@as(u32, 3) << 12),
    /// `VK_VERSION_1_4`
    @"1_4" = (@as(u32, 1) << 22) | (@as(u32, 4) << 12),

    pub fn apiVersion(self: ApiVersion) u32 {
        return @intFromEnum(self);
    }

    pub fn atLeast(self: ApiVersion, other: ApiVersion) bool {
        return @intFromEnum(self) >= @intFromEnum(other);
    }
};

pub const Extension = enum {
    /// `VK_KHR_surface`
    khr_surface,
    /// `VK_KHR_swapchain`
    khr_swapchain,
    /// `VK_KHR_display`
    khr_display,
    /// `VK_KHR_display_swapchain`
    khr_display_swapchain,
    /// `VK_KHR_xlib_surface`
    khr_xlib_surface,
    /// `VK_KHR_xcb_surface`
    khr_xcb_surface,
    /// `VK_KHR_wayland_surface`
    khr_wayland_surface,
    /// `VK_KHR_android_surface`
    khr_android_surface,
    /// `VK_KHR_win32_surface`
    khr_win32_surface,
    /// `VK_EXT_debug_report`
    ext_debug_report,
    /// `VK_NV_glsl_shader`
    nv_glsl_shader,
    /// `VK_EXT_depth_range_unrestricted`
    ext_depth_range_unrestricted,
    /// `VK_KHR_sampler_mirror_clamp_to_edge`
    khr_sampler_mirror_clamp_to_edge,
    /// `VK_IMG_filter_cubic`
    img_filter_cubic,
    /// `VK_AMD_rasterization_order`
    amd_rasterization_order,
    /// `VK_AMD_shader_trinary_minmax`
    amd_shader_trinary_minmax,
    /// `VK_AMD_shader_explicit_vertex_parameter`
    amd_shader_explicit_vertex_parameter,
    /// `VK_EXT_debug_marker`
    ext_debug_marker,
    /// `VK_KHR_video_queue`
    khr_video_queue,
    /// `VK_KHR_video_decode_queue`
    khr_video_decode_queue,
    /// `VK_AMD_gcn_shader`
    amd_gcn_shader,
    /// `VK_NV_dedicated_allocation`
    nv_dedicated_allocation,
    /// `VK_EXT_transform_feedback`
    ext_transform_feedback,
    /// `VK_NVX_binary_import`
    nvx_binary_import,
    /// `VK_NVX_image_view_handle`
    nvx_image_view_handle,
    /// `VK_AMD_draw_indirect_count`
    amd_draw_indirect_count,
    /// `VK_AMD_negative_viewport_height`
    amd_negative_viewport_height,
    /// `VK_AMD_gpu_shader_half_float`
    amd_gpu_shader_half_float,
    /// `VK_AMD_shader_ballot`
    amd_shader_ballot,
    /// `VK_KHR_video_encode_h264`
    khr_video_encode_h264,
    /// `VK_KHR_video_encode_h265`
    khr_video_encode_h265,
    /// `VK_KHR_video_decode_h264`
    khr_video_decode_h264,
    /// `VK_AMD_texture_gather_bias_lod`
    amd_texture_gather_bias_lod,
    /// `VK_AMD_shader_info`
    amd_shader_info,
    /// `VK_KHR_dynamic_rendering`
    khr_dynamic_rendering,
    /// `VK_AMD_shader_image_load_store_lod`
    amd_shader_image_load_store_lod,
    /// `VK_GGP_stream_descriptor_surface`
    ggp_stream_descriptor_surface,
    /// `VK_NV_corner_sampled_image`
    nv_corner_sampled_image,
    /// `VK_KHR_multiview`
    khr_multiview,
    /// `VK_IMG_format_pvrtc`
    img_format_pvrtc,
    /// `VK_NV_external_memory_capabilities`
    nv_external_memory_capabilities,
    /// `VK_NV_external_memory`
    nv_external_memory,
    /// `VK_NV_external_memory_win32`
    nv_external_memory_win32,
    /// `VK_NV_win32_keyed_mutex`
    nv_win32_keyed_mutex,
    /// `VK_KHR_get_physical_device_properties2`
    khr_get_physical_device_properties2,
    /// `VK_KHR_device_group`
    khr_device_group,
    /// `VK_EXT_validation_flags`
    ext_validation_flags,
    /// `VK_NN_vi_surface`
    nn_vi_surface,
    /// `VK_KHR_shader_draw_parameters`
    khr_shader_draw_parameters,
    /// `VK_EXT_shader_subgroup_ballot`
    ext_shader_subgroup_ballot,
    /// `VK_EXT_shader_subgroup_vote`
    ext_shader_subgroup_vote,
    /// `VK_EXT_texture_compression_astc_hdr`
    ext_texture_compression_astc_hdr,
    /// `VK_EXT_astc_decode_mode`
    ext_astc_decode_mode,
    /// `VK_EXT_pipeline_robustness`
    ext_pipeline_robustness,
    /// `VK_KHR_maintenance1`
    khr_maintenance1,
    /// `VK_KHR_device_group_creation`
    khr_device_group_creation,
    /// `VK_KHR_external_memory_capabilities`
    khr_external_memory_capabilities,
    /// `VK_KHR_external_memory`
    khr_external_memory,
    /// `VK_KHR_external_memory_win32`
    khr_external_memory_win32,
    /// `VK_KHR_external_memory_fd`
    khr_external_memory_fd,
    /// `VK_KHR_win32_keyed_mutex`
    khr_win32_keyed_mutex,
    /// `VK_KHR_external_semaphore_capabilities`
    khr_external_semaphore_capabilities,
    /// `VK_KHR_external_semaphore`
    khr_external_semaphore,
    /// `VK_KHR_external_semaphore_win32`
    khr_external_semaphore_win32,
    /// `VK_KHR_external_semaphore_fd`
    khr_external_semaphore_fd,
    /// `VK_KHR_push_descriptor`
    khr_push_descriptor,
    /// `VK_EXT_conditional_rendering`
    ext_conditional_rendering,
    /// `VK_KHR_shader_float16_int8`
    khr_shader_float16_int8,
    /// `VK_KHR_16bit_storage`
    khr_16bit_storage,
    /// `VK_KHR_incremental_present`
    khr_incremental_present,
    /// `VK_KHR_descriptor_update_template`
    khr_descriptor_update_template,
    /// `VK_NV_clip_space_w_scaling`
    nv_clip_space_w_scaling,
    /// `VK_EXT_direct_mode_display`
    ext_direct_mode_display,
    /// `VK_EXT_acquire_xlib_display`
    ext_acquire_xlib_display,
    /// `VK_EXT_display_surface_counter`
    ext_display_surface_counter,
    /// `VK_EXT_display_control`
    ext_display_control,
    /// `VK_GOOGLE_display_timing`
    google_display_timing,
    /// `VK_NV_sample_mask_override_coverage`
    nv_sample_mask_override_coverage,
    /// `VK_NV_geometry_shader_passthrough`
    nv_geometry_shader_passthrough,
    /// `VK_NV_viewport_array2`
    nv_viewport_array2,
    /// `VK_NVX_multiview_per_view_attributes`
    nvx_multiview_per_view_attributes,
    /// `VK_NV_viewport_swizzle`
    nv_viewport_swizzle,
    /// `VK_EXT_discard_rectangles`
    ext_discard_rectangles,
    /// `VK_EXT_conservative_rasterization`
    ext_conservative_rasterization,
    /// `VK_EXT_depth_clip_enable`
    ext_depth_clip_enable,
    /// `VK_EXT_swapchain_colorspace`
    ext_swapchain_colorspace,
    /// `VK_EXT_hdr_metadata`
    ext_hdr_metadata,
    /// `VK_KHR_imageless_framebuffer`
    khr_imageless_framebuffer,
    /// `VK_KHR_create_renderpass2`
    khr_create_renderpass2,
    /// `VK_IMG_relaxed_line_rasterization`
    img_relaxed_line_rasterization,
    /// `VK_KHR_shared_presentable_image`
    khr_shared_presentable_image,
    /// `VK_KHR_external_fence_capabilities`
    khr_external_fence_capabilities,
    /// `VK_KHR_external_fence`
    khr_external_fence,
    /// `VK_KHR_external_fence_win32`
    khr_external_fence_win32,
    /// `VK_KHR_external_fence_fd`
    khr_external_fence_fd,
    /// `VK_KHR_performance_query`
    khr_performance_query,
    /// `VK_KHR_maintenance2`
    khr_maintenance2,
    /// `VK_KHR_get_surface_capabilities2`
    khr_get_surface_capabilities2,
    /// `VK_KHR_variable_pointers`
    khr_variable_pointers,
    /// `VK_KHR_get_display_properties2`
    khr_get_display_properties2,
    /// `VK_MVK_ios_surface`
    mvk_ios_surface,
    /// `VK_MVK_macos_surface`
    mvk_macos_surface,
    /// `VK_EXT_external_memory_dma_buf`
    ext_external_memory_dma_buf,
    /// `VK_EXT_queue_family_foreign`
    ext_queue_family_foreign,
    /// `VK_KHR_dedicated_allocation`
    khr_dedicated_allocation,
    /// `VK_EXT_debug_utils`
    ext_debug_utils,
    /// `VK_ANDROID_external_memory_android_hardware_buffer`
    android_external_memory_android_hardware_buffer,
    /// `VK_EXT_sampler_filter_minmax`
    ext_sampler_filter_minmax,
    /// `VK_KHR_storage_buffer_storage_class`
    khr_storage_buffer_storage_class,
    /// `VK_AMD_gpu_shader_int16`
    amd_gpu_shader_int16,
    /// `VK_AMD_gpa_interface`
    amd_gpa_interface,
    /// `VK_AMDX_shader_enqueue`
    amdx_shader_enqueue,
    /// `VK_EXT_descriptor_heap`
    ext_descriptor_heap,
    /// `VK_AMD_mixed_attachment_samples`
    amd_mixed_attachment_samples,
    /// `VK_AMD_shader_fragment_mask`
    amd_shader_fragment_mask,
    /// `VK_EXT_inline_uniform_block`
    ext_inline_uniform_block,
    /// `VK_EXT_shader_stencil_export`
    ext_shader_stencil_export,
    /// `VK_KHR_shader_bfloat16`
    khr_shader_bfloat16,
    /// `VK_EXT_sample_locations`
    ext_sample_locations,
    /// `VK_KHR_relaxed_block_layout`
    khr_relaxed_block_layout,
    /// `VK_KHR_get_memory_requirements2`
    khr_get_memory_requirements2,
    /// `VK_KHR_image_format_list`
    khr_image_format_list,
    /// `VK_EXT_blend_operation_advanced`
    ext_blend_operation_advanced,
    /// `VK_NV_fragment_coverage_to_color`
    nv_fragment_coverage_to_color,
    /// `VK_KHR_acceleration_structure`
    khr_acceleration_structure,
    /// `VK_KHR_ray_tracing_pipeline`
    khr_ray_tracing_pipeline,
    /// `VK_KHR_ray_query`
    khr_ray_query,
    /// `VK_NV_framebuffer_mixed_samples`
    nv_framebuffer_mixed_samples,
    /// `VK_NV_fill_rectangle`
    nv_fill_rectangle,
    /// `VK_NV_shader_sm_builtins`
    nv_shader_sm_builtins,
    /// `VK_EXT_post_depth_coverage`
    ext_post_depth_coverage,
    /// `VK_KHR_sampler_ycbcr_conversion`
    khr_sampler_ycbcr_conversion,
    /// `VK_KHR_bind_memory2`
    khr_bind_memory2,
    /// `VK_EXT_image_drm_format_modifier`
    ext_image_drm_format_modifier,
    /// `VK_EXT_validation_cache`
    ext_validation_cache,
    /// `VK_EXT_descriptor_indexing`
    ext_descriptor_indexing,
    /// `VK_EXT_shader_viewport_index_layer`
    ext_shader_viewport_index_layer,
    /// `VK_KHR_portability_subset`
    khr_portability_subset,
    /// `VK_NV_shading_rate_image`
    nv_shading_rate_image,
    /// `VK_NV_ray_tracing`
    nv_ray_tracing,
    /// `VK_NV_representative_fragment_test`
    nv_representative_fragment_test,
    /// `VK_KHR_maintenance3`
    khr_maintenance3,
    /// `VK_KHR_draw_indirect_count`
    khr_draw_indirect_count,
    /// `VK_EXT_filter_cubic`
    ext_filter_cubic,
    /// `VK_QCOM_render_pass_shader_resolve`
    qcom_render_pass_shader_resolve,
    /// `VK_QCOM_cooperative_matrix_conversion`
    qcom_cooperative_matrix_conversion,
    /// `VK_QCOM_elapsed_timer_query`
    qcom_elapsed_timer_query,
    /// `VK_EXT_global_priority`
    ext_global_priority,
    /// `VK_KHR_shader_subgroup_extended_types`
    khr_shader_subgroup_extended_types,
    /// `VK_KHR_8bit_storage`
    khr_8bit_storage,
    /// `VK_EXT_external_memory_host`
    ext_external_memory_host,
    /// `VK_AMD_buffer_marker`
    amd_buffer_marker,
    /// `VK_KHR_shader_atomic_int64`
    khr_shader_atomic_int64,
    /// `VK_KHR_shader_clock`
    khr_shader_clock,
    /// `VK_AMD_pipeline_compiler_control`
    amd_pipeline_compiler_control,
    /// `VK_EXT_calibrated_timestamps`
    ext_calibrated_timestamps,
    /// `VK_AMD_shader_core_properties`
    amd_shader_core_properties,
    /// `VK_KHR_video_decode_h265`
    khr_video_decode_h265,
    /// `VK_KHR_global_priority`
    khr_global_priority,
    /// `VK_AMD_memory_overallocation_behavior`
    amd_memory_overallocation_behavior,
    /// `VK_EXT_vertex_attribute_divisor`
    ext_vertex_attribute_divisor,
    /// `VK_GGP_frame_token`
    ggp_frame_token,
    /// `VK_EXT_pipeline_creation_feedback`
    ext_pipeline_creation_feedback,
    /// `VK_KHR_driver_properties`
    khr_driver_properties,
    /// `VK_KHR_shader_float_controls`
    khr_shader_float_controls,
    /// `VK_NV_shader_subgroup_partitioned`
    nv_shader_subgroup_partitioned,
    /// `VK_KHR_depth_stencil_resolve`
    khr_depth_stencil_resolve,
    /// `VK_KHR_swapchain_mutable_format`
    khr_swapchain_mutable_format,
    /// `VK_NV_compute_shader_derivatives`
    nv_compute_shader_derivatives,
    /// `VK_NV_mesh_shader`
    nv_mesh_shader,
    /// `VK_NV_fragment_shader_barycentric`
    nv_fragment_shader_barycentric,
    /// `VK_NV_shader_image_footprint`
    nv_shader_image_footprint,
    /// `VK_NV_scissor_exclusive`
    nv_scissor_exclusive,
    /// `VK_NV_device_diagnostic_checkpoints`
    nv_device_diagnostic_checkpoints,
    /// `VK_KHR_timeline_semaphore`
    khr_timeline_semaphore,
    /// `VK_EXT_present_timing`
    ext_present_timing,
    /// `VK_INTEL_shader_integer_functions2`
    intel_shader_integer_functions2,
    /// `VK_INTEL_performance_query`
    intel_performance_query,
    /// `VK_KHR_vulkan_memory_model`
    khr_vulkan_memory_model,
    /// `VK_EXT_pci_bus_info`
    ext_pci_bus_info,
    /// `VK_AMD_display_native_hdr`
    amd_display_native_hdr,
    /// `VK_FUCHSIA_imagepipe_surface`
    fuchsia_imagepipe_surface,
    /// `VK_KHR_shader_terminate_invocation`
    khr_shader_terminate_invocation,
    /// `VK_EXT_metal_surface`
    ext_metal_surface,
    /// `VK_EXT_fragment_density_map`
    ext_fragment_density_map,
    /// `VK_EXT_scalar_block_layout`
    ext_scalar_block_layout,
    /// `VK_GOOGLE_hlsl_functionality1`
    google_hlsl_functionality1,
    /// `VK_GOOGLE_decorate_string`
    google_decorate_string,
    /// `VK_EXT_subgroup_size_control`
    ext_subgroup_size_control,
    /// `VK_KHR_fragment_shading_rate`
    khr_fragment_shading_rate,
    /// `VK_AMD_shader_core_properties2`
    amd_shader_core_properties2,
    /// `VK_AMD_device_coherent_memory`
    amd_device_coherent_memory,
    /// `VK_KHR_shader_constant_data`
    khr_shader_constant_data,
    /// `VK_KHR_dynamic_rendering_local_read`
    khr_dynamic_rendering_local_read,
    /// `VK_KHR_shader_abort`
    khr_shader_abort,
    /// `VK_EXT_shader_image_atomic_int64`
    ext_shader_image_atomic_int64,
    /// `VK_KHR_shader_quad_control`
    khr_shader_quad_control,
    /// `VK_KHR_spirv_1_4`
    khr_spirv_1_4,
    /// `VK_EXT_memory_budget`
    ext_memory_budget,
    /// `VK_EXT_memory_priority`
    ext_memory_priority,
    /// `VK_KHR_surface_protected_capabilities`
    khr_surface_protected_capabilities,
    /// `VK_NV_dedicated_allocation_image_aliasing`
    nv_dedicated_allocation_image_aliasing,
    /// `VK_KHR_separate_depth_stencil_layouts`
    khr_separate_depth_stencil_layouts,
    /// `VK_EXT_buffer_device_address`
    ext_buffer_device_address,
    /// `VK_EXT_tooling_info`
    ext_tooling_info,
    /// `VK_EXT_separate_stencil_usage`
    ext_separate_stencil_usage,
    /// `VK_EXT_validation_features`
    ext_validation_features,
    /// `VK_KHR_present_wait`
    khr_present_wait,
    /// `VK_NV_cooperative_matrix`
    nv_cooperative_matrix,
    /// `VK_NV_coverage_reduction_mode`
    nv_coverage_reduction_mode,
    /// `VK_EXT_fragment_shader_interlock`
    ext_fragment_shader_interlock,
    /// `VK_EXT_ycbcr_image_arrays`
    ext_ycbcr_image_arrays,
    /// `VK_KHR_uniform_buffer_standard_layout`
    khr_uniform_buffer_standard_layout,
    /// `VK_EXT_provoking_vertex`
    ext_provoking_vertex,
    /// `VK_EXT_full_screen_exclusive`
    ext_full_screen_exclusive,
    /// `VK_EXT_headless_surface`
    ext_headless_surface,
    /// `VK_KHR_buffer_device_address`
    khr_buffer_device_address,
    /// `VK_EXT_line_rasterization`
    ext_line_rasterization,
    /// `VK_EXT_shader_atomic_float`
    ext_shader_atomic_float,
    /// `VK_EXT_host_query_reset`
    ext_host_query_reset,
    /// `VK_EXT_index_type_uint8`
    ext_index_type_uint8,
    /// `VK_EXT_extended_dynamic_state`
    ext_extended_dynamic_state,
    /// `VK_KHR_deferred_host_operations`
    khr_deferred_host_operations,
    /// `VK_KHR_pipeline_executable_properties`
    khr_pipeline_executable_properties,
    /// `VK_EXT_host_image_copy`
    ext_host_image_copy,
    /// `VK_KHR_map_memory2`
    khr_map_memory2,
    /// `VK_EXT_map_memory_placed`
    ext_map_memory_placed,
    /// `VK_EXT_shader_atomic_float2`
    ext_shader_atomic_float2,
    /// `VK_EXT_surface_maintenance1`
    ext_surface_maintenance1,
    /// `VK_EXT_swapchain_maintenance1`
    ext_swapchain_maintenance1,
    /// `VK_EXT_shader_demote_to_helper_invocation`
    ext_shader_demote_to_helper_invocation,
    /// `VK_NV_device_generated_commands`
    nv_device_generated_commands,
    /// `VK_NV_inherited_viewport_scissor`
    nv_inherited_viewport_scissor,
    /// `VK_KHR_shader_integer_dot_product`
    khr_shader_integer_dot_product,
    /// `VK_EXT_texel_buffer_alignment`
    ext_texel_buffer_alignment,
    /// `VK_QCOM_render_pass_transform`
    qcom_render_pass_transform,
    /// `VK_EXT_depth_bias_control`
    ext_depth_bias_control,
    /// `VK_EXT_device_memory_report`
    ext_device_memory_report,
    /// `VK_EXT_acquire_drm_display`
    ext_acquire_drm_display,
    /// `VK_EXT_robustness2`
    ext_robustness2,
    /// `VK_EXT_custom_border_color`
    ext_custom_border_color,
    /// `VK_EXT_texture_compression_astc_3d`
    ext_texture_compression_astc_3d,
    /// `VK_GOOGLE_user_type`
    google_user_type,
    /// `VK_KHR_pipeline_library`
    khr_pipeline_library,
    /// `VK_NV_present_barrier`
    nv_present_barrier,
    /// `VK_KHR_shader_non_semantic_info`
    khr_shader_non_semantic_info,
    /// `VK_KHR_present_id`
    khr_present_id,
    /// `VK_EXT_private_data`
    ext_private_data,
    /// `VK_EXT_pipeline_creation_cache_control`
    ext_pipeline_creation_cache_control,
    /// `VK_KHR_video_encode_queue`
    khr_video_encode_queue,
    /// `VK_NV_device_diagnostics_config`
    nv_device_diagnostics_config,
    /// `VK_QCOM_render_pass_store_ops`
    qcom_render_pass_store_ops,
    /// `VK_QCOM_queue_perf_hint`
    qcom_queue_perf_hint,
    /// `VK_QCOM_image_processing3`
    qcom_image_processing3,
    /// `VK_QCOM_shader_multiple_wait_queues`
    qcom_shader_multiple_wait_queues,
    /// `VK_EXT_shader_split_barrier`
    ext_shader_split_barrier,
    /// `VK_NV_cuda_kernel_launch`
    nv_cuda_kernel_launch,
    /// `VK_QCOM_tile_shading`
    qcom_tile_shading,
    /// `VK_NV_low_latency`
    nv_low_latency,
    /// `VK_EXT_metal_objects`
    ext_metal_objects,
    /// `VK_KHR_synchronization2`
    khr_synchronization2,
    /// `VK_EXT_descriptor_buffer`
    ext_descriptor_buffer,
    /// `VK_KHR_device_address_commands`
    khr_device_address_commands,
    /// `VK_EXT_graphics_pipeline_library`
    ext_graphics_pipeline_library,
    /// `VK_AMD_shader_early_and_late_fragment_tests`
    amd_shader_early_and_late_fragment_tests,
    /// `VK_KHR_fragment_shader_barycentric`
    khr_fragment_shader_barycentric,
    /// `VK_KHR_shader_subgroup_uniform_control_flow`
    khr_shader_subgroup_uniform_control_flow,
    /// `VK_KHR_zero_initialize_workgroup_memory`
    khr_zero_initialize_workgroup_memory,
    /// `VK_NV_fragment_shading_rate_enums`
    nv_fragment_shading_rate_enums,
    /// `VK_NV_ray_tracing_motion_blur`
    nv_ray_tracing_motion_blur,
    /// `VK_EXT_mesh_shader`
    ext_mesh_shader,
    /// `VK_EXT_ycbcr_2plane_444_formats`
    ext_ycbcr_2plane_444_formats,
    /// `VK_EXT_fragment_density_map2`
    ext_fragment_density_map2,
    /// `VK_QCOM_rotated_copy_commands`
    qcom_rotated_copy_commands,
    /// `VK_EXT_image_robustness`
    ext_image_robustness,
    /// `VK_KHR_workgroup_memory_explicit_layout`
    khr_workgroup_memory_explicit_layout,
    /// `VK_KHR_copy_commands2`
    khr_copy_commands2,
    /// `VK_EXT_image_compression_control`
    ext_image_compression_control,
    /// `VK_EXT_attachment_feedback_loop_layout`
    ext_attachment_feedback_loop_layout,
    /// `VK_EXT_4444_formats`
    ext_4444_formats,
    /// `VK_EXT_device_fault`
    ext_device_fault,
    /// `VK_ARM_rasterization_order_attachment_access`
    arm_rasterization_order_attachment_access,
    /// `VK_EXT_rgba10x6_formats`
    ext_rgba10x6_formats,
    /// `VK_NV_acquire_winrt_display`
    nv_acquire_winrt_display,
    /// `VK_EXT_directfb_surface`
    ext_directfb_surface,
    /// `VK_VALVE_mutable_descriptor_type`
    valve_mutable_descriptor_type,
    /// `VK_EXT_vertex_input_dynamic_state`
    ext_vertex_input_dynamic_state,
    /// `VK_EXT_physical_device_drm`
    ext_physical_device_drm,
    /// `VK_EXT_device_address_binding_report`
    ext_device_address_binding_report,
    /// `VK_EXT_depth_clip_control`
    ext_depth_clip_control,
    /// `VK_EXT_primitive_topology_list_restart`
    ext_primitive_topology_list_restart,
    /// `VK_KHR_format_feature_flags2`
    khr_format_feature_flags2,
    /// `VK_EXT_present_mode_fifo_latest_ready`
    ext_present_mode_fifo_latest_ready,
    /// `VK_FUCHSIA_external_memory`
    fuchsia_external_memory,
    /// `VK_FUCHSIA_external_semaphore`
    fuchsia_external_semaphore,
    /// `VK_FUCHSIA_buffer_collection`
    fuchsia_buffer_collection,
    /// `VK_HUAWEI_subpass_shading`
    huawei_subpass_shading,
    /// `VK_HUAWEI_invocation_mask`
    huawei_invocation_mask,
    /// `VK_NV_external_memory_rdma`
    nv_external_memory_rdma,
    /// `VK_EXT_pipeline_properties`
    ext_pipeline_properties,
    /// `VK_EXT_frame_boundary`
    ext_frame_boundary,
    /// `VK_EXT_multisampled_render_to_single_sampled`
    ext_multisampled_render_to_single_sampled,
    /// `VK_EXT_extended_dynamic_state2`
    ext_extended_dynamic_state2,
    /// `VK_QNX_screen_surface`
    qnx_screen_surface,
    /// `VK_EXT_color_write_enable`
    ext_color_write_enable,
    /// `VK_EXT_primitives_generated_query`
    ext_primitives_generated_query,
    /// `VK_KHR_ray_tracing_maintenance1`
    khr_ray_tracing_maintenance1,
    /// `VK_KHR_shader_untyped_pointers`
    khr_shader_untyped_pointers,
    /// `VK_EXT_global_priority_query`
    ext_global_priority_query,
    /// `VK_VALVE_video_encode_rgb_conversion`
    valve_video_encode_rgb_conversion,
    /// `VK_EXT_image_view_min_lod`
    ext_image_view_min_lod,
    /// `VK_EXT_multi_draw`
    ext_multi_draw,
    /// `VK_EXT_image_2d_view_of_3d`
    ext_image_2d_view_of_3d,
    /// `VK_KHR_portability_enumeration`
    khr_portability_enumeration,
    /// `VK_EXT_shader_tile_image`
    ext_shader_tile_image,
    /// `VK_EXT_opacity_micromap`
    ext_opacity_micromap,
    /// `VK_NV_displacement_micromap`
    nv_displacement_micromap,
    /// `VK_EXT_load_store_op_none`
    ext_load_store_op_none,
    /// `VK_HUAWEI_cluster_culling_shader`
    huawei_cluster_culling_shader,
    /// `VK_EXT_border_color_swizzle`
    ext_border_color_swizzle,
    /// `VK_EXT_pageable_device_local_memory`
    ext_pageable_device_local_memory,
    /// `VK_KHR_maintenance4`
    khr_maintenance4,
    /// `VK_ARM_shader_core_properties`
    arm_shader_core_properties,
    /// `VK_KHR_shader_subgroup_rotate`
    khr_shader_subgroup_rotate,
    /// `VK_ARM_scheduling_controls`
    arm_scheduling_controls,
    /// `VK_EXT_image_sliced_view_of_3d`
    ext_image_sliced_view_of_3d,
    /// `VK_VALVE_descriptor_set_host_mapping`
    valve_descriptor_set_host_mapping,
    /// `VK_EXT_depth_clamp_zero_one`
    ext_depth_clamp_zero_one,
    /// `VK_EXT_non_seamless_cube_map`
    ext_non_seamless_cube_map,
    /// `VK_ARM_render_pass_striped`
    arm_render_pass_striped,
    /// `VK_QCOM_fragment_density_map_offset`
    qcom_fragment_density_map_offset,
    /// `VK_NV_copy_memory_indirect`
    nv_copy_memory_indirect,
    /// `VK_NV_memory_decompression`
    nv_memory_decompression,
    /// `VK_NV_device_generated_commands_compute`
    nv_device_generated_commands_compute,
    /// `VK_NV_ray_tracing_linear_swept_spheres`
    nv_ray_tracing_linear_swept_spheres,
    /// `VK_NV_linear_color_attachment`
    nv_linear_color_attachment,
    /// `VK_GOOGLE_surfaceless_query`
    google_surfaceless_query,
    /// `VK_KHR_shader_maximal_reconvergence`
    khr_shader_maximal_reconvergence,
    /// `VK_EXT_image_compression_control_swapchain`
    ext_image_compression_control_swapchain,
    /// `VK_QCOM_image_processing`
    qcom_image_processing,
    /// `VK_EXT_nested_command_buffer`
    ext_nested_command_buffer,
    /// `VK_OHOS_external_memory`
    ohos_external_memory,
    /// `VK_EXT_external_memory_acquire_unmodified`
    ext_external_memory_acquire_unmodified,
    /// `VK_EXT_extended_dynamic_state3`
    ext_extended_dynamic_state3,
    /// `VK_EXT_subpass_merge_feedback`
    ext_subpass_merge_feedback,
    /// `VK_LUNARG_direct_driver_loading`
    lunarg_direct_driver_loading,
    /// `VK_ARM_tensors`
    arm_tensors,
    /// `VK_EXT_shader_module_identifier`
    ext_shader_module_identifier,
    /// `VK_EXT_rasterization_order_attachment_access`
    ext_rasterization_order_attachment_access,
    /// `VK_NV_optical_flow`
    nv_optical_flow,
    /// `VK_EXT_legacy_dithering`
    ext_legacy_dithering,
    /// `VK_EXT_pipeline_protected_access`
    ext_pipeline_protected_access,
    /// `VK_ANDROID_external_format_resolve`
    android_external_format_resolve,
    /// `VK_KHR_maintenance5`
    khr_maintenance5,
    /// `VK_AMD_anti_lag`
    amd_anti_lag,
    /// `VK_AMDX_dense_geometry_format`
    amdx_dense_geometry_format,
    /// `VK_KHR_present_id2`
    khr_present_id2,
    /// `VK_KHR_present_wait2`
    khr_present_wait2,
    /// `VK_KHR_ray_tracing_position_fetch`
    khr_ray_tracing_position_fetch,
    /// `VK_EXT_shader_object`
    ext_shader_object,
    /// `VK_KHR_pipeline_binary`
    khr_pipeline_binary,
    /// `VK_QCOM_tile_properties`
    qcom_tile_properties,
    /// `VK_SEC_amigo_profiling`
    sec_amigo_profiling,
    /// `VK_KHR_surface_maintenance1`
    khr_surface_maintenance1,
    /// `VK_KHR_swapchain_maintenance1`
    khr_swapchain_maintenance1,
    /// `VK_QCOM_multiview_per_view_viewports`
    qcom_multiview_per_view_viewports,
    /// `VK_NV_ray_tracing_invocation_reorder`
    nv_ray_tracing_invocation_reorder,
    /// `VK_NV_cooperative_vector`
    nv_cooperative_vector,
    /// `VK_NV_extended_sparse_address_space`
    nv_extended_sparse_address_space,
    /// `VK_EXT_mutable_descriptor_type`
    ext_mutable_descriptor_type,
    /// `VK_EXT_legacy_vertex_attributes`
    ext_legacy_vertex_attributes,
    /// `VK_EXT_layer_settings`
    ext_layer_settings,
    /// `VK_ARM_shader_core_builtins`
    arm_shader_core_builtins,
    /// `VK_EXT_pipeline_library_group_handles`
    ext_pipeline_library_group_handles,
    /// `VK_EXT_dynamic_rendering_unused_attachments`
    ext_dynamic_rendering_unused_attachments,
    /// `VK_KHR_internally_synchronized_queues`
    khr_internally_synchronized_queues,
    /// `VK_NV_low_latency2`
    nv_low_latency2,
    /// `VK_KHR_cooperative_matrix`
    khr_cooperative_matrix,
    /// `VK_ARM_data_graph`
    arm_data_graph,
    /// `VK_ARM_data_graph_instruction_set_tosa`
    arm_data_graph_instruction_set_tosa,
    /// `VK_QCOM_multiview_per_view_render_areas`
    qcom_multiview_per_view_render_areas,
    /// `VK_KHR_compute_shader_derivatives`
    khr_compute_shader_derivatives,
    /// `VK_KHR_video_decode_av1`
    khr_video_decode_av1,
    /// `VK_KHR_video_encode_av1`
    khr_video_encode_av1,
    /// `VK_KHR_video_decode_vp9`
    khr_video_decode_vp9,
    /// `VK_KHR_video_maintenance1`
    khr_video_maintenance1,
    /// `VK_NV_per_stage_descriptor_set`
    nv_per_stage_descriptor_set,
    /// `VK_QCOM_image_processing2`
    qcom_image_processing2,
    /// `VK_QCOM_filter_cubic_weights`
    qcom_filter_cubic_weights,
    /// `VK_QCOM_ycbcr_degamma`
    qcom_ycbcr_degamma,
    /// `VK_QCOM_filter_cubic_clamp`
    qcom_filter_cubic_clamp,
    /// `VK_EXT_attachment_feedback_loop_dynamic_state`
    ext_attachment_feedback_loop_dynamic_state,
    /// `VK_KHR_vertex_attribute_divisor`
    khr_vertex_attribute_divisor,
    /// `VK_KHR_load_store_op_none`
    khr_load_store_op_none,
    /// `VK_KHR_unified_image_layouts`
    khr_unified_image_layouts,
    /// `VK_KHR_shader_float_controls2`
    khr_shader_float_controls2,
    /// `VK_QNX_external_memory_screen_buffer`
    qnx_external_memory_screen_buffer,
    /// `VK_MSFT_layered_driver`
    msft_layered_driver,
    /// `VK_KHR_index_type_uint8`
    khr_index_type_uint8,
    /// `VK_KHR_line_rasterization`
    khr_line_rasterization,
    /// `VK_KHR_calibrated_timestamps`
    khr_calibrated_timestamps,
    /// `VK_KHR_shader_expect_assume`
    khr_shader_expect_assume,
    /// `VK_KHR_maintenance6`
    khr_maintenance6,
    /// `VK_NV_descriptor_pool_overallocation`
    nv_descriptor_pool_overallocation,
    /// `VK_QCOM_tile_memory_heap`
    qcom_tile_memory_heap,
    /// `VK_KHR_copy_memory_indirect`
    khr_copy_memory_indirect,
    /// `VK_EXT_memory_decompression`
    ext_memory_decompression,
    /// `VK_NV_display_stereo`
    nv_display_stereo,
    /// `VK_KHR_video_encode_intra_refresh`
    khr_video_encode_intra_refresh,
    /// `VK_KHR_video_encode_quantization_map`
    khr_video_encode_quantization_map,
    /// `VK_NV_raw_access_chains`
    nv_raw_access_chains,
    /// `VK_NV_external_compute_queue`
    nv_external_compute_queue,
    /// `VK_KHR_shader_relaxed_extended_instruction`
    khr_shader_relaxed_extended_instruction,
    /// `VK_NV_command_buffer_inheritance`
    nv_command_buffer_inheritance,
    /// `VK_KHR_maintenance7`
    khr_maintenance7,
    /// `VK_NV_shader_atomic_float16_vector`
    nv_shader_atomic_float16_vector,
    /// `VK_EXT_shader_replicated_composites`
    ext_shader_replicated_composites,
    /// `VK_ARM_tensor_controls`
    arm_tensor_controls,
    /// `VK_EXT_shader_float8`
    ext_shader_float8,
    /// `VK_NV_ray_tracing_validation`
    nv_ray_tracing_validation,
    /// `VK_NV_cluster_acceleration_structure`
    nv_cluster_acceleration_structure,
    /// `VK_NV_partitioned_acceleration_structure`
    nv_partitioned_acceleration_structure,
    /// `VK_EXT_device_generated_commands`
    ext_device_generated_commands,
    /// `VK_KHR_device_fault`
    khr_device_fault,
    /// `VK_KHR_maintenance8`
    khr_maintenance8,
    /// `VK_MESA_image_alignment_control`
    mesa_image_alignment_control,
    /// `VK_KHR_shader_fma`
    khr_shader_fma,
    /// `VK_NV_push_constant_bank`
    nv_push_constant_bank,
    /// `VK_EXT_ray_tracing_invocation_reorder`
    ext_ray_tracing_invocation_reorder,
    /// `VK_EXT_depth_clamp_control`
    ext_depth_clamp_control,
    /// `VK_KHR_maintenance9`
    khr_maintenance9,
    /// `VK_KHR_video_maintenance2`
    khr_video_maintenance2,
    /// `VK_OHOS_surface`
    ohos_surface,
    /// `VK_HUAWEI_hdr_vivid`
    huawei_hdr_vivid,
    /// `VK_NV_cooperative_matrix2`
    nv_cooperative_matrix2,
    /// `VK_ARM_pipeline_opacity_micromap`
    arm_pipeline_opacity_micromap,
    /// `VK_KHR_video_encode_feedback2`
    khr_video_encode_feedback2,
    /// `VK_IMG_filter_linear_2d`
    img_filter_linear_2d,
    /// `VK_EXT_external_memory_metal`
    ext_external_memory_metal,
    /// `VK_KHR_depth_clamp_zero_one`
    khr_depth_clamp_zero_one,
    /// `VK_ARM_performance_counters_by_region`
    arm_performance_counters_by_region,
    /// `VK_ARM_shader_instrumentation`
    arm_shader_instrumentation,
    /// `VK_EXT_vertex_attribute_robustness`
    ext_vertex_attribute_robustness,
    /// `VK_ARM_format_pack`
    arm_format_pack,
    /// `VK_VALVE_fragment_density_map_layered`
    valve_fragment_density_map_layered,
    /// `VK_KHR_robustness2`
    khr_robustness2,
    /// `VK_NV_present_metering`
    nv_present_metering,
    /// `VK_EXT_multisampled_render_to_swapchain`
    ext_multisampled_render_to_swapchain,
    /// `VK_EXT_fragment_density_map_offset`
    ext_fragment_density_map_offset,
    /// `VK_EXT_zero_initialize_device_memory`
    ext_zero_initialize_device_memory,
    /// `VK_KHR_present_mode_fifo_latest_ready`
    khr_present_mode_fifo_latest_ready,
    /// `VK_KHR_opacity_micromap`
    khr_opacity_micromap,
    /// `VK_EXT_shader_64bit_indexing`
    ext_shader_64bit_indexing,
    /// `VK_EXT_custom_resolve`
    ext_custom_resolve,
    /// `VK_QCOM_data_graph_model`
    qcom_data_graph_model,
    /// `VK_KHR_maintenance10`
    khr_maintenance10,
    /// `VK_ARM_data_graph_optical_flow`
    arm_data_graph_optical_flow,
    /// `VK_EXT_shader_long_vector`
    ext_shader_long_vector,
    /// `VK_SEC_pipeline_cache_incremental_mode`
    sec_pipeline_cache_incremental_mode,
    /// `VK_EXT_shader_uniform_buffer_unsized_array`
    ext_shader_uniform_buffer_unsized_array,
    /// `VK_NV_compute_occupancy_priority`
    nv_compute_occupancy_priority,
    /// `VK_KHR_maintenance11`
    khr_maintenance11,
    /// `VK_EXT_shader_subgroup_partitioned`
    ext_shader_subgroup_partitioned,
    /// `VK_SEC_ubm_surface`
    sec_ubm_surface,
    /// `VK_KHR_extended_flags`
    khr_extended_flags,
    /// `VK_EXT_shader_ocp_microscaling_types`
    ext_shader_ocp_microscaling_types,
    /// `VK_VALVE_shader_mixed_float_dot_product`
    valve_shader_mixed_float_dot_product,
    /// `VK_SEC_throttle_hint`
    sec_throttle_hint,
    /// `VK_ARM_data_graph_neural_accelerator_statistics`
    arm_data_graph_neural_accelerator_statistics,
    /// `VK_EXT_primitive_restart_index`
    ext_primitive_restart_index,
    /// `VK_EXT_image_tiling_control`
    ext_image_tiling_control,
    /// `VK_NV_cooperative_matrix_decode_vector`
    nv_cooperative_matrix_decode_vector,

    pub fn info(self: Extension) ExtensionInfo {
        return extension_info[@intFromEnum(self)];
    }

    pub fn name(self: Extension) [:0]const u8 {
        return extension_info[@intFromEnum(self)].name;
    }
};

pub const ExtensionKind = enum { instance, device, unknown };

pub const ExtensionInfo = struct {
    name: [:0]const u8,
    number: u32,
    kind: ExtensionKind,
    promoted_to: ?[]const u8 = null,
    deprecated_by: ?[]const u8 = null,
    platform: ?[]const u8 = null,
    depends: ?[]const u8 = null,
};

const extension_info = [_]ExtensionInfo{
    .{ .name = "VK_KHR_surface", .number = 1, .kind = .instance },
    .{ .name = "VK_KHR_swapchain", .number = 2, .kind = .device, .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_display", .number = 3, .kind = .instance, .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_display_swapchain", .number = 4, .kind = .device, .depends = "VK_KHR_swapchain+VK_KHR_display" },
    .{ .name = "VK_KHR_xlib_surface", .number = 5, .kind = .instance, .platform = "xlib", .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_xcb_surface", .number = 6, .kind = .instance, .platform = "xcb", .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_wayland_surface", .number = 7, .kind = .instance, .platform = "wayland", .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_android_surface", .number = 9, .kind = .instance, .platform = "android", .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_win32_surface", .number = 10, .kind = .instance, .platform = "win32", .depends = "VK_KHR_surface" },
    .{ .name = "VK_EXT_debug_report", .number = 12, .kind = .instance, .deprecated_by = "VK_EXT_debug_utils" },
    .{ .name = "VK_NV_glsl_shader", .number = 13, .kind = .device, .deprecated_by = "" },
    .{ .name = "VK_EXT_depth_range_unrestricted", .number = 14, .kind = .device },
    .{ .name = "VK_KHR_sampler_mirror_clamp_to_edge", .number = 15, .kind = .device, .promoted_to = "VK_VERSION_1_2" },
    .{ .name = "VK_IMG_filter_cubic", .number = 16, .kind = .device },
    .{ .name = "VK_AMD_rasterization_order", .number = 19, .kind = .device },
    .{ .name = "VK_AMD_shader_trinary_minmax", .number = 21, .kind = .device },
    .{ .name = "VK_AMD_shader_explicit_vertex_parameter", .number = 22, .kind = .device },
    .{ .name = "VK_EXT_debug_marker", .number = 23, .kind = .device, .promoted_to = "VK_EXT_debug_utils", .depends = "VK_EXT_debug_report" },
    .{ .name = "VK_KHR_video_queue", .number = 24, .kind = .device, .depends = "(VK_VERSION_1_1+VK_KHR_synchronization2),VK_VERSION_1_3" },
    .{ .name = "VK_KHR_video_decode_queue", .number = 25, .kind = .device, .depends = "VK_KHR_video_queue+(VK_KHR_synchronization2,VK_VERSION_1_3)" },
    .{ .name = "VK_AMD_gcn_shader", .number = 26, .kind = .device },
    .{ .name = "VK_NV_dedicated_allocation", .number = 27, .kind = .device, .deprecated_by = "VK_KHR_dedicated_allocation" },
    .{ .name = "VK_EXT_transform_feedback", .number = 29, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NVX_binary_import", .number = 30, .kind = .device },
    .{ .name = "VK_NVX_image_view_handle", .number = 31, .kind = .device },
    .{ .name = "VK_AMD_draw_indirect_count", .number = 34, .kind = .device, .promoted_to = "VK_KHR_draw_indirect_count" },
    .{ .name = "VK_AMD_negative_viewport_height", .number = 36, .kind = .device },
    .{ .name = "VK_AMD_gpu_shader_half_float", .number = 37, .kind = .device, .deprecated_by = "VK_KHR_shader_float16_int8" },
    .{ .name = "VK_AMD_shader_ballot", .number = 38, .kind = .device },
    .{ .name = "VK_KHR_video_encode_h264", .number = 39, .kind = .device, .depends = "VK_KHR_video_encode_queue" },
    .{ .name = "VK_KHR_video_encode_h265", .number = 40, .kind = .device, .depends = "VK_KHR_video_encode_queue" },
    .{ .name = "VK_KHR_video_decode_h264", .number = 41, .kind = .device, .depends = "VK_KHR_video_decode_queue" },
    .{ .name = "VK_AMD_texture_gather_bias_lod", .number = 42, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_AMD_shader_info", .number = 43, .kind = .device },
    .{ .name = "VK_KHR_dynamic_rendering", .number = 45, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_depth_stencil_resolve),VK_VERSION_1_2" },
    .{ .name = "VK_AMD_shader_image_load_store_lod", .number = 47, .kind = .device },
    .{ .name = "VK_GGP_stream_descriptor_surface", .number = 50, .kind = .instance, .platform = "ggp", .depends = "VK_KHR_surface" },
    .{ .name = "VK_NV_corner_sampled_image", .number = 51, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_multiview", .number = 54, .kind = .device, .promoted_to = "VK_VERSION_1_1", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_IMG_format_pvrtc", .number = 55, .kind = .device, .deprecated_by = "" },
    .{ .name = "VK_NV_external_memory_capabilities", .number = 56, .kind = .instance, .deprecated_by = "VK_KHR_external_memory_capabilities" },
    .{ .name = "VK_NV_external_memory", .number = 57, .kind = .device, .deprecated_by = "VK_KHR_external_memory", .depends = "VK_NV_external_memory_capabilities" },
    .{ .name = "VK_NV_external_memory_win32", .number = 58, .kind = .device, .deprecated_by = "VK_KHR_external_memory_win32", .platform = "win32", .depends = "VK_NV_external_memory" },
    .{ .name = "VK_NV_win32_keyed_mutex", .number = 59, .kind = .device, .promoted_to = "VK_KHR_win32_keyed_mutex", .platform = "win32", .depends = "VK_NV_external_memory_win32" },
    .{ .name = "VK_KHR_get_physical_device_properties2", .number = 60, .kind = .instance, .promoted_to = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_device_group", .number = 61, .kind = .device, .promoted_to = "VK_VERSION_1_1", .depends = "VK_KHR_device_group_creation" },
    .{ .name = "VK_EXT_validation_flags", .number = 62, .kind = .instance, .deprecated_by = "VK_EXT_layer_settings" },
    .{ .name = "VK_NN_vi_surface", .number = 63, .kind = .instance, .platform = "vi", .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_shader_draw_parameters", .number = 64, .kind = .device, .promoted_to = "VK_VERSION_1_1" },
    .{ .name = "VK_EXT_shader_subgroup_ballot", .number = 65, .kind = .device, .deprecated_by = "VK_VERSION_1_2" },
    .{ .name = "VK_EXT_shader_subgroup_vote", .number = 66, .kind = .device, .deprecated_by = "VK_VERSION_1_1" },
    .{ .name = "VK_EXT_texture_compression_astc_hdr", .number = 67, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_astc_decode_mode", .number = 68, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_pipeline_robustness", .number = 69, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_maintenance1", .number = 70, .kind = .device, .promoted_to = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_device_group_creation", .number = 71, .kind = .instance, .promoted_to = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_external_memory_capabilities", .number = 72, .kind = .instance, .promoted_to = "VK_VERSION_1_1", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_external_memory", .number = 73, .kind = .device, .promoted_to = "VK_VERSION_1_1", .depends = "VK_KHR_external_memory_capabilities,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_external_memory_win32", .number = 74, .kind = .device, .platform = "win32", .depends = "VK_KHR_external_memory,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_external_memory_fd", .number = 75, .kind = .device, .depends = "VK_KHR_external_memory,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_win32_keyed_mutex", .number = 76, .kind = .device, .platform = "win32", .depends = "VK_KHR_external_memory_win32" },
    .{ .name = "VK_KHR_external_semaphore_capabilities", .number = 77, .kind = .instance, .promoted_to = "VK_VERSION_1_1", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_external_semaphore", .number = 78, .kind = .device, .promoted_to = "VK_VERSION_1_1", .depends = "VK_KHR_external_semaphore_capabilities" },
    .{ .name = "VK_KHR_external_semaphore_win32", .number = 79, .kind = .device, .platform = "win32", .depends = "VK_KHR_external_semaphore" },
    .{ .name = "VK_KHR_external_semaphore_fd", .number = 80, .kind = .device, .depends = "VK_KHR_external_semaphore,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_push_descriptor", .number = 81, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_conditional_rendering", .number = 82, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_float16_int8", .number = 83, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_16bit_storage", .number = 84, .kind = .device, .promoted_to = "VK_VERSION_1_1", .depends = "(VK_KHR_get_physical_device_properties2+VK_KHR_storage_buffer_storage_class),VK_VERSION_1_1" },
    .{ .name = "VK_KHR_incremental_present", .number = 85, .kind = .device, .depends = "VK_KHR_swapchain" },
    .{ .name = "VK_KHR_descriptor_update_template", .number = 86, .kind = .device, .promoted_to = "VK_VERSION_1_1" },
    .{ .name = "VK_NV_clip_space_w_scaling", .number = 88, .kind = .device },
    .{ .name = "VK_EXT_direct_mode_display", .number = 89, .kind = .instance, .depends = "VK_KHR_display" },
    .{ .name = "VK_EXT_acquire_xlib_display", .number = 90, .kind = .instance, .platform = "xlib_xrandr", .depends = "VK_EXT_direct_mode_display" },
    .{ .name = "VK_EXT_display_surface_counter", .number = 91, .kind = .instance, .depends = "VK_KHR_display" },
    .{ .name = "VK_EXT_display_control", .number = 92, .kind = .device, .depends = "VK_EXT_display_surface_counter+VK_KHR_swapchain" },
    .{ .name = "VK_GOOGLE_display_timing", .number = 93, .kind = .device, .depends = "VK_KHR_swapchain" },
    .{ .name = "VK_NV_sample_mask_override_coverage", .number = 95, .kind = .device },
    .{ .name = "VK_NV_geometry_shader_passthrough", .number = 96, .kind = .device },
    .{ .name = "VK_NV_viewport_array2", .number = 97, .kind = .device },
    .{ .name = "VK_NVX_multiview_per_view_attributes", .number = 98, .kind = .device, .depends = "VK_KHR_multiview,VK_VERSION_1_1" },
    .{ .name = "VK_NV_viewport_swizzle", .number = 99, .kind = .device },
    .{ .name = "VK_EXT_discard_rectangles", .number = 100, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_conservative_rasterization", .number = 102, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_depth_clip_enable", .number = 103, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_swapchain_colorspace", .number = 105, .kind = .instance, .depends = "VK_KHR_surface" },
    .{ .name = "VK_EXT_hdr_metadata", .number = 106, .kind = .device, .depends = "VK_KHR_swapchain" },
    .{ .name = "VK_KHR_imageless_framebuffer", .number = 109, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "(((VK_KHR_get_physical_device_properties2+VK_KHR_maintenance2),VK_VERSION_1_1)+VK_KHR_image_format_list),VK_VERSION_1_2" },
    .{ .name = "VK_KHR_create_renderpass2", .number = 110, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "(VK_KHR_multiview+VK_KHR_maintenance2),VK_VERSION_1_1" },
    .{ .name = "VK_IMG_relaxed_line_rasterization", .number = 111, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shared_presentable_image", .number = 112, .kind = .device, .depends = "VK_KHR_swapchain+VK_KHR_get_surface_capabilities2+(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)" },
    .{ .name = "VK_KHR_external_fence_capabilities", .number = 113, .kind = .instance, .promoted_to = "VK_VERSION_1_1", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_external_fence", .number = 114, .kind = .device, .promoted_to = "VK_VERSION_1_1", .depends = "VK_KHR_external_fence_capabilities" },
    .{ .name = "VK_KHR_external_fence_win32", .number = 115, .kind = .device, .platform = "win32", .depends = "VK_KHR_external_fence" },
    .{ .name = "VK_KHR_external_fence_fd", .number = 116, .kind = .device, .depends = "VK_KHR_external_fence,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_performance_query", .number = 117, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_maintenance2", .number = 118, .kind = .device, .promoted_to = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_get_surface_capabilities2", .number = 120, .kind = .instance, .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_variable_pointers", .number = 121, .kind = .device, .promoted_to = "VK_VERSION_1_1", .depends = "(VK_KHR_get_physical_device_properties2+VK_KHR_storage_buffer_storage_class),VK_VERSION_1_1" },
    .{ .name = "VK_KHR_get_display_properties2", .number = 122, .kind = .instance, .depends = "VK_KHR_display" },
    .{ .name = "VK_MVK_ios_surface", .number = 123, .kind = .instance, .deprecated_by = "VK_EXT_metal_surface", .platform = "ios", .depends = "VK_KHR_surface" },
    .{ .name = "VK_MVK_macos_surface", .number = 124, .kind = .instance, .deprecated_by = "VK_EXT_metal_surface", .platform = "macos", .depends = "VK_KHR_surface" },
    .{ .name = "VK_EXT_external_memory_dma_buf", .number = 126, .kind = .device, .depends = "VK_KHR_external_memory_fd" },
    .{ .name = "VK_EXT_queue_family_foreign", .number = 127, .kind = .device, .depends = "VK_KHR_external_memory,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_dedicated_allocation", .number = 128, .kind = .device, .promoted_to = "VK_VERSION_1_1", .depends = "VK_KHR_get_memory_requirements2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_debug_utils", .number = 129, .kind = .instance },
    .{ .name = "VK_ANDROID_external_memory_android_hardware_buffer", .number = 130, .kind = .device, .platform = "android", .depends = "((VK_KHR_sampler_ycbcr_conversion+VK_KHR_external_memory+VK_KHR_dedicated_allocation),VK_VERSION_1_1)+VK_EXT_queue_family_foreign" },
    .{ .name = "VK_EXT_sampler_filter_minmax", .number = 131, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_storage_buffer_storage_class", .number = 132, .kind = .device, .promoted_to = "VK_VERSION_1_1" },
    .{ .name = "VK_AMD_gpu_shader_int16", .number = 133, .kind = .device, .deprecated_by = "VK_KHR_shader_float16_int8" },
    .{ .name = "VK_AMD_gpa_interface", .number = 134, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_AMDX_shader_enqueue", .number = 135, .kind = .device, .platform = "provisional", .depends = "((VK_KHR_synchronization2+VK_KHR_spirv_1_4+VK_EXT_extended_dynamic_state),VK_VERSION_1_3)+VK_KHR_maintenance5+VK_KHR_pipeline_library" },
    .{ .name = "VK_EXT_descriptor_heap", .number = 136, .kind = .device, .depends = "((VK_KHR_extended_flags,VK_KHR_maintenance5)+(VK_KHR_buffer_device_address,VK_VERSION_1_2),VK_VERSION_1_4)" },
    .{ .name = "VK_AMD_mixed_attachment_samples", .number = 137, .kind = .device },
    .{ .name = "VK_AMD_shader_fragment_mask", .number = 138, .kind = .device },
    .{ .name = "VK_EXT_inline_uniform_block", .number = 139, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "(VK_KHR_get_physical_device_properties2+VK_KHR_maintenance1),VK_VERSION_1_1" },
    .{ .name = "VK_EXT_shader_stencil_export", .number = 141, .kind = .device },
    .{ .name = "VK_KHR_shader_bfloat16", .number = 142, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_sample_locations", .number = 144, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_relaxed_block_layout", .number = 145, .kind = .device, .promoted_to = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_get_memory_requirements2", .number = 147, .kind = .device, .promoted_to = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_image_format_list", .number = 148, .kind = .device, .promoted_to = "VK_VERSION_1_2" },
    .{ .name = "VK_EXT_blend_operation_advanced", .number = 149, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_fragment_coverage_to_color", .number = 150, .kind = .device },
    .{ .name = "VK_KHR_acceleration_structure", .number = 151, .kind = .device, .depends = "((VK_VERSION_1_1+VK_EXT_descriptor_indexing+VK_KHR_buffer_device_address),VK_VERSION_1_2)+VK_KHR_deferred_host_operations" },
    .{ .name = "VK_KHR_ray_tracing_pipeline", .number = 348, .kind = .device, .depends = "(VK_KHR_spirv_1_4,VK_VERSION_1_2)+VK_KHR_acceleration_structure" },
    .{ .name = "VK_KHR_ray_query", .number = 349, .kind = .device, .depends = "(VK_KHR_spirv_1_4,VK_VERSION_1_2)+VK_KHR_acceleration_structure" },
    .{ .name = "VK_NV_framebuffer_mixed_samples", .number = 153, .kind = .device },
    .{ .name = "VK_NV_fill_rectangle", .number = 154, .kind = .device },
    .{ .name = "VK_NV_shader_sm_builtins", .number = 155, .kind = .device, .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_EXT_post_depth_coverage", .number = 156, .kind = .device },
    .{ .name = "VK_KHR_sampler_ycbcr_conversion", .number = 157, .kind = .device, .promoted_to = "VK_VERSION_1_1", .depends = "(VK_KHR_maintenance1+VK_KHR_bind_memory2+VK_KHR_get_memory_requirements2+VK_KHR_get_physical_device_properties2),VK_VERSION_1_1" },
    .{ .name = "VK_KHR_bind_memory2", .number = 158, .kind = .device, .promoted_to = "VK_VERSION_1_1" },
    .{ .name = "VK_EXT_image_drm_format_modifier", .number = 159, .kind = .device, .depends = "(((VK_KHR_bind_memory2+VK_KHR_get_physical_device_properties2+VK_KHR_sampler_ycbcr_conversion),VK_VERSION_1_1)+VK_KHR_image_format_list),VK_VERSION_1_2" },
    .{ .name = "VK_EXT_validation_cache", .number = 161, .kind = .device },
    .{ .name = "VK_EXT_descriptor_indexing", .number = 162, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "(VK_KHR_get_physical_device_properties2+VK_KHR_maintenance3),VK_VERSION_1_1" },
    .{ .name = "VK_EXT_shader_viewport_index_layer", .number = 163, .kind = .device, .promoted_to = "VK_VERSION_1_2" },
    .{ .name = "VK_KHR_portability_subset", .number = 164, .kind = .device, .platform = "provisional", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_shading_rate_image", .number = 165, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_ray_tracing", .number = 166, .kind = .device, .deprecated_by = "VK_KHR_ray_tracing_pipeline", .depends = "(VK_KHR_get_physical_device_properties2+VK_KHR_get_memory_requirements2),VK_VERSION_1_1" },
    .{ .name = "VK_NV_representative_fragment_test", .number = 167, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_maintenance3", .number = 169, .kind = .device, .promoted_to = "VK_VERSION_1_1", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_draw_indirect_count", .number = 170, .kind = .device, .promoted_to = "VK_VERSION_1_2" },
    .{ .name = "VK_EXT_filter_cubic", .number = 171, .kind = .device },
    .{ .name = "VK_QCOM_render_pass_shader_resolve", .number = 172, .kind = .device, .promoted_to = "VK_EXT_custom_resolve" },
    .{ .name = "VK_QCOM_cooperative_matrix_conversion", .number = 173, .kind = .device, .depends = "VK_KHR_cooperative_matrix" },
    .{ .name = "VK_QCOM_elapsed_timer_query", .number = 174, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_global_priority", .number = 175, .kind = .device, .promoted_to = "VK_KHR_global_priority" },
    .{ .name = "VK_KHR_shader_subgroup_extended_types", .number = 176, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_8bit_storage", .number = 178, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "(VK_KHR_get_physical_device_properties2+VK_KHR_storage_buffer_storage_class),VK_VERSION_1_1" },
    .{ .name = "VK_EXT_external_memory_host", .number = 179, .kind = .device, .depends = "VK_KHR_external_memory,VK_VERSION_1_1" },
    .{ .name = "VK_AMD_buffer_marker", .number = 180, .kind = .device },
    .{ .name = "VK_KHR_shader_atomic_int64", .number = 181, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_clock", .number = 182, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_AMD_pipeline_compiler_control", .number = 184, .kind = .device },
    .{ .name = "VK_EXT_calibrated_timestamps", .number = 185, .kind = .device, .promoted_to = "VK_KHR_calibrated_timestamps", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_AMD_shader_core_properties", .number = 186, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_video_decode_h265", .number = 188, .kind = .device, .depends = "VK_KHR_video_decode_queue" },
    .{ .name = "VK_KHR_global_priority", .number = 189, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_AMD_memory_overallocation_behavior", .number = 190, .kind = .device },
    .{ .name = "VK_EXT_vertex_attribute_divisor", .number = 191, .kind = .device, .promoted_to = "VK_KHR_vertex_attribute_divisor", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_GGP_frame_token", .number = 192, .kind = .device, .platform = "ggp", .depends = "VK_KHR_swapchain+VK_GGP_stream_descriptor_surface" },
    .{ .name = "VK_EXT_pipeline_creation_feedback", .number = 193, .kind = .device, .promoted_to = "VK_VERSION_1_3" },
    .{ .name = "VK_KHR_driver_properties", .number = 197, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_float_controls", .number = 198, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_shader_subgroup_partitioned", .number = 199, .kind = .device, .promoted_to = "VK_EXT_shader_subgroup_partitioned", .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_depth_stencil_resolve", .number = 200, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_create_renderpass2,VK_VERSION_1_2" },
    .{ .name = "VK_KHR_swapchain_mutable_format", .number = 201, .kind = .device, .depends = "VK_KHR_swapchain+(VK_KHR_maintenance2,VK_VERSION_1_1)+(VK_KHR_image_format_list,VK_VERSION_1_2)" },
    .{ .name = "VK_NV_compute_shader_derivatives", .number = 202, .kind = .device, .promoted_to = "VK_KHR_compute_shader_derivatives", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_mesh_shader", .number = 203, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_fragment_shader_barycentric", .number = 204, .kind = .device, .promoted_to = "VK_KHR_fragment_shader_barycentric", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_shader_image_footprint", .number = 205, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_scissor_exclusive", .number = 206, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_device_diagnostic_checkpoints", .number = 207, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_timeline_semaphore", .number = 208, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_present_timing", .number = 209, .kind = .device, .depends = "VK_KHR_swapchain+VK_KHR_present_id2+VK_KHR_get_surface_capabilities2+VK_KHR_calibrated_timestamps" },
    .{ .name = "VK_INTEL_shader_integer_functions2", .number = 210, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_INTEL_performance_query", .number = 211, .kind = .device },
    .{ .name = "VK_KHR_vulkan_memory_model", .number = 212, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_pci_bus_info", .number = 213, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_AMD_display_native_hdr", .number = 214, .kind = .device, .depends = "(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_get_surface_capabilities2+VK_KHR_swapchain" },
    .{ .name = "VK_FUCHSIA_imagepipe_surface", .number = 215, .kind = .instance, .platform = "fuchsia", .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_shader_terminate_invocation", .number = 216, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_metal_surface", .number = 218, .kind = .instance, .platform = "metal", .depends = "VK_KHR_surface" },
    .{ .name = "VK_EXT_fragment_density_map", .number = 219, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_scalar_block_layout", .number = 222, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_GOOGLE_hlsl_functionality1", .number = 224, .kind = .device },
    .{ .name = "VK_GOOGLE_decorate_string", .number = 225, .kind = .device },
    .{ .name = "VK_EXT_subgroup_size_control", .number = 226, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_fragment_shading_rate", .number = 227, .kind = .device, .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_create_renderpass2),VK_VERSION_1_2" },
    .{ .name = "VK_AMD_shader_core_properties2", .number = 228, .kind = .device, .depends = "VK_AMD_shader_core_properties" },
    .{ .name = "VK_AMD_device_coherent_memory", .number = 230, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_constant_data", .number = 232, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_dynamic_rendering_local_read", .number = 233, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_KHR_dynamic_rendering,VK_VERSION_1_3" },
    .{ .name = "VK_KHR_shader_abort", .number = 234, .kind = .device, .depends = "VK_KHR_device_fault+VK_KHR_shader_constant_data" },
    .{ .name = "VK_EXT_shader_image_atomic_int64", .number = 235, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_quad_control", .number = 236, .kind = .device, .depends = "((VK_VERSION_1_1+VK_KHR_vulkan_memory_model),VK_VERSION_1_2)+VK_KHR_shader_maximal_reconvergence" },
    .{ .name = "VK_KHR_spirv_1_4", .number = 237, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_VERSION_1_1+VK_KHR_shader_float_controls" },
    .{ .name = "VK_EXT_memory_budget", .number = 238, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_memory_priority", .number = 239, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_surface_protected_capabilities", .number = 240, .kind = .instance, .depends = "VK_VERSION_1_1+VK_KHR_get_surface_capabilities2" },
    .{ .name = "VK_NV_dedicated_allocation_image_aliasing", .number = 241, .kind = .device, .depends = "(VK_KHR_dedicated_allocation+VK_KHR_get_physical_device_properties2),VK_VERSION_1_1" },
    .{ .name = "VK_KHR_separate_depth_stencil_layouts", .number = 242, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_create_renderpass2),VK_VERSION_1_2" },
    .{ .name = "VK_EXT_buffer_device_address", .number = 245, .kind = .device, .deprecated_by = "VK_KHR_buffer_device_address", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_tooling_info", .number = 246, .kind = .device, .promoted_to = "VK_VERSION_1_3" },
    .{ .name = "VK_EXT_separate_stencil_usage", .number = 247, .kind = .device, .promoted_to = "VK_VERSION_1_2" },
    .{ .name = "VK_EXT_validation_features", .number = 248, .kind = .instance, .deprecated_by = "VK_EXT_layer_settings" },
    .{ .name = "VK_KHR_present_wait", .number = 249, .kind = .device, .depends = "VK_KHR_swapchain+VK_KHR_present_id" },
    .{ .name = "VK_NV_cooperative_matrix", .number = 250, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_coverage_reduction_mode", .number = 251, .kind = .device, .depends = "VK_NV_framebuffer_mixed_samples+(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)" },
    .{ .name = "VK_EXT_fragment_shader_interlock", .number = 252, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_ycbcr_image_arrays", .number = 253, .kind = .device, .depends = "VK_KHR_sampler_ycbcr_conversion,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_uniform_buffer_standard_layout", .number = 254, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_provoking_vertex", .number = 255, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_full_screen_exclusive", .number = 256, .kind = .device, .platform = "win32", .depends = "(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_surface+VK_KHR_get_surface_capabilities2+VK_KHR_swapchain" },
    .{ .name = "VK_EXT_headless_surface", .number = 257, .kind = .instance, .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_buffer_device_address", .number = 258, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "(VK_KHR_get_physical_device_properties2+VK_KHR_device_group),VK_VERSION_1_1" },
    .{ .name = "VK_EXT_line_rasterization", .number = 260, .kind = .device, .promoted_to = "VK_KHR_line_rasterization", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_shader_atomic_float", .number = 261, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_host_query_reset", .number = 262, .kind = .device, .promoted_to = "VK_VERSION_1_2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_index_type_uint8", .number = 266, .kind = .device, .promoted_to = "VK_KHR_index_type_uint8", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_extended_dynamic_state", .number = 268, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_deferred_host_operations", .number = 269, .kind = .device },
    .{ .name = "VK_KHR_pipeline_executable_properties", .number = 270, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_host_image_copy", .number = 271, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_copy_commands2+VK_KHR_format_feature_flags2),VK_VERSION_1_3" },
    .{ .name = "VK_KHR_map_memory2", .number = 272, .kind = .device, .promoted_to = "VK_VERSION_1_4" },
    .{ .name = "VK_EXT_map_memory_placed", .number = 273, .kind = .device, .depends = "VK_KHR_map_memory2,VK_VERSION_1_4" },
    .{ .name = "VK_EXT_shader_atomic_float2", .number = 274, .kind = .device, .depends = "VK_EXT_shader_atomic_float" },
    .{ .name = "VK_EXT_surface_maintenance1", .number = 275, .kind = .instance, .promoted_to = "VK_KHR_surface_maintenance1", .depends = "VK_KHR_surface+VK_KHR_get_surface_capabilities2" },
    .{ .name = "VK_EXT_swapchain_maintenance1", .number = 276, .kind = .device, .promoted_to = "VK_KHR_swapchain_maintenance1", .depends = "VK_KHR_swapchain+VK_EXT_surface_maintenance1+(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)" },
    .{ .name = "VK_EXT_shader_demote_to_helper_invocation", .number = 277, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_device_generated_commands", .number = 278, .kind = .device, .depends = "(VK_VERSION_1_1+VK_KHR_buffer_device_address),VK_VERSION_1_2" },
    .{ .name = "VK_NV_inherited_viewport_scissor", .number = 279, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_integer_dot_product", .number = 281, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_texel_buffer_alignment", .number = 282, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_QCOM_render_pass_transform", .number = 283, .kind = .device },
    .{ .name = "VK_EXT_depth_bias_control", .number = 284, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_device_memory_report", .number = 285, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_acquire_drm_display", .number = 286, .kind = .instance, .depends = "VK_EXT_direct_mode_display" },
    .{ .name = "VK_EXT_robustness2", .number = 287, .kind = .device, .promoted_to = "VK_KHR_robustness2", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_custom_border_color", .number = 288, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_texture_compression_astc_3d", .number = 289, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_GOOGLE_user_type", .number = 290, .kind = .device },
    .{ .name = "VK_KHR_pipeline_library", .number = 291, .kind = .device },
    .{ .name = "VK_NV_present_barrier", .number = 293, .kind = .device, .depends = "(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_surface+VK_KHR_get_surface_capabilities2+VK_KHR_swapchain" },
    .{ .name = "VK_KHR_shader_non_semantic_info", .number = 294, .kind = .device, .promoted_to = "VK_VERSION_1_3" },
    .{ .name = "VK_KHR_present_id", .number = 295, .kind = .device, .depends = "VK_KHR_swapchain+(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)" },
    .{ .name = "VK_EXT_private_data", .number = 296, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_pipeline_creation_cache_control", .number = 298, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_video_encode_queue", .number = 300, .kind = .device, .depends = "VK_KHR_video_queue+(VK_KHR_synchronization2,VK_VERSION_1_3)" },
    .{ .name = "VK_NV_device_diagnostics_config", .number = 301, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_QCOM_render_pass_store_ops", .number = 302, .kind = .device },
    .{ .name = "VK_QCOM_queue_perf_hint", .number = 303, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_QCOM_image_processing3", .number = 304, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_QCOM_shader_multiple_wait_queues", .number = 305, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_shader_split_barrier", .number = 306, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_cuda_kernel_launch", .number = 308, .kind = .device, .platform = "provisional", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_QCOM_tile_shading", .number = 310, .kind = .device, .depends = "VK_QCOM_tile_properties" },
    .{ .name = "VK_NV_low_latency", .number = 311, .kind = .device, .deprecated_by = "VK_NV_low_latency2" },
    .{ .name = "VK_EXT_metal_objects", .number = 312, .kind = .device, .platform = "metal" },
    .{ .name = "VK_KHR_synchronization2", .number = 315, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_descriptor_buffer", .number = 317, .kind = .device, .deprecated_by = "VK_EXT_descriptor_heap", .depends = "((((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_buffer_device_address+VK_EXT_descriptor_indexing),VK_VERSION_1_2)+VK_KHR_synchronization2),VK_VERSION_1_3" },
    .{ .name = "VK_KHR_device_address_commands", .number = 319, .kind = .device, .depends = "((((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_buffer_device_address),VK_VERSION_1_2)+VK_KHR_synchronization2+VK_EXT_extended_dynamic_state),VK_VERSION_1_3" },
    .{ .name = "VK_EXT_graphics_pipeline_library", .number = 321, .kind = .device, .depends = "(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_pipeline_library" },
    .{ .name = "VK_AMD_shader_early_and_late_fragment_tests", .number = 322, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_fragment_shader_barycentric", .number = 323, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_subgroup_uniform_control_flow", .number = 324, .kind = .device, .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_zero_initialize_workgroup_memory", .number = 326, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_fragment_shading_rate_enums", .number = 327, .kind = .device, .depends = "VK_KHR_fragment_shading_rate" },
    .{ .name = "VK_NV_ray_tracing_motion_blur", .number = 328, .kind = .device, .depends = "VK_KHR_ray_tracing_pipeline" },
    .{ .name = "VK_EXT_mesh_shader", .number = 329, .kind = .device, .depends = "VK_KHR_spirv_1_4,VK_VERSION_1_2" },
    .{ .name = "VK_EXT_ycbcr_2plane_444_formats", .number = 331, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_sampler_ycbcr_conversion,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_fragment_density_map2", .number = 333, .kind = .device, .depends = "VK_EXT_fragment_density_map" },
    .{ .name = "VK_QCOM_rotated_copy_commands", .number = 334, .kind = .device, .depends = "VK_KHR_copy_commands2,VK_VERSION_1_3" },
    .{ .name = "VK_EXT_image_robustness", .number = 336, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_workgroup_memory_explicit_layout", .number = 337, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_copy_commands2", .number = 338, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_image_compression_control", .number = 339, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_attachment_feedback_loop_layout", .number = 340, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_4444_formats", .number = 341, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_device_fault", .number = 342, .kind = .device, .promoted_to = "VK_KHR_device_fault", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_ARM_rasterization_order_attachment_access", .number = 343, .kind = .device, .promoted_to = "VK_EXT_rasterization_order_attachment_access", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_rgba10x6_formats", .number = 345, .kind = .device, .depends = "VK_KHR_sampler_ycbcr_conversion,VK_VERSION_1_1" },
    .{ .name = "VK_NV_acquire_winrt_display", .number = 346, .kind = .device, .platform = "win32", .depends = "VK_EXT_direct_mode_display" },
    .{ .name = "VK_EXT_directfb_surface", .number = 347, .kind = .instance, .platform = "directfb", .depends = "VK_KHR_surface" },
    .{ .name = "VK_VALVE_mutable_descriptor_type", .number = 352, .kind = .device, .promoted_to = "VK_EXT_mutable_descriptor_type", .depends = "VK_KHR_maintenance3" },
    .{ .name = "VK_EXT_vertex_input_dynamic_state", .number = 353, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_physical_device_drm", .number = 354, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_device_address_binding_report", .number = 355, .kind = .device, .depends = "(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_EXT_debug_utils" },
    .{ .name = "VK_EXT_depth_clip_control", .number = 356, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_primitive_topology_list_restart", .number = 357, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_format_feature_flags2", .number = 361, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_present_mode_fifo_latest_ready", .number = 362, .kind = .device, .promoted_to = "VK_KHR_present_mode_fifo_latest_ready", .depends = "VK_KHR_swapchain" },
    .{ .name = "VK_FUCHSIA_external_memory", .number = 365, .kind = .device, .platform = "fuchsia", .depends = "(VK_KHR_external_memory_capabilities+VK_KHR_external_memory),VK_VERSION_1_1" },
    .{ .name = "VK_FUCHSIA_external_semaphore", .number = 366, .kind = .device, .platform = "fuchsia", .depends = "VK_KHR_external_semaphore_capabilities+VK_KHR_external_semaphore" },
    .{ .name = "VK_FUCHSIA_buffer_collection", .number = 367, .kind = .device, .platform = "fuchsia", .depends = "VK_FUCHSIA_external_memory+(VK_KHR_sampler_ycbcr_conversion,VK_VERSION_1_1)" },
    .{ .name = "VK_HUAWEI_subpass_shading", .number = 370, .kind = .device, .depends = "((VK_KHR_create_renderpass2,VK_VERSION_1_2)+VK_KHR_synchronization2),VK_VERSION_1_3" },
    .{ .name = "VK_HUAWEI_invocation_mask", .number = 371, .kind = .device, .depends = "VK_KHR_ray_tracing_pipeline+(VK_KHR_synchronization2,VK_VERSION_1_3)" },
    .{ .name = "VK_NV_external_memory_rdma", .number = 372, .kind = .device, .depends = "VK_KHR_external_memory,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_pipeline_properties", .number = 373, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_frame_boundary", .number = 376, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_multisampled_render_to_single_sampled", .number = 377, .kind = .device, .depends = "(VK_KHR_create_renderpass2+VK_KHR_depth_stencil_resolve),VK_VERSION_1_2" },
    .{ .name = "VK_EXT_extended_dynamic_state2", .number = 378, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_QNX_screen_surface", .number = 379, .kind = .instance, .platform = "screen", .depends = "VK_KHR_surface" },
    .{ .name = "VK_EXT_color_write_enable", .number = 382, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_primitives_generated_query", .number = 383, .kind = .device, .depends = "VK_EXT_transform_feedback" },
    .{ .name = "VK_KHR_ray_tracing_maintenance1", .number = 387, .kind = .device, .depends = "VK_KHR_acceleration_structure" },
    .{ .name = "VK_KHR_shader_untyped_pointers", .number = 388, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2" },
    .{ .name = "VK_EXT_global_priority_query", .number = 389, .kind = .device, .promoted_to = "VK_KHR_global_priority", .depends = "VK_EXT_global_priority+(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)" },
    .{ .name = "VK_VALVE_video_encode_rgb_conversion", .number = 391, .kind = .device, .depends = "VK_KHR_video_encode_queue+(VK_KHR_sampler_ycbcr_conversion,VK_VERSION_1_1)" },
    .{ .name = "VK_EXT_image_view_min_lod", .number = 392, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_multi_draw", .number = 393, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_image_2d_view_of_3d", .number = 394, .kind = .device, .depends = "(VK_KHR_maintenance1+VK_KHR_get_physical_device_properties2),VK_VERSION_1_1" },
    .{ .name = "VK_KHR_portability_enumeration", .number = 395, .kind = .instance },
    .{ .name = "VK_EXT_shader_tile_image", .number = 396, .kind = .device, .depends = "VK_VERSION_1_3" },
    .{ .name = "VK_EXT_opacity_micromap", .number = 397, .kind = .device, .promoted_to = "VK_KHR_opacity_micromap", .depends = "VK_KHR_acceleration_structure+(VK_KHR_synchronization2,VK_VERSION_1_3)" },
    .{ .name = "VK_NV_displacement_micromap", .number = 398, .kind = .device, .deprecated_by = "VK_NV_cluster_acceleration_structure", .platform = "provisional", .depends = "VK_EXT_opacity_micromap" },
    .{ .name = "VK_EXT_load_store_op_none", .number = 401, .kind = .device, .promoted_to = "VK_KHR_load_store_op_none" },
    .{ .name = "VK_HUAWEI_cluster_culling_shader", .number = 405, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_border_color_swizzle", .number = 412, .kind = .device, .depends = "VK_EXT_custom_border_color" },
    .{ .name = "VK_EXT_pageable_device_local_memory", .number = 413, .kind = .device, .depends = "VK_EXT_memory_priority" },
    .{ .name = "VK_KHR_maintenance4", .number = 414, .kind = .device, .promoted_to = "VK_VERSION_1_3", .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_ARM_shader_core_properties", .number = 416, .kind = .device, .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_subgroup_rotate", .number = 417, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_ARM_scheduling_controls", .number = 418, .kind = .device, .depends = "VK_ARM_shader_core_builtins" },
    .{ .name = "VK_EXT_image_sliced_view_of_3d", .number = 419, .kind = .device, .depends = "(VK_KHR_maintenance1+VK_KHR_get_physical_device_properties2),VK_VERSION_1_1" },
    .{ .name = "VK_VALVE_descriptor_set_host_mapping", .number = 421, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_depth_clamp_zero_one", .number = 422, .kind = .device, .promoted_to = "VK_KHR_depth_clamp_zero_one", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_non_seamless_cube_map", .number = 423, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_ARM_render_pass_striped", .number = 425, .kind = .device, .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_synchronization2),VK_VERSION_1_3" },
    .{ .name = "VK_QCOM_fragment_density_map_offset", .number = 426, .kind = .device, .promoted_to = "VK_EXT_fragment_density_map_offset", .depends = "(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_EXT_fragment_density_map" },
    .{ .name = "VK_NV_copy_memory_indirect", .number = 427, .kind = .device, .promoted_to = "VK_KHR_copy_memory_indirect", .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_buffer_device_address),VK_VERSION_1_2" },
    .{ .name = "VK_NV_memory_decompression", .number = 428, .kind = .device, .promoted_to = "VK_EXT_memory_decompression", .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_buffer_device_address),VK_VERSION_1_2" },
    .{ .name = "VK_NV_device_generated_commands_compute", .number = 429, .kind = .device, .depends = "VK_NV_device_generated_commands" },
    .{ .name = "VK_NV_ray_tracing_linear_swept_spheres", .number = 430, .kind = .device, .depends = "VK_KHR_ray_tracing_pipeline" },
    .{ .name = "VK_NV_linear_color_attachment", .number = 431, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_GOOGLE_surfaceless_query", .number = 434, .kind = .instance, .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_shader_maximal_reconvergence", .number = 435, .kind = .device, .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_EXT_image_compression_control_swapchain", .number = 438, .kind = .device, .depends = "VK_EXT_image_compression_control" },
    .{ .name = "VK_QCOM_image_processing", .number = 441, .kind = .device, .depends = "VK_KHR_format_feature_flags2,VK_VERSION_1_3" },
    .{ .name = "VK_EXT_nested_command_buffer", .number = 452, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_OHOS_external_memory", .number = 453, .kind = .device, .platform = "ohos", .depends = "((VK_KHR_sampler_ycbcr_conversion+VK_KHR_external_memory+VK_KHR_dedicated_allocation),VK_VERSION_1_1)+VK_EXT_queue_family_foreign" },
    .{ .name = "VK_EXT_external_memory_acquire_unmodified", .number = 454, .kind = .device, .depends = "VK_KHR_external_memory,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_extended_dynamic_state3", .number = 456, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_subpass_merge_feedback", .number = 459, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_LUNARG_direct_driver_loading", .number = 460, .kind = .instance },
    .{ .name = "VK_ARM_tensors", .number = 461, .kind = .device, .depends = "VK_VERSION_1_3" },
    .{ .name = "VK_EXT_shader_module_identifier", .number = 463, .kind = .device, .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_EXT_pipeline_creation_cache_control),VK_VERSION_1_3" },
    .{ .name = "VK_EXT_rasterization_order_attachment_access", .number = 464, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_optical_flow", .number = 465, .kind = .device, .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_format_feature_flags2+VK_KHR_synchronization2),VK_VERSION_1_3" },
    .{ .name = "VK_EXT_legacy_dithering", .number = 466, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_pipeline_protected_access", .number = 467, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_ANDROID_external_format_resolve", .number = 469, .kind = .device, .platform = "android", .depends = "VK_ANDROID_external_memory_android_hardware_buffer" },
    .{ .name = "VK_KHR_maintenance5", .number = 471, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "(VK_VERSION_1_1+VK_KHR_dynamic_rendering),VK_VERSION_1_3" },
    .{ .name = "VK_AMD_anti_lag", .number = 477, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_AMDX_dense_geometry_format", .number = 479, .kind = .device, .platform = "provisional", .depends = "VK_KHR_acceleration_structure+(VK_VERSION_1_4,VK_KHR_extended_flags,VK_KHR_maintenance5)" },
    .{ .name = "VK_KHR_present_id2", .number = 480, .kind = .device, .depends = "VK_KHR_get_surface_capabilities2+VK_KHR_surface+VK_KHR_swapchain" },
    .{ .name = "VK_KHR_present_wait2", .number = 481, .kind = .device, .depends = "VK_KHR_get_surface_capabilities2+VK_KHR_surface+VK_KHR_swapchain+VK_KHR_present_id2" },
    .{ .name = "VK_KHR_ray_tracing_position_fetch", .number = 482, .kind = .device, .depends = "VK_KHR_acceleration_structure" },
    .{ .name = "VK_EXT_shader_object", .number = 483, .kind = .device, .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_dynamic_rendering),VK_VERSION_1_3" },
    .{ .name = "VK_KHR_pipeline_binary", .number = 484, .kind = .device, .depends = "VK_VERSION_1_4,VK_KHR_extended_flags,VK_KHR_maintenance5" },
    .{ .name = "VK_QCOM_tile_properties", .number = 485, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_SEC_amigo_profiling", .number = 486, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_surface_maintenance1", .number = 487, .kind = .instance, .depends = "VK_KHR_surface+VK_KHR_get_surface_capabilities2" },
    .{ .name = "VK_KHR_swapchain_maintenance1", .number = 488, .kind = .device, .depends = "VK_KHR_swapchain+VK_KHR_surface_maintenance1+(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)" },
    .{ .name = "VK_QCOM_multiview_per_view_viewports", .number = 489, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_ray_tracing_invocation_reorder", .number = 491, .kind = .device, .promoted_to = "VK_EXT_ray_tracing_invocation_reorder", .depends = "VK_KHR_ray_tracing_pipeline" },
    .{ .name = "VK_NV_cooperative_vector", .number = 492, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_extended_sparse_address_space", .number = 493, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_mutable_descriptor_type", .number = 495, .kind = .device, .depends = "VK_KHR_maintenance3,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_legacy_vertex_attributes", .number = 496, .kind = .device, .depends = "VK_EXT_vertex_input_dynamic_state" },
    .{ .name = "VK_EXT_layer_settings", .number = 497, .kind = .instance },
    .{ .name = "VK_ARM_shader_core_builtins", .number = 498, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_pipeline_library_group_handles", .number = 499, .kind = .device, .depends = "VK_KHR_ray_tracing_pipeline+VK_KHR_pipeline_library" },
    .{ .name = "VK_EXT_dynamic_rendering_unused_attachments", .number = 500, .kind = .device, .depends = "((VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_dynamic_rendering),VK_VERSION_1_3" },
    .{ .name = "VK_KHR_internally_synchronized_queues", .number = 505, .kind = .device, .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_NV_low_latency2", .number = 506, .kind = .device, .depends = "(VK_VERSION_1_2,VK_KHR_timeline_semaphore)+(VK_KHR_present_id,VK_KHR_present_id2)" },
    .{ .name = "VK_KHR_cooperative_matrix", .number = 507, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_ARM_data_graph", .number = 508, .kind = .device, .depends = "VK_VERSION_1_3+(VK_KHR_extended_flags,VK_KHR_maintenance5)+VK_KHR_deferred_host_operations" },
    .{ .name = "VK_ARM_data_graph_instruction_set_tosa", .number = 509, .kind = .device, .depends = "VK_ARM_data_graph" },
    .{ .name = "VK_QCOM_multiview_per_view_render_areas", .number = 511, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_compute_shader_derivatives", .number = 512, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_video_decode_av1", .number = 513, .kind = .device, .depends = "VK_KHR_video_decode_queue" },
    .{ .name = "VK_KHR_video_encode_av1", .number = 514, .kind = .device, .depends = "VK_KHR_video_encode_queue" },
    .{ .name = "VK_KHR_video_decode_vp9", .number = 515, .kind = .device, .depends = "VK_KHR_video_decode_queue" },
    .{ .name = "VK_KHR_video_maintenance1", .number = 516, .kind = .device, .depends = "VK_KHR_video_queue" },
    .{ .name = "VK_NV_per_stage_descriptor_set", .number = 517, .kind = .device, .deprecated_by = "VK_EXT_descriptor_heap", .depends = "VK_KHR_maintenance6,VK_VERSION_1_4" },
    .{ .name = "VK_QCOM_image_processing2", .number = 519, .kind = .device, .depends = "VK_QCOM_image_processing" },
    .{ .name = "VK_QCOM_filter_cubic_weights", .number = 520, .kind = .device, .depends = "VK_EXT_filter_cubic" },
    .{ .name = "VK_QCOM_ycbcr_degamma", .number = 521, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_QCOM_filter_cubic_clamp", .number = 522, .kind = .device, .depends = "(VK_EXT_filter_cubic)+(VK_VERSION_1_2,VK_EXT_sampler_filter_minmax)" },
    .{ .name = "VK_EXT_attachment_feedback_loop_dynamic_state", .number = 525, .kind = .device, .depends = "(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_EXT_attachment_feedback_loop_layout" },
    .{ .name = "VK_KHR_vertex_attribute_divisor", .number = 526, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_load_store_op_none", .number = 527, .kind = .device, .promoted_to = "VK_VERSION_1_4" },
    .{ .name = "VK_KHR_unified_image_layouts", .number = 528, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_float_controls2", .number = 529, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_VERSION_1_1+VK_KHR_shader_float_controls" },
    .{ .name = "VK_QNX_external_memory_screen_buffer", .number = 530, .kind = .device, .platform = "screen", .depends = "((VK_KHR_sampler_ycbcr_conversion+VK_KHR_external_memory+VK_KHR_dedicated_allocation),VK_VERSION_1_1)+VK_EXT_queue_family_foreign" },
    .{ .name = "VK_MSFT_layered_driver", .number = 531, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_index_type_uint8", .number = 534, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_line_rasterization", .number = 535, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_calibrated_timestamps", .number = 544, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_expect_assume", .number = 545, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_maintenance6", .number = 546, .kind = .device, .promoted_to = "VK_VERSION_1_4", .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_NV_descriptor_pool_overallocation", .number = 547, .kind = .device, .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_QCOM_tile_memory_heap", .number = 548, .kind = .device, .depends = "(VK_KHR_get_memory_requirements2+VK_KHR_get_physical_device_properties2),VK_VERSION_1_1" },
    .{ .name = "VK_KHR_copy_memory_indirect", .number = 550, .kind = .device, .depends = "(VK_KHR_get_physical_device_properties2+VK_KHR_buffer_device_address),VK_VERSION_1_2" },
    .{ .name = "VK_EXT_memory_decompression", .number = 551, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2+VK_KHR_buffer_device_address" },
    .{ .name = "VK_NV_display_stereo", .number = 552, .kind = .instance, .depends = "VK_KHR_display+VK_KHR_get_display_properties2" },
    .{ .name = "VK_KHR_video_encode_intra_refresh", .number = 553, .kind = .device, .depends = "VK_KHR_video_encode_queue" },
    .{ .name = "VK_KHR_video_encode_quantization_map", .number = 554, .kind = .device, .depends = "VK_KHR_video_encode_queue+(VK_KHR_format_feature_flags2,VK_VERSION_1_3)" },
    .{ .name = "VK_NV_raw_access_chains", .number = 556, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_external_compute_queue", .number = 557, .kind = .device },
    .{ .name = "VK_KHR_shader_relaxed_extended_instruction", .number = 559, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_command_buffer_inheritance", .number = 560, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_maintenance7", .number = 563, .kind = .device, .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_NV_shader_atomic_float16_vector", .number = 564, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_shader_replicated_composites", .number = 565, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_ARM_tensor_controls", .number = 566, .kind = .device, .depends = "VK_ARM_tensors" },
    .{ .name = "VK_EXT_shader_float8", .number = 568, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_ray_tracing_validation", .number = 569, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_cluster_acceleration_structure", .number = 570, .kind = .device, .depends = "VK_KHR_acceleration_structure" },
    .{ .name = "VK_NV_partitioned_acceleration_structure", .number = 571, .kind = .device, .depends = "VK_KHR_acceleration_structure" },
    .{ .name = "VK_EXT_device_generated_commands", .number = 573, .kind = .device, .depends = "((VK_KHR_buffer_device_address,VK_VERSION_1_2)+(VK_KHR_extended_flags,VK_KHR_maintenance5)),VK_VERSION_1_3" },
    .{ .name = "VK_KHR_device_fault", .number = 574, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_maintenance8", .number = 575, .kind = .device, .depends = "VK_VERSION_1_1" },
    .{ .name = "VK_MESA_image_alignment_control", .number = 576, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_shader_fma", .number = 580, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_push_constant_bank", .number = 581, .kind = .device },
    .{ .name = "VK_EXT_ray_tracing_invocation_reorder", .number = 582, .kind = .device, .depends = "VK_KHR_ray_tracing_pipeline" },
    .{ .name = "VK_EXT_depth_clamp_control", .number = 583, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_maintenance9", .number = 585, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_video_maintenance2", .number = 587, .kind = .device, .depends = "VK_KHR_video_queue" },
    .{ .name = "VK_OHOS_surface", .number = 588, .kind = .instance, .platform = "ohos", .depends = "VK_KHR_surface" },
    .{ .name = "VK_HUAWEI_hdr_vivid", .number = 591, .kind = .device, .depends = "(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_KHR_swapchain+VK_EXT_hdr_metadata" },
    .{ .name = "VK_NV_cooperative_matrix2", .number = 594, .kind = .device, .depends = "VK_KHR_cooperative_matrix" },
    .{ .name = "VK_ARM_pipeline_opacity_micromap", .number = 597, .kind = .device, .depends = "VK_EXT_opacity_micromap" },
    .{ .name = "VK_KHR_video_encode_feedback2", .number = 599, .kind = .device, .depends = "VK_KHR_video_encode_queue" },
    .{ .name = "VK_IMG_filter_linear_2d", .number = 601, .kind = .device, .depends = "VK_KHR_format_feature_flags2,VK_VERSION_1_3" },
    .{ .name = "VK_EXT_external_memory_metal", .number = 603, .kind = .device, .platform = "metal", .depends = "VK_KHR_external_memory,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_depth_clamp_zero_one", .number = 605, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_ARM_performance_counters_by_region", .number = 606, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_ARM_shader_instrumentation", .number = 608, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_vertex_attribute_robustness", .number = 609, .kind = .device, .promoted_to = "VK_KHR_maintenance9", .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_ARM_format_pack", .number = 610, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_VALVE_fragment_density_map_layered", .number = 612, .kind = .device, .depends = "(VK_VERSION_1_4,VK_KHR_extended_flags,VK_KHR_maintenance5)+VK_EXT_fragment_density_map" },
    .{ .name = "VK_KHR_robustness2", .number = 613, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_present_metering", .number = 614, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_multisampled_render_to_swapchain", .number = 617, .kind = .device, .depends = "VK_KHR_swapchain+VK_EXT_multisampled_render_to_single_sampled" },
    .{ .name = "VK_EXT_fragment_density_map_offset", .number = 620, .kind = .device, .depends = "(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+VK_EXT_fragment_density_map+(VK_KHR_create_renderpass2,VK_VERSION_1_2)+(VK_VERSION_1_3,VK_KHR_dynamic_rendering)" },
    .{ .name = "VK_EXT_zero_initialize_device_memory", .number = 621, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_present_mode_fifo_latest_ready", .number = 622, .kind = .device, .depends = "VK_KHR_swapchain" },
    .{ .name = "VK_KHR_opacity_micromap", .number = 624, .kind = .device, .depends = "VK_KHR_acceleration_structure+VK_KHR_device_address_commands" },
    .{ .name = "VK_EXT_shader_64bit_indexing", .number = 628, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_custom_resolve", .number = 629, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_QCOM_data_graph_model", .number = 630, .kind = .device, .depends = "VK_ARM_data_graph" },
    .{ .name = "VK_KHR_maintenance10", .number = 631, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_ARM_data_graph_optical_flow", .number = 632, .kind = .device, .depends = "VK_ARM_data_graph" },
    .{ .name = "VK_EXT_shader_long_vector", .number = 636, .kind = .device, .depends = "VK_VERSION_1_2" },
    .{ .name = "VK_SEC_pipeline_cache_incremental_mode", .number = 638, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_shader_uniform_buffer_unsized_array", .number = 643, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_NV_compute_occupancy_priority", .number = 646, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_KHR_maintenance11", .number = 658, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_shader_subgroup_partitioned", .number = 663, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_SEC_ubm_surface", .number = 665, .kind = .instance, .platform = "ubm", .depends = "VK_KHR_surface" },
    .{ .name = "VK_KHR_extended_flags", .number = 669, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_shader_ocp_microscaling_types", .number = 673, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_VALVE_shader_mixed_float_dot_product", .number = 674, .kind = .device, .depends = "(VK_KHR_get_physical_device_properties2,VK_VERSION_1_1)+(VK_KHR_shader_float16_int8,VK_VERSION_1_2)" },
    .{ .name = "VK_SEC_throttle_hint", .number = 675, .kind = .device },
    .{ .name = "VK_ARM_data_graph_neural_accelerator_statistics", .number = 677, .kind = .device },
    .{ .name = "VK_EXT_primitive_restart_index", .number = 679, .kind = .device, .depends = "VK_KHR_get_physical_device_properties2,VK_VERSION_1_1" },
    .{ .name = "VK_EXT_image_tiling_control", .number = 688, .kind = .device },
    .{ .name = "VK_NV_cooperative_matrix_decode_vector", .number = 690, .kind = .device, .depends = "VK_NV_cooperative_matrix2" },
};

pub const Config = struct {
    api_version: ApiVersion = .@"1_0",

    extensions: []const Extension = &.{},

    strict_load: bool = true,

    pub const everything: Config = .{
        .api_version = .@"1_4",
        .extensions = all_extensions,
    };

    pub fn has(comptime self: Config, comptime ext: Extension) bool {
        return self.enabledSet().contains(ext);
    }

    pub fn enabledSet(comptime self: Config) std.EnumSet(Extension) {
        comptime {
            @setEvalBranchQuota(200 * self.extensions.len + 100000);
            var set: std.EnumSet(Extension) = .initEmpty();
            for (self.extensions) |e| set.insert(e);
            return set;
        }
    }

    pub fn missingDependencies(comptime self: Config) []const []const u8 {
        comptime {
            @setEvalBranchQuota(100000);
            const enabled = self.enabledSet();
            var missing: []const []const u8 = &.{};
            for (self.extensions) |e| {
                const dep = extension_info[@intFromEnum(e)].depends orelse continue;
                if (std.mem.indexOfAny(u8, dep, ",()") != null) continue;
                var it = std.mem.splitScalar(u8, dep, '+');
                while (it.next()) |term| {
                    if (!std.mem.startsWith(u8, term, "VK_")) continue;
                    if (std.mem.startsWith(u8, term, "VK_VERSION_")) continue;
                    var found = false;
                    for (all_extensions) |cand| {
                        if (std.mem.eql(u8, extension_info[@intFromEnum(cand)].name, term)) {
                            found = enabled.contains(cand);
                            break;
                        }
                    }
                    if (!found) missing = missing ++ [_][]const u8{term};
                }
            }
            return missing;
        }
    }
};

pub const all_extensions = blk: {
    var list: [extension_info.len]Extension = undefined;
    for (&list, 0..) |*slot, i| slot.* = @enumFromInt(i);
    const frozen = list;
    break :blk &frozen;
};

pub const CommandSource = union(enum) {
    core: ApiVersion,
    extension: Extension,
};

pub const CommandDecl = struct {
    c_name: [:0]const u8,
    field: [:0]const u8,
    source: CommandSource,
};

pub const base_commands = [_]CommandDecl{
    .{ .c_name = "vkCreateInstance", .field = "createInstance", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkEnumerateInstanceExtensionProperties", .field = "enumerateInstanceExtensionProperties", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkEnumerateInstanceLayerProperties", .field = "enumerateInstanceLayerProperties", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkEnumerateInstanceVersion", .field = "enumerateInstanceVersion", .source = .{ .core = .@"1_1" } },
};

pub const instance_commands = [_]CommandDecl{
    .{ .c_name = "vkDestroyInstance", .field = "destroyInstance", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkEnumeratePhysicalDevices", .field = "enumeratePhysicalDevices", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetPhysicalDeviceFeatures", .field = "getPhysicalDeviceFeatures", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetPhysicalDeviceFormatProperties", .field = "getPhysicalDeviceFormatProperties", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetPhysicalDeviceImageFormatProperties", .field = "getPhysicalDeviceImageFormatProperties", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetPhysicalDeviceProperties", .field = "getPhysicalDeviceProperties", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetPhysicalDeviceQueueFamilyProperties", .field = "getPhysicalDeviceQueueFamilyProperties", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetPhysicalDeviceMemoryProperties", .field = "getPhysicalDeviceMemoryProperties", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetInstanceProcAddr", .field = "getInstanceProcAddr", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetDeviceProcAddr", .field = "getDeviceProcAddr", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateDevice", .field = "createDevice", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkEnumerateDeviceExtensionProperties", .field = "enumerateDeviceExtensionProperties", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkEnumerateDeviceLayerProperties", .field = "enumerateDeviceLayerProperties", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetPhysicalDeviceSparseImageFormatProperties", .field = "getPhysicalDeviceSparseImageFormatProperties", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkEnumeratePhysicalDeviceGroups", .field = "enumeratePhysicalDeviceGroups", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceFeatures2", .field = "getPhysicalDeviceFeatures2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceProperties2", .field = "getPhysicalDeviceProperties2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceFormatProperties2", .field = "getPhysicalDeviceFormatProperties2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceImageFormatProperties2", .field = "getPhysicalDeviceImageFormatProperties2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceQueueFamilyProperties2", .field = "getPhysicalDeviceQueueFamilyProperties2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceMemoryProperties2", .field = "getPhysicalDeviceMemoryProperties2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceSparseImageFormatProperties2", .field = "getPhysicalDeviceSparseImageFormatProperties2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceExternalBufferProperties", .field = "getPhysicalDeviceExternalBufferProperties", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceExternalFenceProperties", .field = "getPhysicalDeviceExternalFenceProperties", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceExternalSemaphoreProperties", .field = "getPhysicalDeviceExternalSemaphoreProperties", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetPhysicalDeviceToolProperties", .field = "getPhysicalDeviceToolProperties", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkDestroySurfaceKHR", .field = "destroySurfaceKHR", .source = .{ .extension = .khr_surface } },
    .{ .c_name = "vkGetPhysicalDeviceSurfaceSupportKHR", .field = "getPhysicalDeviceSurfaceSupportKHR", .source = .{ .extension = .khr_surface } },
    .{ .c_name = "vkGetPhysicalDeviceSurfaceCapabilitiesKHR", .field = "getPhysicalDeviceSurfaceCapabilitiesKHR", .source = .{ .extension = .khr_surface } },
    .{ .c_name = "vkGetPhysicalDeviceSurfaceFormatsKHR", .field = "getPhysicalDeviceSurfaceFormatsKHR", .source = .{ .extension = .khr_surface } },
    .{ .c_name = "vkGetPhysicalDeviceSurfacePresentModesKHR", .field = "getPhysicalDeviceSurfacePresentModesKHR", .source = .{ .extension = .khr_surface } },
    .{ .c_name = "vkGetPhysicalDevicePresentRectanglesKHR", .field = "getPhysicalDevicePresentRectanglesKHR", .source = .{ .extension = .khr_swapchain } },
    .{ .c_name = "vkGetPhysicalDeviceDisplayPropertiesKHR", .field = "getPhysicalDeviceDisplayPropertiesKHR", .source = .{ .extension = .khr_display } },
    .{ .c_name = "vkGetPhysicalDeviceDisplayPlanePropertiesKHR", .field = "getPhysicalDeviceDisplayPlanePropertiesKHR", .source = .{ .extension = .khr_display } },
    .{ .c_name = "vkGetDisplayPlaneSupportedDisplaysKHR", .field = "getDisplayPlaneSupportedDisplaysKHR", .source = .{ .extension = .khr_display } },
    .{ .c_name = "vkGetDisplayModePropertiesKHR", .field = "getDisplayModePropertiesKHR", .source = .{ .extension = .khr_display } },
    .{ .c_name = "vkCreateDisplayModeKHR", .field = "createDisplayModeKHR", .source = .{ .extension = .khr_display } },
    .{ .c_name = "vkGetDisplayPlaneCapabilitiesKHR", .field = "getDisplayPlaneCapabilitiesKHR", .source = .{ .extension = .khr_display } },
    .{ .c_name = "vkCreateDisplayPlaneSurfaceKHR", .field = "createDisplayPlaneSurfaceKHR", .source = .{ .extension = .khr_display } },
    .{ .c_name = "vkCreateXlibSurfaceKHR", .field = "createXlibSurfaceKHR", .source = .{ .extension = .khr_xlib_surface } },
    .{ .c_name = "vkGetPhysicalDeviceXlibPresentationSupportKHR", .field = "getPhysicalDeviceXlibPresentationSupportKHR", .source = .{ .extension = .khr_xlib_surface } },
    .{ .c_name = "vkCreateXcbSurfaceKHR", .field = "createXcbSurfaceKHR", .source = .{ .extension = .khr_xcb_surface } },
    .{ .c_name = "vkGetPhysicalDeviceXcbPresentationSupportKHR", .field = "getPhysicalDeviceXcbPresentationSupportKHR", .source = .{ .extension = .khr_xcb_surface } },
    .{ .c_name = "vkCreateWaylandSurfaceKHR", .field = "createWaylandSurfaceKHR", .source = .{ .extension = .khr_wayland_surface } },
    .{ .c_name = "vkGetPhysicalDeviceWaylandPresentationSupportKHR", .field = "getPhysicalDeviceWaylandPresentationSupportKHR", .source = .{ .extension = .khr_wayland_surface } },
    .{ .c_name = "vkCreateAndroidSurfaceKHR", .field = "createAndroidSurfaceKHR", .source = .{ .extension = .khr_android_surface } },
    .{ .c_name = "vkCreateWin32SurfaceKHR", .field = "createWin32SurfaceKHR", .source = .{ .extension = .khr_win32_surface } },
    .{ .c_name = "vkGetPhysicalDeviceWin32PresentationSupportKHR", .field = "getPhysicalDeviceWin32PresentationSupportKHR", .source = .{ .extension = .khr_win32_surface } },
    .{ .c_name = "vkCreateDebugReportCallbackEXT", .field = "createDebugReportCallbackEXT", .source = .{ .extension = .ext_debug_report } },
    .{ .c_name = "vkDestroyDebugReportCallbackEXT", .field = "destroyDebugReportCallbackEXT", .source = .{ .extension = .ext_debug_report } },
    .{ .c_name = "vkDebugReportMessageEXT", .field = "debugReportMessageEXT", .source = .{ .extension = .ext_debug_report } },
    .{ .c_name = "vkGetPhysicalDeviceVideoCapabilitiesKHR", .field = "getPhysicalDeviceVideoCapabilitiesKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkGetPhysicalDeviceVideoFormatPropertiesKHR", .field = "getPhysicalDeviceVideoFormatPropertiesKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkCreateStreamDescriptorSurfaceGGP", .field = "createStreamDescriptorSurfaceGGP", .source = .{ .extension = .ggp_stream_descriptor_surface } },
    .{ .c_name = "vkGetPhysicalDeviceExternalImageFormatPropertiesNV", .field = "getPhysicalDeviceExternalImageFormatPropertiesNV", .source = .{ .extension = .nv_external_memory_capabilities } },
    .{ .c_name = "vkGetPhysicalDeviceFeatures2KHR", .field = "getPhysicalDeviceFeatures2KHR", .source = .{ .extension = .khr_get_physical_device_properties2 } },
    .{ .c_name = "vkGetPhysicalDeviceProperties2KHR", .field = "getPhysicalDeviceProperties2KHR", .source = .{ .extension = .khr_get_physical_device_properties2 } },
    .{ .c_name = "vkGetPhysicalDeviceFormatProperties2KHR", .field = "getPhysicalDeviceFormatProperties2KHR", .source = .{ .extension = .khr_get_physical_device_properties2 } },
    .{ .c_name = "vkGetPhysicalDeviceImageFormatProperties2KHR", .field = "getPhysicalDeviceImageFormatProperties2KHR", .source = .{ .extension = .khr_get_physical_device_properties2 } },
    .{ .c_name = "vkGetPhysicalDeviceQueueFamilyProperties2KHR", .field = "getPhysicalDeviceQueueFamilyProperties2KHR", .source = .{ .extension = .khr_get_physical_device_properties2 } },
    .{ .c_name = "vkGetPhysicalDeviceMemoryProperties2KHR", .field = "getPhysicalDeviceMemoryProperties2KHR", .source = .{ .extension = .khr_get_physical_device_properties2 } },
    .{ .c_name = "vkGetPhysicalDeviceSparseImageFormatProperties2KHR", .field = "getPhysicalDeviceSparseImageFormatProperties2KHR", .source = .{ .extension = .khr_get_physical_device_properties2 } },
    .{ .c_name = "vkCreateViSurfaceNN", .field = "createViSurfaceNN", .source = .{ .extension = .nn_vi_surface } },
    .{ .c_name = "vkEnumeratePhysicalDeviceGroupsKHR", .field = "enumeratePhysicalDeviceGroupsKHR", .source = .{ .extension = .khr_device_group_creation } },
    .{ .c_name = "vkGetPhysicalDeviceExternalBufferPropertiesKHR", .field = "getPhysicalDeviceExternalBufferPropertiesKHR", .source = .{ .extension = .khr_external_memory_capabilities } },
    .{ .c_name = "vkGetPhysicalDeviceExternalSemaphorePropertiesKHR", .field = "getPhysicalDeviceExternalSemaphorePropertiesKHR", .source = .{ .extension = .khr_external_semaphore_capabilities } },
    .{ .c_name = "vkReleaseDisplayEXT", .field = "releaseDisplayEXT", .source = .{ .extension = .ext_direct_mode_display } },
    .{ .c_name = "vkAcquireXlibDisplayEXT", .field = "acquireXlibDisplayEXT", .source = .{ .extension = .ext_acquire_xlib_display } },
    .{ .c_name = "vkGetRandROutputDisplayEXT", .field = "getRandROutputDisplayEXT", .source = .{ .extension = .ext_acquire_xlib_display } },
    .{ .c_name = "vkGetPhysicalDeviceSurfaceCapabilities2EXT", .field = "getPhysicalDeviceSurfaceCapabilities2EXT", .source = .{ .extension = .ext_display_surface_counter } },
    .{ .c_name = "vkGetPhysicalDeviceExternalFencePropertiesKHR", .field = "getPhysicalDeviceExternalFencePropertiesKHR", .source = .{ .extension = .khr_external_fence_capabilities } },
    .{ .c_name = "vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR", .field = "enumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR", .source = .{ .extension = .khr_performance_query } },
    .{ .c_name = "vkGetPhysicalDeviceQueueFamilyPerformanceQueryPassesKHR", .field = "getPhysicalDeviceQueueFamilyPerformanceQueryPassesKHR", .source = .{ .extension = .khr_performance_query } },
    .{ .c_name = "vkGetPhysicalDeviceSurfaceCapabilities2KHR", .field = "getPhysicalDeviceSurfaceCapabilities2KHR", .source = .{ .extension = .khr_get_surface_capabilities2 } },
    .{ .c_name = "vkGetPhysicalDeviceSurfaceFormats2KHR", .field = "getPhysicalDeviceSurfaceFormats2KHR", .source = .{ .extension = .khr_get_surface_capabilities2 } },
    .{ .c_name = "vkGetPhysicalDeviceDisplayProperties2KHR", .field = "getPhysicalDeviceDisplayProperties2KHR", .source = .{ .extension = .khr_get_display_properties2 } },
    .{ .c_name = "vkGetPhysicalDeviceDisplayPlaneProperties2KHR", .field = "getPhysicalDeviceDisplayPlaneProperties2KHR", .source = .{ .extension = .khr_get_display_properties2 } },
    .{ .c_name = "vkGetDisplayModeProperties2KHR", .field = "getDisplayModeProperties2KHR", .source = .{ .extension = .khr_get_display_properties2 } },
    .{ .c_name = "vkGetDisplayPlaneCapabilities2KHR", .field = "getDisplayPlaneCapabilities2KHR", .source = .{ .extension = .khr_get_display_properties2 } },
    .{ .c_name = "vkCreateIOSSurfaceMVK", .field = "createIOSSurfaceMVK", .source = .{ .extension = .mvk_ios_surface } },
    .{ .c_name = "vkCreateMacOSSurfaceMVK", .field = "createMacOSSurfaceMVK", .source = .{ .extension = .mvk_macos_surface } },
    .{ .c_name = "vkCreateDebugUtilsMessengerEXT", .field = "createDebugUtilsMessengerEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkDestroyDebugUtilsMessengerEXT", .field = "destroyDebugUtilsMessengerEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkSubmitDebugUtilsMessageEXT", .field = "submitDebugUtilsMessageEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkGetPhysicalDeviceDescriptorSizeEXT", .field = "getPhysicalDeviceDescriptorSizeEXT", .source = .{ .extension = .ext_descriptor_heap } },
    .{ .c_name = "vkGetPhysicalDeviceMultisamplePropertiesEXT", .field = "getPhysicalDeviceMultisamplePropertiesEXT", .source = .{ .extension = .ext_sample_locations } },
    .{ .c_name = "vkGetPhysicalDeviceCalibrateableTimeDomainsEXT", .field = "getPhysicalDeviceCalibrateableTimeDomainsEXT", .source = .{ .extension = .ext_calibrated_timestamps } },
    .{ .c_name = "vkCreateImagePipeSurfaceFUCHSIA", .field = "createImagePipeSurfaceFUCHSIA", .source = .{ .extension = .fuchsia_imagepipe_surface } },
    .{ .c_name = "vkCreateMetalSurfaceEXT", .field = "createMetalSurfaceEXT", .source = .{ .extension = .ext_metal_surface } },
    .{ .c_name = "vkGetPhysicalDeviceFragmentShadingRatesKHR", .field = "getPhysicalDeviceFragmentShadingRatesKHR", .source = .{ .extension = .khr_fragment_shading_rate } },
    .{ .c_name = "vkGetPhysicalDeviceToolPropertiesEXT", .field = "getPhysicalDeviceToolPropertiesEXT", .source = .{ .extension = .ext_tooling_info } },
    .{ .c_name = "vkGetPhysicalDeviceCooperativeMatrixPropertiesNV", .field = "getPhysicalDeviceCooperativeMatrixPropertiesNV", .source = .{ .extension = .nv_cooperative_matrix } },
    .{ .c_name = "vkGetPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV", .field = "getPhysicalDeviceSupportedFramebufferMixedSamplesCombinationsNV", .source = .{ .extension = .nv_coverage_reduction_mode } },
    .{ .c_name = "vkGetPhysicalDeviceSurfacePresentModes2EXT", .field = "getPhysicalDeviceSurfacePresentModes2EXT", .source = .{ .extension = .ext_full_screen_exclusive } },
    .{ .c_name = "vkCreateHeadlessSurfaceEXT", .field = "createHeadlessSurfaceEXT", .source = .{ .extension = .ext_headless_surface } },
    .{ .c_name = "vkAcquireDrmDisplayEXT", .field = "acquireDrmDisplayEXT", .source = .{ .extension = .ext_acquire_drm_display } },
    .{ .c_name = "vkGetDrmDisplayEXT", .field = "getDrmDisplayEXT", .source = .{ .extension = .ext_acquire_drm_display } },
    .{ .c_name = "vkGetPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR", .field = "getPhysicalDeviceVideoEncodeQualityLevelPropertiesKHR", .source = .{ .extension = .khr_video_encode_queue } },
    .{ .c_name = "vkAcquireWinrtDisplayNV", .field = "acquireWinrtDisplayNV", .source = .{ .extension = .nv_acquire_winrt_display } },
    .{ .c_name = "vkGetWinrtDisplayNV", .field = "getWinrtDisplayNV", .source = .{ .extension = .nv_acquire_winrt_display } },
    .{ .c_name = "vkCreateDirectFBSurfaceEXT", .field = "createDirectFBSurfaceEXT", .source = .{ .extension = .ext_directfb_surface } },
    .{ .c_name = "vkGetPhysicalDeviceDirectFBPresentationSupportEXT", .field = "getPhysicalDeviceDirectFBPresentationSupportEXT", .source = .{ .extension = .ext_directfb_surface } },
    .{ .c_name = "vkCreateScreenSurfaceQNX", .field = "createScreenSurfaceQNX", .source = .{ .extension = .qnx_screen_surface } },
    .{ .c_name = "vkGetPhysicalDeviceScreenPresentationSupportQNX", .field = "getPhysicalDeviceScreenPresentationSupportQNX", .source = .{ .extension = .qnx_screen_surface } },
    .{ .c_name = "vkGetPhysicalDeviceExternalTensorPropertiesARM", .field = "getPhysicalDeviceExternalTensorPropertiesARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkGetPhysicalDeviceOpticalFlowImageFormatsNV", .field = "getPhysicalDeviceOpticalFlowImageFormatsNV", .source = .{ .extension = .nv_optical_flow } },
    .{ .c_name = "vkGetPhysicalDeviceCooperativeVectorPropertiesNV", .field = "getPhysicalDeviceCooperativeVectorPropertiesNV", .source = .{ .extension = .nv_cooperative_vector } },
    .{ .c_name = "vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR", .field = "getPhysicalDeviceCooperativeMatrixPropertiesKHR", .source = .{ .extension = .khr_cooperative_matrix } },
    .{ .c_name = "vkGetPhysicalDeviceQueueFamilyDataGraphPropertiesARM", .field = "getPhysicalDeviceQueueFamilyDataGraphPropertiesARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkGetPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM", .field = "getPhysicalDeviceQueueFamilyDataGraphProcessingEnginePropertiesARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkGetPhysicalDeviceQueueFamilyDataGraphEngineOperationPropertiesARM", .field = "getPhysicalDeviceQueueFamilyDataGraphEngineOperationPropertiesARM", .source = .{ .extension = .arm_data_graph_instruction_set_tosa } },
    .{ .c_name = "vkGetPhysicalDeviceCalibrateableTimeDomainsKHR", .field = "getPhysicalDeviceCalibrateableTimeDomainsKHR", .source = .{ .extension = .khr_calibrated_timestamps } },
    .{ .c_name = "vkCreateSurfaceOHOS", .field = "createSurfaceOHOS", .source = .{ .extension = .ohos_surface } },
    .{ .c_name = "vkGetPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV", .field = "getPhysicalDeviceCooperativeMatrixFlexibleDimensionsPropertiesNV", .source = .{ .extension = .nv_cooperative_matrix2 } },
    .{ .c_name = "vkEnumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM", .field = "enumeratePhysicalDeviceQueueFamilyPerformanceCountersByRegionARM", .source = .{ .extension = .arm_performance_counters_by_region } },
    .{ .c_name = "vkEnumeratePhysicalDeviceShaderInstrumentationMetricsARM", .field = "enumeratePhysicalDeviceShaderInstrumentationMetricsARM", .source = .{ .extension = .arm_shader_instrumentation } },
    .{ .c_name = "vkGetPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM", .field = "getPhysicalDeviceQueueFamilyDataGraphOpticalFlowImageFormatsARM", .source = .{ .extension = .arm_data_graph_optical_flow } },
    .{ .c_name = "vkCreateUbmSurfaceSEC", .field = "createUbmSurfaceSEC", .source = .{ .extension = .sec_ubm_surface } },
    .{ .c_name = "vkGetPhysicalDeviceUbmPresentationSupportSEC", .field = "getPhysicalDeviceUbmPresentationSupportSEC", .source = .{ .extension = .sec_ubm_surface } },
};

pub const device_commands = [_]CommandDecl{
    .{ .c_name = "vkDestroyDevice", .field = "destroyDevice", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetDeviceQueue", .field = "getDeviceQueue", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkQueueSubmit", .field = "queueSubmit", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkQueueWaitIdle", .field = "queueWaitIdle", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDeviceWaitIdle", .field = "deviceWaitIdle", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkAllocateMemory", .field = "allocateMemory", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkFreeMemory", .field = "freeMemory", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkMapMemory", .field = "mapMemory", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkUnmapMemory", .field = "unmapMemory", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkFlushMappedMemoryRanges", .field = "flushMappedMemoryRanges", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkInvalidateMappedMemoryRanges", .field = "invalidateMappedMemoryRanges", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetDeviceMemoryCommitment", .field = "getDeviceMemoryCommitment", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkBindBufferMemory", .field = "bindBufferMemory", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkBindImageMemory", .field = "bindImageMemory", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetBufferMemoryRequirements", .field = "getBufferMemoryRequirements", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetImageMemoryRequirements", .field = "getImageMemoryRequirements", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetImageSparseMemoryRequirements", .field = "getImageSparseMemoryRequirements", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkQueueBindSparse", .field = "queueBindSparse", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateFence", .field = "createFence", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyFence", .field = "destroyFence", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkResetFences", .field = "resetFences", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetFenceStatus", .field = "getFenceStatus", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkWaitForFences", .field = "waitForFences", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateSemaphore", .field = "createSemaphore", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroySemaphore", .field = "destroySemaphore", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateQueryPool", .field = "createQueryPool", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyQueryPool", .field = "destroyQueryPool", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetQueryPoolResults", .field = "getQueryPoolResults", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateBuffer", .field = "createBuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyBuffer", .field = "destroyBuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateImage", .field = "createImage", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyImage", .field = "destroyImage", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetImageSubresourceLayout", .field = "getImageSubresourceLayout", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateImageView", .field = "createImageView", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyImageView", .field = "destroyImageView", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateCommandPool", .field = "createCommandPool", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyCommandPool", .field = "destroyCommandPool", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkResetCommandPool", .field = "resetCommandPool", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkAllocateCommandBuffers", .field = "allocateCommandBuffers", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkFreeCommandBuffers", .field = "freeCommandBuffers", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkBeginCommandBuffer", .field = "beginCommandBuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkEndCommandBuffer", .field = "endCommandBuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkResetCommandBuffer", .field = "resetCommandBuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdCopyBuffer", .field = "cmdCopyBuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdCopyImage", .field = "cmdCopyImage", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdCopyBufferToImage", .field = "cmdCopyBufferToImage", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdCopyImageToBuffer", .field = "cmdCopyImageToBuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdUpdateBuffer", .field = "cmdUpdateBuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdFillBuffer", .field = "cmdFillBuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdPipelineBarrier", .field = "cmdPipelineBarrier", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdBeginQuery", .field = "cmdBeginQuery", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdEndQuery", .field = "cmdEndQuery", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdResetQueryPool", .field = "cmdResetQueryPool", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdWriteTimestamp", .field = "cmdWriteTimestamp", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdCopyQueryPoolResults", .field = "cmdCopyQueryPoolResults", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdExecuteCommands", .field = "cmdExecuteCommands", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateEvent", .field = "createEvent", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyEvent", .field = "destroyEvent", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetEventStatus", .field = "getEventStatus", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkSetEvent", .field = "setEvent", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkResetEvent", .field = "resetEvent", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateBufferView", .field = "createBufferView", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyBufferView", .field = "destroyBufferView", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateShaderModule", .field = "createShaderModule", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyShaderModule", .field = "destroyShaderModule", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreatePipelineCache", .field = "createPipelineCache", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyPipelineCache", .field = "destroyPipelineCache", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetPipelineCacheData", .field = "getPipelineCacheData", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkMergePipelineCaches", .field = "mergePipelineCaches", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateComputePipelines", .field = "createComputePipelines", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyPipeline", .field = "destroyPipeline", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreatePipelineLayout", .field = "createPipelineLayout", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyPipelineLayout", .field = "destroyPipelineLayout", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateSampler", .field = "createSampler", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroySampler", .field = "destroySampler", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateDescriptorSetLayout", .field = "createDescriptorSetLayout", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyDescriptorSetLayout", .field = "destroyDescriptorSetLayout", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateDescriptorPool", .field = "createDescriptorPool", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyDescriptorPool", .field = "destroyDescriptorPool", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkResetDescriptorPool", .field = "resetDescriptorPool", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkAllocateDescriptorSets", .field = "allocateDescriptorSets", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkFreeDescriptorSets", .field = "freeDescriptorSets", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkUpdateDescriptorSets", .field = "updateDescriptorSets", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdBindPipeline", .field = "cmdBindPipeline", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdBindDescriptorSets", .field = "cmdBindDescriptorSets", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdClearColorImage", .field = "cmdClearColorImage", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdDispatch", .field = "cmdDispatch", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdDispatchIndirect", .field = "cmdDispatchIndirect", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdSetEvent", .field = "cmdSetEvent", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdResetEvent", .field = "cmdResetEvent", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdWaitEvents", .field = "cmdWaitEvents", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdPushConstants", .field = "cmdPushConstants", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateGraphicsPipelines", .field = "createGraphicsPipelines", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateFramebuffer", .field = "createFramebuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyFramebuffer", .field = "destroyFramebuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCreateRenderPass", .field = "createRenderPass", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkDestroyRenderPass", .field = "destroyRenderPass", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkGetRenderAreaGranularity", .field = "getRenderAreaGranularity", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdSetViewport", .field = "cmdSetViewport", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdSetScissor", .field = "cmdSetScissor", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdSetLineWidth", .field = "cmdSetLineWidth", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdSetDepthBias", .field = "cmdSetDepthBias", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdSetBlendConstants", .field = "cmdSetBlendConstants", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdSetDepthBounds", .field = "cmdSetDepthBounds", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdSetStencilCompareMask", .field = "cmdSetStencilCompareMask", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdSetStencilWriteMask", .field = "cmdSetStencilWriteMask", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdSetStencilReference", .field = "cmdSetStencilReference", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdBindIndexBuffer", .field = "cmdBindIndexBuffer", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdBindVertexBuffers", .field = "cmdBindVertexBuffers", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdDraw", .field = "cmdDraw", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdDrawIndexed", .field = "cmdDrawIndexed", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdDrawIndirect", .field = "cmdDrawIndirect", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdDrawIndexedIndirect", .field = "cmdDrawIndexedIndirect", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdBlitImage", .field = "cmdBlitImage", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdClearDepthStencilImage", .field = "cmdClearDepthStencilImage", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdClearAttachments", .field = "cmdClearAttachments", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdResolveImage", .field = "cmdResolveImage", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdBeginRenderPass", .field = "cmdBeginRenderPass", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdNextSubpass", .field = "cmdNextSubpass", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkCmdEndRenderPass", .field = "cmdEndRenderPass", .source = .{ .core = .@"1_0" } },
    .{ .c_name = "vkBindBufferMemory2", .field = "bindBufferMemory2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkBindImageMemory2", .field = "bindImageMemory2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetDeviceGroupPeerMemoryFeatures", .field = "getDeviceGroupPeerMemoryFeatures", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkCmdSetDeviceMask", .field = "cmdSetDeviceMask", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetImageMemoryRequirements2", .field = "getImageMemoryRequirements2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetBufferMemoryRequirements2", .field = "getBufferMemoryRequirements2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetImageSparseMemoryRequirements2", .field = "getImageSparseMemoryRequirements2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkTrimCommandPool", .field = "trimCommandPool", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetDeviceQueue2", .field = "getDeviceQueue2", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkCmdDispatchBase", .field = "cmdDispatchBase", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkCreateDescriptorUpdateTemplate", .field = "createDescriptorUpdateTemplate", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkDestroyDescriptorUpdateTemplate", .field = "destroyDescriptorUpdateTemplate", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkUpdateDescriptorSetWithTemplate", .field = "updateDescriptorSetWithTemplate", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkGetDescriptorSetLayoutSupport", .field = "getDescriptorSetLayoutSupport", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkCreateSamplerYcbcrConversion", .field = "createSamplerYcbcrConversion", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkDestroySamplerYcbcrConversion", .field = "destroySamplerYcbcrConversion", .source = .{ .core = .@"1_1" } },
    .{ .c_name = "vkResetQueryPool", .field = "resetQueryPool", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkGetSemaphoreCounterValue", .field = "getSemaphoreCounterValue", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkWaitSemaphores", .field = "waitSemaphores", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkSignalSemaphore", .field = "signalSemaphore", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkGetBufferDeviceAddress", .field = "getBufferDeviceAddress", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkGetBufferOpaqueCaptureAddress", .field = "getBufferOpaqueCaptureAddress", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkGetDeviceMemoryOpaqueCaptureAddress", .field = "getDeviceMemoryOpaqueCaptureAddress", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkCmdDrawIndirectCount", .field = "cmdDrawIndirectCount", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkCmdDrawIndexedIndirectCount", .field = "cmdDrawIndexedIndirectCount", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkCreateRenderPass2", .field = "createRenderPass2", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkCmdBeginRenderPass2", .field = "cmdBeginRenderPass2", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkCmdNextSubpass2", .field = "cmdNextSubpass2", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkCmdEndRenderPass2", .field = "cmdEndRenderPass2", .source = .{ .core = .@"1_2" } },
    .{ .c_name = "vkCreatePrivateDataSlot", .field = "createPrivateDataSlot", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkDestroyPrivateDataSlot", .field = "destroyPrivateDataSlot", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkSetPrivateData", .field = "setPrivateData", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkGetPrivateData", .field = "getPrivateData", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdPipelineBarrier2", .field = "cmdPipelineBarrier2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdWriteTimestamp2", .field = "cmdWriteTimestamp2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkQueueSubmit2", .field = "queueSubmit2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdCopyBuffer2", .field = "cmdCopyBuffer2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdCopyImage2", .field = "cmdCopyImage2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdCopyBufferToImage2", .field = "cmdCopyBufferToImage2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdCopyImageToBuffer2", .field = "cmdCopyImageToBuffer2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkGetDeviceBufferMemoryRequirements", .field = "getDeviceBufferMemoryRequirements", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkGetDeviceImageMemoryRequirements", .field = "getDeviceImageMemoryRequirements", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkGetDeviceImageSparseMemoryRequirements", .field = "getDeviceImageSparseMemoryRequirements", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetEvent2", .field = "cmdSetEvent2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdResetEvent2", .field = "cmdResetEvent2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdWaitEvents2", .field = "cmdWaitEvents2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdBlitImage2", .field = "cmdBlitImage2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdResolveImage2", .field = "cmdResolveImage2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdBeginRendering", .field = "cmdBeginRendering", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdEndRendering", .field = "cmdEndRendering", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetCullMode", .field = "cmdSetCullMode", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetFrontFace", .field = "cmdSetFrontFace", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetPrimitiveTopology", .field = "cmdSetPrimitiveTopology", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetViewportWithCount", .field = "cmdSetViewportWithCount", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetScissorWithCount", .field = "cmdSetScissorWithCount", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdBindVertexBuffers2", .field = "cmdBindVertexBuffers2", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetDepthTestEnable", .field = "cmdSetDepthTestEnable", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetDepthWriteEnable", .field = "cmdSetDepthWriteEnable", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetDepthCompareOp", .field = "cmdSetDepthCompareOp", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetDepthBoundsTestEnable", .field = "cmdSetDepthBoundsTestEnable", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetStencilTestEnable", .field = "cmdSetStencilTestEnable", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetStencilOp", .field = "cmdSetStencilOp", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetRasterizerDiscardEnable", .field = "cmdSetRasterizerDiscardEnable", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetDepthBiasEnable", .field = "cmdSetDepthBiasEnable", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkCmdSetPrimitiveRestartEnable", .field = "cmdSetPrimitiveRestartEnable", .source = .{ .core = .@"1_3" } },
    .{ .c_name = "vkMapMemory2", .field = "mapMemory2", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkUnmapMemory2", .field = "unmapMemory2", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkGetDeviceImageSubresourceLayout", .field = "getDeviceImageSubresourceLayout", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkGetImageSubresourceLayout2", .field = "getImageSubresourceLayout2", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCopyMemoryToImage", .field = "copyMemoryToImage", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCopyImageToMemory", .field = "copyImageToMemory", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCopyImageToImage", .field = "copyImageToImage", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkTransitionImageLayout", .field = "transitionImageLayout", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCmdPushDescriptorSet", .field = "cmdPushDescriptorSet", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCmdPushDescriptorSetWithTemplate", .field = "cmdPushDescriptorSetWithTemplate", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCmdBindDescriptorSets2", .field = "cmdBindDescriptorSets2", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCmdPushConstants2", .field = "cmdPushConstants2", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCmdPushDescriptorSet2", .field = "cmdPushDescriptorSet2", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCmdPushDescriptorSetWithTemplate2", .field = "cmdPushDescriptorSetWithTemplate2", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCmdSetLineStipple", .field = "cmdSetLineStipple", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCmdBindIndexBuffer2", .field = "cmdBindIndexBuffer2", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkGetRenderingAreaGranularity", .field = "getRenderingAreaGranularity", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCmdSetRenderingAttachmentLocations", .field = "cmdSetRenderingAttachmentLocations", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCmdSetRenderingInputAttachmentIndices", .field = "cmdSetRenderingInputAttachmentIndices", .source = .{ .core = .@"1_4" } },
    .{ .c_name = "vkCreateSwapchainKHR", .field = "createSwapchainKHR", .source = .{ .extension = .khr_swapchain } },
    .{ .c_name = "vkDestroySwapchainKHR", .field = "destroySwapchainKHR", .source = .{ .extension = .khr_swapchain } },
    .{ .c_name = "vkGetSwapchainImagesKHR", .field = "getSwapchainImagesKHR", .source = .{ .extension = .khr_swapchain } },
    .{ .c_name = "vkAcquireNextImageKHR", .field = "acquireNextImageKHR", .source = .{ .extension = .khr_swapchain } },
    .{ .c_name = "vkQueuePresentKHR", .field = "queuePresentKHR", .source = .{ .extension = .khr_swapchain } },
    .{ .c_name = "vkGetDeviceGroupPresentCapabilitiesKHR", .field = "getDeviceGroupPresentCapabilitiesKHR", .source = .{ .extension = .khr_swapchain } },
    .{ .c_name = "vkGetDeviceGroupSurfacePresentModesKHR", .field = "getDeviceGroupSurfacePresentModesKHR", .source = .{ .extension = .khr_swapchain } },
    .{ .c_name = "vkAcquireNextImage2KHR", .field = "acquireNextImage2KHR", .source = .{ .extension = .khr_swapchain } },
    .{ .c_name = "vkCreateSharedSwapchainsKHR", .field = "createSharedSwapchainsKHR", .source = .{ .extension = .khr_display_swapchain } },
    .{ .c_name = "vkDebugMarkerSetObjectTagEXT", .field = "debugMarkerSetObjectTagEXT", .source = .{ .extension = .ext_debug_marker } },
    .{ .c_name = "vkDebugMarkerSetObjectNameEXT", .field = "debugMarkerSetObjectNameEXT", .source = .{ .extension = .ext_debug_marker } },
    .{ .c_name = "vkCmdDebugMarkerBeginEXT", .field = "cmdDebugMarkerBeginEXT", .source = .{ .extension = .ext_debug_marker } },
    .{ .c_name = "vkCmdDebugMarkerEndEXT", .field = "cmdDebugMarkerEndEXT", .source = .{ .extension = .ext_debug_marker } },
    .{ .c_name = "vkCmdDebugMarkerInsertEXT", .field = "cmdDebugMarkerInsertEXT", .source = .{ .extension = .ext_debug_marker } },
    .{ .c_name = "vkCreateVideoSessionKHR", .field = "createVideoSessionKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkDestroyVideoSessionKHR", .field = "destroyVideoSessionKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkGetVideoSessionMemoryRequirementsKHR", .field = "getVideoSessionMemoryRequirementsKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkBindVideoSessionMemoryKHR", .field = "bindVideoSessionMemoryKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkCreateVideoSessionParametersKHR", .field = "createVideoSessionParametersKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkUpdateVideoSessionParametersKHR", .field = "updateVideoSessionParametersKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkDestroyVideoSessionParametersKHR", .field = "destroyVideoSessionParametersKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkCmdBeginVideoCodingKHR", .field = "cmdBeginVideoCodingKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkCmdEndVideoCodingKHR", .field = "cmdEndVideoCodingKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkCmdControlVideoCodingKHR", .field = "cmdControlVideoCodingKHR", .source = .{ .extension = .khr_video_queue } },
    .{ .c_name = "vkCmdDecodeVideoKHR", .field = "cmdDecodeVideoKHR", .source = .{ .extension = .khr_video_decode_queue } },
    .{ .c_name = "vkCmdBindTransformFeedbackBuffersEXT", .field = "cmdBindTransformFeedbackBuffersEXT", .source = .{ .extension = .ext_transform_feedback } },
    .{ .c_name = "vkCmdBeginTransformFeedbackEXT", .field = "cmdBeginTransformFeedbackEXT", .source = .{ .extension = .ext_transform_feedback } },
    .{ .c_name = "vkCmdEndTransformFeedbackEXT", .field = "cmdEndTransformFeedbackEXT", .source = .{ .extension = .ext_transform_feedback } },
    .{ .c_name = "vkCmdBeginQueryIndexedEXT", .field = "cmdBeginQueryIndexedEXT", .source = .{ .extension = .ext_transform_feedback } },
    .{ .c_name = "vkCmdEndQueryIndexedEXT", .field = "cmdEndQueryIndexedEXT", .source = .{ .extension = .ext_transform_feedback } },
    .{ .c_name = "vkCmdDrawIndirectByteCountEXT", .field = "cmdDrawIndirectByteCountEXT", .source = .{ .extension = .ext_transform_feedback } },
    .{ .c_name = "vkCreateCuModuleNVX", .field = "createCuModuleNVX", .source = .{ .extension = .nvx_binary_import } },
    .{ .c_name = "vkCreateCuFunctionNVX", .field = "createCuFunctionNVX", .source = .{ .extension = .nvx_binary_import } },
    .{ .c_name = "vkDestroyCuModuleNVX", .field = "destroyCuModuleNVX", .source = .{ .extension = .nvx_binary_import } },
    .{ .c_name = "vkDestroyCuFunctionNVX", .field = "destroyCuFunctionNVX", .source = .{ .extension = .nvx_binary_import } },
    .{ .c_name = "vkCmdCuLaunchKernelNVX", .field = "cmdCuLaunchKernelNVX", .source = .{ .extension = .nvx_binary_import } },
    .{ .c_name = "vkGetImageViewHandleNVX", .field = "getImageViewHandleNVX", .source = .{ .extension = .nvx_image_view_handle } },
    .{ .c_name = "vkGetImageViewHandle64NVX", .field = "getImageViewHandle64NVX", .source = .{ .extension = .nvx_image_view_handle } },
    .{ .c_name = "vkGetImageViewAddressNVX", .field = "getImageViewAddressNVX", .source = .{ .extension = .nvx_image_view_handle } },
    .{ .c_name = "vkGetDeviceCombinedImageSamplerIndexNVX", .field = "getDeviceCombinedImageSamplerIndexNVX", .source = .{ .extension = .nvx_image_view_handle } },
    .{ .c_name = "vkCmdDrawIndirectCountAMD", .field = "cmdDrawIndirectCountAMD", .source = .{ .extension = .amd_draw_indirect_count } },
    .{ .c_name = "vkCmdDrawIndexedIndirectCountAMD", .field = "cmdDrawIndexedIndirectCountAMD", .source = .{ .extension = .amd_draw_indirect_count } },
    .{ .c_name = "vkGetShaderInfoAMD", .field = "getShaderInfoAMD", .source = .{ .extension = .amd_shader_info } },
    .{ .c_name = "vkCmdBeginRenderingKHR", .field = "cmdBeginRenderingKHR", .source = .{ .extension = .khr_dynamic_rendering } },
    .{ .c_name = "vkCmdEndRenderingKHR", .field = "cmdEndRenderingKHR", .source = .{ .extension = .khr_dynamic_rendering } },
    .{ .c_name = "vkGetMemoryWin32HandleNV", .field = "getMemoryWin32HandleNV", .source = .{ .extension = .nv_external_memory_win32 } },
    .{ .c_name = "vkGetDeviceGroupPeerMemoryFeaturesKHR", .field = "getDeviceGroupPeerMemoryFeaturesKHR", .source = .{ .extension = .khr_device_group } },
    .{ .c_name = "vkCmdSetDeviceMaskKHR", .field = "cmdSetDeviceMaskKHR", .source = .{ .extension = .khr_device_group } },
    .{ .c_name = "vkCmdDispatchBaseKHR", .field = "cmdDispatchBaseKHR", .source = .{ .extension = .khr_device_group } },
    .{ .c_name = "vkTrimCommandPoolKHR", .field = "trimCommandPoolKHR", .source = .{ .extension = .khr_maintenance1 } },
    .{ .c_name = "vkGetMemoryWin32HandleKHR", .field = "getMemoryWin32HandleKHR", .source = .{ .extension = .khr_external_memory_win32 } },
    .{ .c_name = "vkGetMemoryWin32HandlePropertiesKHR", .field = "getMemoryWin32HandlePropertiesKHR", .source = .{ .extension = .khr_external_memory_win32 } },
    .{ .c_name = "vkGetMemoryFdKHR", .field = "getMemoryFdKHR", .source = .{ .extension = .khr_external_memory_fd } },
    .{ .c_name = "vkGetMemoryFdPropertiesKHR", .field = "getMemoryFdPropertiesKHR", .source = .{ .extension = .khr_external_memory_fd } },
    .{ .c_name = "vkImportSemaphoreWin32HandleKHR", .field = "importSemaphoreWin32HandleKHR", .source = .{ .extension = .khr_external_semaphore_win32 } },
    .{ .c_name = "vkGetSemaphoreWin32HandleKHR", .field = "getSemaphoreWin32HandleKHR", .source = .{ .extension = .khr_external_semaphore_win32 } },
    .{ .c_name = "vkImportSemaphoreFdKHR", .field = "importSemaphoreFdKHR", .source = .{ .extension = .khr_external_semaphore_fd } },
    .{ .c_name = "vkGetSemaphoreFdKHR", .field = "getSemaphoreFdKHR", .source = .{ .extension = .khr_external_semaphore_fd } },
    .{ .c_name = "vkCmdPushDescriptorSetKHR", .field = "cmdPushDescriptorSetKHR", .source = .{ .extension = .khr_push_descriptor } },
    .{ .c_name = "vkCmdPushDescriptorSetWithTemplateKHR", .field = "cmdPushDescriptorSetWithTemplateKHR", .source = .{ .extension = .khr_push_descriptor } },
    .{ .c_name = "vkCmdBeginConditionalRenderingEXT", .field = "cmdBeginConditionalRenderingEXT", .source = .{ .extension = .ext_conditional_rendering } },
    .{ .c_name = "vkCmdEndConditionalRenderingEXT", .field = "cmdEndConditionalRenderingEXT", .source = .{ .extension = .ext_conditional_rendering } },
    .{ .c_name = "vkCreateDescriptorUpdateTemplateKHR", .field = "createDescriptorUpdateTemplateKHR", .source = .{ .extension = .khr_descriptor_update_template } },
    .{ .c_name = "vkDestroyDescriptorUpdateTemplateKHR", .field = "destroyDescriptorUpdateTemplateKHR", .source = .{ .extension = .khr_descriptor_update_template } },
    .{ .c_name = "vkUpdateDescriptorSetWithTemplateKHR", .field = "updateDescriptorSetWithTemplateKHR", .source = .{ .extension = .khr_descriptor_update_template } },
    .{ .c_name = "vkCmdSetViewportWScalingNV", .field = "cmdSetViewportWScalingNV", .source = .{ .extension = .nv_clip_space_w_scaling } },
    .{ .c_name = "vkDisplayPowerControlEXT", .field = "displayPowerControlEXT", .source = .{ .extension = .ext_display_control } },
    .{ .c_name = "vkRegisterDeviceEventEXT", .field = "registerDeviceEventEXT", .source = .{ .extension = .ext_display_control } },
    .{ .c_name = "vkRegisterDisplayEventEXT", .field = "registerDisplayEventEXT", .source = .{ .extension = .ext_display_control } },
    .{ .c_name = "vkGetSwapchainCounterEXT", .field = "getSwapchainCounterEXT", .source = .{ .extension = .ext_display_control } },
    .{ .c_name = "vkGetRefreshCycleDurationGOOGLE", .field = "getRefreshCycleDurationGOOGLE", .source = .{ .extension = .google_display_timing } },
    .{ .c_name = "vkGetPastPresentationTimingGOOGLE", .field = "getPastPresentationTimingGOOGLE", .source = .{ .extension = .google_display_timing } },
    .{ .c_name = "vkCmdSetDiscardRectangleEXT", .field = "cmdSetDiscardRectangleEXT", .source = .{ .extension = .ext_discard_rectangles } },
    .{ .c_name = "vkCmdSetDiscardRectangleEnableEXT", .field = "cmdSetDiscardRectangleEnableEXT", .source = .{ .extension = .ext_discard_rectangles } },
    .{ .c_name = "vkCmdSetDiscardRectangleModeEXT", .field = "cmdSetDiscardRectangleModeEXT", .source = .{ .extension = .ext_discard_rectangles } },
    .{ .c_name = "vkSetHdrMetadataEXT", .field = "setHdrMetadataEXT", .source = .{ .extension = .ext_hdr_metadata } },
    .{ .c_name = "vkCreateRenderPass2KHR", .field = "createRenderPass2KHR", .source = .{ .extension = .khr_create_renderpass2 } },
    .{ .c_name = "vkCmdBeginRenderPass2KHR", .field = "cmdBeginRenderPass2KHR", .source = .{ .extension = .khr_create_renderpass2 } },
    .{ .c_name = "vkCmdNextSubpass2KHR", .field = "cmdNextSubpass2KHR", .source = .{ .extension = .khr_create_renderpass2 } },
    .{ .c_name = "vkCmdEndRenderPass2KHR", .field = "cmdEndRenderPass2KHR", .source = .{ .extension = .khr_create_renderpass2 } },
    .{ .c_name = "vkGetSwapchainStatusKHR", .field = "getSwapchainStatusKHR", .source = .{ .extension = .khr_shared_presentable_image } },
    .{ .c_name = "vkImportFenceWin32HandleKHR", .field = "importFenceWin32HandleKHR", .source = .{ .extension = .khr_external_fence_win32 } },
    .{ .c_name = "vkGetFenceWin32HandleKHR", .field = "getFenceWin32HandleKHR", .source = .{ .extension = .khr_external_fence_win32 } },
    .{ .c_name = "vkImportFenceFdKHR", .field = "importFenceFdKHR", .source = .{ .extension = .khr_external_fence_fd } },
    .{ .c_name = "vkGetFenceFdKHR", .field = "getFenceFdKHR", .source = .{ .extension = .khr_external_fence_fd } },
    .{ .c_name = "vkAcquireProfilingLockKHR", .field = "acquireProfilingLockKHR", .source = .{ .extension = .khr_performance_query } },
    .{ .c_name = "vkReleaseProfilingLockKHR", .field = "releaseProfilingLockKHR", .source = .{ .extension = .khr_performance_query } },
    .{ .c_name = "vkSetDebugUtilsObjectNameEXT", .field = "setDebugUtilsObjectNameEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkSetDebugUtilsObjectTagEXT", .field = "setDebugUtilsObjectTagEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkQueueBeginDebugUtilsLabelEXT", .field = "queueBeginDebugUtilsLabelEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkQueueEndDebugUtilsLabelEXT", .field = "queueEndDebugUtilsLabelEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkQueueInsertDebugUtilsLabelEXT", .field = "queueInsertDebugUtilsLabelEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkCmdBeginDebugUtilsLabelEXT", .field = "cmdBeginDebugUtilsLabelEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkCmdEndDebugUtilsLabelEXT", .field = "cmdEndDebugUtilsLabelEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkCmdInsertDebugUtilsLabelEXT", .field = "cmdInsertDebugUtilsLabelEXT", .source = .{ .extension = .ext_debug_utils } },
    .{ .c_name = "vkGetAndroidHardwareBufferPropertiesANDROID", .field = "getAndroidHardwareBufferPropertiesANDROID", .source = .{ .extension = .android_external_memory_android_hardware_buffer } },
    .{ .c_name = "vkGetMemoryAndroidHardwareBufferANDROID", .field = "getMemoryAndroidHardwareBufferANDROID", .source = .{ .extension = .android_external_memory_android_hardware_buffer } },
    .{ .c_name = "vkCreateGpaSessionAMD", .field = "createGpaSessionAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkDestroyGpaSessionAMD", .field = "destroyGpaSessionAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkSetGpaDeviceClockModeAMD", .field = "setGpaDeviceClockModeAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkGetGpaDeviceClockInfoAMD", .field = "getGpaDeviceClockInfoAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkCmdBeginGpaSessionAMD", .field = "cmdBeginGpaSessionAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkCmdEndGpaSessionAMD", .field = "cmdEndGpaSessionAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkCmdBeginGpaSampleAMD", .field = "cmdBeginGpaSampleAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkCmdEndGpaSampleAMD", .field = "cmdEndGpaSampleAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkGetGpaSessionStatusAMD", .field = "getGpaSessionStatusAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkGetGpaSessionResultsAMD", .field = "getGpaSessionResultsAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkResetGpaSessionAMD", .field = "resetGpaSessionAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkCmdCopyGpaSessionResultsAMD", .field = "cmdCopyGpaSessionResultsAMD", .source = .{ .extension = .amd_gpa_interface } },
    .{ .c_name = "vkCreateExecutionGraphPipelinesAMDX", .field = "createExecutionGraphPipelinesAMDX", .source = .{ .extension = .amdx_shader_enqueue } },
    .{ .c_name = "vkGetExecutionGraphPipelineScratchSizeAMDX", .field = "getExecutionGraphPipelineScratchSizeAMDX", .source = .{ .extension = .amdx_shader_enqueue } },
    .{ .c_name = "vkGetExecutionGraphPipelineNodeIndexAMDX", .field = "getExecutionGraphPipelineNodeIndexAMDX", .source = .{ .extension = .amdx_shader_enqueue } },
    .{ .c_name = "vkCmdInitializeGraphScratchMemoryAMDX", .field = "cmdInitializeGraphScratchMemoryAMDX", .source = .{ .extension = .amdx_shader_enqueue } },
    .{ .c_name = "vkCmdDispatchGraphAMDX", .field = "cmdDispatchGraphAMDX", .source = .{ .extension = .amdx_shader_enqueue } },
    .{ .c_name = "vkCmdDispatchGraphIndirectAMDX", .field = "cmdDispatchGraphIndirectAMDX", .source = .{ .extension = .amdx_shader_enqueue } },
    .{ .c_name = "vkCmdDispatchGraphIndirectCountAMDX", .field = "cmdDispatchGraphIndirectCountAMDX", .source = .{ .extension = .amdx_shader_enqueue } },
    .{ .c_name = "vkWriteSamplerDescriptorsEXT", .field = "writeSamplerDescriptorsEXT", .source = .{ .extension = .ext_descriptor_heap } },
    .{ .c_name = "vkWriteResourceDescriptorsEXT", .field = "writeResourceDescriptorsEXT", .source = .{ .extension = .ext_descriptor_heap } },
    .{ .c_name = "vkCmdBindSamplerHeapEXT", .field = "cmdBindSamplerHeapEXT", .source = .{ .extension = .ext_descriptor_heap } },
    .{ .c_name = "vkCmdBindResourceHeapEXT", .field = "cmdBindResourceHeapEXT", .source = .{ .extension = .ext_descriptor_heap } },
    .{ .c_name = "vkCmdPushDataEXT", .field = "cmdPushDataEXT", .source = .{ .extension = .ext_descriptor_heap } },
    .{ .c_name = "vkGetImageOpaqueCaptureDataEXT", .field = "getImageOpaqueCaptureDataEXT", .source = .{ .extension = .ext_descriptor_heap } },
    .{ .c_name = "vkRegisterCustomBorderColorEXT", .field = "registerCustomBorderColorEXT", .source = .{ .extension = .ext_descriptor_heap } },
    .{ .c_name = "vkUnregisterCustomBorderColorEXT", .field = "unregisterCustomBorderColorEXT", .source = .{ .extension = .ext_descriptor_heap } },
    .{ .c_name = "vkGetTensorOpaqueCaptureDataARM", .field = "getTensorOpaqueCaptureDataARM", .source = .{ .extension = .ext_descriptor_heap } },
    .{ .c_name = "vkCmdSetSampleLocationsEXT", .field = "cmdSetSampleLocationsEXT", .source = .{ .extension = .ext_sample_locations } },
    .{ .c_name = "vkGetImageMemoryRequirements2KHR", .field = "getImageMemoryRequirements2KHR", .source = .{ .extension = .khr_get_memory_requirements2 } },
    .{ .c_name = "vkGetBufferMemoryRequirements2KHR", .field = "getBufferMemoryRequirements2KHR", .source = .{ .extension = .khr_get_memory_requirements2 } },
    .{ .c_name = "vkGetImageSparseMemoryRequirements2KHR", .field = "getImageSparseMemoryRequirements2KHR", .source = .{ .extension = .khr_get_memory_requirements2 } },
    .{ .c_name = "vkCreateAccelerationStructureKHR", .field = "createAccelerationStructureKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkDestroyAccelerationStructureKHR", .field = "destroyAccelerationStructureKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkCmdBuildAccelerationStructuresKHR", .field = "cmdBuildAccelerationStructuresKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkCmdBuildAccelerationStructuresIndirectKHR", .field = "cmdBuildAccelerationStructuresIndirectKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkBuildAccelerationStructuresKHR", .field = "buildAccelerationStructuresKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkCopyAccelerationStructureKHR", .field = "copyAccelerationStructureKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkCopyAccelerationStructureToMemoryKHR", .field = "copyAccelerationStructureToMemoryKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkCopyMemoryToAccelerationStructureKHR", .field = "copyMemoryToAccelerationStructureKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkWriteAccelerationStructuresPropertiesKHR", .field = "writeAccelerationStructuresPropertiesKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkCmdCopyAccelerationStructureKHR", .field = "cmdCopyAccelerationStructureKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkCmdCopyAccelerationStructureToMemoryKHR", .field = "cmdCopyAccelerationStructureToMemoryKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkCmdCopyMemoryToAccelerationStructureKHR", .field = "cmdCopyMemoryToAccelerationStructureKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkGetAccelerationStructureDeviceAddressKHR", .field = "getAccelerationStructureDeviceAddressKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkCmdWriteAccelerationStructuresPropertiesKHR", .field = "cmdWriteAccelerationStructuresPropertiesKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkGetDeviceAccelerationStructureCompatibilityKHR", .field = "getDeviceAccelerationStructureCompatibilityKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkGetAccelerationStructureBuildSizesKHR", .field = "getAccelerationStructureBuildSizesKHR", .source = .{ .extension = .khr_acceleration_structure } },
    .{ .c_name = "vkCmdTraceRaysKHR", .field = "cmdTraceRaysKHR", .source = .{ .extension = .khr_ray_tracing_pipeline } },
    .{ .c_name = "vkCreateRayTracingPipelinesKHR", .field = "createRayTracingPipelinesKHR", .source = .{ .extension = .khr_ray_tracing_pipeline } },
    .{ .c_name = "vkGetRayTracingShaderGroupHandlesKHR", .field = "getRayTracingShaderGroupHandlesKHR", .source = .{ .extension = .khr_ray_tracing_pipeline } },
    .{ .c_name = "vkGetRayTracingCaptureReplayShaderGroupHandlesKHR", .field = "getRayTracingCaptureReplayShaderGroupHandlesKHR", .source = .{ .extension = .khr_ray_tracing_pipeline } },
    .{ .c_name = "vkCmdTraceRaysIndirectKHR", .field = "cmdTraceRaysIndirectKHR", .source = .{ .extension = .khr_ray_tracing_pipeline } },
    .{ .c_name = "vkGetRayTracingShaderGroupStackSizeKHR", .field = "getRayTracingShaderGroupStackSizeKHR", .source = .{ .extension = .khr_ray_tracing_pipeline } },
    .{ .c_name = "vkCmdSetRayTracingPipelineStackSizeKHR", .field = "cmdSetRayTracingPipelineStackSizeKHR", .source = .{ .extension = .khr_ray_tracing_pipeline } },
    .{ .c_name = "vkCreateSamplerYcbcrConversionKHR", .field = "createSamplerYcbcrConversionKHR", .source = .{ .extension = .khr_sampler_ycbcr_conversion } },
    .{ .c_name = "vkDestroySamplerYcbcrConversionKHR", .field = "destroySamplerYcbcrConversionKHR", .source = .{ .extension = .khr_sampler_ycbcr_conversion } },
    .{ .c_name = "vkBindBufferMemory2KHR", .field = "bindBufferMemory2KHR", .source = .{ .extension = .khr_bind_memory2 } },
    .{ .c_name = "vkBindImageMemory2KHR", .field = "bindImageMemory2KHR", .source = .{ .extension = .khr_bind_memory2 } },
    .{ .c_name = "vkGetImageDrmFormatModifierPropertiesEXT", .field = "getImageDrmFormatModifierPropertiesEXT", .source = .{ .extension = .ext_image_drm_format_modifier } },
    .{ .c_name = "vkCreateValidationCacheEXT", .field = "createValidationCacheEXT", .source = .{ .extension = .ext_validation_cache } },
    .{ .c_name = "vkDestroyValidationCacheEXT", .field = "destroyValidationCacheEXT", .source = .{ .extension = .ext_validation_cache } },
    .{ .c_name = "vkMergeValidationCachesEXT", .field = "mergeValidationCachesEXT", .source = .{ .extension = .ext_validation_cache } },
    .{ .c_name = "vkGetValidationCacheDataEXT", .field = "getValidationCacheDataEXT", .source = .{ .extension = .ext_validation_cache } },
    .{ .c_name = "vkCmdBindShadingRateImageNV", .field = "cmdBindShadingRateImageNV", .source = .{ .extension = .nv_shading_rate_image } },
    .{ .c_name = "vkCmdSetViewportShadingRatePaletteNV", .field = "cmdSetViewportShadingRatePaletteNV", .source = .{ .extension = .nv_shading_rate_image } },
    .{ .c_name = "vkCmdSetCoarseSampleOrderNV", .field = "cmdSetCoarseSampleOrderNV", .source = .{ .extension = .nv_shading_rate_image } },
    .{ .c_name = "vkCreateAccelerationStructureNV", .field = "createAccelerationStructureNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkDestroyAccelerationStructureNV", .field = "destroyAccelerationStructureNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkGetAccelerationStructureMemoryRequirementsNV", .field = "getAccelerationStructureMemoryRequirementsNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkBindAccelerationStructureMemoryNV", .field = "bindAccelerationStructureMemoryNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkCmdBuildAccelerationStructureNV", .field = "cmdBuildAccelerationStructureNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkCmdCopyAccelerationStructureNV", .field = "cmdCopyAccelerationStructureNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkCmdTraceRaysNV", .field = "cmdTraceRaysNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkCreateRayTracingPipelinesNV", .field = "createRayTracingPipelinesNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkGetRayTracingShaderGroupHandlesNV", .field = "getRayTracingShaderGroupHandlesNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkGetAccelerationStructureHandleNV", .field = "getAccelerationStructureHandleNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkCmdWriteAccelerationStructuresPropertiesNV", .field = "cmdWriteAccelerationStructuresPropertiesNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkCompileDeferredNV", .field = "compileDeferredNV", .source = .{ .extension = .nv_ray_tracing } },
    .{ .c_name = "vkGetDescriptorSetLayoutSupportKHR", .field = "getDescriptorSetLayoutSupportKHR", .source = .{ .extension = .khr_maintenance3 } },
    .{ .c_name = "vkCmdDrawIndirectCountKHR", .field = "cmdDrawIndirectCountKHR", .source = .{ .extension = .khr_draw_indirect_count } },
    .{ .c_name = "vkCmdDrawIndexedIndirectCountKHR", .field = "cmdDrawIndexedIndirectCountKHR", .source = .{ .extension = .khr_draw_indirect_count } },
    .{ .c_name = "vkGetMemoryHostPointerPropertiesEXT", .field = "getMemoryHostPointerPropertiesEXT", .source = .{ .extension = .ext_external_memory_host } },
    .{ .c_name = "vkCmdWriteBufferMarkerAMD", .field = "cmdWriteBufferMarkerAMD", .source = .{ .extension = .amd_buffer_marker } },
    .{ .c_name = "vkCmdWriteBufferMarker2AMD", .field = "cmdWriteBufferMarker2AMD", .source = .{ .extension = .amd_buffer_marker } },
    .{ .c_name = "vkGetCalibratedTimestampsEXT", .field = "getCalibratedTimestampsEXT", .source = .{ .extension = .ext_calibrated_timestamps } },
    .{ .c_name = "vkCmdDrawMeshTasksNV", .field = "cmdDrawMeshTasksNV", .source = .{ .extension = .nv_mesh_shader } },
    .{ .c_name = "vkCmdDrawMeshTasksIndirectNV", .field = "cmdDrawMeshTasksIndirectNV", .source = .{ .extension = .nv_mesh_shader } },
    .{ .c_name = "vkCmdDrawMeshTasksIndirectCountNV", .field = "cmdDrawMeshTasksIndirectCountNV", .source = .{ .extension = .nv_mesh_shader } },
    .{ .c_name = "vkCmdSetExclusiveScissorEnableNV", .field = "cmdSetExclusiveScissorEnableNV", .source = .{ .extension = .nv_scissor_exclusive } },
    .{ .c_name = "vkCmdSetExclusiveScissorNV", .field = "cmdSetExclusiveScissorNV", .source = .{ .extension = .nv_scissor_exclusive } },
    .{ .c_name = "vkCmdSetCheckpointNV", .field = "cmdSetCheckpointNV", .source = .{ .extension = .nv_device_diagnostic_checkpoints } },
    .{ .c_name = "vkGetQueueCheckpointDataNV", .field = "getQueueCheckpointDataNV", .source = .{ .extension = .nv_device_diagnostic_checkpoints } },
    .{ .c_name = "vkGetQueueCheckpointData2NV", .field = "getQueueCheckpointData2NV", .source = .{ .extension = .nv_device_diagnostic_checkpoints } },
    .{ .c_name = "vkGetSemaphoreCounterValueKHR", .field = "getSemaphoreCounterValueKHR", .source = .{ .extension = .khr_timeline_semaphore } },
    .{ .c_name = "vkWaitSemaphoresKHR", .field = "waitSemaphoresKHR", .source = .{ .extension = .khr_timeline_semaphore } },
    .{ .c_name = "vkSignalSemaphoreKHR", .field = "signalSemaphoreKHR", .source = .{ .extension = .khr_timeline_semaphore } },
    .{ .c_name = "vkSetSwapchainPresentTimingQueueSizeEXT", .field = "setSwapchainPresentTimingQueueSizeEXT", .source = .{ .extension = .ext_present_timing } },
    .{ .c_name = "vkGetSwapchainTimingPropertiesEXT", .field = "getSwapchainTimingPropertiesEXT", .source = .{ .extension = .ext_present_timing } },
    .{ .c_name = "vkGetSwapchainTimeDomainPropertiesEXT", .field = "getSwapchainTimeDomainPropertiesEXT", .source = .{ .extension = .ext_present_timing } },
    .{ .c_name = "vkGetPastPresentationTimingEXT", .field = "getPastPresentationTimingEXT", .source = .{ .extension = .ext_present_timing } },
    .{ .c_name = "vkInitializePerformanceApiINTEL", .field = "initializePerformanceApiINTEL", .source = .{ .extension = .intel_performance_query } },
    .{ .c_name = "vkUninitializePerformanceApiINTEL", .field = "uninitializePerformanceApiINTEL", .source = .{ .extension = .intel_performance_query } },
    .{ .c_name = "vkCmdSetPerformanceMarkerINTEL", .field = "cmdSetPerformanceMarkerINTEL", .source = .{ .extension = .intel_performance_query } },
    .{ .c_name = "vkCmdSetPerformanceStreamMarkerINTEL", .field = "cmdSetPerformanceStreamMarkerINTEL", .source = .{ .extension = .intel_performance_query } },
    .{ .c_name = "vkCmdSetPerformanceOverrideINTEL", .field = "cmdSetPerformanceOverrideINTEL", .source = .{ .extension = .intel_performance_query } },
    .{ .c_name = "vkAcquirePerformanceConfigurationINTEL", .field = "acquirePerformanceConfigurationINTEL", .source = .{ .extension = .intel_performance_query } },
    .{ .c_name = "vkReleasePerformanceConfigurationINTEL", .field = "releasePerformanceConfigurationINTEL", .source = .{ .extension = .intel_performance_query } },
    .{ .c_name = "vkQueueSetPerformanceConfigurationINTEL", .field = "queueSetPerformanceConfigurationINTEL", .source = .{ .extension = .intel_performance_query } },
    .{ .c_name = "vkGetPerformanceParameterINTEL", .field = "getPerformanceParameterINTEL", .source = .{ .extension = .intel_performance_query } },
    .{ .c_name = "vkSetLocalDimmingAMD", .field = "setLocalDimmingAMD", .source = .{ .extension = .amd_display_native_hdr } },
    .{ .c_name = "vkCmdSetFragmentShadingRateKHR", .field = "cmdSetFragmentShadingRateKHR", .source = .{ .extension = .khr_fragment_shading_rate } },
    .{ .c_name = "vkCmdSetRenderingAttachmentLocationsKHR", .field = "cmdSetRenderingAttachmentLocationsKHR", .source = .{ .extension = .khr_dynamic_rendering_local_read } },
    .{ .c_name = "vkCmdSetRenderingInputAttachmentIndicesKHR", .field = "cmdSetRenderingInputAttachmentIndicesKHR", .source = .{ .extension = .khr_dynamic_rendering_local_read } },
    .{ .c_name = "vkGetBufferDeviceAddressEXT", .field = "getBufferDeviceAddressEXT", .source = .{ .extension = .ext_buffer_device_address } },
    .{ .c_name = "vkWaitForPresentKHR", .field = "waitForPresentKHR", .source = .{ .extension = .khr_present_wait } },
    .{ .c_name = "vkAcquireFullScreenExclusiveModeEXT", .field = "acquireFullScreenExclusiveModeEXT", .source = .{ .extension = .ext_full_screen_exclusive } },
    .{ .c_name = "vkReleaseFullScreenExclusiveModeEXT", .field = "releaseFullScreenExclusiveModeEXT", .source = .{ .extension = .ext_full_screen_exclusive } },
    .{ .c_name = "vkGetDeviceGroupSurfacePresentModes2EXT", .field = "getDeviceGroupSurfacePresentModes2EXT", .source = .{ .extension = .ext_full_screen_exclusive } },
    .{ .c_name = "vkGetBufferDeviceAddressKHR", .field = "getBufferDeviceAddressKHR", .source = .{ .extension = .khr_buffer_device_address } },
    .{ .c_name = "vkGetBufferOpaqueCaptureAddressKHR", .field = "getBufferOpaqueCaptureAddressKHR", .source = .{ .extension = .khr_buffer_device_address } },
    .{ .c_name = "vkGetDeviceMemoryOpaqueCaptureAddressKHR", .field = "getDeviceMemoryOpaqueCaptureAddressKHR", .source = .{ .extension = .khr_buffer_device_address } },
    .{ .c_name = "vkCmdSetLineStippleEXT", .field = "cmdSetLineStippleEXT", .source = .{ .extension = .ext_line_rasterization } },
    .{ .c_name = "vkResetQueryPoolEXT", .field = "resetQueryPoolEXT", .source = .{ .extension = .ext_host_query_reset } },
    .{ .c_name = "vkCmdSetCullModeEXT", .field = "cmdSetCullModeEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdSetFrontFaceEXT", .field = "cmdSetFrontFaceEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdSetPrimitiveTopologyEXT", .field = "cmdSetPrimitiveTopologyEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdSetViewportWithCountEXT", .field = "cmdSetViewportWithCountEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdSetScissorWithCountEXT", .field = "cmdSetScissorWithCountEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdBindVertexBuffers2EXT", .field = "cmdBindVertexBuffers2EXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdSetDepthTestEnableEXT", .field = "cmdSetDepthTestEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdSetDepthWriteEnableEXT", .field = "cmdSetDepthWriteEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdSetDepthCompareOpEXT", .field = "cmdSetDepthCompareOpEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdSetDepthBoundsTestEnableEXT", .field = "cmdSetDepthBoundsTestEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdSetStencilTestEnableEXT", .field = "cmdSetStencilTestEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCmdSetStencilOpEXT", .field = "cmdSetStencilOpEXT", .source = .{ .extension = .ext_extended_dynamic_state } },
    .{ .c_name = "vkCreateDeferredOperationKHR", .field = "createDeferredOperationKHR", .source = .{ .extension = .khr_deferred_host_operations } },
    .{ .c_name = "vkDestroyDeferredOperationKHR", .field = "destroyDeferredOperationKHR", .source = .{ .extension = .khr_deferred_host_operations } },
    .{ .c_name = "vkGetDeferredOperationMaxConcurrencyKHR", .field = "getDeferredOperationMaxConcurrencyKHR", .source = .{ .extension = .khr_deferred_host_operations } },
    .{ .c_name = "vkGetDeferredOperationResultKHR", .field = "getDeferredOperationResultKHR", .source = .{ .extension = .khr_deferred_host_operations } },
    .{ .c_name = "vkDeferredOperationJoinKHR", .field = "deferredOperationJoinKHR", .source = .{ .extension = .khr_deferred_host_operations } },
    .{ .c_name = "vkGetPipelineExecutablePropertiesKHR", .field = "getPipelineExecutablePropertiesKHR", .source = .{ .extension = .khr_pipeline_executable_properties } },
    .{ .c_name = "vkGetPipelineExecutableStatisticsKHR", .field = "getPipelineExecutableStatisticsKHR", .source = .{ .extension = .khr_pipeline_executable_properties } },
    .{ .c_name = "vkGetPipelineExecutableInternalRepresentationsKHR", .field = "getPipelineExecutableInternalRepresentationsKHR", .source = .{ .extension = .khr_pipeline_executable_properties } },
    .{ .c_name = "vkCopyMemoryToImageEXT", .field = "copyMemoryToImageEXT", .source = .{ .extension = .ext_host_image_copy } },
    .{ .c_name = "vkCopyImageToMemoryEXT", .field = "copyImageToMemoryEXT", .source = .{ .extension = .ext_host_image_copy } },
    .{ .c_name = "vkCopyImageToImageEXT", .field = "copyImageToImageEXT", .source = .{ .extension = .ext_host_image_copy } },
    .{ .c_name = "vkTransitionImageLayoutEXT", .field = "transitionImageLayoutEXT", .source = .{ .extension = .ext_host_image_copy } },
    .{ .c_name = "vkGetImageSubresourceLayout2EXT", .field = "getImageSubresourceLayout2EXT", .source = .{ .extension = .ext_host_image_copy } },
    .{ .c_name = "vkMapMemory2KHR", .field = "mapMemory2KHR", .source = .{ .extension = .khr_map_memory2 } },
    .{ .c_name = "vkUnmapMemory2KHR", .field = "unmapMemory2KHR", .source = .{ .extension = .khr_map_memory2 } },
    .{ .c_name = "vkReleaseSwapchainImagesEXT", .field = "releaseSwapchainImagesEXT", .source = .{ .extension = .ext_swapchain_maintenance1 } },
    .{ .c_name = "vkGetGeneratedCommandsMemoryRequirementsNV", .field = "getGeneratedCommandsMemoryRequirementsNV", .source = .{ .extension = .nv_device_generated_commands } },
    .{ .c_name = "vkCmdPreprocessGeneratedCommandsNV", .field = "cmdPreprocessGeneratedCommandsNV", .source = .{ .extension = .nv_device_generated_commands } },
    .{ .c_name = "vkCmdExecuteGeneratedCommandsNV", .field = "cmdExecuteGeneratedCommandsNV", .source = .{ .extension = .nv_device_generated_commands } },
    .{ .c_name = "vkCmdBindPipelineShaderGroupNV", .field = "cmdBindPipelineShaderGroupNV", .source = .{ .extension = .nv_device_generated_commands } },
    .{ .c_name = "vkCreateIndirectCommandsLayoutNV", .field = "createIndirectCommandsLayoutNV", .source = .{ .extension = .nv_device_generated_commands } },
    .{ .c_name = "vkDestroyIndirectCommandsLayoutNV", .field = "destroyIndirectCommandsLayoutNV", .source = .{ .extension = .nv_device_generated_commands } },
    .{ .c_name = "vkCmdSetDepthBias2EXT", .field = "cmdSetDepthBias2EXT", .source = .{ .extension = .ext_depth_bias_control } },
    .{ .c_name = "vkCreatePrivateDataSlotEXT", .field = "createPrivateDataSlotEXT", .source = .{ .extension = .ext_private_data } },
    .{ .c_name = "vkDestroyPrivateDataSlotEXT", .field = "destroyPrivateDataSlotEXT", .source = .{ .extension = .ext_private_data } },
    .{ .c_name = "vkSetPrivateDataEXT", .field = "setPrivateDataEXT", .source = .{ .extension = .ext_private_data } },
    .{ .c_name = "vkGetPrivateDataEXT", .field = "getPrivateDataEXT", .source = .{ .extension = .ext_private_data } },
    .{ .c_name = "vkGetEncodedVideoSessionParametersKHR", .field = "getEncodedVideoSessionParametersKHR", .source = .{ .extension = .khr_video_encode_queue } },
    .{ .c_name = "vkCmdEncodeVideoKHR", .field = "cmdEncodeVideoKHR", .source = .{ .extension = .khr_video_encode_queue } },
    .{ .c_name = "vkQueueSetPerfHintQCOM", .field = "queueSetPerfHintQCOM", .source = .{ .extension = .qcom_queue_perf_hint } },
    .{ .c_name = "vkCreateCudaModuleNV", .field = "createCudaModuleNV", .source = .{ .extension = .nv_cuda_kernel_launch } },
    .{ .c_name = "vkGetCudaModuleCacheNV", .field = "getCudaModuleCacheNV", .source = .{ .extension = .nv_cuda_kernel_launch } },
    .{ .c_name = "vkCreateCudaFunctionNV", .field = "createCudaFunctionNV", .source = .{ .extension = .nv_cuda_kernel_launch } },
    .{ .c_name = "vkDestroyCudaModuleNV", .field = "destroyCudaModuleNV", .source = .{ .extension = .nv_cuda_kernel_launch } },
    .{ .c_name = "vkDestroyCudaFunctionNV", .field = "destroyCudaFunctionNV", .source = .{ .extension = .nv_cuda_kernel_launch } },
    .{ .c_name = "vkCmdCudaLaunchKernelNV", .field = "cmdCudaLaunchKernelNV", .source = .{ .extension = .nv_cuda_kernel_launch } },
    .{ .c_name = "vkCmdDispatchTileQCOM", .field = "cmdDispatchTileQCOM", .source = .{ .extension = .qcom_tile_shading } },
    .{ .c_name = "vkCmdBeginPerTileExecutionQCOM", .field = "cmdBeginPerTileExecutionQCOM", .source = .{ .extension = .qcom_tile_shading } },
    .{ .c_name = "vkCmdEndPerTileExecutionQCOM", .field = "cmdEndPerTileExecutionQCOM", .source = .{ .extension = .qcom_tile_shading } },
    .{ .c_name = "vkSetLatencySleepModeLegacyNV", .field = "setLatencySleepModeLegacyNV", .source = .{ .extension = .nv_low_latency } },
    .{ .c_name = "vkLatencySleepLegacyNV", .field = "latencySleepLegacyNV", .source = .{ .extension = .nv_low_latency } },
    .{ .c_name = "vkSetLatencyMarkerLegacyNV", .field = "setLatencyMarkerLegacyNV", .source = .{ .extension = .nv_low_latency } },
    .{ .c_name = "vkGetLatencyTimingsLegacyNV", .field = "getLatencyTimingsLegacyNV", .source = .{ .extension = .nv_low_latency } },
    .{ .c_name = "vkQueueNotifyOutOfBandLegacyNV", .field = "queueNotifyOutOfBandLegacyNV", .source = .{ .extension = .nv_low_latency } },
    .{ .c_name = "vkGetSleepStatusLegacyNV", .field = "getSleepStatusLegacyNV", .source = .{ .extension = .nv_low_latency } },
    .{ .c_name = "vkShutdownLatencyDeviceLegacyNV", .field = "shutdownLatencyDeviceLegacyNV", .source = .{ .extension = .nv_low_latency } },
    .{ .c_name = "vkExportMetalObjectsEXT", .field = "exportMetalObjectsEXT", .source = .{ .extension = .ext_metal_objects } },
    .{ .c_name = "vkCmdSetEvent2KHR", .field = "cmdSetEvent2KHR", .source = .{ .extension = .khr_synchronization2 } },
    .{ .c_name = "vkCmdResetEvent2KHR", .field = "cmdResetEvent2KHR", .source = .{ .extension = .khr_synchronization2 } },
    .{ .c_name = "vkCmdWaitEvents2KHR", .field = "cmdWaitEvents2KHR", .source = .{ .extension = .khr_synchronization2 } },
    .{ .c_name = "vkCmdPipelineBarrier2KHR", .field = "cmdPipelineBarrier2KHR", .source = .{ .extension = .khr_synchronization2 } },
    .{ .c_name = "vkCmdWriteTimestamp2KHR", .field = "cmdWriteTimestamp2KHR", .source = .{ .extension = .khr_synchronization2 } },
    .{ .c_name = "vkQueueSubmit2KHR", .field = "queueSubmit2KHR", .source = .{ .extension = .khr_synchronization2 } },
    .{ .c_name = "vkGetDescriptorSetLayoutSizeEXT", .field = "getDescriptorSetLayoutSizeEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkGetDescriptorSetLayoutBindingOffsetEXT", .field = "getDescriptorSetLayoutBindingOffsetEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkGetDescriptorEXT", .field = "getDescriptorEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkCmdBindDescriptorBuffersEXT", .field = "cmdBindDescriptorBuffersEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkCmdSetDescriptorBufferOffsetsEXT", .field = "cmdSetDescriptorBufferOffsetsEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkCmdBindDescriptorBufferEmbeddedSamplersEXT", .field = "cmdBindDescriptorBufferEmbeddedSamplersEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkGetBufferOpaqueCaptureDescriptorDataEXT", .field = "getBufferOpaqueCaptureDescriptorDataEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkGetImageOpaqueCaptureDescriptorDataEXT", .field = "getImageOpaqueCaptureDescriptorDataEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkGetImageViewOpaqueCaptureDescriptorDataEXT", .field = "getImageViewOpaqueCaptureDescriptorDataEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkGetSamplerOpaqueCaptureDescriptorDataEXT", .field = "getSamplerOpaqueCaptureDescriptorDataEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkGetAccelerationStructureOpaqueCaptureDescriptorDataEXT", .field = "getAccelerationStructureOpaqueCaptureDescriptorDataEXT", .source = .{ .extension = .ext_descriptor_buffer } },
    .{ .c_name = "vkCmdBindIndexBuffer3KHR", .field = "cmdBindIndexBuffer3KHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdBindVertexBuffers3KHR", .field = "cmdBindVertexBuffers3KHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdDrawIndirect2KHR", .field = "cmdDrawIndirect2KHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdDrawIndexedIndirect2KHR", .field = "cmdDrawIndexedIndirect2KHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdDispatchIndirect2KHR", .field = "cmdDispatchIndirect2KHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdCopyMemoryKHR", .field = "cmdCopyMemoryKHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdCopyMemoryToImageKHR", .field = "cmdCopyMemoryToImageKHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdCopyImageToMemoryKHR", .field = "cmdCopyImageToMemoryKHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdUpdateMemoryKHR", .field = "cmdUpdateMemoryKHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdFillMemoryKHR", .field = "cmdFillMemoryKHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdCopyQueryPoolResultsToMemoryKHR", .field = "cmdCopyQueryPoolResultsToMemoryKHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdDrawIndirectCount2KHR", .field = "cmdDrawIndirectCount2KHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdDrawIndexedIndirectCount2KHR", .field = "cmdDrawIndexedIndirectCount2KHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdBeginConditionalRendering2EXT", .field = "cmdBeginConditionalRendering2EXT", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdBindTransformFeedbackBuffers2EXT", .field = "cmdBindTransformFeedbackBuffers2EXT", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdBeginTransformFeedback2EXT", .field = "cmdBeginTransformFeedback2EXT", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdEndTransformFeedback2EXT", .field = "cmdEndTransformFeedback2EXT", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdDrawIndirectByteCount2EXT", .field = "cmdDrawIndirectByteCount2EXT", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdDrawMeshTasksIndirect2EXT", .field = "cmdDrawMeshTasksIndirect2EXT", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdDrawMeshTasksIndirectCount2EXT", .field = "cmdDrawMeshTasksIndirectCount2EXT", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdWriteMarkerToMemoryAMD", .field = "cmdWriteMarkerToMemoryAMD", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCreateAccelerationStructure2KHR", .field = "createAccelerationStructure2KHR", .source = .{ .extension = .khr_device_address_commands } },
    .{ .c_name = "vkCmdSetFragmentShadingRateEnumNV", .field = "cmdSetFragmentShadingRateEnumNV", .source = .{ .extension = .nv_fragment_shading_rate_enums } },
    .{ .c_name = "vkCmdDrawMeshTasksEXT", .field = "cmdDrawMeshTasksEXT", .source = .{ .extension = .ext_mesh_shader } },
    .{ .c_name = "vkCmdDrawMeshTasksIndirectEXT", .field = "cmdDrawMeshTasksIndirectEXT", .source = .{ .extension = .ext_mesh_shader } },
    .{ .c_name = "vkCmdDrawMeshTasksIndirectCountEXT", .field = "cmdDrawMeshTasksIndirectCountEXT", .source = .{ .extension = .ext_mesh_shader } },
    .{ .c_name = "vkCmdCopyBuffer2KHR", .field = "cmdCopyBuffer2KHR", .source = .{ .extension = .khr_copy_commands2 } },
    .{ .c_name = "vkCmdCopyImage2KHR", .field = "cmdCopyImage2KHR", .source = .{ .extension = .khr_copy_commands2 } },
    .{ .c_name = "vkCmdCopyBufferToImage2KHR", .field = "cmdCopyBufferToImage2KHR", .source = .{ .extension = .khr_copy_commands2 } },
    .{ .c_name = "vkCmdCopyImageToBuffer2KHR", .field = "cmdCopyImageToBuffer2KHR", .source = .{ .extension = .khr_copy_commands2 } },
    .{ .c_name = "vkCmdBlitImage2KHR", .field = "cmdBlitImage2KHR", .source = .{ .extension = .khr_copy_commands2 } },
    .{ .c_name = "vkCmdResolveImage2KHR", .field = "cmdResolveImage2KHR", .source = .{ .extension = .khr_copy_commands2 } },
    .{ .c_name = "vkGetDeviceFaultInfoEXT", .field = "getDeviceFaultInfoEXT", .source = .{ .extension = .ext_device_fault } },
    .{ .c_name = "vkCmdSetVertexInputEXT", .field = "cmdSetVertexInputEXT", .source = .{ .extension = .ext_vertex_input_dynamic_state } },
    .{ .c_name = "vkGetMemoryZirconHandleFUCHSIA", .field = "getMemoryZirconHandleFUCHSIA", .source = .{ .extension = .fuchsia_external_memory } },
    .{ .c_name = "vkGetMemoryZirconHandlePropertiesFUCHSIA", .field = "getMemoryZirconHandlePropertiesFUCHSIA", .source = .{ .extension = .fuchsia_external_memory } },
    .{ .c_name = "vkImportSemaphoreZirconHandleFUCHSIA", .field = "importSemaphoreZirconHandleFUCHSIA", .source = .{ .extension = .fuchsia_external_semaphore } },
    .{ .c_name = "vkGetSemaphoreZirconHandleFUCHSIA", .field = "getSemaphoreZirconHandleFUCHSIA", .source = .{ .extension = .fuchsia_external_semaphore } },
    .{ .c_name = "vkCreateBufferCollectionFUCHSIA", .field = "createBufferCollectionFUCHSIA", .source = .{ .extension = .fuchsia_buffer_collection } },
    .{ .c_name = "vkSetBufferCollectionImageConstraintsFUCHSIA", .field = "setBufferCollectionImageConstraintsFUCHSIA", .source = .{ .extension = .fuchsia_buffer_collection } },
    .{ .c_name = "vkSetBufferCollectionBufferConstraintsFUCHSIA", .field = "setBufferCollectionBufferConstraintsFUCHSIA", .source = .{ .extension = .fuchsia_buffer_collection } },
    .{ .c_name = "vkDestroyBufferCollectionFUCHSIA", .field = "destroyBufferCollectionFUCHSIA", .source = .{ .extension = .fuchsia_buffer_collection } },
    .{ .c_name = "vkGetBufferCollectionPropertiesFUCHSIA", .field = "getBufferCollectionPropertiesFUCHSIA", .source = .{ .extension = .fuchsia_buffer_collection } },
    .{ .c_name = "vkGetDeviceSubpassShadingMaxWorkgroupSizeHUAWEI", .field = "getDeviceSubpassShadingMaxWorkgroupSizeHUAWEI", .source = .{ .extension = .huawei_subpass_shading } },
    .{ .c_name = "vkCmdSubpassShadingHUAWEI", .field = "cmdSubpassShadingHUAWEI", .source = .{ .extension = .huawei_subpass_shading } },
    .{ .c_name = "vkCmdBindInvocationMaskHUAWEI", .field = "cmdBindInvocationMaskHUAWEI", .source = .{ .extension = .huawei_invocation_mask } },
    .{ .c_name = "vkGetMemoryRemoteAddressNV", .field = "getMemoryRemoteAddressNV", .source = .{ .extension = .nv_external_memory_rdma } },
    .{ .c_name = "vkGetPipelinePropertiesEXT", .field = "getPipelinePropertiesEXT", .source = .{ .extension = .ext_pipeline_properties } },
    .{ .c_name = "vkCmdSetPatchControlPointsEXT", .field = "cmdSetPatchControlPointsEXT", .source = .{ .extension = .ext_extended_dynamic_state2 } },
    .{ .c_name = "vkCmdSetRasterizerDiscardEnableEXT", .field = "cmdSetRasterizerDiscardEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state2 } },
    .{ .c_name = "vkCmdSetDepthBiasEnableEXT", .field = "cmdSetDepthBiasEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state2 } },
    .{ .c_name = "vkCmdSetLogicOpEXT", .field = "cmdSetLogicOpEXT", .source = .{ .extension = .ext_extended_dynamic_state2 } },
    .{ .c_name = "vkCmdSetPrimitiveRestartEnableEXT", .field = "cmdSetPrimitiveRestartEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state2 } },
    .{ .c_name = "vkCmdSetColorWriteEnableEXT", .field = "cmdSetColorWriteEnableEXT", .source = .{ .extension = .ext_color_write_enable } },
    .{ .c_name = "vkCmdTraceRaysIndirect2KHR", .field = "cmdTraceRaysIndirect2KHR", .source = .{ .extension = .khr_ray_tracing_maintenance1 } },
    .{ .c_name = "vkCmdDrawMultiEXT", .field = "cmdDrawMultiEXT", .source = .{ .extension = .ext_multi_draw } },
    .{ .c_name = "vkCmdDrawMultiIndexedEXT", .field = "cmdDrawMultiIndexedEXT", .source = .{ .extension = .ext_multi_draw } },
    .{ .c_name = "vkCreateMicromapEXT", .field = "createMicromapEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkDestroyMicromapEXT", .field = "destroyMicromapEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkCmdBuildMicromapsEXT", .field = "cmdBuildMicromapsEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkBuildMicromapsEXT", .field = "buildMicromapsEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkCopyMicromapEXT", .field = "copyMicromapEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkCopyMicromapToMemoryEXT", .field = "copyMicromapToMemoryEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkCopyMemoryToMicromapEXT", .field = "copyMemoryToMicromapEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkWriteMicromapsPropertiesEXT", .field = "writeMicromapsPropertiesEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkCmdCopyMicromapEXT", .field = "cmdCopyMicromapEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkCmdCopyMicromapToMemoryEXT", .field = "cmdCopyMicromapToMemoryEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkCmdCopyMemoryToMicromapEXT", .field = "cmdCopyMemoryToMicromapEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkCmdWriteMicromapsPropertiesEXT", .field = "cmdWriteMicromapsPropertiesEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkGetDeviceMicromapCompatibilityEXT", .field = "getDeviceMicromapCompatibilityEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkGetMicromapBuildSizesEXT", .field = "getMicromapBuildSizesEXT", .source = .{ .extension = .ext_opacity_micromap } },
    .{ .c_name = "vkCmdDrawClusterHUAWEI", .field = "cmdDrawClusterHUAWEI", .source = .{ .extension = .huawei_cluster_culling_shader } },
    .{ .c_name = "vkCmdDrawClusterIndirectHUAWEI", .field = "cmdDrawClusterIndirectHUAWEI", .source = .{ .extension = .huawei_cluster_culling_shader } },
    .{ .c_name = "vkSetDeviceMemoryPriorityEXT", .field = "setDeviceMemoryPriorityEXT", .source = .{ .extension = .ext_pageable_device_local_memory } },
    .{ .c_name = "vkGetDeviceBufferMemoryRequirementsKHR", .field = "getDeviceBufferMemoryRequirementsKHR", .source = .{ .extension = .khr_maintenance4 } },
    .{ .c_name = "vkGetDeviceImageMemoryRequirementsKHR", .field = "getDeviceImageMemoryRequirementsKHR", .source = .{ .extension = .khr_maintenance4 } },
    .{ .c_name = "vkGetDeviceImageSparseMemoryRequirementsKHR", .field = "getDeviceImageSparseMemoryRequirementsKHR", .source = .{ .extension = .khr_maintenance4 } },
    .{ .c_name = "vkCmdSetDispatchParametersARM", .field = "cmdSetDispatchParametersARM", .source = .{ .extension = .arm_scheduling_controls } },
    .{ .c_name = "vkGetDescriptorSetLayoutHostMappingInfoVALVE", .field = "getDescriptorSetLayoutHostMappingInfoVALVE", .source = .{ .extension = .valve_descriptor_set_host_mapping } },
    .{ .c_name = "vkGetDescriptorSetHostMappingVALVE", .field = "getDescriptorSetHostMappingVALVE", .source = .{ .extension = .valve_descriptor_set_host_mapping } },
    .{ .c_name = "vkCmdCopyMemoryIndirectNV", .field = "cmdCopyMemoryIndirectNV", .source = .{ .extension = .nv_copy_memory_indirect } },
    .{ .c_name = "vkCmdCopyMemoryToImageIndirectNV", .field = "cmdCopyMemoryToImageIndirectNV", .source = .{ .extension = .nv_copy_memory_indirect } },
    .{ .c_name = "vkCmdDecompressMemoryNV", .field = "cmdDecompressMemoryNV", .source = .{ .extension = .nv_memory_decompression } },
    .{ .c_name = "vkCmdDecompressMemoryIndirectCountNV", .field = "cmdDecompressMemoryIndirectCountNV", .source = .{ .extension = .nv_memory_decompression } },
    .{ .c_name = "vkGetPipelineIndirectMemoryRequirementsNV", .field = "getPipelineIndirectMemoryRequirementsNV", .source = .{ .extension = .nv_device_generated_commands_compute } },
    .{ .c_name = "vkCmdUpdatePipelineIndirectBufferNV", .field = "cmdUpdatePipelineIndirectBufferNV", .source = .{ .extension = .nv_device_generated_commands_compute } },
    .{ .c_name = "vkGetPipelineIndirectDeviceAddressNV", .field = "getPipelineIndirectDeviceAddressNV", .source = .{ .extension = .nv_device_generated_commands_compute } },
    .{ .c_name = "vkGetNativeBufferPropertiesOHOS", .field = "getNativeBufferPropertiesOHOS", .source = .{ .extension = .ohos_external_memory } },
    .{ .c_name = "vkGetMemoryNativeBufferOHOS", .field = "getMemoryNativeBufferOHOS", .source = .{ .extension = .ohos_external_memory } },
    .{ .c_name = "vkCmdSetDepthClampEnableEXT", .field = "cmdSetDepthClampEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetPolygonModeEXT", .field = "cmdSetPolygonModeEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetRasterizationSamplesEXT", .field = "cmdSetRasterizationSamplesEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetSampleMaskEXT", .field = "cmdSetSampleMaskEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetAlphaToCoverageEnableEXT", .field = "cmdSetAlphaToCoverageEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetAlphaToOneEnableEXT", .field = "cmdSetAlphaToOneEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetLogicOpEnableEXT", .field = "cmdSetLogicOpEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetColorBlendEnableEXT", .field = "cmdSetColorBlendEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetColorBlendEquationEXT", .field = "cmdSetColorBlendEquationEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetColorWriteMaskEXT", .field = "cmdSetColorWriteMaskEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetTessellationDomainOriginEXT", .field = "cmdSetTessellationDomainOriginEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetRasterizationStreamEXT", .field = "cmdSetRasterizationStreamEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetConservativeRasterizationModeEXT", .field = "cmdSetConservativeRasterizationModeEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetExtraPrimitiveOverestimationSizeEXT", .field = "cmdSetExtraPrimitiveOverestimationSizeEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetDepthClipEnableEXT", .field = "cmdSetDepthClipEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetSampleLocationsEnableEXT", .field = "cmdSetSampleLocationsEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetColorBlendAdvancedEXT", .field = "cmdSetColorBlendAdvancedEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetProvokingVertexModeEXT", .field = "cmdSetProvokingVertexModeEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetLineRasterizationModeEXT", .field = "cmdSetLineRasterizationModeEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetLineStippleEnableEXT", .field = "cmdSetLineStippleEnableEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetDepthClipNegativeOneToOneEXT", .field = "cmdSetDepthClipNegativeOneToOneEXT", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetViewportWScalingEnableNV", .field = "cmdSetViewportWScalingEnableNV", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetViewportSwizzleNV", .field = "cmdSetViewportSwizzleNV", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetCoverageToColorEnableNV", .field = "cmdSetCoverageToColorEnableNV", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetCoverageToColorLocationNV", .field = "cmdSetCoverageToColorLocationNV", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetCoverageModulationModeNV", .field = "cmdSetCoverageModulationModeNV", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetCoverageModulationTableEnableNV", .field = "cmdSetCoverageModulationTableEnableNV", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetCoverageModulationTableNV", .field = "cmdSetCoverageModulationTableNV", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetShadingRateImageEnableNV", .field = "cmdSetShadingRateImageEnableNV", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetRepresentativeFragmentTestEnableNV", .field = "cmdSetRepresentativeFragmentTestEnableNV", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCmdSetCoverageReductionModeNV", .field = "cmdSetCoverageReductionModeNV", .source = .{ .extension = .ext_extended_dynamic_state3 } },
    .{ .c_name = "vkCreateTensorARM", .field = "createTensorARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkDestroyTensorARM", .field = "destroyTensorARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkCreateTensorViewARM", .field = "createTensorViewARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkDestroyTensorViewARM", .field = "destroyTensorViewARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkGetTensorMemoryRequirementsARM", .field = "getTensorMemoryRequirementsARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkBindTensorMemoryARM", .field = "bindTensorMemoryARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkGetDeviceTensorMemoryRequirementsARM", .field = "getDeviceTensorMemoryRequirementsARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkCmdCopyTensorARM", .field = "cmdCopyTensorARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkGetTensorOpaqueCaptureDescriptorDataARM", .field = "getTensorOpaqueCaptureDescriptorDataARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkGetTensorViewOpaqueCaptureDescriptorDataARM", .field = "getTensorViewOpaqueCaptureDescriptorDataARM", .source = .{ .extension = .arm_tensors } },
    .{ .c_name = "vkGetShaderModuleIdentifierEXT", .field = "getShaderModuleIdentifierEXT", .source = .{ .extension = .ext_shader_module_identifier } },
    .{ .c_name = "vkGetShaderModuleCreateInfoIdentifierEXT", .field = "getShaderModuleCreateInfoIdentifierEXT", .source = .{ .extension = .ext_shader_module_identifier } },
    .{ .c_name = "vkCreateOpticalFlowSessionNV", .field = "createOpticalFlowSessionNV", .source = .{ .extension = .nv_optical_flow } },
    .{ .c_name = "vkDestroyOpticalFlowSessionNV", .field = "destroyOpticalFlowSessionNV", .source = .{ .extension = .nv_optical_flow } },
    .{ .c_name = "vkBindOpticalFlowSessionImageNV", .field = "bindOpticalFlowSessionImageNV", .source = .{ .extension = .nv_optical_flow } },
    .{ .c_name = "vkCmdOpticalFlowExecuteNV", .field = "cmdOpticalFlowExecuteNV", .source = .{ .extension = .nv_optical_flow } },
    .{ .c_name = "vkCmdBindIndexBuffer2KHR", .field = "cmdBindIndexBuffer2KHR", .source = .{ .extension = .khr_maintenance5 } },
    .{ .c_name = "vkGetRenderingAreaGranularityKHR", .field = "getRenderingAreaGranularityKHR", .source = .{ .extension = .khr_maintenance5 } },
    .{ .c_name = "vkGetDeviceImageSubresourceLayoutKHR", .field = "getDeviceImageSubresourceLayoutKHR", .source = .{ .extension = .khr_maintenance5 } },
    .{ .c_name = "vkGetImageSubresourceLayout2KHR", .field = "getImageSubresourceLayout2KHR", .source = .{ .extension = .khr_maintenance5 } },
    .{ .c_name = "vkAntiLagUpdateAMD", .field = "antiLagUpdateAMD", .source = .{ .extension = .amd_anti_lag } },
    .{ .c_name = "vkWaitForPresent2KHR", .field = "waitForPresent2KHR", .source = .{ .extension = .khr_present_wait2 } },
    .{ .c_name = "vkCreateShadersEXT", .field = "createShadersEXT", .source = .{ .extension = .ext_shader_object } },
    .{ .c_name = "vkDestroyShaderEXT", .field = "destroyShaderEXT", .source = .{ .extension = .ext_shader_object } },
    .{ .c_name = "vkGetShaderBinaryDataEXT", .field = "getShaderBinaryDataEXT", .source = .{ .extension = .ext_shader_object } },
    .{ .c_name = "vkCmdBindShadersEXT", .field = "cmdBindShadersEXT", .source = .{ .extension = .ext_shader_object } },
    .{ .c_name = "vkCmdSetDepthClampRangeEXT", .field = "cmdSetDepthClampRangeEXT", .source = .{ .extension = .ext_shader_object } },
    .{ .c_name = "vkCreatePipelineBinariesKHR", .field = "createPipelineBinariesKHR", .source = .{ .extension = .khr_pipeline_binary } },
    .{ .c_name = "vkDestroyPipelineBinaryKHR", .field = "destroyPipelineBinaryKHR", .source = .{ .extension = .khr_pipeline_binary } },
    .{ .c_name = "vkGetPipelineKeyKHR", .field = "getPipelineKeyKHR", .source = .{ .extension = .khr_pipeline_binary } },
    .{ .c_name = "vkGetPipelineBinaryDataKHR", .field = "getPipelineBinaryDataKHR", .source = .{ .extension = .khr_pipeline_binary } },
    .{ .c_name = "vkReleaseCapturedPipelineDataKHR", .field = "releaseCapturedPipelineDataKHR", .source = .{ .extension = .khr_pipeline_binary } },
    .{ .c_name = "vkGetFramebufferTilePropertiesQCOM", .field = "getFramebufferTilePropertiesQCOM", .source = .{ .extension = .qcom_tile_properties } },
    .{ .c_name = "vkGetDynamicRenderingTilePropertiesQCOM", .field = "getDynamicRenderingTilePropertiesQCOM", .source = .{ .extension = .qcom_tile_properties } },
    .{ .c_name = "vkReleaseSwapchainImagesKHR", .field = "releaseSwapchainImagesKHR", .source = .{ .extension = .khr_swapchain_maintenance1 } },
    .{ .c_name = "vkConvertCooperativeVectorMatrixNV", .field = "convertCooperativeVectorMatrixNV", .source = .{ .extension = .nv_cooperative_vector } },
    .{ .c_name = "vkCmdConvertCooperativeVectorMatrixNV", .field = "cmdConvertCooperativeVectorMatrixNV", .source = .{ .extension = .nv_cooperative_vector } },
    .{ .c_name = "vkSetLatencySleepModeNV", .field = "setLatencySleepModeNV", .source = .{ .extension = .nv_low_latency2 } },
    .{ .c_name = "vkLatencySleepNV", .field = "latencySleepNV", .source = .{ .extension = .nv_low_latency2 } },
    .{ .c_name = "vkSetLatencyMarkerNV", .field = "setLatencyMarkerNV", .source = .{ .extension = .nv_low_latency2 } },
    .{ .c_name = "vkGetLatencyTimingsNV", .field = "getLatencyTimingsNV", .source = .{ .extension = .nv_low_latency2 } },
    .{ .c_name = "vkQueueNotifyOutOfBandNV", .field = "queueNotifyOutOfBandNV", .source = .{ .extension = .nv_low_latency2 } },
    .{ .c_name = "vkCreateDataGraphPipelinesARM", .field = "createDataGraphPipelinesARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkCreateDataGraphPipelineSessionARM", .field = "createDataGraphPipelineSessionARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkGetDataGraphPipelineSessionBindPointRequirementsARM", .field = "getDataGraphPipelineSessionBindPointRequirementsARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkGetDataGraphPipelineSessionMemoryRequirementsARM", .field = "getDataGraphPipelineSessionMemoryRequirementsARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkBindDataGraphPipelineSessionMemoryARM", .field = "bindDataGraphPipelineSessionMemoryARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkDestroyDataGraphPipelineSessionARM", .field = "destroyDataGraphPipelineSessionARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkCmdDispatchDataGraphARM", .field = "cmdDispatchDataGraphARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkGetDataGraphPipelineAvailablePropertiesARM", .field = "getDataGraphPipelineAvailablePropertiesARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkGetDataGraphPipelinePropertiesARM", .field = "getDataGraphPipelinePropertiesARM", .source = .{ .extension = .arm_data_graph } },
    .{ .c_name = "vkCmdSetAttachmentFeedbackLoopEnableEXT", .field = "cmdSetAttachmentFeedbackLoopEnableEXT", .source = .{ .extension = .ext_attachment_feedback_loop_dynamic_state } },
    .{ .c_name = "vkGetScreenBufferPropertiesQNX", .field = "getScreenBufferPropertiesQNX", .source = .{ .extension = .qnx_external_memory_screen_buffer } },
    .{ .c_name = "vkCmdSetLineStippleKHR", .field = "cmdSetLineStippleKHR", .source = .{ .extension = .khr_line_rasterization } },
    .{ .c_name = "vkGetCalibratedTimestampsKHR", .field = "getCalibratedTimestampsKHR", .source = .{ .extension = .khr_calibrated_timestamps } },
    .{ .c_name = "vkCmdBindDescriptorSets2KHR", .field = "cmdBindDescriptorSets2KHR", .source = .{ .extension = .khr_maintenance6 } },
    .{ .c_name = "vkCmdPushConstants2KHR", .field = "cmdPushConstants2KHR", .source = .{ .extension = .khr_maintenance6 } },
    .{ .c_name = "vkCmdPushDescriptorSet2KHR", .field = "cmdPushDescriptorSet2KHR", .source = .{ .extension = .khr_maintenance6 } },
    .{ .c_name = "vkCmdPushDescriptorSetWithTemplate2KHR", .field = "cmdPushDescriptorSetWithTemplate2KHR", .source = .{ .extension = .khr_maintenance6 } },
    .{ .c_name = "vkCmdSetDescriptorBufferOffsets2EXT", .field = "cmdSetDescriptorBufferOffsets2EXT", .source = .{ .extension = .khr_maintenance6 } },
    .{ .c_name = "vkCmdBindDescriptorBufferEmbeddedSamplers2EXT", .field = "cmdBindDescriptorBufferEmbeddedSamplers2EXT", .source = .{ .extension = .khr_maintenance6 } },
    .{ .c_name = "vkCmdBindTileMemoryQCOM", .field = "cmdBindTileMemoryQCOM", .source = .{ .extension = .qcom_tile_memory_heap } },
    .{ .c_name = "vkCmdCopyMemoryIndirectKHR", .field = "cmdCopyMemoryIndirectKHR", .source = .{ .extension = .khr_copy_memory_indirect } },
    .{ .c_name = "vkCmdCopyMemoryToImageIndirectKHR", .field = "cmdCopyMemoryToImageIndirectKHR", .source = .{ .extension = .khr_copy_memory_indirect } },
    .{ .c_name = "vkCmdDecompressMemoryEXT", .field = "cmdDecompressMemoryEXT", .source = .{ .extension = .ext_memory_decompression } },
    .{ .c_name = "vkCmdDecompressMemoryIndirectCountEXT", .field = "cmdDecompressMemoryIndirectCountEXT", .source = .{ .extension = .ext_memory_decompression } },
    .{ .c_name = "vkCreateExternalComputeQueueNV", .field = "createExternalComputeQueueNV", .source = .{ .extension = .nv_external_compute_queue } },
    .{ .c_name = "vkDestroyExternalComputeQueueNV", .field = "destroyExternalComputeQueueNV", .source = .{ .extension = .nv_external_compute_queue } },
    .{ .c_name = "vkGetExternalComputeQueueDataNV", .field = "getExternalComputeQueueDataNV", .source = .{ .extension = .nv_external_compute_queue } },
    .{ .c_name = "vkGetClusterAccelerationStructureBuildSizesNV", .field = "getClusterAccelerationStructureBuildSizesNV", .source = .{ .extension = .nv_cluster_acceleration_structure } },
    .{ .c_name = "vkCmdBuildClusterAccelerationStructureIndirectNV", .field = "cmdBuildClusterAccelerationStructureIndirectNV", .source = .{ .extension = .nv_cluster_acceleration_structure } },
    .{ .c_name = "vkGetPartitionedAccelerationStructuresBuildSizesNV", .field = "getPartitionedAccelerationStructuresBuildSizesNV", .source = .{ .extension = .nv_partitioned_acceleration_structure } },
    .{ .c_name = "vkCmdBuildPartitionedAccelerationStructuresNV", .field = "cmdBuildPartitionedAccelerationStructuresNV", .source = .{ .extension = .nv_partitioned_acceleration_structure } },
    .{ .c_name = "vkGetGeneratedCommandsMemoryRequirementsEXT", .field = "getGeneratedCommandsMemoryRequirementsEXT", .source = .{ .extension = .ext_device_generated_commands } },
    .{ .c_name = "vkCmdPreprocessGeneratedCommandsEXT", .field = "cmdPreprocessGeneratedCommandsEXT", .source = .{ .extension = .ext_device_generated_commands } },
    .{ .c_name = "vkCmdExecuteGeneratedCommandsEXT", .field = "cmdExecuteGeneratedCommandsEXT", .source = .{ .extension = .ext_device_generated_commands } },
    .{ .c_name = "vkCreateIndirectCommandsLayoutEXT", .field = "createIndirectCommandsLayoutEXT", .source = .{ .extension = .ext_device_generated_commands } },
    .{ .c_name = "vkDestroyIndirectCommandsLayoutEXT", .field = "destroyIndirectCommandsLayoutEXT", .source = .{ .extension = .ext_device_generated_commands } },
    .{ .c_name = "vkCreateIndirectExecutionSetEXT", .field = "createIndirectExecutionSetEXT", .source = .{ .extension = .ext_device_generated_commands } },
    .{ .c_name = "vkDestroyIndirectExecutionSetEXT", .field = "destroyIndirectExecutionSetEXT", .source = .{ .extension = .ext_device_generated_commands } },
    .{ .c_name = "vkUpdateIndirectExecutionSetPipelineEXT", .field = "updateIndirectExecutionSetPipelineEXT", .source = .{ .extension = .ext_device_generated_commands } },
    .{ .c_name = "vkUpdateIndirectExecutionSetShaderEXT", .field = "updateIndirectExecutionSetShaderEXT", .source = .{ .extension = .ext_device_generated_commands } },
    .{ .c_name = "vkGetDeviceFaultReportsKHR", .field = "getDeviceFaultReportsKHR", .source = .{ .extension = .khr_device_fault } },
    .{ .c_name = "vkGetDeviceFaultDebugInfoKHR", .field = "getDeviceFaultDebugInfoKHR", .source = .{ .extension = .khr_device_fault } },
    .{ .c_name = "vkGetMemoryMetalHandleEXT", .field = "getMemoryMetalHandleEXT", .source = .{ .extension = .ext_external_memory_metal } },
    .{ .c_name = "vkGetMemoryMetalHandlePropertiesEXT", .field = "getMemoryMetalHandlePropertiesEXT", .source = .{ .extension = .ext_external_memory_metal } },
    .{ .c_name = "vkCreateShaderInstrumentationARM", .field = "createShaderInstrumentationARM", .source = .{ .extension = .arm_shader_instrumentation } },
    .{ .c_name = "vkDestroyShaderInstrumentationARM", .field = "destroyShaderInstrumentationARM", .source = .{ .extension = .arm_shader_instrumentation } },
    .{ .c_name = "vkCmdBeginShaderInstrumentationARM", .field = "cmdBeginShaderInstrumentationARM", .source = .{ .extension = .arm_shader_instrumentation } },
    .{ .c_name = "vkCmdEndShaderInstrumentationARM", .field = "cmdEndShaderInstrumentationARM", .source = .{ .extension = .arm_shader_instrumentation } },
    .{ .c_name = "vkGetShaderInstrumentationValuesARM", .field = "getShaderInstrumentationValuesARM", .source = .{ .extension = .arm_shader_instrumentation } },
    .{ .c_name = "vkClearShaderInstrumentationMetricsARM", .field = "clearShaderInstrumentationMetricsARM", .source = .{ .extension = .arm_shader_instrumentation } },
    .{ .c_name = "vkCmdEndRendering2EXT", .field = "cmdEndRendering2EXT", .source = .{ .extension = .ext_fragment_density_map_offset } },
    .{ .c_name = "vkCmdBeginCustomResolveEXT", .field = "cmdBeginCustomResolveEXT", .source = .{ .extension = .ext_custom_resolve } },
    .{ .c_name = "vkCmdEndRendering2KHR", .field = "cmdEndRendering2KHR", .source = .{ .extension = .khr_maintenance10 } },
    .{ .c_name = "vkCmdSetComputeOccupancyPriorityNV", .field = "cmdSetComputeOccupancyPriorityNV", .source = .{ .extension = .nv_compute_occupancy_priority } },
    .{ .c_name = "vkCmdSetPrimitiveRestartIndexEXT", .field = "cmdSetPrimitiveRestartIndexEXT", .source = .{ .extension = .ext_primitive_restart_index } },
};

pub fn selects(comptime cfg: Config, comptime src: CommandSource) bool {
    return switch (src) {
        .core => |v| cfg.api_version.atLeast(v),
        .extension => |e| cfg.enabledSet().contains(e),
    };
}

fn Table(comptime cfg: Config, comptime decls: []const CommandDecl) type {
    @setEvalBranchQuota(200 * decls.len + 100000);
    const enabled = comptime cfg.enabledSet();
    comptime var names: []const [:0]const u8 = &.{};
    comptime var types: []const type = &.{};
    comptime var attrs: []const std.builtin.Type.StructField.Attributes = &.{};

    inline for (decls) |d| {
        const selected = switch (d.source) {
            .core => |v| cfg.api_version.atLeast(v),
            .extension => |e| enabled.contains(e),
        };
        if (!selected) continue;
        const Pfn = @field(raw, "Pfn" ++ pfnSuffix(d.c_name));
        const Opt = ?Pfn;
        const default: Opt = null;
        names = names ++ [_][:0]const u8{d.field};
        types = types ++ [_]type{Opt};
        attrs = attrs ++ [_]std.builtin.Type.StructField.Attributes{
            .{ .default_value_ptr = @as(*const anyopaque, @ptrCast(&default)) },
        };
    }

    return @Struct(.auto, null, names, types[0..names.len], attrs[0..names.len]);
}

fn pfnSuffix(comptime c_name: []const u8) []const u8 {
    return if (std.mem.startsWith(u8, c_name, "vk")) c_name[2..] else c_name;
}

pub const LoadError = error{CommandLoadFailure};

fn loadInto(
    comptime cfg: Config,
    comptime decls: []const CommandDecl,
    table: anytype,
    ctx: anytype,
    get: anytype,
) LoadError!void {
    @setEvalBranchQuota(200 * decls.len + 100000);
    const enabled = comptime cfg.enabledSet();
    inline for (decls) |d| {
        const selected = comptime switch (d.source) {
            .core => |v| cfg.api_version.atLeast(v),
            .extension => |e| enabled.contains(e),
        };
        if (!selected) continue;
        const ptr = get(ctx, d.c_name.ptr);
        if (ptr) |p| {
            @field(table, d.field) = @ptrCast(p);
        } else if (cfg.strict_load) {
            switch (d.source) {
                .extension => |ext| std.log.scoped(.zvk).err(
                    "failed to load {s}, provided by {s} — is that extension in the " ++
                        "create-info's enabled-extension list? Selecting it in `Config` " ++
                        "is only half of it.",
                    .{ d.c_name, comptime extension_info[@intFromEnum(ext)].name },
                ),
                .core => |v| std.log.scoped(.zvk).err(
                    "failed to load {s}, core since Vulkan {s} — does the instance or " ++
                        "device actually support that version?",
                    .{ d.c_name, comptime @tagName(v) },
                ),
            }
            return error.CommandLoadFailure;
        }
    }
}

pub fn BaseDispatch(comptime cfg: Config) type {
    return struct {
        table: Table(cfg, &base_commands) = .{},

        pub fn load(get_instance_proc_addr: raw.PfnGetInstanceProcAddr) LoadError!@This() {
            var self: @This() = .{};
            try loadInto(cfg, &base_commands, &self.table, get_instance_proc_addr, struct {
                fn get(g: raw.PfnGetInstanceProcAddr, name: [*:0]const u8) ?raw.PfnVoidFunction {
                    return g(.null_handle, name);
                }
            }.get);
            return self;
        }
    };
}

pub fn InstanceDispatch(comptime cfg: Config) type {
    return struct {
        table: Table(cfg, &instance_commands) = .{},

        pub fn load(
            instance: raw.Instance,
            get_instance_proc_addr: raw.PfnGetInstanceProcAddr,
        ) LoadError!@This() {
            var self: @This() = .{};
            const Ctx = struct { inst: raw.Instance, g: raw.PfnGetInstanceProcAddr };
            try loadInto(cfg, &instance_commands, &self.table, Ctx{
                .inst = instance,
                .g = get_instance_proc_addr,
            }, struct {
                fn get(c: Ctx, name: [*:0]const u8) ?raw.PfnVoidFunction {
                    return c.g(c.inst, name);
                }
            }.get);
            return self;
        }
        pub fn deviceProcAddr(self: @This()) raw.PfnGetDeviceProcAddr {
            return self.table.getDeviceProcAddr.?;
        }
    };
}

pub fn DeviceDispatch(comptime cfg: Config) type {
    return struct {
        table: Table(cfg, &device_commands) = .{},

        pub fn load(
            device: raw.Device,
            get_device_proc_addr: raw.PfnGetDeviceProcAddr,
        ) LoadError!@This() {
            var self: @This() = .{};
            const Ctx = struct { dev: raw.Device, g: raw.PfnGetDeviceProcAddr };
            try loadInto(cfg, &device_commands, &self.table, Ctx{
                .dev = device,
                .g = get_device_proc_addr,
            }, struct {
                fn get(c: Ctx, name: [*:0]const u8) ?raw.PfnVoidFunction {
                    return c.g(c.dev, name);
                }
            }.get);
            return self;
        }
    };
}
