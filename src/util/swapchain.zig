//! Layer 2 swapchain helper: an opinionated choice of surface format, present
//! mode, image count and extent, together with creation, image acquisition,
//! presentation, and recreation on resize.

const std = @import("std");
const Allocator = std.mem.Allocator;

const raw = @import("../generated/raw.zig");
const features = @import("../generated/features.zig");
const wrappers = @import("../generated/wrappers.zig");

pub const extent_undefined: u32 = 0xFFFF_FFFF;

pub const default_surface_formats = [_]raw.SurfaceFormatKHR{
    .{ .format = .b8g8r8a8_srgb, .color_space = .srgb_nonlinear_khr },
    .{ .format = .r8g8b8a8_srgb, .color_space = .srgb_nonlinear_khr },
};

pub const default_present_modes = [_]raw.PresentModeKHR{
    .mailbox_khr,
    .fifo_khr,
};

pub const default_composite_alpha = [_]raw.CompositeAlphaFlagsKHR{
    .{ .opaque_khr = true },
    .{ .inherit_khr = true },
};

pub const Preferences = struct {
    surface_formats: []const raw.SurfaceFormatKHR = &default_surface_formats,
    present_modes: []const raw.PresentModeKHR = &default_present_modes,
    composite_alpha: []const raw.CompositeAlphaFlagsKHR = &default_composite_alpha,
    extra_images: u32 = 1,
    image_usage: raw.ImageUsageFlags = .{ .color_attachment = true },
    image_array_layers: u32 = 1,
    clipped: bool = true,
    allocation_callbacks: ?*const raw.AllocationCallbacks = null,
};

pub const Choice = struct {
    surface_format: raw.SurfaceFormatKHR,
    present_mode: raw.PresentModeKHR,
    image_count: u32,
    extent: raw.Extent2D,
    composite_alpha: raw.CompositeAlphaFlagsKHR,
    pre_transform: raw.SurfaceTransformFlagBitsKHR,
};

pub const ChoiceError = error{
    NoSurfaceFormats,
    NoCompositeAlpha,
    ZeroExtent,
};

pub fn chooseSurfaceFormat(
    available: []const raw.SurfaceFormatKHR,
    preferred: []const raw.SurfaceFormatKHR,
) ?raw.SurfaceFormatKHR {
    if (available.len == 0) return null;
    for (preferred) |want| {
        for (available) |have| {
            if (have.format == want.format and have.color_space == want.color_space) return have;
        }
    }
    return available[0];
}

pub fn choosePresentMode(
    available: []const raw.PresentModeKHR,
    preferred: []const raw.PresentModeKHR,
) raw.PresentModeKHR {
    for (preferred) |want| {
        for (available) |have| {
            if (have == want) return want;
        }
    }
    return .fifo_khr;
}

pub fn chooseImageCount(capabilities: raw.SurfaceCapabilitiesKHR, extra: u32) u32 {
    const wanted = capabilities.min_image_count +| extra;
    if (capabilities.max_image_count == 0) return wanted;
    return @min(wanted, capabilities.max_image_count);
}

pub fn chooseExtent(
    capabilities: raw.SurfaceCapabilitiesKHR,
    window_extent: raw.Extent2D,
) raw.Extent2D {
    const current = capabilities.current_extent;
    if (current.width != extent_undefined or current.height != extent_undefined) return current;
    return .{
        .width = std.math.clamp(
            window_extent.width,
            capabilities.min_image_extent.width,
            capabilities.max_image_extent.width,
        ),
        .height = std.math.clamp(
            window_extent.height,
            capabilities.min_image_extent.height,
            capabilities.max_image_extent.height,
        ),
    };
}

pub fn chooseCompositeAlpha(
    supported: raw.CompositeAlphaFlagsKHR,
    preferred: []const raw.CompositeAlphaFlagsKHR,
) ?raw.CompositeAlphaFlagsKHR {
    const have: u32 = @bitCast(supported);
    for (preferred) |want| {
        const w: u32 = @bitCast(want);
        if (w != 0 and have & w == w) return want;
    }
    return null;
}

