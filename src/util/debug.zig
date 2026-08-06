//! Layer 2 support for `VK_EXT_debug_utils`: message severity and type presets,
//! a default callback that routes driver messages to `std.log`, a filled
//! messenger create-info, and an owning `Messenger` handle.

const std = @import("std");
const raw = @import("../generated/raw.zig");
const features = @import("../generated/features.zig");
const wrappers = @import("../generated/wrappers.zig");

const Config = features.Config;

pub const log_scope = .vulkan;

const log = std.log.scoped(log_scope);

pub const severity_all: raw.DebugUtilsMessageSeverityFlagsEXT = .{
    .verbose_ext = true,
    .info_ext = true,
    .warning_ext = true,
    .error_ext = true,
};

pub const severity_warnings_and_errors: raw.DebugUtilsMessageSeverityFlagsEXT = .{
    .warning_ext = true,
    .error_ext = true,
};

pub const types_all: raw.DebugUtilsMessageTypeFlagsEXT = .{
    .general_ext = true,
    .validation_ext = true,
    .performance_ext = true,
    .device_address_binding_ext = true,
};

pub const types_general_and_validation: raw.DebugUtilsMessageTypeFlagsEXT = .{
    .general_ext = true,
    .validation_ext = true,
};

pub fn severityToLogLevel(severity: raw.DebugUtilsMessageSeverityFlagsEXT) std.log.Level {
    if (severity.error_ext) return .err;
    if (severity.warning_ext) return .warn;
    if (severity.info_ext) return .info;
    if (severity.verbose_ext) return .debug;
    return .warn;
}

pub fn severityBitsToFlags(bits: raw.DebugUtilsMessageSeverityFlagBitsEXT) raw.DebugUtilsMessageSeverityFlagsEXT {
    return bits;
}

const type_bit_names = [_][]const u8{ "GENERAL", "VALIDATION", "PERFORMANCE", "ADDRESS_BINDING" };

const type_labels: [1 << type_bit_names.len][]const u8 = blk: {
    var out: [1 << type_bit_names.len][]const u8 = undefined;
    for (0..out.len) |i| {
        var s: []const u8 = "";
        for (type_bit_names, 0..) |name, bit| {
            if (i & (1 << bit) != 0) s = if (s.len == 0) name else s ++ "|" ++ name;
        }
        out[i] = if (s.len == 0) "?" else s;
    }
    break :blk out;
};

pub fn typeLabel(types: raw.DebugUtilsMessageTypeFlagsEXT) []const u8 {
    const bits: u32 = @bitCast(types);
    return type_labels[@as(usize, bits & (type_labels.len - 1))];
}

pub fn defaultCallback(
    severity: raw.DebugUtilsMessageSeverityFlagBitsEXT,
    types: raw.DebugUtilsMessageTypeFlagsEXT,
    data: ?*const raw.DebugUtilsMessengerCallbackDataEXT,
    user_data: ?*anyopaque,
) callconv(.c) raw.Bool32 {
    _ = user_data;

    const level = severityToLogLevel(severityBitsToFlags(severity));
    const kind = typeLabel(types);

    const d = data orelse {
        emit(level, "[{s}] <no callback data>", .{kind});
        return raw.FALSE;
    };

    const id_name: []const u8 = if (d.p_message_id_name) |p| std.mem.span(p) else "<no id>";
    const message: []const u8 = if (d.p_message) |p| std.mem.span(p) else "<no message>";
    const id_number: u32 = @bitCast(d.message_id_number);

    emit(level, "[{s}] {s} (0x{x:0>8}): {s}", .{ kind, id_name, id_number, message });
    return raw.FALSE;
}

fn emit(level: std.log.Level, comptime fmt: []const u8, args: anytype) void {
    switch (level) {
        .err => log.err(fmt, args),
        .warn => log.warn(fmt, args),
        .info => log.info(fmt, args),
        .debug => log.debug(fmt, args),
    }
}

pub const default_callback: raw.PfnDebugUtilsMessengerCallbackEXT = &defaultCallback;

pub fn createInfo(
    severity: raw.DebugUtilsMessageSeverityFlagsEXT,
    types: raw.DebugUtilsMessageTypeFlagsEXT,
    callback: raw.PfnDebugUtilsMessengerCallbackEXT,
    user_data: ?*anyopaque,
) raw.DebugUtilsMessengerCreateInfoEXT {
    return .{
        .message_severity = severity,
        .message_type = types,
        .pfn_user_callback = callback,
        .p_user_data = user_data,
    };
}

