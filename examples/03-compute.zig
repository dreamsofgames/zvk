//! Example 03: an end-to-end GPU compute dispatch computing `c[i] = a[i] + b[i]`
//! over three host-visible storage buffers, with the SPIR-V shader assembled at
//! comptime by this file, and the result read back and checked against the CPU.

const std = @import("std");
const zvk = @import("zvk");
const raw = zvk.raw;
const wrappers = zvk.wrappers;

const cfg: zvk.Config = .{ .api_version = .@"1_0" };

const BaseWrapper = wrappers.BaseWrapper(cfg);
const Instance = wrappers.Instance(cfg);
const PhysicalDevice = wrappers.PhysicalDevice(cfg);
const Device = wrappers.Device(cfg);
const Queue = wrappers.Queue(cfg);
const CommandBuffer = wrappers.CommandBuffer(cfg);

const local_size: u32 = 64;

const element_count: u32 = 1024;

comptime {
    std.debug.assert(element_count % local_size == 0);
}

const group_count: u32 = element_count / local_size;

const buffer_bytes: raw.DeviceSize = @as(raw.DeviceSize, element_count) * @sizeOf(f32);

const fence_timeout_ns: u64 = 5_000_000_000;

const spv = struct {
    const magic: u32 = 0x0723_0203;
    const version_1_0: u32 = 0x0001_0000;

    const op = struct {
        const memory_model = 14;
        const entry_point = 15;
        const execution_mode = 16;
        const capability = 17;
        const type_void = 19;
        const type_int = 21;
        const type_float = 22;
        const type_vector = 23;
        const type_runtime_array = 29;
        const type_struct = 30;
        const type_pointer = 32;
        const type_function = 33;
        const constant = 43;
        const function = 54;
        const function_end = 56;
        const variable = 59;
        const load = 61;
        const store = 62;
        const access_chain = 65;
        const decorate = 71;
        const member_decorate = 72;
        const composite_extract = 81;
        const f_add = 129;
        const label = 248;
        const @"return" = 253;
    };

    const capability = struct {
        const shader = 1;
    };

    const addressing_model = struct {
        const logical = 0;
    };

    const memory_model = struct {
        const glsl450 = 1;
    };

    const execution_model = struct {
        const gl_compute = 5;
    };

    const execution_mode = struct {
        const local_size = 17;
    };

    const storage_class = struct {
        const input = 1;
        const uniform = 2;
    };

    const decoration = struct {
        const buffer_block = 3;
        const array_stride = 6;
        const built_in = 11;
        const binding = 33;
        const descriptor_set = 34;
        const offset = 35;
    };

    const built_in = struct {
        const global_invocation_id = 28;
    };

    const function_control = struct {
        const none = 0;
    };
};

const id = struct {
    const type_void = 1;
    const type_fn_void = 2;
    const type_float = 3;
    const type_uint = 4;
    const type_uvec3 = 5;
    const type_ptr_input_uvec3 = 6;
    const gid = 7;
    const type_runtime_array_float = 8;
    const type_buffer_struct = 9;
    const type_ptr_uniform_buffer = 10;
    const buf_a = 11;
    const buf_b = 12;
    const buf_c = 13;
    const type_ptr_uniform_float = 14;
    const uint_0 = 15;

    const main = 16;
    const entry_label = 17;
    const gid_value = 18;
    const index = 19;
    const ptr_a_i = 20;
    const val_a = 21;
    const ptr_b_i = 22;
    const val_b = 23;
    const sum = 24;
    const ptr_c_i = 25;

    const bound = 26;
};

const Assembler = struct {
    words: [512]u32 = undefined,
    len: usize = 0,

    fn word(self: *Assembler, w: u32) void {
        self.words[self.len] = w;
        self.len += 1;
    }

    fn inst(self: *Assembler, opcode: u32, operands: []const u32) void {
        self.word((@as(u32, @intCast(operands.len + 1)) << 16) | opcode);
        for (operands) |o| self.word(o);
    }

    fn instString(
        self: *Assembler,
        opcode: u32,
        before: []const u32,
        text: []const u8,
        after: []const u32,
    ) void {
        const string_words = text.len / 4 + 1;
        const total = 1 + before.len + string_words + after.len;
        self.word((@as(u32, @intCast(total)) << 16) | opcode);
        for (before) |o| self.word(o);
        for (0..string_words) |w| {
            var packed_word: u32 = 0;
            for (0..4) |b| {
                const i = w * 4 + b;
                if (i < text.len) packed_word |= @as(u32, text[i]) << @intCast(b * 8);
            }
            self.word(packed_word);
        }
        for (after) |o| self.word(o);
    }
};