pub fn choose(
    preferences: Preferences,
    capabilities: raw.SurfaceCapabilitiesKHR,
    available_formats: []const raw.SurfaceFormatKHR,
    available_present_modes: []const raw.PresentModeKHR,
    window_extent: raw.Extent2D,
) ChoiceError!Choice {
    const surface_format = chooseSurfaceFormat(available_formats, preferences.surface_formats) orelse
        return error.NoSurfaceFormats;
    const composite_alpha = chooseCompositeAlpha(
        capabilities.supported_composite_alpha,
        preferences.composite_alpha,
    ) orelse return error.NoCompositeAlpha;
    const extent = chooseExtent(capabilities, window_extent);
    if (extent.width == 0 or extent.height == 0) return error.ZeroExtent;

    return .{
        .surface_format = surface_format,
        .present_mode = choosePresentMode(available_present_modes, preferences.present_modes),
        .image_count = chooseImageCount(capabilities, preferences.extra_images),
        .extent = extent,
        .composite_alpha = composite_alpha,
        .pre_transform = capabilities.current_transform,
    };
}

pub fn compositeAlphaBit(flags: raw.CompositeAlphaFlagsKHR) raw.CompositeAlphaFlagBitsKHR {
    return flags;
}

pub fn createInfo(
    surface: raw.SurfaceKHR,
    choice: Choice,
    preferences: Preferences,
    old_swapchain: raw.SwapchainKHR,
) raw.SwapchainCreateInfoKHR {
    return .{
        .surface = surface,
        .min_image_count = choice.image_count,
        .image_format = choice.surface_format.format,
        .image_color_space = choice.surface_format.color_space,
        .image_extent = choice.extent,
        .image_array_layers = preferences.image_array_layers,
        .image_usage = preferences.image_usage,
        .image_sharing_mode = .exclusive,
        .queue_family_index_count = 0,
        .p_queue_family_indices = null,
        .pre_transform = choice.pre_transform,
        .composite_alpha = compositeAlphaBit(choice.composite_alpha),
        .present_mode = choice.present_mode,
        .clipped = if (preferences.clipped) raw.TRUE else raw.FALSE,
        .old_swapchain = old_swapchain,
    };
}

pub const Swapchain = struct {
    handle: raw.SwapchainKHR,
    images: []raw.Image,
    surface_format: raw.SurfaceFormatKHR,
    extent: raw.Extent2D,
    present_mode: raw.PresentModeKHR,

    pub fn deinit(
        self: *Swapchain,
        gpa: Allocator,
        device: anytype,
        preferences: Preferences,
    ) void {
        device.destroySwapchainKHR(self.handle, preferences.allocation_callbacks);
        gpa.free(self.images);
        self.* = undefined;
    }
};

pub fn create(
    gpa: Allocator,
    physical_device: anytype,
    device: anytype,
    surface: raw.SurfaceKHR,
    preferences: Preferences,
    window_extent: raw.Extent2D,
    old_swapchain: raw.SwapchainKHR,
) !Swapchain {
    const capabilities = try physical_device.getPhysicalDeviceSurfaceCapabilitiesKHR(surface);

    const formats = try physical_device.getPhysicalDeviceSurfaceFormatsKHRAlloc(gpa, surface);
    defer gpa.free(formats);

    const present_modes = try physical_device.getPhysicalDeviceSurfacePresentModesKHRAlloc(gpa, surface);
    defer gpa.free(present_modes);

    const choice = try choose(preferences, capabilities, formats, present_modes, window_extent);
    const info = createInfo(surface, choice, preferences, old_swapchain);

    const handle = try device.createSwapchainKHR(&info, preferences.allocation_callbacks);
    errdefer device.destroySwapchainKHR(handle, preferences.allocation_callbacks);

    const images = try device.getSwapchainImagesKHRAlloc(gpa, handle);
    errdefer gpa.free(images);

    return .{
        .handle = handle,
        .images = images,
        .surface_format = choice.surface_format,
        .extent = choice.extent,
        .present_mode = choice.present_mode,
    };
}

