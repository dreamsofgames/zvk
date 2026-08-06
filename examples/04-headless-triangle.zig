//! Example 04: a coloured triangle rendered through the full graphics pipeline
//! with no window system — into an offscreen image, using comptime-assembled
//! SPIR-V and no vertex buffer, then copied to host memory and written as a PPM.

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

const width: u32 = 256;
const height: u32 = 256;
const bytes_per_pixel: u32 = 4;
const readback_size: usize = @as(usize, width) * height * bytes_per_pixel;

const clear_colour = [4]f32{ 0.1, 0.1, 0.15, 1.0 };

const fence_timeout_ns: u64 = 10_000_000_000;

const Op = enum(u16) {
    memory_model = 14,
    entry_point = 15,
    execution_mode = 16,
    capability = 17,
    type_void = 19,
    type_int = 21,
    type_float = 22,
    type_vector = 23,
    type_array = 28,
    type_pointer = 32,
    type_function = 33,
    constant = 43,
    constant_composite = 44,
    function = 54,
    function_end = 56,
    variable = 59,
    load = 61,
    store = 62,
    access_chain = 65,
    decorate = 71,
    composite_construct = 80,
    composite_extract = 81,
    label = 248,
    ret = 253,
};

const exec_model_vertex: u32 = 0;
const exec_model_fragment: u32 = 4;
const exec_mode_origin_upper_left: u32 = 7;
const cap_shader: u32 = 1;
const addressing_logical: u32 = 0;
const memory_model_glsl450: u32 = 1;
const sc_input: u32 = 1;
const sc_output: u32 = 3;
const sc_private: u32 = 6;
const dec_builtin: u32 = 11;
const dec_location: u32 = 30;
const builtin_position: u32 = 0;
const builtin_vertex_index: u32 = 42;
const function_control_none: u32 = 0;

const Assembler = struct {
    words: [256]u32 = undefined,
    len: usize = 0,

    fn word(a: *Assembler, w: u32) void {
        a.words[a.len] = w;
        a.len += 1;
    }

    fn header(a: *Assembler, bound: u32) void {
        a.word(0x07230203);
        a.word(0x0001_0000);
        a.word(0);
        a.word(bound);
        a.word(0);
    }

    fn inst(a: *Assembler, opcode: Op, operands: []const u32) void {
        const word_count: u32 = @intCast(operands.len + 1);
        a.word((word_count << 16) | @intFromEnum(opcode));
        for (operands) |w| a.word(w);
    }

    fn f32Bits(x: f32) u32 {
        return @bitCast(x);
    }
};

fn strWordCount(comptime s: []const u8) usize {
    return (s.len + 4) / 4;
}

fn strWords(comptime s: []const u8) [strWordCount(s)]u32 {
    var out: [strWordCount(s)]u32 = @splat(0);
    for (s, 0..) |c, i| out[i / 4] |= @as(u32, c) << @intCast(8 * (i % 4));
    return out;
}

