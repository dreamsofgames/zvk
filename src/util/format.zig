//! Layer 2 format capability queries: pure predicates over `VkFormatProperties`
//! values, plus physical-device queries across both the 32-bit
//! `VkFormatFeatureFlags` and the 64-bit `VkFormatFeatureFlags2` paths.

const std = @import("std");

const raw = @import("../generated/raw.zig");
const features = @import("../generated/features.zig");
const wrappers = @import("../generated/wrappers.zig");

pub const Use = enum {
    linear_tiling,
    optimal_tiling,
    buffer,

    pub fn fromTiling(tiling: raw.ImageTiling) ?Use {
        return switch (tiling) {
            .linear => .linear_tiling,
            .optimal => .optimal_tiling,
            else => null,
        };
    }
};

pub fn hasFeatures(have: raw.FormatFeatureFlags2, want: raw.FormatFeatureFlags2) bool {
    const h: u64 = @bitCast(have);
    const w: u64 = @bitCast(want);
    return h & w == w;
}

pub fn hasFeatures32(have: raw.FormatFeatureFlags, want: raw.FormatFeatureFlags) bool {
    const h: u32 = @bitCast(have);
    const w: u32 = @bitCast(want);
    return h & w == w;
}

pub fn widen(flags: raw.FormatFeatureFlags) raw.FormatFeatureFlags2 {
    comptime assertFeatureBitsAgree();
    return @bitCast(@as(u64, @as(u32, @bitCast(flags))));
}

fn assertFeatureBitsAgree() void {
    @setEvalBranchQuota(20_000);
    const narrow = @typeInfo(raw.FormatFeatureFlags).@"struct".fields;
    const wide = @typeInfo(raw.FormatFeatureFlags2).@"struct".fields;
    for (narrow) |n| {
        if (n.type != bool) continue;
        const bit = @bitOffsetOf(raw.FormatFeatureFlags, n.name);
        var found = false;
        for (wide) |w| {
            if (w.type != bool) continue;
            if (@bitOffsetOf(raw.FormatFeatureFlags2, w.name) == bit) {
                found = true;
                break;
            }
        }
        if (!found) @compileError(
            "zvk: VkFormatFeatureFlagBits." ++ n.name ++
                " has no VkFormatFeatureFlagBits2 bit at the same position; " ++
                "util/format.zig's `widen` is no longer sound for this registry",
        );
    }
}

pub fn select(props: raw.FormatProperties3, use: Use) raw.FormatFeatureFlags2 {
    return switch (use) {
        .linear_tiling => props.linear_tiling_features,
        .optimal_tiling => props.optimal_tiling_features,
        .buffer => props.buffer_features,
    };
}

pub fn select32(props: raw.FormatProperties, use: Use) raw.FormatFeatureFlags {
    return switch (use) {
        .linear_tiling => props.linear_tiling_features,
        .optimal_tiling => props.optimal_tiling_features,
        .buffer => props.buffer_features,
    };
}

pub fn firstSupported(
    candidates: []const raw.Format,
    available: []const raw.FormatFeatureFlags2,
    required: raw.FormatFeatureFlags2,
) ?raw.Format {
    std.debug.assert(candidates.len == available.len);
    for (candidates, available) |candidate, have| {
        if (hasFeatures(have, required)) return candidate;
    }
    return null;
}

pub const depth_stencil_formats = [_]raw.Format{
    .d16_unorm,
    .x8_d24_unorm_pack32,
    .d32_sfloat,
    .s8_uint,
    .d16_unorm_s8_uint,
    .d24_unorm_s8_uint,
    .d32_sfloat_s8_uint,
};

pub fn hasDepth(format: raw.Format) bool {
    return switch (format) {
        .d16_unorm,
        .x8_d24_unorm_pack32,
        .d32_sfloat,
        .d16_unorm_s8_uint,
        .d24_unorm_s8_uint,
        .d32_sfloat_s8_uint,
        => true,
        else => false,
    };
}

pub fn hasStencil(format: raw.Format) bool {
    return switch (format) {
        .s8_uint,
        .d16_unorm_s8_uint,
        .d24_unorm_s8_uint,
        .d32_sfloat_s8_uint,
        => true,
        else => false,
    };
}

pub fn isDepthStencil(format: raw.Format) bool {
    return hasDepth(format) or hasStencil(format);
}

pub fn aspectMask(format: raw.Format) raw.ImageAspectFlags {
    if (isDepthStencil(format)) return .{
        .depth = hasDepth(format),
        .stencil = hasStencil(format),
    };
    return .{ .color = true };
}

pub const depth_candidates = [_]raw.Format{
    .d32_sfloat,
    .x8_d24_unorm_pack32,
    .d16_unorm,
};

pub const depth_stencil_candidates = [_]raw.Format{
    .d32_sfloat_s8_uint,
    .d24_unorm_s8_uint,
};

pub fn formatProperties(physical_device: anytype, format: raw.Format) raw.FormatProperties {
    return physical_device.getPhysicalDeviceFormatProperties(format);
}

