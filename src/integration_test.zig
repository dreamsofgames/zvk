//! Live integration tests against a real Vulkan ICD, covering the parts of Layer
//! 1 that do work on the device: two-call enumeration, memory properties, host
//! events, the command-buffer and fence lifecycle, and a buffer copy verified by
//! readback. Skips cleanly when no driver is present.

const std = @import("std");
const zvk = @import("zvk.zig");
const raw = zvk.raw;
const wrappers = zvk.wrappers;

const cfg: zvk.Config = .{ .api_version = .@"1_0" };

const BaseWrapper = wrappers.BaseWrapper(cfg);
const Instance = wrappers.Instance(cfg);
const PhysicalDevice = wrappers.PhysicalDevice(cfg);
const Device = wrappers.Device(cfg);
const Queue = wrappers.Queue(cfg);
const CommandBuffer = wrappers.CommandBuffer(cfg);

const fence_timeout_ns: u64 = 5_000_000_000;

const Ctx = struct {
    loader: zvk.Loader,
    instance_dispatch: zvk.InstanceDispatch(cfg),
    device_dispatch: zvk.DeviceDispatch(cfg),

    instance_handle: raw.Instance,
    physical_device_handle: raw.PhysicalDevice,
    device_handle: raw.Device,
    queue_handle: raw.Queue,

    queue_family: u32,
    queue_flags: raw.QueueFlags,
    memory_properties: raw.PhysicalDeviceMemoryProperties,
    non_coherent_atom_size: raw.DeviceSize,

    fn instance(self: *const Ctx) Instance {
        return Instance.init(self.instance_handle, &self.instance_dispatch);
    }
    fn physicalDevice(self: *const Ctx) PhysicalDevice {
        return PhysicalDevice.init(self.physical_device_handle, &self.instance_dispatch);
    }
    fn device(self: *const Ctx) Device {
        return Device.init(self.device_handle, &self.device_dispatch);
    }
    fn queue(self: *const Ctx) Queue {
        return Queue.init(self.queue_handle, &self.device_dispatch);
    }

    fn deinit(self: *Ctx) void {
        self.device().deviceWaitIdle() catch {};
        self.device().destroyDevice(null);
        self.instance().destroyInstance(null);
        self.loader.deinit();
        self.* = undefined;
    }
};

const require_icd = @import("test_options").integration;

fn unavailable(comptime what: []const u8) anyerror {
    if (require_icd) {
        std.debug.print(
            "\nintegration: required but unavailable: {s}\n" ++
                "  (-Dintegration was passed, so this is a failure rather than a skip)\n",
            .{what},
        );
        return error.VulkanUnavailable;
    }
    return error.SkipZigTest;
}

fn boot(gpa: std.mem.Allocator) !Ctx {
    var loader = zvk.Loader.init() catch return unavailable("no Vulkan loader");
    errdefer loader.deinit();

    const base = zvk.BaseDispatch(cfg).load(loader.get_instance_proc_addr) catch
        return unavailable("loader exports no global commands");
    const bw = BaseWrapper.init(&base);

    const app: raw.ApplicationInfo = .{
        .p_application_name = "zvk-integration",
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
        => return unavailable("no usable ICD behind the loader"),
        else => return err,
    };

    var instance_dispatch = zvk.InstanceDispatch(cfg).load(
        instance_handle,
        loader.get_instance_proc_addr,
    ) catch |err| {
        if (loader.get_instance_proc_addr(instance_handle, "vkDestroyInstance")) |p| {
            const pfn: raw.PfnDestroyInstance = @ptrCast(p);
            pfn(instance_handle, null);
        }
        return err;
    };
    const instance = Instance.init(instance_handle, &instance_dispatch);
    errdefer instance.destroyInstance(null);

    const physical_devices = try instance.enumeratePhysicalDevicesAlloc(gpa);
    defer gpa.free(physical_devices);
    if (physical_devices.len == 0) return unavailable("no physical devices");

    const Pick = struct { pd: raw.PhysicalDevice, family: u32, flags: raw.QueueFlags };
    var pick: ?Pick = null;
    for (physical_devices) |handle| {
        const pd = PhysicalDevice.init(handle, &instance_dispatch);
        const families = try pd.getPhysicalDeviceQueueFamilyPropertiesAlloc(gpa);
        defer gpa.free(families);
        for (families, 0..) |f, i| {
            if (f.queue_count == 0) continue;
            if (f.queue_flags.graphics or f.queue_flags.compute) {
                pick = .{ .pd = handle, .family = @intCast(i), .flags = f.queue_flags };
                break;
            }
        }
        if (pick != null) break;
    }
    const chosen = pick orelse return unavailable("no graphics/compute queue family");

    const physical_device = PhysicalDevice.init(chosen.pd, &instance_dispatch);

    const priorities = [_]f32{1.0};
    const queue_infos = [_]raw.DeviceQueueCreateInfo{.{
        .queue_family_index = chosen.family,
        .queue_count = 1,
        .p_queue_priorities = &priorities,
    }};
    const dci: raw.DeviceCreateInfo = .{
        .queue_create_info_count = queue_infos.len,
        .p_queue_create_infos = &queue_infos,
    };
    const device_handle = physical_device.createDevice(&dci, null) catch |err| switch (err) {
        error.InitializationFailed,
        error.ExtensionNotPresent,
        error.FeatureNotPresent,
        error.TooManyObjects,
        => return unavailable("device creation refused by the driver"),
        else => return err,
    };

    var device_dispatch = zvk.DeviceDispatch(cfg).load(
        device_handle,
        instance_dispatch.table.getDeviceProcAddr.?,
    ) catch |err| {
        if (instance_dispatch.table.getDeviceProcAddr.?(device_handle, "vkDestroyDevice")) |p| {
            const pfn: raw.PfnDestroyDevice = @ptrCast(p);
            pfn(device_handle, null);
        }
        return err;
    };
    const device = Device.init(device_handle, &device_dispatch);
    errdefer device.destroyDevice(null);

    const queue_handle = device.getDeviceQueue(chosen.family, 0);
    if (queue_handle == .null_handle) return unavailable("driver returned a null queue");

    return .{
        .loader = loader,
        .instance_dispatch = instance_dispatch,
        .device_dispatch = device_dispatch,
        .instance_handle = instance_handle,
        .physical_device_handle = chosen.pd,
        .device_handle = device_handle,
        .queue_handle = queue_handle,
        .queue_family = chosen.family,
        .queue_flags = chosen.flags,
        .memory_properties = physical_device.getPhysicalDeviceMemoryProperties(),
        .non_coherent_atom_size = physical_device.getPhysicalDeviceProperties()
            .limits.non_coherent_atom_size,
    };
}