const shader_spv = blk: {
    @setEvalBranchQuota(100_000);
    const op = spv.op;
    var a: Assembler = .{};

    a.word(spv.magic);
    a.word(spv.version_1_0);
    a.word(0);
    a.word(id.bound);
    a.word(0);

    a.inst(op.capability, &.{spv.capability.shader});
    a.inst(op.memory_model, &.{ spv.addressing_model.logical, spv.memory_model.glsl450 });

    a.instString(op.entry_point, &.{ spv.execution_model.gl_compute, id.main }, "main", &.{id.gid});

    a.inst(op.execution_mode, &.{ id.main, spv.execution_mode.local_size, local_size, 1, 1 });

    a.inst(op.decorate, &.{ id.gid, spv.decoration.built_in, spv.built_in.global_invocation_id });
    a.inst(op.decorate, &.{ id.type_runtime_array_float, spv.decoration.array_stride, 4 });
    a.inst(op.member_decorate, &.{ id.type_buffer_struct, 0, spv.decoration.offset, 0 });
    a.inst(op.decorate, &.{ id.type_buffer_struct, spv.decoration.buffer_block });

    for ([_]u32{ id.buf_a, id.buf_b, id.buf_c }, 0..) |buf, binding| {
        a.inst(op.decorate, &.{ buf, spv.decoration.descriptor_set, 0 });
        a.inst(op.decorate, &.{ buf, spv.decoration.binding, @intCast(binding) });
    }

    a.inst(op.type_void, &.{id.type_void});
    a.inst(op.type_function, &.{ id.type_fn_void, id.type_void });
    a.inst(op.type_float, &.{ id.type_float, 32 });
    a.inst(op.type_int, &.{ id.type_uint, 32, 0 });
    a.inst(op.type_vector, &.{ id.type_uvec3, id.type_uint, 3 });

    a.inst(op.type_pointer, &.{ id.type_ptr_input_uvec3, spv.storage_class.input, id.type_uvec3 });
    a.inst(op.variable, &.{ id.type_ptr_input_uvec3, id.gid, spv.storage_class.input });

    a.inst(op.type_runtime_array, &.{ id.type_runtime_array_float, id.type_float });
    a.inst(op.type_struct, &.{ id.type_buffer_struct, id.type_runtime_array_float });
    a.inst(op.type_pointer, &.{
        id.type_ptr_uniform_buffer,
        spv.storage_class.uniform,
        id.type_buffer_struct,
    });

    a.inst(op.variable, &.{ id.type_ptr_uniform_buffer, id.buf_a, spv.storage_class.uniform });
    a.inst(op.variable, &.{ id.type_ptr_uniform_buffer, id.buf_b, spv.storage_class.uniform });
    a.inst(op.variable, &.{ id.type_ptr_uniform_buffer, id.buf_c, spv.storage_class.uniform });

    a.inst(op.type_pointer, &.{
        id.type_ptr_uniform_float,
        spv.storage_class.uniform,
        id.type_float,
    });
    a.inst(op.constant, &.{ id.type_uint, id.uint_0, 0 });

    a.inst(op.function, &.{
        id.type_void,
        id.main,
        spv.function_control.none,
        id.type_fn_void,
    });
    a.inst(op.label, &.{id.entry_label});

    a.inst(op.load, &.{ id.type_uvec3, id.gid_value, id.gid });
    a.inst(op.composite_extract, &.{ id.type_uint, id.index, id.gid_value, 0 });

    a.inst(op.access_chain, &.{ id.type_ptr_uniform_float, id.ptr_a_i, id.buf_a, id.uint_0, id.index });
    a.inst(op.load, &.{ id.type_float, id.val_a, id.ptr_a_i });
    a.inst(op.access_chain, &.{ id.type_ptr_uniform_float, id.ptr_b_i, id.buf_b, id.uint_0, id.index });
    a.inst(op.load, &.{ id.type_float, id.val_b, id.ptr_b_i });
    a.inst(op.f_add, &.{ id.type_float, id.sum, id.val_a, id.val_b });
    a.inst(op.access_chain, &.{ id.type_ptr_uniform_float, id.ptr_c_i, id.buf_c, id.uint_0, id.index });
    a.inst(op.store, &.{ id.ptr_c_i, id.sum });

    a.inst(op.@"return", &.{});
    a.inst(op.function_end, &.{});

    break :blk a.words[0..a.len].*;
};