pub fn supportsFeatures(
    physical_device: anytype,
    format: raw.Format,
    use: Use,
    required: raw.FormatFeatureFlags,
) bool {
    const props = formatProperties(physical_device, format);
    return hasFeatures32(select32(props, use), required);
}

pub fn findSupportedFormat(
    physical_device: anytype,
    candidates: []const raw.Format,
    tiling: raw.ImageTiling,
    required: raw.FormatFeatureFlags,
) ?raw.Format {
    const use = Use.fromTiling(tiling) orelse return null;
    for (candidates) |candidate| {
        if (supportsFeatures(physical_device, candidate, use, required)) return candidate;
    }
    return null;
}

pub fn findDepthFormat(physical_device: anytype) ?raw.Format {
    return findSupportedFormat(
        physical_device,
        &depth_candidates,
        .optimal,
        .{ .depth_stencil_attachment = true },
    );
}

pub fn findDepthStencilFormat(physical_device: anytype) ?raw.Format {
    return findSupportedFormat(
        physical_device,
        &depth_stencil_candidates,
        .optimal,
        .{ .depth_stencil_attachment = true },
    );
}

pub fn formatProperties3(physical_device: anytype, format: raw.Format) raw.FormatProperties3 {
    const Table = @TypeOf(physical_device.dispatch.table);
    if (!@hasField(Table, "getPhysicalDeviceFormatProperties2")) @compileError(
        "zvk: vkGetPhysicalDeviceFormatProperties2 is not in this Config's dispatch " ++
            "table — raise `Config.api_version` to 1.1 or later, or add " ++
            "`.khr_get_physical_device_properties2` to `Config.extensions`. " ++
            "For VkFormatProperties3 itself you additionally need 1.3 or " ++
            "`.khr_format_feature_flags2`.",
    );
    var props3: raw.FormatProperties3 = .{};
    var props2: raw.FormatProperties2 = .{
        .p_next = &props3,
        .format_properties = .{},
    };
    const pfn = physical_device.dispatch.table.getPhysicalDeviceFormatProperties2.?;
    pfn(physical_device.handle, format, &props2);
    return props3;
}

pub fn supportsFeatures2(
    physical_device: anytype,
    format: raw.Format,
    use: Use,
    required: raw.FormatFeatureFlags2,
) bool {
    const props = formatProperties3(physical_device, format);
    return hasFeatures(select(props, use), required);
}

pub fn findSupportedFormat2(
    physical_device: anytype,
    candidates: []const raw.Format,
    tiling: raw.ImageTiling,
    required: raw.FormatFeatureFlags2,
) ?raw.Format {
    const use = Use.fromTiling(tiling) orelse return null;
    for (candidates) |candidate| {
        if (supportsFeatures2(physical_device, candidate, use, required)) return candidate;
    }
    return null;
}

const testing = std.testing;

test "hasFeatures is a subset test, not equality" {
    const have: raw.FormatFeatureFlags2 = .{
        .sampled_image = true,
        .depth_stencil_attachment = true,
        .storage_read_without_format = true,
    };
    try testing.expect(hasFeatures(have, .{}));
    try testing.expect(hasFeatures(have, .{ .sampled_image = true }));
    try testing.expect(hasFeatures(have, .{
        .sampled_image = true,
        .depth_stencil_attachment = true,
    }));
    try testing.expect(hasFeatures(have, .{ .storage_read_without_format = true }));
    try testing.expect(!hasFeatures(have, .{ .color_attachment = true }));
    try testing.expect(!hasFeatures(have, .{
        .sampled_image = true,
        .color_attachment = true,
    }));
}

test "hasFeatures32 mirrors hasFeatures on the 32-bit mask" {
    const have: raw.FormatFeatureFlags = .{ .blit_src = true, .blit_dst = true };
    try testing.expect(hasFeatures32(have, .{ .blit_src = true }));
    try testing.expect(hasFeatures32(have, .{ .blit_src = true, .blit_dst = true }));
    try testing.expect(!hasFeatures32(have, .{ .vertex_buffer = true }));
}

test "widen preserves every 32-bit bit at its own position" {
    const narrow: raw.FormatFeatureFlags = .{
        .sampled_image = true,
        .depth_stencil_attachment = true,
        .sampled_image_filter_cubic_ext = true,
    };
    const wide = widen(narrow);
    try testing.expect(wide.sampled_image);
    try testing.expect(wide.depth_stencil_attachment);
    try testing.expect(wide.sampled_image_filter_cubic);
    try testing.expect(!wide.storage_read_without_format);
    try testing.expectEqual(
        @as(u64, @as(u32, @bitCast(narrow))),
        @as(u64, @bitCast(wide)),
    );
}

test "Use.fromTiling refuses the DRM-modifier tiling" {
    try testing.expectEqual(@as(?Use, .optimal_tiling), Use.fromTiling(.optimal));
    try testing.expectEqual(@as(?Use, .linear_tiling), Use.fromTiling(.linear));
    try testing.expectEqual(@as(?Use, null), Use.fromTiling(.drm_format_modifier_ext));
}