fn findMemoryType(
    props: *const raw.PhysicalDeviceMemoryProperties,
    type_bits: u32,
    required: raw.MemoryPropertyFlags,
) ?u32 {
    const required_bits: u32 = @bitCast(required);
    const count = @min(props.memory_type_count, raw.MAX_MEMORY_TYPES);
    var i: u32 = 0;
    while (i < count) : (i += 1) {
        const is_required_type = (type_bits & (@as(u32, 1) << @intCast(i))) != 0;
        const flags: u32 = @bitCast(props.memory_types[i].property_flags);
        const has_required_properties = (flags & required_bits) == required_bits;
        if (is_required_type and has_required_properties) return i;
    }
    return null;
}

const BoundBuffer = struct {
    buffer: raw.Buffer,
    memory: raw.DeviceMemory,
    allocation_size: raw.DeviceSize,
    size: raw.DeviceSize,

    fn deinit(self: BoundBuffer, device: Device) void {
        device.freeMemory(self.memory, null);
        device.destroyBuffer(self.buffer, null);
    }
};

fn createBoundBuffer(
    ctx: *const Ctx,
    size: raw.DeviceSize,
    usage: raw.BufferUsageFlags,
    required: raw.MemoryPropertyFlags,
) !BoundBuffer {
    const device = ctx.device();

    const bci: raw.BufferCreateInfo = .{
        .size = size,
        .usage = usage,
        .sharing_mode = .exclusive,
    };
    const buffer = try device.createBuffer(&bci, null);
    errdefer device.destroyBuffer(buffer, null);

    const reqs = device.getBufferMemoryRequirements(buffer);
    const type_index = findMemoryType(&ctx.memory_properties, reqs.memory_type_bits, required) orelse
        return error.SkipZigTest;

    const mai: raw.MemoryAllocateInfo = .{
        .allocation_size = reqs.size,
        .memory_type_index = type_index,
    };
    const memory = device.allocateMemory(&mai, null) catch |err| switch (err) {
        error.OutOfDeviceMemory, error.OutOfHostMemory => return error.SkipZigTest,
        else => return err,
    };
    errdefer device.freeMemory(memory, null);

    try device.bindBufferMemory(buffer, memory, 0);

    return .{
        .buffer = buffer,
        .memory = memory,
        .allocation_size = reqs.size,
        .size = size,
    };
}