pub fn recreate(
    self: *Swapchain,
    gpa: Allocator,
    physical_device: anytype,
    device: anytype,
    surface: raw.SurfaceKHR,
    preferences: Preferences,
    window_extent: raw.Extent2D,
) !void {
    const old = self.handle;
    const fresh = create(
        gpa,
        physical_device,
        device,
        surface,
        preferences,
        window_extent,
        old,
    ) catch |err| {
        device.deviceWaitIdle() catch {};
        device.destroySwapchainKHR(old, preferences.allocation_callbacks);
        gpa.free(self.images);
        self.* = undefined;
        return err;
    };

    try device.deviceWaitIdle();
    device.destroySwapchainKHR(old, preferences.allocation_callbacks);
    gpa.free(self.images);
    self.* = fresh;
}

pub const Acquisition = struct {
    image_index: u32,
    suboptimal: bool,
};

pub fn acquireNextImage(
    device: anytype,
    swapchain: *const Swapchain,
    timeout: u64,
    semaphore: raw.Semaphore,
    fence: raw.Fence,
) !?Acquisition {
    const r = device.acquireNextImageKHR(
        swapchain.handle,
        timeout,
        semaphore,
        fence,
    ) catch |err| switch (err) {
        error.OutOfDateKHR => return null,
        else => return err,
    };
    const image_index = r.value;
    return switch (r.status) {
        .success => .{ .image_index = image_index, .suboptimal = false },
        .suboptimal_khr => .{ .image_index = image_index, .suboptimal = true },
        .timeout, .not_ready => null,
    };
}

pub fn present(
    queue: anytype,
    swapchain: *const Swapchain,
    image_index: u32,
    wait_semaphores: []const raw.Semaphore,
) !bool {
    const handles = [_]raw.SwapchainKHR{swapchain.handle};
    const indices = [_]u32{image_index};
    const info: raw.PresentInfoKHR = .{
        .wait_semaphore_count = @intCast(wait_semaphores.len),
        .p_wait_semaphores = wait_semaphores.ptr,
        .swapchain_count = 1,
        .p_swapchains = &handles,
        .p_image_indices = &indices,
        .p_results = null,
    };
    const status = queue.queuePresentKHR(&info) catch |err| switch (err) {
        error.OutOfDateKHR => return true,
        else => return err,
    };
    return status == .suboptimal_khr;
}

const testing = std.testing;

fn testCaps() raw.SurfaceCapabilitiesKHR {
    return .{
        .min_image_count = 2,
        .max_image_count = 4,
        .current_extent = .{ .width = 1280, .height = 720 },
        .min_image_extent = .{ .width = 16, .height = 16 },
        .max_image_extent = .{ .width = 4096, .height = 4096 },
        .max_image_array_layers = 1,
        .supported_transforms = .{ .identity_khr = true },
        .current_transform = .{ .identity_khr = true },
        .supported_composite_alpha = .{ .opaque_khr = true },
        .supported_usage_flags = .{ .color_attachment = true },
    };
}

test "chooseSurfaceFormat prefers, then falls back, then gives up" {
    const srgb: raw.SurfaceFormatKHR = .{ .format = .b8g8r8a8_srgb, .color_space = .srgb_nonlinear_khr };
    const unorm: raw.SurfaceFormatKHR = .{ .format = .b8g8r8a8_unorm, .color_space = .srgb_nonlinear_khr };
    const rgba_srgb: raw.SurfaceFormatKHR = .{ .format = .r8g8b8a8_srgb, .color_space = .srgb_nonlinear_khr };

    try testing.expectEqual(
        @as(?raw.SurfaceFormatKHR, srgb),
        chooseSurfaceFormat(&.{ unorm, srgb }, &default_surface_formats),
    );
    try testing.expectEqual(
        @as(?raw.SurfaceFormatKHR, rgba_srgb),
        chooseSurfaceFormat(&.{ unorm, rgba_srgb }, &default_surface_formats),
    );
    try testing.expectEqual(
        @as(?raw.SurfaceFormatKHR, unorm),
        chooseSurfaceFormat(&.{unorm}, &default_surface_formats),
    );
    try testing.expectEqual(
        @as(?raw.SurfaceFormatKHR, null),
        chooseSurfaceFormat(&.{}, &default_surface_formats),
    );
}