pub fn Messenger(comptime cfg: Config) type {
    comptime {
        if (!cfg.has(.ext_debug_utils)) @compileError(
            "zvk: util.debug.Messenger requires VK_EXT_debug_utils — " ++
                "add `.ext_debug_utils` to this Config's `extensions`",
        );
    }

    return struct {
        const Self = @This();

        pub const InstanceProxy = wrappers.Instance(cfg);

        instance: InstanceProxy,
        handle: raw.DebugUtilsMessengerEXT,
        allocation_callbacks: ?*const raw.AllocationCallbacks,

        pub fn create(
            instance: InstanceProxy,
            info: *const raw.DebugUtilsMessengerCreateInfoEXT,
            allocation_callbacks: ?*const raw.AllocationCallbacks,
        ) wrappers.CreateDebugUtilsMessengerEXTError!Self {
            return .{
                .instance = instance,
                .handle = try instance.createDebugUtilsMessengerEXT(info, allocation_callbacks),
                .allocation_callbacks = allocation_callbacks,
            };
        }

        pub fn createDefault(instance: InstanceProxy) wrappers.CreateDebugUtilsMessengerEXTError!Self {
            const info = createInfo(
                severity_warnings_and_errors,
                types_general_and_validation,
                default_callback,
                null,
            );
            return create(instance, &info, null);
        }

        pub fn deinit(self: Self) void {
            self.instance.destroyDebugUtilsMessengerEXT(self.handle, self.allocation_callbacks);
        }
    };
}

const testing = std.testing;

const severity_verbose: u32 = 0x0000_0001;
const severity_info: u32 = 0x0000_0010;
const severity_warning: u32 = 0x0000_0100;
const severity_error: u32 = 0x0000_1000;

const type_general: u32 = 0x0000_0001;
const type_validation: u32 = 0x0000_0002;
const type_performance: u32 = 0x0000_0004;
const type_address_binding: u32 = 0x0000_0008;

test "severity presets have exactly the documented bits" {
    try testing.expectEqual(
        severity_verbose | severity_info | severity_warning | severity_error,
        @as(u32, @bitCast(severity_all)),
    );
    try testing.expectEqual(
        severity_warning | severity_error,
        @as(u32, @bitCast(severity_warnings_and_errors)),
    );

    try testing.expect(severity_all.verbose_ext);
    try testing.expect(severity_all.info_ext);
    try testing.expect(severity_all.warning_ext);
    try testing.expect(severity_all.error_ext);

    try testing.expect(!severity_warnings_and_errors.verbose_ext);
    try testing.expect(!severity_warnings_and_errors.info_ext);
    try testing.expect(severity_warnings_and_errors.warning_ext);
    try testing.expect(severity_warnings_and_errors.error_ext);
}

test "type presets have exactly the documented bits" {
    try testing.expectEqual(
        type_general | type_validation | type_performance | type_address_binding,
        @as(u32, @bitCast(types_all)),
    );
    try testing.expectEqual(
        type_general | type_validation,
        @as(u32, @bitCast(types_general_and_validation)),
    );

    try testing.expect(types_all.general_ext);
    try testing.expect(types_all.validation_ext);
    try testing.expect(types_all.performance_ext);
    try testing.expect(types_all.device_address_binding_ext);

    try testing.expect(types_general_and_validation.general_ext);
    try testing.expect(types_general_and_validation.validation_ext);
    try testing.expect(!types_general_and_validation.performance_ext);
    try testing.expect(!types_general_and_validation.device_address_binding_ext);
}

test "presets set no reserved bits" {
    const known_severity = severity_verbose | severity_info | severity_warning | severity_error;
    const known_types = type_general | type_validation | type_performance | type_address_binding;
    try testing.expectEqual(@as(u32, 0), @as(u32, @bitCast(severity_all)) & ~known_severity);
    try testing.expectEqual(@as(u32, 0), @as(u32, @bitCast(types_all)) & ~known_types);
}