const Recorder = struct {
    pool: raw.CommandPool,
    command_buffer: raw.CommandBuffer,
    fence: raw.Fence,

    fn init(ctx: *const Ctx) !Recorder {
        const device = ctx.device();

        const cpci: raw.CommandPoolCreateInfo = .{
            .flags = .{ .reset_command_buffer = true },
            .queue_family_index = ctx.queue_family,
        };
        const pool = try device.createCommandPool(&cpci, null);
        errdefer device.destroyCommandPool(pool, null);

        var buffers: [1]raw.CommandBuffer = undefined;
        const cbai: raw.CommandBufferAllocateInfo = .{
            .command_pool = pool,
            .level = .primary,
            .command_buffer_count = buffers.len,
        };
        try device.allocateCommandBuffers(&cbai, &buffers);
        errdefer device.freeCommandBuffers(pool, &buffers);

        const fci: raw.FenceCreateInfo = .{};
        const fence = try device.createFence(&fci, null);

        return .{ .pool = pool, .command_buffer = buffers[0], .fence = fence };
    }

    fn cmd(self: Recorder, ctx: *const Ctx) CommandBuffer {
        return CommandBuffer.init(self.command_buffer, &ctx.device_dispatch);
    }

    fn submitAndWait(self: Recorder, ctx: *const Ctx) !void {
        const device = ctx.device();
        const command_buffers = [_]raw.CommandBuffer{self.command_buffer};
        const submits = [_]raw.SubmitInfo{.{
            .command_buffer_count = command_buffers.len,
            .p_command_buffers = &command_buffers,
        }};
        try ctx.queue().queueSubmit(&submits, self.fence);

        const status = try device.waitForFences(&.{self.fence}, true, fence_timeout_ns);
        try std.testing.expectEqual(wrappers.WaitForFencesStatus.success, status);
    }

    fn deinit(self: Recorder, ctx: *const Ctx) void {
        const device = ctx.device();
        device.destroyFence(self.fence, null);
        device.freeCommandBuffers(self.pool, &.{self.command_buffer});
        device.destroyCommandPool(self.pool, null);
    }
};

test "integration: instance extension enumeration drives both halves of the two-call idiom" {
    const gpa = std.testing.allocator;

    var loader = zvk.Loader.init() catch return unavailable("no Vulkan loader");
    defer loader.deinit();

    const base = zvk.BaseDispatch(cfg).load(loader.get_instance_proc_addr) catch
        return unavailable("loader exports no global commands");
    const bw = BaseWrapper.init(&base);

    const all = try bw.enumerateInstanceExtensionPropertiesAlloc(gpa, null);
    defer gpa.free(all);

    if (all.len == 0) return unavailable("loader reports no instance extensions");

    for (all) |ext| {
        const name: [*:0]const u8 = @ptrCast(&ext.extension_name);
        try std.testing.expect(std.mem.len(name) > 0);
        try std.testing.expect(std.mem.len(name) < ext.extension_name.len);
    }

    var small: [1]raw.ExtensionProperties = undefined;
    if (all.len > small.len) {
        const partial = try bw.enumerateInstanceExtensionProperties(null, &small);
        try std.testing.expectEqual(
            wrappers.EnumerateInstanceExtensionPropertiesStatus.incomplete,
            partial.status,
        );
        try std.testing.expectEqual(small.len, partial.value.len);
    }

    const exact = try gpa.alloc(raw.ExtensionProperties, all.len);
    defer gpa.free(exact);
    const full = try bw.enumerateInstanceExtensionProperties(null, exact);
    try std.testing.expectEqual(
        wrappers.EnumerateInstanceExtensionPropertiesStatus.success,
        full.status,
    );
    try std.testing.expectEqual(all.len, full.value.len);
}

test "integration: physical device memory properties satisfy the spec's guarantees" {
    const gpa = std.testing.allocator;
    var ctx = try boot(gpa);
    defer ctx.deinit();

    const props = &ctx.memory_properties;

    try std.testing.expect(props.memory_type_count > 0);
    try std.testing.expect(props.memory_type_count <= raw.MAX_MEMORY_TYPES);
    try std.testing.expect(props.memory_heap_count > 0);
    try std.testing.expect(props.memory_heap_count <= raw.MAX_MEMORY_HEAPS);

    for (props.memory_heaps[0..props.memory_heap_count]) |heap| {
        try std.testing.expect(heap.size > 0);
    }
    for (props.memory_types[0..props.memory_type_count]) |mem_type| {
        try std.testing.expect(mem_type.heap_index < props.memory_heap_count);
    }

    const all_bits: u32 = ~@as(u32, 0);
    try std.testing.expect(findMemoryType(
        props,
        all_bits,
        .{ .host_visible = true, .host_coherent = true },
    ) != null);
    try std.testing.expect(findMemoryType(props, all_bits, .{ .device_local = true }) != null);

    const host_index = findMemoryType(props, all_bits, .{ .host_visible = true }).?;
    const without_that_type = all_bits & ~(@as(u32, 1) << @intCast(host_index));
    if (findMemoryType(props, without_that_type, .{ .host_visible = true })) |other| {
        try std.testing.expect(other != host_index);
    }
    try std.testing.expect(findMemoryType(props, 0, .{}) == null);
}