const vertex_spirv = blk: {
    @setEvalBranchQuota(10_000);

    const id_void = 1;
    const id_fn_void = 2;
    const id_f32 = 3;
    const id_v4f = 4;
    const id_v3f = 5;
    const id_i32 = 6;
    const id_u32 = 7;
    const id_u32_3 = 8;
    const id_arr_v4 = 9;
    const id_arr_v3 = 10;
    const id_ptr_out_v4 = 11;
    const id_ptr_out_v3 = 12;
    const id_ptr_in_i32 = 13;
    const id_ptr_priv_arr_v4 = 14;
    const id_ptr_priv_arr_v3 = 15;
    const id_ptr_priv_v4 = 16;
    const id_ptr_priv_v3 = 17;
    const id_f_0 = 18;
    const id_f_1 = 19;
    const id_f_pos = 20;
    const id_f_neg = 21;
    const id_p0 = 22;
    const id_p1 = 23;
    const id_p2 = 24;
    const id_c0 = 25;
    const id_c1 = 26;
    const id_c2 = 27;
    const id_positions_init = 28;
    const id_colours_init = 29;
    const id_positions = 30;
    const id_colours = 31;
    const id_out_position = 32;
    const id_out_colour = 33;
    const id_in_vertex_index = 34;
    const id_main = 35;
    const id_entry_label = 36;
    const id_index = 37;
    const id_pos_ptr = 38;
    const id_pos_val = 39;
    const id_col_ptr = 40;
    const id_col_val = 41;
    const bound = 42;

    var a: Assembler = .{};
    a.header(bound);

    a.inst(.capability, &.{cap_shader});
    a.inst(.memory_model, &.{ addressing_logical, memory_model_glsl450 });

    a.inst(.entry_point, &([_]u32{ exec_model_vertex, id_main } ++
        strWords("main") ++
        [_]u32{ id_out_position, id_out_colour, id_in_vertex_index }));

    a.inst(.decorate, &.{ id_out_position, dec_builtin, builtin_position });
    a.inst(.decorate, &.{ id_in_vertex_index, dec_builtin, builtin_vertex_index });
    a.inst(.decorate, &.{ id_out_colour, dec_location, 0 });

    a.inst(.type_void, &.{id_void});
    a.inst(.type_function, &.{ id_fn_void, id_void });
    a.inst(.type_float, &.{ id_f32, 32 });
    a.inst(.type_vector, &.{ id_v4f, id_f32, 4 });
    a.inst(.type_vector, &.{ id_v3f, id_f32, 3 });
    a.inst(.type_int, &.{ id_i32, 32, 1 });
    a.inst(.type_int, &.{ id_u32, 32, 0 });
    a.inst(.constant, &.{ id_u32, id_u32_3, 3 });
    a.inst(.type_array, &.{ id_arr_v4, id_v4f, id_u32_3 });
    a.inst(.type_array, &.{ id_arr_v3, id_v3f, id_u32_3 });
    a.inst(.type_pointer, &.{ id_ptr_out_v4, sc_output, id_v4f });
    a.inst(.type_pointer, &.{ id_ptr_out_v3, sc_output, id_v3f });
    a.inst(.type_pointer, &.{ id_ptr_in_i32, sc_input, id_i32 });
    a.inst(.type_pointer, &.{ id_ptr_priv_arr_v4, sc_private, id_arr_v4 });
    a.inst(.type_pointer, &.{ id_ptr_priv_arr_v3, sc_private, id_arr_v3 });
    a.inst(.type_pointer, &.{ id_ptr_priv_v4, sc_private, id_v4f });
    a.inst(.type_pointer, &.{ id_ptr_priv_v3, sc_private, id_v3f });

    a.inst(.constant, &.{ id_f32, id_f_0, Assembler.f32Bits(0.0) });
    a.inst(.constant, &.{ id_f32, id_f_1, Assembler.f32Bits(1.0) });
    a.inst(.constant, &.{ id_f32, id_f_pos, Assembler.f32Bits(0.75) });
    a.inst(.constant, &.{ id_f32, id_f_neg, Assembler.f32Bits(-0.75) });

    a.inst(.constant_composite, &.{ id_v4f, id_p0, id_f_0, id_f_neg, id_f_0, id_f_1 });
    a.inst(.constant_composite, &.{ id_v4f, id_p1, id_f_pos, id_f_pos, id_f_0, id_f_1 });
    a.inst(.constant_composite, &.{ id_v4f, id_p2, id_f_neg, id_f_pos, id_f_0, id_f_1 });
    a.inst(.constant_composite, &.{ id_v3f, id_c0, id_f_1, id_f_0, id_f_0 });
    a.inst(.constant_composite, &.{ id_v3f, id_c1, id_f_0, id_f_1, id_f_0 });
    a.inst(.constant_composite, &.{ id_v3f, id_c2, id_f_0, id_f_0, id_f_1 });
    a.inst(.constant_composite, &.{ id_arr_v4, id_positions_init, id_p0, id_p1, id_p2 });
    a.inst(.constant_composite, &.{ id_arr_v3, id_colours_init, id_c0, id_c1, id_c2 });

    a.inst(.variable, &.{ id_ptr_priv_arr_v4, id_positions, sc_private, id_positions_init });
    a.inst(.variable, &.{ id_ptr_priv_arr_v3, id_colours, sc_private, id_colours_init });
    a.inst(.variable, &.{ id_ptr_out_v4, id_out_position, sc_output });
    a.inst(.variable, &.{ id_ptr_out_v3, id_out_colour, sc_output });
    a.inst(.variable, &.{ id_ptr_in_i32, id_in_vertex_index, sc_input });

    a.inst(.function, &.{ id_void, id_main, function_control_none, id_fn_void });
    a.inst(.label, &.{id_entry_label});
    a.inst(.load, &.{ id_i32, id_index, id_in_vertex_index });
    a.inst(.access_chain, &.{ id_ptr_priv_v4, id_pos_ptr, id_positions, id_index });
    a.inst(.load, &.{ id_v4f, id_pos_val, id_pos_ptr });
    a.inst(.store, &.{ id_out_position, id_pos_val });
    a.inst(.access_chain, &.{ id_ptr_priv_v3, id_col_ptr, id_colours, id_index });
    a.inst(.load, &.{ id_v3f, id_col_val, id_col_ptr });
    a.inst(.store, &.{ id_out_colour, id_col_val });
    a.inst(.ret, &.{});
    a.inst(.function_end, &.{});

    const n = a.len;
    break :blk a.words[0..n].*;
};