test "severityToLogLevel is exhaustive over the severity bits" {
    const cases = [_]struct { raw.DebugUtilsMessageSeverityFlagsEXT, std.log.Level }{
        .{ .{ .verbose_ext = true }, .debug },
        .{ .{ .info_ext = true }, .info },
        .{ .{ .warning_ext = true }, .warn },
        .{ .{ .error_ext = true }, .err },
    };
    comptime {
        var declared: usize = 0;
        for (@typeInfo(raw.DebugUtilsMessageSeverityFlagsEXT).@"struct".fields) |f| {
            if (f.type == bool) declared += 1;
        }
        if (declared != cases.len) @compileError(
            "zvk: severityToLogLevel no longer covers every VkDebugUtilsMessageSeverityFlagBitsEXT bit",
        );
    }

    for (cases) |c| try testing.expectEqual(c[1], severityToLogLevel(c[0]));

    try testing.expectEqual(std.log.Level.warn, severityToLogLevel(.{}));
    try testing.expectEqual(std.log.Level.err, severityToLogLevel(severity_all));
    try testing.expectEqual(std.log.Level.err, severityToLogLevel(severity_warnings_and_errors));
    try testing.expectEqual(
        std.log.Level.warn,
        severityToLogLevel(.{ .verbose_ext = true, .info_ext = true, .warning_ext = true }),
    );
}

test "severityBitsToFlags round-trips through the FlagBits enum" {
    const bits: raw.DebugUtilsMessageSeverityFlagBitsEXT = @bitCast(severity_warning);
    const flags = severityBitsToFlags(bits);
    try testing.expect(flags.warning_ext);
    try testing.expect(!flags.error_ext);
    try testing.expectEqual(severity_warning, @as(u32, @bitCast(flags)));
}

test "typeLabel names the known bits and never fails" {
    try testing.expectEqualStrings("VALIDATION", typeLabel(.{ .validation_ext = true }));
    try testing.expectEqualStrings("GENERAL|VALIDATION", typeLabel(types_general_and_validation));
    try testing.expectEqualStrings(
        "GENERAL|VALIDATION|PERFORMANCE|ADDRESS_BINDING",
        typeLabel(types_all),
    );
    try testing.expectEqualStrings("?", typeLabel(.{}));
    try testing.expectEqualStrings("GENERAL", typeLabel(@bitCast(@as(u32, type_general | 0x1000))));
}

test "createInfo produces a usable VkDebugUtilsMessengerCreateInfoEXT" {
    var user: u32 = 0xfeed;
    const info = createInfo(
        severity_warnings_and_errors,
        types_general_and_validation,
        default_callback,
        &user,
    );

    try testing.expectEqual(raw.StructureType.debug_utils_messenger_create_info_ext, info.s_type);
    try testing.expectEqual(@as(?*const anyopaque, null), info.p_next);
    try testing.expectEqual(@as(u32, 0), @as(u32, @bitCast(info.flags)));

    try testing.expectEqual(
        severity_warning | severity_error,
        @as(u32, @bitCast(info.message_severity)),
    );
    try testing.expectEqual(
        type_general | type_validation,
        @as(u32, @bitCast(info.message_type)),
    );

    try testing.expectEqual(@intFromPtr(default_callback), @intFromPtr(info.pfn_user_callback));
    try testing.expectEqual(@intFromPtr(&defaultCallback), @intFromPtr(info.pfn_user_callback));

    try testing.expectEqual(@as(?*anyopaque, @ptrCast(&user)), info.p_user_data);
}

test "createInfo accepts a hand-written callback and null user data" {
    const Custom = struct {
        fn cb(
            _: raw.DebugUtilsMessageSeverityFlagBitsEXT,
            _: raw.DebugUtilsMessageTypeFlagsEXT,
            _: ?*const raw.DebugUtilsMessengerCallbackDataEXT,
            _: ?*anyopaque,
        ) callconv(.c) raw.Bool32 {
            return raw.FALSE;
        }
    };
    const info = createInfo(severity_all, types_all, &Custom.cb, null);
    try testing.expectEqual(@intFromPtr(&Custom.cb), @intFromPtr(info.pfn_user_callback));
    try testing.expectEqual(@as(?*anyopaque, null), info.p_user_data);
}