test "select and select32 pick the right field" {
    const p3: raw.FormatProperties3 = .{
        .linear_tiling_features = .{ .blit_src = true },
        .optimal_tiling_features = .{ .sampled_image = true },
        .buffer_features = .{ .vertex_buffer = true },
    };
    try testing.expect(select(p3, .linear_tiling).blit_src);
    try testing.expect(select(p3, .optimal_tiling).sampled_image);
    try testing.expect(select(p3, .buffer).vertex_buffer);

    const p1: raw.FormatProperties = .{
        .linear_tiling_features = .{ .blit_src = true },
        .optimal_tiling_features = .{ .sampled_image = true },
        .buffer_features = .{ .vertex_buffer = true },
    };
    try testing.expect(select32(p1, .linear_tiling).blit_src);
    try testing.expect(select32(p1, .optimal_tiling).sampled_image);
    try testing.expect(select32(p1, .buffer).vertex_buffer);
}

test "firstSupported returns the earliest qualifying candidate" {
    const candidates = [_]raw.Format{ .d32_sfloat, .x8_d24_unorm_pack32, .d16_unorm };
    const attachment: raw.FormatFeatureFlags2 = .{ .depth_stencil_attachment = true };

    try testing.expectEqual(@as(?raw.Format, .d16_unorm), firstSupported(
        &candidates,
        &.{ .{}, .{ .sampled_image = true }, attachment },
        attachment,
    ));
    try testing.expectEqual(@as(?raw.Format, .d32_sfloat), firstSupported(
        &candidates,
        &.{ attachment, attachment, .{} },
        attachment,
    ));
    try testing.expectEqual(@as(?raw.Format, null), firstSupported(
        &candidates,
        &.{ .{}, .{}, .{} },
        attachment,
    ));
    try testing.expectEqual(@as(?raw.Format, .d32_sfloat), firstSupported(
        &candidates,
        &.{ .{}, .{}, .{} },
        .{},
    ));
}

test "depth/stencil classification matches the spec's seven formats" {
    for ([_]raw.Format{ .d16_unorm, .x8_d24_unorm_pack32, .d32_sfloat }) |f| {
        try testing.expect(hasDepth(f));
        try testing.expect(!hasStencil(f));
        try testing.expect(isDepthStencil(f));
    }
    try testing.expect(!hasDepth(.s8_uint));
    try testing.expect(hasStencil(.s8_uint));
    try testing.expect(isDepthStencil(.s8_uint));
    for ([_]raw.Format{ .d16_unorm_s8_uint, .d24_unorm_s8_uint, .d32_sfloat_s8_uint }) |f| {
        try testing.expect(hasDepth(f));
        try testing.expect(hasStencil(f));
    }
    for ([_]raw.Format{ .undefined, .r8g8b8a8_unorm, .b8g8r8a8_srgb }) |f| {
        try testing.expect(!isDepthStencil(f));
    }
    for (depth_stencil_formats) |f| try testing.expect(isDepthStencil(f));
}

test "aspectMask" {
    try testing.expectEqual(
        raw.ImageAspectFlags{ .color = true },
        aspectMask(.b8g8r8a8_srgb),
    );
    try testing.expectEqual(
        raw.ImageAspectFlags{ .depth = true },
        aspectMask(.d32_sfloat),
    );
    try testing.expectEqual(
        raw.ImageAspectFlags{ .stencil = true },
        aspectMask(.s8_uint),
    );
    try testing.expectEqual(
        raw.ImageAspectFlags{ .depth = true, .stencil = true },
        aspectMask(.d24_unorm_s8_uint),
    );
}

test "candidate lists are the documented ones" {
    try testing.expectEqualSlices(raw.Format, &.{
        .d32_sfloat,
        .x8_d24_unorm_pack32,
        .d16_unorm,
    }, &depth_candidates);
    try testing.expectEqualSlices(raw.Format, &.{
        .d32_sfloat_s8_uint,
        .d24_unorm_s8_uint,
    }, &depth_stencil_candidates);
    for (depth_candidates) |f| {
        try testing.expect(hasDepth(f));
        try testing.expect(!hasStencil(f));
    }
    for (depth_stencil_candidates) |f| {
        try testing.expect(hasDepth(f));
        try testing.expect(hasStencil(f));
    }
}

const test_config: features.Config = .{ .api_version = .@"1_3" };

fn deviceEntryPointsTypeCheck() void {
    const PhysicalDevice = wrappers.PhysicalDevice(test_config);
    const pd: PhysicalDevice = undefined;

    _ = formatProperties(pd, .d32_sfloat);
    _ = supportsFeatures(pd, .d32_sfloat, .optimal_tiling, .{ .depth_stencil_attachment = true });
    _ = findSupportedFormat(pd, &depth_candidates, .optimal, .{ .depth_stencil_attachment = true });
    _ = findDepthFormat(pd);
    _ = findDepthStencilFormat(pd);

    _ = formatProperties3(pd, .d32_sfloat);
    _ = supportsFeatures2(pd, .d32_sfloat, .optimal_tiling, .{ .depth_stencil_attachment = true });
    _ = findSupportedFormat2(pd, &depth_candidates, .optimal, .{ .storage_read_without_format = true });
}

test "device-facing entry points compile" {
    _ = &deviceEntryPointsTypeCheck;
}