const fragment_spirv = blk: {
    @setEvalBranchQuota(10_000);

    const id_void = 1;
    const id_fn_void = 2;
    const id_f32 = 3;
    const id_v3f = 4;
    const id_v4f = 5;
    const id_ptr_in_v3 = 6;
    const id_ptr_out_v4 = 7;
    const id_f_1 = 8;
    const id_in_colour = 9;
    const id_out_colour = 10;
    const id_main = 11;
    const id_entry_label = 12;
    const id_colour = 13;
    const id_r = 14;
    const id_g = 15;
    const id_b = 16;
    const id_rgba = 17;
    const bound = 18;

    var a: Assembler = .{};
    a.header(bound);

    a.inst(.capability, &.{cap_shader});
    a.inst(.memory_model, &.{ addressing_logical, memory_model_glsl450 });
    a.inst(.entry_point, &([_]u32{ exec_model_fragment, id_main } ++
        strWords("main") ++
        [_]u32{ id_in_colour, id_out_colour }));
    a.inst(.execution_mode, &.{ id_main, exec_mode_origin_upper_left });

    a.inst(.decorate, &.{ id_in_colour, dec_location, 0 });
    a.inst(.decorate, &.{ id_out_colour, dec_location, 0 });

    a.inst(.type_void, &.{id_void});
    a.inst(.type_function, &.{ id_fn_void, id_void });
    a.inst(.type_float, &.{ id_f32, 32 });
    a.inst(.type_vector, &.{ id_v3f, id_f32, 3 });
    a.inst(.type_vector, &.{ id_v4f, id_f32, 4 });
    a.inst(.type_pointer, &.{ id_ptr_in_v3, sc_input, id_v3f });
    a.inst(.type_pointer, &.{ id_ptr_out_v4, sc_output, id_v4f });
    a.inst(.constant, &.{ id_f32, id_f_1, Assembler.f32Bits(1.0) });
    a.inst(.variable, &.{ id_ptr_in_v3, id_in_colour, sc_input });
    a.inst(.variable, &.{ id_ptr_out_v4, id_out_colour, sc_output });

    a.inst(.function, &.{ id_void, id_main, function_control_none, id_fn_void });
    a.inst(.label, &.{id_entry_label});
    a.inst(.load, &.{ id_v3f, id_colour, id_in_colour });
    a.inst(.composite_extract, &.{ id_f32, id_r, id_colour, 0 });
    a.inst(.composite_extract, &.{ id_f32, id_g, id_colour, 1 });
    a.inst(.composite_extract, &.{ id_f32, id_b, id_colour, 2 });
    a.inst(.composite_construct, &.{ id_v4f, id_rgba, id_r, id_g, id_b, id_f_1 });
    a.inst(.store, &.{ id_out_colour, id_rgba });
    a.inst(.ret, &.{});
    a.inst(.function_end, &.{});

    const n = a.len;
    break :blk a.words[0..n].*;
};