test "chooseSurfaceFormat matches on the format/colour-space pair, not format alone" {
    const wrong_space: raw.SurfaceFormatKHR = .{
        .format = .b8g8r8a8_srgb,
        .color_space = .display_p3_nonlinear_ext,
    };
    const other: raw.SurfaceFormatKHR = .{
        .format = .r8g8b8a8_unorm,
        .color_space = .srgb_nonlinear_khr,
    };
    try testing.expectEqual(
        @as(?raw.SurfaceFormatKHR, wrong_space),
        chooseSurfaceFormat(&.{ wrong_space, other }, &default_surface_formats),
    );
    try testing.expectEqual(
        @as(?raw.SurfaceFormatKHR, other),
        chooseSurfaceFormat(&.{ other, wrong_space }, &default_surface_formats),
    );
}

test "choosePresentMode prefers in order and falls back to FIFO" {
    try testing.expectEqual(
        raw.PresentModeKHR.mailbox_khr,
        choosePresentMode(&.{ .fifo_khr, .mailbox_khr, .immediate_khr }, &default_present_modes),
    );
    try testing.expectEqual(
        raw.PresentModeKHR.fifo_khr,
        choosePresentMode(&.{ .fifo_khr, .immediate_khr }, &default_present_modes),
    );
    try testing.expectEqual(
        raw.PresentModeKHR.fifo_khr,
        choosePresentMode(&.{.immediate_khr}, &.{.mailbox_khr}),
    );
    try testing.expectEqual(
        raw.PresentModeKHR.fifo_khr,
        choosePresentMode(&.{}, &default_present_modes),
    );
    try testing.expectEqual(
        raw.PresentModeKHR.immediate_khr,
        choosePresentMode(&.{ .fifo_khr, .mailbox_khr, .immediate_khr }, &.{ .immediate_khr, .mailbox_khr }),
    );
}

test "chooseImageCount clamps, and treats max_image_count == 0 as no limit" {
    var caps = testCaps();

    try testing.expectEqual(@as(u32, 3), chooseImageCount(caps, 1));
    try testing.expectEqual(@as(u32, 4), chooseImageCount(caps, 5));
    try testing.expectEqual(@as(u32, 2), chooseImageCount(caps, 0));

    caps.max_image_count = 0;
    try testing.expectEqual(@as(u32, 3), chooseImageCount(caps, 1));
    try testing.expectEqual(@as(u32, 1002), chooseImageCount(caps, 1000));

    caps.min_image_count = 3;
    caps.max_image_count = 3;
    try testing.expectEqual(@as(u32, 3), chooseImageCount(caps, 1));

    try testing.expectEqual(@as(u32, 3), chooseImageCount(caps, std.math.maxInt(u32)));
    caps.max_image_count = 0;
    try testing.expectEqual(
        @as(u32, std.math.maxInt(u32)),
        chooseImageCount(caps, std.math.maxInt(u32)),
    );
}

test "chooseExtent uses currentExtent when it is not the sentinel" {
    const caps = testCaps();
    try testing.expectEqual(
        raw.Extent2D{ .width = 1280, .height = 720 },
        chooseExtent(caps, .{ .width = 800, .height = 600 }),
    );
}