fn invoke(
    severity_bits: u32,
    types: raw.DebugUtilsMessageTypeFlagsEXT,
    data: *const raw.DebugUtilsMessengerCallbackDataEXT,
) !void {
    const bits: raw.DebugUtilsMessageSeverityFlagBitsEXT = @bitCast(severity_bits);
    const rc = defaultCallback(bits, types, data, null);
    try testing.expectEqual(raw.FALSE, rc);
}

test "defaultCallback survives null pMessage and null pMessageIdName" {
    const id_names = [_]?[*:0]const u8{ null, "VUID-vkQueueSubmit-fence-00064" };
    const messages = [_]?[*:0]const u8{ null, "Validation Error: something is wrong" };

    for (id_names) |id_name| {
        for (messages) |message| {
            const data: raw.DebugUtilsMessengerCallbackDataEXT = .{
                .p_message_id_name = id_name,
                .message_id_number = -559038737,
                .p_message = message,
            };
            const sev = if (id_name == null and message == null) severity_warning else severity_verbose;
            try invoke(sev, .{ .device_address_binding_ext = true }, &data);
        }
    }
}

test "defaultCallback accepts every severity bit, including an unknown one" {
    const data: raw.DebugUtilsMessengerCallbackDataEXT = .{
        .message_id_number = 0,
        .p_message = "severity sweep",
    };
    const severities = [_]u32{
        severity_verbose,
        severity_info,
        severity_warning,
        0,
        0x8000_0000,
    };
    for (severities) |sev| try invoke(sev, .{ .general_ext = true }, &data);
}

test "defaultCallback accepts every message-type mask" {
    const data: raw.DebugUtilsMessengerCallbackDataEXT = .{
        .message_id_number = 0,
        .p_message = "type sweep",
    };
    const type_masks = [_]raw.DebugUtilsMessageTypeFlagsEXT{
        .{ .general_ext = true },
        .{ .validation_ext = true },
        .{ .performance_ext = true },
        .{ .device_address_binding_ext = true },
        types_all,
        .{},
    };
    for (type_masks) |types| try invoke(severity_verbose, types, &data);
}

test "defaultCallback ignores labels and objects rather than dereferencing them" {
    var data: raw.DebugUtilsMessengerCallbackDataEXT = .{
        .p_message_id_name = null,
        .message_id_number = 0,
        .p_message = "no labels were harmed",
        .queue_label_count = 3,
        .p_queue_labels = null,
        .cmd_buf_label_count = 7,
        .p_cmd_buf_labels = null,
        .object_count = 11,
        .p_objects = null,
    };
    var user_data: u64 = 0;
    try testing.expectEqual(
        raw.FALSE,
        defaultCallback(@as(raw.DebugUtilsMessageSeverityFlagBitsEXT, @bitCast(severity_verbose)), types_all, &data, &user_data),
    );
}

test "defaultCallback tolerates null callback data" {
    try testing.expectEqual(
        raw.FALSE,
        defaultCallback(@as(raw.DebugUtilsMessageSeverityFlagBitsEXT, @bitCast(severity_verbose)), types_all, null, null),
    );
}

test "default_callback is callable through the Layer 0 function-pointer type" {
    var data: raw.DebugUtilsMessengerCallbackDataEXT = .{
        .message_id_number = 1,
        .p_message = "through the ABI type",
    };
    var user_data: u64 = 0;
    const rc = default_callback(
        @as(raw.DebugUtilsMessageSeverityFlagBitsEXT, @bitCast(severity_info)),
        .{ .general_ext = true },
        &data,
        &user_data,
    );
    try testing.expectEqual(raw.FALSE, rc);
}

test "Messenger pairs the handle with the instance proxy" {
    @setEvalBranchQuota(2_000_000);
    const cfg: Config = .{ .extensions = &.{.ext_debug_utils} };
    const M = Messenger(cfg);

    _ = &M.create;
    _ = &M.createDefault;
    _ = &M.deinit;

    try testing.expectEqual(wrappers.Instance(cfg), M.InstanceProxy);
    try testing.expectEqual(raw.DebugUtilsMessengerEXT, @FieldType(M, "handle"));
    try testing.expectEqual(M.InstanceProxy, @FieldType(M, "instance"));

    const T = @FieldType(features.InstanceDispatch(cfg), "table");
    try testing.expect(@hasField(T, "createDebugUtilsMessengerEXT"));
    try testing.expect(@hasField(T, "destroyDebugUtilsMessengerEXT"));
}