const Ctx = struct {
    loader: zvk.Loader,
    instance_dispatch: zvk.InstanceDispatch(cfg),
    device_dispatch: zvk.DeviceDispatch(cfg),

    instance_handle: raw.Instance,
    physical_device_handle: raw.PhysicalDevice,
    device_handle: raw.Device,
    queue_handle: raw.Queue,

    queue_family: u32,
    memory_properties: raw.PhysicalDeviceMemoryProperties,
    device_name: [raw.MAX_PHYSICAL_DEVICE_NAME_SIZE]u8,

    fn instance(self: *const Ctx) Instance {
        return Instance.init(self.instance_handle, &self.instance_dispatch);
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

fn unavailable(out: *std.Io.Writer, comptime what: []const u8) anyerror {
    out.print("SKIP: " ++ what ++ "\n", .{}) catch {};
    return error.VulkanUnavailable;
}

fn boot(gpa: std.mem.Allocator, out: *std.Io.Writer) !Ctx {
    var loader = zvk.Loader.init() catch
        return unavailable(out, "no Vulkan loader could be opened");
    errdefer loader.deinit();

    const base = zvk.BaseDispatch(cfg).load(loader.get_instance_proc_addr) catch
        return unavailable(out, "the loader exports no global commands");
    const bw = BaseWrapper.init(&base);

    const app: raw.ApplicationInfo = .{
        .p_application_name = "zvk-headless-triangle",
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
        => return unavailable(out, "no usable ICD behind the loader"),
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
    if (physical_devices.len == 0) return unavailable(out, "the ICD reports no physical devices");

    var chosen_pd: ?raw.PhysicalDevice = null;
    var chosen_family: u32 = 0;
    for (physical_devices) |handle| {
        const pd = PhysicalDevice.init(handle, &instance_dispatch);
        const families = try pd.getPhysicalDeviceQueueFamilyPropertiesAlloc(gpa);
        defer gpa.free(families);
        for (families, 0..) |f, i| {
            if (f.queue_count == 0) continue;
            if (f.queue_flags.graphics) {
                chosen_pd = handle;
                chosen_family = @intCast(i);
                break;
            }
        }
        if (chosen_pd != null) break;
    }
    const pd_handle = chosen_pd orelse
        return unavailable(out, "no queue family on any device supports graphics");
    const physical_device = PhysicalDevice.init(pd_handle, &instance_dispatch);

    const fmt_props = physical_device.getPhysicalDeviceFormatProperties(.r8g8b8a8_unorm);
    if (!fmt_props.optimal_tiling_features.color_attachment)
        return unavailable(out, "R8G8B8A8_UNORM is not a colour attachment format here");

    const priorities = [_]f32{1.0};
    const queue_infos = [_]raw.DeviceQueueCreateInfo{.{
        .queue_family_index = chosen_family,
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
        => return unavailable(out, "device creation refused by the driver"),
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

    const queue_handle = device.getDeviceQueue(chosen_family, 0);
    if (queue_handle == .null_handle) return unavailable(out, "the driver returned a null queue");

    const props = physical_device.getPhysicalDeviceProperties();

    return .{
        .loader = loader,
        .instance_dispatch = instance_dispatch,
        .device_dispatch = device_dispatch,
        .instance_handle = instance_handle,
        .physical_device_handle = pd_handle,
        .device_handle = device_handle,
        .queue_handle = queue_handle,
        .queue_family = chosen_family,
        .memory_properties = physical_device.getPhysicalDeviceMemoryProperties(),
        .device_name = props.device_name,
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
        if (is_required_type and (flags & required_bits) == required_bits) return i;
    }
    return null;
}

fn render(ctx: *const Ctx, pixels: []u8) !void {
    std.debug.assert(pixels.len == readback_size);
    const device = ctx.device();

    const ici: raw.ImageCreateInfo = .{
        .image_type = .@"2d",
        .format = .r8g8b8a8_unorm,
        .extent = .{ .width = width, .height = height, .depth = 1 },
        .mip_levels = 1,
        .array_layers = 1,
        .samples = .{ .@"1" = true },
        .tiling = .optimal,
        .usage = .{ .color_attachment = true, .transfer_src = true },
        .sharing_mode = .exclusive,
        .initial_layout = .undefined,
    };
    const image = try device.createImage(&ici, null);
    defer device.destroyImage(image, null);

    const image_reqs = device.getImageMemoryRequirements(image);
    const image_type_index = findMemoryType(
        &ctx.memory_properties,
        image_reqs.memory_type_bits,
        .{ .device_local = true },
    ) orelse findMemoryType(&ctx.memory_properties, image_reqs.memory_type_bits, .{}) orelse
        return error.NoSuitableImageMemoryType;

    const image_memory = try device.allocateMemory(&.{
        .allocation_size = image_reqs.size,
        .memory_type_index = image_type_index,
    }, null);
    defer device.freeMemory(image_memory, null);
    try device.bindImageMemory(image, image_memory, 0);

    const view = try device.createImageView(&.{
        .image = image,
        .view_type = .@"2d",
        .format = .r8g8b8a8_unorm,
        .components = .{ .r = .identity, .g = .identity, .b = .identity, .a = .identity },
        .subresource_range = .{
            .aspect_mask = .{ .color = true },
            .base_mip_level = 0,
            .level_count = 1,
            .base_array_layer = 0,
            .layer_count = 1,
        },
    }, null);
    defer device.destroyImageView(view, null);

    const buffer = try device.createBuffer(&.{
        .size = readback_size,
        .usage = .{ .transfer_dst = true },
        .sharing_mode = .exclusive,
    }, null);
    defer device.destroyBuffer(buffer, null);

    const buf_reqs = device.getBufferMemoryRequirements(buffer);
    const buf_type_index = findMemoryType(
        &ctx.memory_properties,
        buf_reqs.memory_type_bits,
        .{ .host_visible = true, .host_coherent = true },
    ) orelse return error.NoHostVisibleMemoryType;

    const buffer_memory = try device.allocateMemory(&.{
        .allocation_size = buf_reqs.size,
        .memory_type_index = buf_type_index,
    }, null);
    defer device.freeMemory(buffer_memory, null);
    try device.bindBufferMemory(buffer, buffer_memory, 0);

    const attachments = [_]raw.AttachmentDescription{.{
        .format = .r8g8b8a8_unorm,
        .samples = .{ .@"1" = true },
        .load_op = .clear,
        .store_op = .store,
        .stencil_load_op = .dont_care,
        .stencil_store_op = .dont_care,
        .initial_layout = .undefined,
        .final_layout = .transfer_src_optimal,
    }};

    const colour_refs = [_]raw.AttachmentReference{.{
        .attachment = 0,
        .layout = .color_attachment_optimal,
    }};
    const subpasses = [_]raw.SubpassDescription{.{
        .pipeline_bind_point = .graphics,
        .color_attachment_count = colour_refs.len,
        .p_color_attachments = &colour_refs,
    }};

    const dependencies = [_]raw.SubpassDependency{
        .{
            .src_subpass = raw.SUBPASS_EXTERNAL,
            .dst_subpass = 0,
            .src_stage_mask = .{ .color_attachment_output = true },
            .dst_stage_mask = .{ .color_attachment_output = true },
            .src_access_mask = .{},
            .dst_access_mask = .{ .color_attachment_write = true },
        },
        .{
            .src_subpass = 0,
            .dst_subpass = raw.SUBPASS_EXTERNAL,
            .src_stage_mask = .{ .color_attachment_output = true },
            .dst_stage_mask = .{ .transfer = true },
            .src_access_mask = .{ .color_attachment_write = true },
            .dst_access_mask = .{ .transfer_read = true },
        },
    };

    const render_pass = try device.createRenderPass(&.{
        .attachment_count = attachments.len,
        .p_attachments = &attachments,
        .subpass_count = subpasses.len,
        .p_subpasses = &subpasses,
        .dependency_count = dependencies.len,
        .p_dependencies = &dependencies,
    }, null);
    defer device.destroyRenderPass(render_pass, null);

    const framebuffer_views = [_]raw.ImageView{view};
    const framebuffer = try device.createFramebuffer(&.{
        .render_pass = render_pass,
        .attachment_count = framebuffer_views.len,
        .p_attachments = &framebuffer_views,
        .width = width,
        .height = height,
        .layers = 1,
    }, null);
    defer device.destroyFramebuffer(framebuffer, null);

    const vert_module = device.createShaderModule(&.{
        .code_size = @sizeOf(@TypeOf(vertex_spirv)),
        .p_code = &vertex_spirv,
    }, null) catch |err| return switch (err) {
        error.InvalidShaderNV => error.VertexShaderRejected,
        else => err,
    };
    defer device.destroyShaderModule(vert_module, null);

    const frag_module = device.createShaderModule(&.{
        .code_size = @sizeOf(@TypeOf(fragment_spirv)),
        .p_code = &fragment_spirv,
    }, null) catch |err| return switch (err) {
        error.InvalidShaderNV => error.FragmentShaderRejected,
        else => err,
    };
    defer device.destroyShaderModule(frag_module, null);

    const pipeline_layout = try device.createPipelineLayout(&.{}, null);
    defer device.destroyPipelineLayout(pipeline_layout, null);

    const stages = [_]raw.PipelineShaderStageCreateInfo{
        .{ .stage = .{ .vertex = true }, .module = vert_module, .p_name = "main" },
        .{ .stage = .{ .fragment = true }, .module = frag_module, .p_name = "main" },
    };

    const vertex_input: raw.PipelineVertexInputStateCreateInfo = .{};

    const input_assembly: raw.PipelineInputAssemblyStateCreateInfo = .{
        .topology = .triangle_list,
        .primitive_restart_enable = raw.FALSE,
    };

    const viewports = [_]raw.Viewport{.{
        .x = 0,
        .y = 0,
        .width = @floatFromInt(width),
        .height = @floatFromInt(height),
        .min_depth = 0,
        .max_depth = 1,
    }};
    const scissors = [_]raw.Rect2D{.{
        .offset = .{ .x = 0, .y = 0 },
        .extent = .{ .width = width, .height = height },
    }};
    const viewport_state: raw.PipelineViewportStateCreateInfo = .{
        .viewport_count = viewports.len,
        .p_viewports = &viewports,
        .scissor_count = scissors.len,
        .p_scissors = &scissors,
    };

    const rasterization: raw.PipelineRasterizationStateCreateInfo = .{
        .depth_clamp_enable = raw.FALSE,
        .rasterizer_discard_enable = raw.FALSE,
        .polygon_mode = .fill,
        .cull_mode = .{},
        .front_face = .counter_clockwise,
        .depth_bias_enable = raw.FALSE,
        .depth_bias_constant_factor = 0,
        .depth_bias_clamp = 0,
        .depth_bias_slope_factor = 0,
        .line_width = 1,
    };

    const multisample: raw.PipelineMultisampleStateCreateInfo = .{
        .rasterization_samples = .{ .@"1" = true },
        .sample_shading_enable = raw.FALSE,
        .min_sample_shading = 0,
        .p_sample_mask = null,
        .alpha_to_coverage_enable = raw.FALSE,
        .alpha_to_one_enable = raw.FALSE,
    };

    const blend_attachments = [_]raw.PipelineColorBlendAttachmentState{.{
        .blend_enable = raw.FALSE,
        .src_color_blend_factor = .one,
        .dst_color_blend_factor = .zero,
        .color_blend_op = .add,
        .src_alpha_blend_factor = .one,
        .dst_alpha_blend_factor = .zero,
        .alpha_blend_op = .add,
        .color_write_mask = .{ .r = true, .g = true, .b = true, .a = true },
    }};
    const colour_blend: raw.PipelineColorBlendStateCreateInfo = .{
        .logic_op_enable = raw.FALSE,
        .logic_op = .copy,
        .attachment_count = blend_attachments.len,
        .p_attachments = &blend_attachments,
        .blend_constants = .{ 0, 0, 0, 0 },
    };

    const pipeline_infos = [_]raw.GraphicsPipelineCreateInfo{.{
        .stage_count = stages.len,
        .p_stages = &stages,
        .p_vertex_input_state = &vertex_input,
        .p_input_assembly_state = &input_assembly,
        .p_viewport_state = &viewport_state,
        .p_rasterization_state = &rasterization,
        .p_multisample_state = &multisample,
        .p_depth_stencil_state = null,
        .p_color_blend_state = &colour_blend,
        .p_dynamic_state = null,
        .layout = pipeline_layout,
        .render_pass = render_pass,
        .subpass = 0,
        .base_pipeline_handle = .null_handle,
        .base_pipeline_index = -1,
    }};
    var pipelines: [1]raw.Pipeline = undefined;
    const pipeline_status = device.createGraphicsPipelines(
        .null_handle,
        &pipeline_infos,
        &pipelines,
        null,
    ) catch |err| return switch (err) {
        error.InvalidShaderNV => error.PipelineRejectedShaders,
        else => err,
    };
    if (pipeline_status != .success) return error.PipelineCreationIncomplete;
    const pipeline = pipelines[0];
    defer device.destroyPipeline(pipeline, null);

    const pool = try device.createCommandPool(&.{
        .flags = .{},
        .queue_family_index = ctx.queue_family,
    }, null);
    defer device.destroyCommandPool(pool, null);

    var command_buffers: [1]raw.CommandBuffer = undefined;
    try device.allocateCommandBuffers(&.{
        .command_pool = pool,
        .level = .primary,
        .command_buffer_count = command_buffers.len,
    }, &command_buffers);
    defer device.freeCommandBuffers(pool, &command_buffers);

    const fence = try device.createFence(&.{}, null);
    defer device.destroyFence(fence, null);

    const cb = CommandBuffer.init(command_buffers[0], &ctx.device_dispatch);
    try cb.beginCommandBuffer(&.{ .flags = .{ .one_time_submit = true } });

    const clear_values = [_]raw.ClearValue{.{ .color = .{ .float32 = clear_colour } }};
    cb.cmdBeginRenderPass(&.{
        .render_pass = render_pass,
        .framebuffer = framebuffer,
        .render_area = .{
            .offset = .{ .x = 0, .y = 0 },
            .extent = .{ .width = width, .height = height },
        },
        .clear_value_count = clear_values.len,
        .p_clear_values = &clear_values,
    }, .@"inline");

    cb.cmdBindPipeline(.graphics, pipeline);
    cb.cmdDraw(3, 1, 0, 0);

    cb.cmdEndRenderPass();

    const copy_regions = [_]raw.BufferImageCopy{.{
        .buffer_offset = 0,
        .buffer_row_length = 0,
        .buffer_image_height = 0,
        .image_subresource = .{
            .aspect_mask = .{ .color = true },
            .mip_level = 0,
            .base_array_layer = 0,
            .layer_count = 1,
        },
        .image_offset = .{ .x = 0, .y = 0, .z = 0 },
        .image_extent = .{ .width = width, .height = height, .depth = 1 },
    }};
    cb.cmdCopyImageToBuffer(image, .transfer_src_optimal, buffer, &copy_regions);

    cb.cmdPipelineBarrier(
        .{ .transfer = true },
        .{ .host = true },
        .{},
        &.{.{
            .src_access_mask = .{ .transfer_write = true },
            .dst_access_mask = .{ .host_read = true },
        }},
        &.{},
        &.{},
    );

    try cb.endCommandBuffer();

    const submit_buffers = [_]raw.CommandBuffer{command_buffers[0]};
    try ctx.queue().queueSubmit(&.{.{
        .command_buffer_count = submit_buffers.len,
        .p_command_buffers = &submit_buffers,
    }}, fence);

    const wait_status = try device.waitForFences(&.{fence}, true, fence_timeout_ns);
    if (wait_status != .success) return error.FenceWaitTimedOut;

    const mapped = try device.mapMemory(buffer_memory, 0, raw.WHOLE_SIZE, .{});
    defer device.unmapMemory(buffer_memory);

    try device.invalidateMappedMemoryRanges(&.{.{
        .memory = buffer_memory,
        .offset = 0,
        .size = raw.WHOLE_SIZE,
    }});

    const src: [*]const u8 = @ptrCast(mapped);
    @memcpy(pixels, src[0..pixels.len]);
}

const Rgba = struct { r: u8, g: u8, b: u8, a: u8 };

fn pixelAt(pixels: []const u8, x: u32, y: u32) Rgba {
    const i = (@as(usize, y) * width + x) * bytes_per_pixel;
    return .{ .r = pixels[i], .g = pixels[i + 1], .b = pixels[i + 2], .a = pixels[i + 3] };
}

fn near(actual: u8, expected: u8, tolerance: u8) bool {
    const delta = @as(i32, actual) - @as(i32, expected);
    return @abs(delta) <= tolerance;
}

fn clearByte(comptime component: usize) u8 {
    return @intFromFloat(@round(clear_colour[component] * 255.0));
}

fn writePpm(gpa: std.mem.Allocator, io: std.Io, path: []const u8, pixels: []const u8) !void {
    var header_buf: [64]u8 = undefined;
    const header = try std.fmt.bufPrint(&header_buf, "P6\n{d} {d}\n255\n", .{ width, height });

    const pixel_count = @as(usize, width) * height;
    const file_bytes = try gpa.alloc(u8, header.len + pixel_count * 3);
    defer gpa.free(file_bytes);

    @memcpy(file_bytes[0..header.len], header);
    for (0..pixel_count) |i| {
        file_bytes[header.len + i * 3 + 0] = pixels[i * 4 + 0];
        file_bytes[header.len + i * 3 + 1] = pixels[i * 4 + 1];
        file_bytes[header.len + i * 3 + 2] = pixels[i * 4 + 2];
    }

    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = path, .data = file_bytes });
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    var stdout_buffer: [4096]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writerStreaming(io, &stdout_buffer);
    const out = &stdout_writer.interface;
    defer out.flush() catch {};

    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const path: []const u8 = if (args.len > 1) args[1] else "triangle.ppm";

    try out.print(
        \\zvk example 04 — headless triangle
        \\  {d}x{d} R8G8B8A8_UNORM; no surface, no swapchain, no window system
        \\  vertex SPIR-V:   {d} words / {d} bytes, hand-assembled, SPIR-V 1.0
        \\  fragment SPIR-V: {d} words / {d} bytes, hand-assembled, SPIR-V 1.0
        \\
    , .{
        width,
        height,
        vertex_spirv.len,
        @sizeOf(@TypeOf(vertex_spirv)),
        fragment_spirv.len,
        @sizeOf(@TypeOf(fragment_spirv)),
    });

    var ctx = boot(gpa, out) catch |err| switch (err) {
        error.VulkanUnavailable => {
            try out.print("  nothing to do — exiting successfully\n", .{});
            return;
        },
        else => return err,
    };
    defer ctx.deinit();

    const name: [*:0]const u8 = @ptrCast(&ctx.device_name);
    try out.print("  device: {s} (graphics queue family {d})\n", .{
        std.mem.span(name),
        ctx.queue_family,
    });

    const pixels = try gpa.alloc(u8, readback_size);
    defer gpa.free(pixels);

    try render(&ctx, pixels);
    try out.print("  rendered and read back {d} bytes\n", .{pixels.len});

    try writePpm(gpa, io, path, pixels);
    try out.print("  wrote {s}\n", .{path});

    const centre = pixelAt(pixels, width / 2, height / 2);
    const corners = [_]Rgba{
        pixelAt(pixels, 0, 0),
        pixelAt(pixels, width - 1, 0),
        pixelAt(pixels, 0, height - 1),
        pixelAt(pixels, width - 1, height - 1),
    };
    const lower_right = pixelAt(pixels, (width * 5) / 8, (height * 3) / 4);

    try out.print(
        \\
        \\  sample pixels (r, g, b, a)
        \\    centre      ({d:>3},{d:>3},{d:>3},{d:>3})   expected ~(127, 65, 63,255)
        \\    lower-right ({d:>3},{d:>3},{d:>3},{d:>3})   expected green-dominant
        \\    corner 0,0  ({d:>3},{d:>3},{d:>3},{d:>3})   expected  ({d:>3},{d:>3},{d:>3},255) = clear
        \\
    , .{
        centre.r,      centre.g,      centre.b,      centre.a,
        lower_right.r, lower_right.g, lower_right.b, lower_right.a,
        corners[0].r,  corners[0].g,  corners[0].b,  corners[0].a,
        clearByte(0),  clearByte(1),  clearByte(2),
    });

    var ok = true;
    if (!near(centre.r, 127, 16) or !near(centre.g, 65, 16) or
        !near(centre.b, 63, 16) or centre.a != 255)
    {
        try out.print("    ! centre pixel is not the expected barycentric mix\n", .{});
        ok = false;
    }
    if (!(lower_right.g > lower_right.r and lower_right.g > lower_right.b)) {
        try out.print("    ! lower-right pixel is not green-dominant\n", .{});
        ok = false;
    }
    for (corners, 0..) |c, i| {
        if (!near(c.r, clearByte(0), 4) or !near(c.g, clearByte(1), 4) or
            !near(c.b, clearByte(2), 4) or c.a != 255)
        {
            try out.print("    ! corner {d} is not the clear colour\n", .{i});
            ok = false;
        }
    }

    if (!ok) {
        try out.print("\nFAIL\n", .{});
        try out.flush();
        return error.PixelVerificationFailed;
    }
    try out.print("\nPASS\n", .{});
}