test "chooseExtent clamps the window extent on the 0xFFFFFFFF sentinel path" {
    var caps = testCaps();
    caps.current_extent = .{ .width = extent_undefined, .height = extent_undefined };

    try testing.expectEqual(
        raw.Extent2D{ .width = 800, .height = 600 },
        chooseExtent(caps, .{ .width = 800, .height = 600 }),
    );
    try testing.expectEqual(
        raw.Extent2D{ .width = 4096, .height = 4096 },
        chooseExtent(caps, .{ .width = 8000, .height = 9000 }),
    );
    try testing.expectEqual(
        raw.Extent2D{ .width = 16, .height = 16 },
        chooseExtent(caps, .{ .width = 0, .height = 1 }),
    );
    try testing.expectEqual(
        raw.Extent2D{ .width = 4096, .height = 16 },
        chooseExtent(caps, .{ .width = 99999, .height = 2 }),
    );

    caps.current_extent = .{ .width = extent_undefined, .height = 720 };
    try testing.expectEqual(
        raw.Extent2D{ .width = extent_undefined, .height = 720 },
        chooseExtent(caps, .{ .width = 800, .height = 600 }),
    );
}

test "chooseCompositeAlpha honours preference order and can fail" {
    try testing.expectEqual(
        @as(?raw.CompositeAlphaFlagsKHR, .{ .opaque_khr = true }),
        chooseCompositeAlpha(
            .{ .opaque_khr = true, .inherit_khr = true },
            &default_composite_alpha,
        ),
    );
    try testing.expectEqual(
        @as(?raw.CompositeAlphaFlagsKHR, .{ .inherit_khr = true }),
        chooseCompositeAlpha(.{ .inherit_khr = true }, &default_composite_alpha),
    );
    try testing.expectEqual(
        @as(?raw.CompositeAlphaFlagsKHR, null),
        chooseCompositeAlpha(.{ .pre_multiplied_khr = true }, &default_composite_alpha),
    );
    const both: raw.CompositeAlphaFlagsKHR = .{ .opaque_khr = true, .inherit_khr = true };
    try testing.expectEqual(
        @as(?raw.CompositeAlphaFlagsKHR, null),
        chooseCompositeAlpha(.{ .opaque_khr = true }, &.{both}),
    );
    try testing.expectEqual(
        @as(?raw.CompositeAlphaFlagsKHR, both),
        chooseCompositeAlpha(both, &.{both}),
    );
}

test "compositeAlphaBit round-trips the bit pattern" {
    try testing.expectEqual(
        @as(u32, 1),
        @as(u32, @bitCast(compositeAlphaBit(.{ .opaque_khr = true }))),
    );
    try testing.expectEqual(
        @as(u32, 8),
        @as(u32, @bitCast(compositeAlphaBit(.{ .inherit_khr = true }))),
    );
}

test "choose assembles the whole policy" {
    const caps = testCaps();
    const formats = [_]raw.SurfaceFormatKHR{
        .{ .format = .b8g8r8a8_unorm, .color_space = .srgb_nonlinear_khr },
        .{ .format = .b8g8r8a8_srgb, .color_space = .srgb_nonlinear_khr },
    };
    const modes = [_]raw.PresentModeKHR{ .fifo_khr, .mailbox_khr };

    const choice = try choose(.{}, caps, &formats, &modes, .{ .width = 800, .height = 600 });
    try testing.expectEqual(raw.Format.b8g8r8a8_srgb, choice.surface_format.format);
    try testing.expectEqual(raw.ColorSpaceKHR.srgb_nonlinear_khr, choice.surface_format.color_space);
    try testing.expectEqual(raw.PresentModeKHR.mailbox_khr, choice.present_mode);
    try testing.expectEqual(@as(u32, 3), choice.image_count);
    try testing.expectEqual(raw.Extent2D{ .width = 1280, .height = 720 }, choice.extent);
    try testing.expectEqual(raw.CompositeAlphaFlagsKHR{ .opaque_khr = true }, choice.composite_alpha);
    try testing.expectEqual(caps.current_transform, choice.pre_transform);
}