fn inputA(i: u32) f32 {
    return @as(f32, @floatFromInt(i)) * 1.5 + 0.25;
}

fn inputB(i: u32) f32 {
    return 1000.0 - @as(f32, @floatFromInt(i)) * 0.25;
}

const c_sentinel: f32 = -12345.0;

const Unavailable = error.Unavailable;

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    var stdout_buffer: [4096]u8 = undefined;
    var stdout_file = std.Io.File.stdout().writerStreaming(io, &stdout_buffer);
    const out = &stdout_file.interface;
    defer out.flush() catch {};

    run(gpa, out) catch |err| switch (err) {
        error.Unavailable => {},
        else => return err,
    };
}

fn unavailable(out: *std.Io.Writer, what: []const u8) anyerror {
    try out.print("SKIP: {s}\n", .{what});
    return Unavailable;
}

fn run(gpa: std.mem.Allocator, out: *std.Io.Writer) !void {
    try out.print(
        \\zvk example 03 — GPU vector add, c[i] = a[i] + b[i]
        \\  elements     : {d}
        \\  local size   : {d}
        \\  workgroups   : {d}
        \\  SPIR-V       : {d} words ({d} bytes), assembled at comptime, version 1.0
        \\
        \\
    , .{ element_count, local_size, group_count, shader_spv.len, shader_spv.len * 4 });

    var loader = zvk.Loader.init() catch
        return unavailable(out, "no Vulkan loader could be opened (is libvulkan.so.1 installed?)");
    defer loader.deinit();

    const base_table = zvk.BaseDispatch(cfg).load(loader.get_instance_proc_addr) catch
        return unavailable(out, "the Vulkan loader exports no global commands");
    const base = BaseWrapper.init(&base_table);

    const app: raw.ApplicationInfo = .{
        .p_application_name = "zvk-03-compute",
        .application_version = 0,
        .p_engine_name = "zvk",
        .engine_version = 0,
        .api_version = zvk.ApiVersion.@"1_0".apiVersion(),
    };
    const instance_ci: raw.InstanceCreateInfo = .{ .p_application_info = &app };

    const instance_handle = base.createInstance(&instance_ci, null) catch |err| switch (err) {
        error.IncompatibleDriver,
        error.InitializationFailed,
        error.ExtensionNotPresent,
        error.LayerNotPresent,
        => return unavailable(out, "no usable Vulkan driver behind the loader"),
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
    defer instance.destroyInstance(null);

    const physical_devices = try instance.enumeratePhysicalDevicesAlloc(gpa);
    defer gpa.free(physical_devices);
    if (physical_devices.len == 0) return unavailable(out, "no physical devices");

    var chosen_pd: ?raw.PhysicalDevice = null;
    var chosen_family: u32 = 0;
    for (physical_devices) |handle| {
        const pd = PhysicalDevice.init(handle, &instance_dispatch);
        const families = try pd.getPhysicalDeviceQueueFamilyPropertiesAlloc(gpa);
        defer gpa.free(families);
        for (families, 0..) |f, i| {
            if (f.queue_count == 0) continue;
            if (f.queue_flags.compute) {
                chosen_pd = handle;
                chosen_family = @intCast(i);
                break;
            }
        }
        if (chosen_pd != null) break;
    }
    const pd_handle = chosen_pd orelse return unavailable(out, "no queue family supports compute");
    const physical_device = PhysicalDevice.init(pd_handle, &instance_dispatch);

    const props = physical_device.getPhysicalDeviceProperties();
    const device_name: [*:0]const u8 = @ptrCast(&props.device_name);
    try out.print("device: {s} (queue family {d})\n\n", .{ device_name, chosen_family });

    const priorities = [_]f32{1.0};
    const queue_infos = [_]raw.DeviceQueueCreateInfo{.{
        .queue_family_index = chosen_family,
        .queue_count = 1,
        .p_queue_priorities = &priorities,
    }};
    const device_ci: raw.DeviceCreateInfo = .{
        .queue_create_info_count = queue_infos.len,
        .p_queue_create_infos = &queue_infos,
    };
    const device_handle = physical_device.createDevice(&device_ci, null) catch |err| switch (err) {
        error.InitializationFailed,
        error.ExtensionNotPresent,
        error.FeatureNotPresent,
        error.TooManyObjects,
        => return unavailable(out, "the driver refused device creation"),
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
    defer device.destroyDevice(null);
    defer device.deviceWaitIdle() catch {};

    const queue_handle = device.getDeviceQueue(chosen_family, 0);
    if (queue_handle == .null_handle) return unavailable(out, "the driver returned a null queue");
    const queue = Queue.init(queue_handle, &device_dispatch);

    const memory_properties = physical_device.getPhysicalDeviceMemoryProperties();

    const host_visible: raw.MemoryPropertyFlags = .{ .host_visible = true, .host_coherent = true };
    const storage_usage: raw.BufferUsageFlags = .{ .storage_buffer = true };

    const buf_a = createBoundBuffer(device, &memory_properties, buffer_bytes, storage_usage, host_visible) catch
        return unavailable(out, "no memory type can back a host-visible storage buffer");
    defer buf_a.deinit(device);

    const buf_b = try createBoundBuffer(device, &memory_properties, buffer_bytes, storage_usage, host_visible);
    defer buf_b.deinit(device);

    const buf_c = try createBoundBuffer(device, &memory_properties, buffer_bytes, storage_usage, host_visible);
    defer buf_c.deinit(device);

    {
        const a_ptr = try mapFloats(device, buf_a.memory);
        defer device.unmapMemory(buf_a.memory);
        const b_ptr = try mapFloats(device, buf_b.memory);
        defer device.unmapMemory(buf_b.memory);
        const c_ptr = try mapFloats(device, buf_c.memory);
        defer device.unmapMemory(buf_c.memory);

        for (0..element_count) |i| {
            a_ptr[i] = inputA(@intCast(i));
            b_ptr[i] = inputB(@intCast(i));
            c_ptr[i] = c_sentinel;
        }
    }

    const shader_ci: raw.ShaderModuleCreateInfo = .{
        .code_size = shader_spv.len * @sizeOf(u32),
        .p_code = &shader_spv,
    };
    const shader_module = device.createShaderModule(&shader_ci, null) catch |err| {
        try out.print("FAIL: the driver rejected the hand-assembled SPIR-V module: {s}\n", .{@errorName(err)});
        return err;
    };
    defer device.destroyShaderModule(shader_module, null);

    const layout_bindings = [_]raw.DescriptorSetLayoutBinding{
        .{ .binding = 0, .descriptor_type = .storage_buffer, .descriptor_count = 1, .stage_flags = .{ .compute = true } },
        .{ .binding = 1, .descriptor_type = .storage_buffer, .descriptor_count = 1, .stage_flags = .{ .compute = true } },
        .{ .binding = 2, .descriptor_type = .storage_buffer, .descriptor_count = 1, .stage_flags = .{ .compute = true } },
    };
    const set_layout_ci: raw.DescriptorSetLayoutCreateInfo = .{
        .binding_count = layout_bindings.len,
        .p_bindings = &layout_bindings,
    };
    const set_layout = try device.createDescriptorSetLayout(&set_layout_ci, null);
    defer device.destroyDescriptorSetLayout(set_layout, null);

    const pool_sizes = [_]raw.DescriptorPoolSize{
        .{ .type = .storage_buffer, .descriptor_count = layout_bindings.len },
    };
    const pool_ci: raw.DescriptorPoolCreateInfo = .{
        .max_sets = 1,
        .pool_size_count = pool_sizes.len,
        .p_pool_sizes = &pool_sizes,
    };
    const descriptor_pool = try device.createDescriptorPool(&pool_ci, null);
    defer device.destroyDescriptorPool(descriptor_pool, null);

    var descriptor_sets: [1]raw.DescriptorSet = undefined;
    const set_layouts = [_]raw.DescriptorSetLayout{set_layout};
    const set_ai: raw.DescriptorSetAllocateInfo = .{
        .descriptor_pool = descriptor_pool,
        .descriptor_set_count = set_layouts.len,
        .p_set_layouts = &set_layouts,
    };
    try device.allocateDescriptorSets(&set_ai, &descriptor_sets);
    const descriptor_set = descriptor_sets[0];

    const buffer_infos = [_]raw.DescriptorBufferInfo{
        .{ .buffer = buf_a.buffer, .offset = 0, .range = raw.WHOLE_SIZE },
        .{ .buffer = buf_b.buffer, .offset = 0, .range = raw.WHOLE_SIZE },
        .{ .buffer = buf_c.buffer, .offset = 0, .range = raw.WHOLE_SIZE },
    };
    var writes: [3]raw.WriteDescriptorSet = undefined;
    for (&writes, 0..) |*w, i| {
        w.* = .{
            .dst_set = descriptor_set,
            .dst_binding = @intCast(i),
            .dst_array_element = 0,
            .descriptor_count = 1,
            .descriptor_type = .storage_buffer,
            .p_buffer_info = buffer_infos[i .. i + 1].ptr,
        };
    }
    device.updateDescriptorSets(&writes, &.{});

    const pipeline_layout_ci: raw.PipelineLayoutCreateInfo = .{
        .set_layout_count = set_layouts.len,
        .p_set_layouts = &set_layouts,
    };
    const pipeline_layout = try device.createPipelineLayout(&pipeline_layout_ci, null);
    defer device.destroyPipelineLayout(pipeline_layout, null);

    const pipeline_cis = [_]raw.ComputePipelineCreateInfo{.{
        .stage = .{
            .stage = .{ .compute = true },
            .module = shader_module,
            .p_name = "main",
        },
        .layout = pipeline_layout,
        .base_pipeline_index = -1,
    }};
    var pipelines: [1]raw.Pipeline = undefined;
    _ = device.createComputePipelines(.null_handle, &pipeline_cis, &pipelines, null) catch |err| {
        try out.print("FAIL: compute pipeline creation rejected the SPIR-V: {s}\n", .{@errorName(err)});
        return err;
    };
    const pipeline = pipelines[0];
    defer device.destroyPipeline(pipeline, null);

    const pool_ci_cmd: raw.CommandPoolCreateInfo = .{ .queue_family_index = chosen_family };
    const command_pool = try device.createCommandPool(&pool_ci_cmd, null);
    defer device.destroyCommandPool(command_pool, null);

    var command_buffers: [1]raw.CommandBuffer = undefined;
    const cb_ai: raw.CommandBufferAllocateInfo = .{
        .command_pool = command_pool,
        .level = .primary,
        .command_buffer_count = command_buffers.len,
    };
    try device.allocateCommandBuffers(&cb_ai, &command_buffers);
    defer device.freeCommandBuffers(command_pool, &command_buffers);

    const fence_ci: raw.FenceCreateInfo = .{};
    const fence = try device.createFence(&fence_ci, null);
    defer device.destroyFence(fence, null);

    const cb = CommandBuffer.init(command_buffers[0], &device_dispatch);
    const begin: raw.CommandBufferBeginInfo = .{ .flags = .{ .one_time_submit = true } };
    try cb.beginCommandBuffer(&begin);

    cb.cmdBindPipeline(.compute, pipeline);
    cb.cmdBindDescriptorSets(
        .compute,
        pipeline_layout,
        0,
        &.{descriptor_set},
        &.{},
    );

    cb.cmdDispatch(group_count, 1, 1);

    cb.cmdPipelineBarrier(
        .{ .compute_shader = true },
        .{ .host = true },
        .{},
        &.{.{
            .src_access_mask = .{ .shader_write = true },
            .dst_access_mask = .{ .host_read = true },
        }},
        &.{},
        &.{},
    );

    try cb.endCommandBuffer();

    const submits = [_]raw.SubmitInfo{.{
        .command_buffer_count = command_buffers.len,
        .p_command_buffers = &command_buffers,
    }};
    try queue.queueSubmit(&submits, fence);

    const status = try device.waitForFences(&.{fence}, true, fence_timeout_ns);
    if (status != .success) {
        try out.print("FAIL: the dispatch did not complete within {d} ns\n", .{fence_timeout_ns});
        return error.DispatchTimeout;
    }

    const c_ptr = try mapFloats(device, buf_c.memory);
    defer device.unmapMemory(buf_c.memory);

    try device.invalidateMappedMemoryRanges(&.{.{
        .memory = buf_c.memory,
        .offset = 0,
        .size = raw.WHOLE_SIZE,
    }});

    const tolerance: f32 = 1e-3;
    var mismatches: u32 = 0;
    var first_bad: ?u32 = null;
    var worst: f32 = 0;
    for (0..element_count) |i| {
        const idx: u32 = @intCast(i);
        const expected = inputA(idx) + inputB(idx);
        const diff = @abs(c_ptr[i] - expected);
        if (diff > worst) worst = diff;
        if (!(diff <= tolerance)) {
            mismatches += 1;
            if (first_bad == null) first_bad = idx;
        }
    }

    try out.print("samples (i, a, b, gpu c, expected):\n", .{});
    for ([_]u32{ 0, 1, 63, 64, 512, element_count - 1 }) |i| {
        try out.print("  [{d:>4}]  {d:>10.3} + {d:>10.3} = {d:>10.3}   (expected {d:>10.3})\n", .{
            i,
            inputA(i),
            inputB(i),
            c_ptr[i],
            inputA(i) + inputB(i),
        });
    }

    try out.print("\nmax absolute error: {d}\n", .{worst});
    if (mismatches == 0) {
        try out.print("PASS: all {d} elements match the host-computed sum.\n", .{element_count});
    } else {
        try out.print(
            "FAIL: {d}/{d} elements differ; first bad index {d} (gpu {d}, expected {d})\n",
            .{
                mismatches,
                element_count,
                first_bad.?,
                c_ptr[first_bad.?],
                inputA(first_bad.?) + inputB(first_bad.?),
            },
        );
        return error.WrongResult;
    }
}

const BoundBuffer = struct {
    buffer: raw.Buffer,
    memory: raw.DeviceMemory,

    fn deinit(self: BoundBuffer, device: Device) void {
        device.freeMemory(self.memory, null);
        device.destroyBuffer(self.buffer, null);
    }
};

fn createBoundBuffer(
    device: Device,
    memory_properties: *const raw.PhysicalDeviceMemoryProperties,
    size: raw.DeviceSize,
    usage: raw.BufferUsageFlags,
    required: raw.MemoryPropertyFlags,
) !BoundBuffer {
    const bci: raw.BufferCreateInfo = .{
        .size = size,
        .usage = usage,
        .sharing_mode = .exclusive,
    };
    const buffer = try device.createBuffer(&bci, null);
    errdefer device.destroyBuffer(buffer, null);

    const reqs = device.getBufferMemoryRequirements(buffer);
    const type_index = findMemoryType(memory_properties, reqs.memory_type_bits, required) orelse
        return error.NoSuitableMemoryType;

    const mai: raw.MemoryAllocateInfo = .{
        .allocation_size = reqs.size,
        .memory_type_index = type_index,
    };
    const memory = try device.allocateMemory(&mai, null);
    errdefer device.freeMemory(memory, null);

    try device.bindBufferMemory(buffer, memory, 0);
    return .{ .buffer = buffer, .memory = memory };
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
        const allowed = (type_bits & (@as(u32, 1) << @intCast(i))) != 0;
        const flags: u32 = @bitCast(props.memory_types[i].property_flags);
        if (allowed and (flags & required_bits) == required_bits) return i;
    }
    return null;
}

fn mapFloats(device: Device, memory: raw.DeviceMemory) ![*]f32 {
    const mapped = try device.mapMemory(memory, 0, raw.WHOLE_SIZE, .{});
    return @ptrCast(@alignCast(mapped));
}