test "integration: host events reach both vkGetEventStatus success codes" {
    const gpa = std.testing.allocator;
    var ctx = try boot(gpa);
    defer ctx.deinit();

    const device = ctx.device();

    const eci: raw.EventCreateInfo = .{};
    const event = try device.createEvent(&eci, null);
    defer device.destroyEvent(event, null);

    try std.testing.expectEqual(
        wrappers.GetEventStatusStatus.event_reset,
        try device.getEventStatus(event),
    );

    try device.setEvent(event);
    try std.testing.expectEqual(
        wrappers.GetEventStatusStatus.event_set,
        try device.getEventStatus(event),
    );

    try device.resetEvent(event);
    try std.testing.expectEqual(
        wrappers.GetEventStatusStatus.event_reset,
        try device.getEventStatus(event),
    );
}

test "integration: command buffer record, submit, fence wait" {
    const gpa = std.testing.allocator;
    var ctx = try boot(gpa);
    defer ctx.deinit();

    const device = ctx.device();
    const rec = try Recorder.init(&ctx);
    defer rec.deinit(&ctx);

    try std.testing.expectEqual(
        wrappers.WaitForFencesStatus.timeout,
        try device.waitForFences(&.{rec.fence}, true, 0),
    );
    try std.testing.expectEqual(
        wrappers.GetFenceStatusStatus.not_ready,
        try device.getFenceStatus(rec.fence),
    );

    const cb = rec.cmd(&ctx);
    const begin: raw.CommandBufferBeginInfo = .{ .flags = .{ .one_time_submit = true } };
    try cb.beginCommandBuffer(&begin);

    cb.cmdPipelineBarrier(
        .{ .top_of_pipe = true },
        .{ .bottom_of_pipe = true },
        .{},
        &.{},
        &.{},
        &.{},
    );

    try cb.endCommandBuffer();
    try rec.submitAndWait(&ctx);

    try std.testing.expectEqual(
        wrappers.GetFenceStatusStatus.success,
        try device.getFenceStatus(rec.fence),
    );
}

test "integration: vkCmdCopyBuffer moves the bytes we wrote" {
    const gpa = std.testing.allocator;
    var ctx = try boot(gpa);
    defer ctx.deinit();

    const device = ctx.device();
    const byte_count: usize = 256;

    const host_mem: raw.MemoryPropertyFlags = .{ .host_visible = true, .host_coherent = true };

    const src = try createBoundBuffer(&ctx, byte_count, .{ .transfer_src = true }, host_mem);
    defer src.deinit(device);

    const dst = try createBoundBuffer(&ctx, byte_count, .{ .transfer_dst = true }, host_mem);
    defer dst.deinit(device);

    var pattern: [byte_count]u8 = undefined;
    for (&pattern, 0..) |*b, i| b.* = @truncate(i *% 7 +% 13);

    {
        const mapped = try device.mapMemory(src.memory, 0, raw.WHOLE_SIZE, .{});
        defer device.unmapMemory(src.memory);

        const bytes: [*]u8 = @ptrCast(mapped);
        @memcpy(bytes[0..byte_count], &pattern);

        try device.flushMappedMemoryRanges(&.{.{
            .memory = src.memory,
            .offset = 0,
            .size = raw.WHOLE_SIZE,
        }});
    }
    {
        const mapped = try device.mapMemory(dst.memory, 0, raw.WHOLE_SIZE, .{});
        defer device.unmapMemory(dst.memory);
        const bytes: [*]u8 = @ptrCast(mapped);
        @memset(bytes[0..byte_count], 0xAA);
    }

    const rec = try Recorder.init(&ctx);
    defer rec.deinit(&ctx);

    const cb = rec.cmd(&ctx);
    const begin: raw.CommandBufferBeginInfo = .{ .flags = .{ .one_time_submit = true } };
    try cb.beginCommandBuffer(&begin);

    cb.cmdCopyBuffer(src.buffer, dst.buffer, &.{.{
        .src_offset = 0,
        .dst_offset = 0,
        .size = byte_count,
    }});

    cb.cmdPipelineBarrier(
        .{ .transfer = true },
        .{ .host = true },
        .{},
        &.{.{ .src_access_mask = .{ .transfer_write = true }, .dst_access_mask = .{ .host_read = true } }},
        &.{},
        &.{},
    );

    try cb.endCommandBuffer();
    try rec.submitAndWait(&ctx);

    const mapped = try device.mapMemory(dst.memory, 0, raw.WHOLE_SIZE, .{});
    defer device.unmapMemory(dst.memory);

    try device.invalidateMappedMemoryRanges(&.{.{
        .memory = dst.memory,
        .offset = 0,
        .size = raw.WHOLE_SIZE,
    }});

    const got: [*]const u8 = @ptrCast(mapped);
    try std.testing.expectEqualSlices(u8, &pattern, got[0..byte_count]);
}