test "choose reports its three failure modes" {
    const caps = testCaps();
    const formats = [_]raw.SurfaceFormatKHR{
        .{ .format = .b8g8r8a8_srgb, .color_space = .srgb_nonlinear_khr },
    };
    const modes = [_]raw.PresentModeKHR{.fifo_khr};
    const window: raw.Extent2D = .{ .width = 800, .height = 600 };

    try testing.expectError(
        error.NoSurfaceFormats,
        choose(.{}, caps, &.{}, &modes, window),
    );
    try testing.expectError(
        error.NoCompositeAlpha,
        choose(.{ .composite_alpha = &.{.{ .post_multiplied_khr = true }} }, caps, &formats, &modes, window),
    );

    var minimised = caps;
    minimised.current_extent = .{ .width = 0, .height = 0 };
    try testing.expectError(
        error.ZeroExtent,
        choose(.{}, minimised, &formats, &modes, window),
    );
}

test "createInfo carries the choice and the house policy" {
    const caps = testCaps();
    const formats = [_]raw.SurfaceFormatKHR{
        .{ .format = .b8g8r8a8_srgb, .color_space = .srgb_nonlinear_khr },
    };
    const modes = [_]raw.PresentModeKHR{.fifo_khr};
    const choice = try choose(.{}, caps, &formats, &modes, .{ .width = 800, .height = 600 });

    const surface: raw.SurfaceKHR = @enumFromInt(0xabcd);
    const old: raw.SwapchainKHR = @enumFromInt(0x1234);
    const info = createInfo(surface, choice, .{}, old);

    try testing.expectEqual(raw.StructureType.swapchain_create_info_khr, info.s_type);
    try testing.expectEqual(surface, info.surface);
    try testing.expectEqual(old, info.old_swapchain);
    try testing.expectEqual(choice.image_count, info.min_image_count);
    try testing.expectEqual(choice.surface_format.format, info.image_format);
    try testing.expectEqual(choice.surface_format.color_space, info.image_color_space);
    try testing.expectEqual(choice.extent, info.image_extent);
    try testing.expectEqual(choice.present_mode, info.present_mode);
    try testing.expectEqual(choice.pre_transform, info.pre_transform);
    try testing.expectEqual(raw.SharingMode.exclusive, info.image_sharing_mode);
    try testing.expectEqual(@as(u32, 0), info.queue_family_index_count);
    try testing.expectEqual(@as(?[*]const u32, null), info.p_queue_family_indices);
    try testing.expectEqual(@as(u32, 1), info.image_array_layers);
    try testing.expectEqual(raw.TRUE, info.clipped);
    try testing.expectEqual(raw.ImageUsageFlags{ .color_attachment = true }, info.image_usage);

    const info2 = createInfo(surface, choice, .{
        .clipped = false,
        .image_array_layers = 2,
        .image_usage = .{ .color_attachment = true, .transfer_dst = true },
    }, .null_handle);
    try testing.expectEqual(raw.FALSE, info2.clipped);
    try testing.expectEqual(@as(u32, 2), info2.image_array_layers);
    try testing.expect(info2.image_usage.transfer_dst);
    try testing.expectEqual(raw.SwapchainKHR.null_handle, info2.old_swapchain);
}

const test_config: features.Config = .{
    .api_version = .@"1_0",
    .extensions = &.{ .khr_surface, .khr_swapchain },
};

fn deviceEntryPointsTypeCheck() void {
    const PhysicalDevice = wrappers.PhysicalDevice(test_config);
    const Device = wrappers.Device(test_config);
    const Queue = wrappers.Queue(test_config);

    const pd: PhysicalDevice = undefined;
    const device: Device = undefined;
    const queue: Queue = undefined;
    const gpa: Allocator = undefined;
    const surface: raw.SurfaceKHR = .null_handle;
    const prefs: Preferences = .{};
    const window: raw.Extent2D = .{ .width = 1, .height = 1 };

    var sc = create(gpa, pd, device, surface, prefs, window, .null_handle) catch unreachable;
    recreate(&sc, gpa, pd, device, surface, prefs, window) catch unreachable;
    _ = acquireNextImage(device, &sc, 0, .null_handle, .null_handle) catch unreachable;
    _ = present(queue, &sc, 0, &.{}) catch unreachable;
    sc.deinit(gpa, device, prefs);
}

test "device-facing entry points compile" {
    _ = &deviceEntryPointsTypeCheck;
}
