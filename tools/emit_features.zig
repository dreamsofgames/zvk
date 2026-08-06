//! Emitter for `src/generated/features.zig`, the comptime API-surface selector:
//! the `ApiVersion` and `Extension` enums, extension metadata, the `Config`
//! struct, and the three dispatch-table constructors.

const std = @import("std");
const reg_mod = @import("registry.zig");
const naming = @import("naming.zig");

const Registry = reg_mod.Registry;
const Allocator = std.mem.Allocator;

pub fn emit(a: Allocator, reg: *Registry, spec_version: []const u8, date: []const u8) ![]u8 {
    var buf: std.ArrayList(u8) = .empty;
    const w = struct {
        fn f(b: *std.ArrayList(u8), al: Allocator, comptime fmt: []const u8, args: anytype) !void {
            try b.print(al, fmt, args);
        }
    }.f;

    try w(&buf, a,
        \\//! Comptime API-surface selection for zvk: the core versions, the
        \\//! extension enum and its registry metadata, the `Config` selector, and
        \\//! the three dispatch tables, generated from `vk.xml` {s} on {s}.
        \\//! Regenerate with `zig build generate` rather than editing this file.
        \\
        \\const std = @import("std");
        \\const raw = @import("raw.zig");
        \\
        \\
    , .{ spec_version, date });

    try emitApiVersion(&buf, a, reg);
    try emitExtensionEnum(&buf, a, reg);
    try emitConfig(&buf, a);
    try emitCommandTables(&buf, a, reg);
    try emitDispatch(&buf, a);

    return buf.toOwnedSlice(a);
}

fn emitApiVersion(buf: *std.ArrayList(u8), a: Allocator, reg: *Registry) !void {
    try buf.print(a,
        \\pub const ApiVersion = enum(u32) {{
        \\
    , .{});

    for (reg.features.items) |f| {
        if (f.internal) continue;
        var it = std.mem.splitScalar(u8, f.number, '.');
        const major = it.next() orelse continue;
        const minor = it.next() orelse continue;
        try buf.print(a, "    /// `{s}`\n    @\"{s}_{s}\" = (@as(u32, {s}) << 22) | (@as(u32, {s}) << 12),\n", .{ f.name, major, minor, major, minor });
    }

    try buf.print(a,
        \\
        \\    pub fn apiVersion(self: ApiVersion) u32 {{
        \\        return @intFromEnum(self);
        \\    }}
        \\
        \\    pub fn atLeast(self: ApiVersion, other: ApiVersion) bool {{
        \\        return @intFromEnum(self) >= @intFromEnum(other);
        \\    }}
        \\}};
        \\
        \\
    , .{});
}

fn emitExtensionEnum(buf: *std.ArrayList(u8), a: Allocator, reg: *Registry) !void {
    try buf.print(a,
        \\pub const Extension = enum {{
        \\
    , .{});

    for (reg.extensions.items) |e| {
        if (!reg_mod.csvContains(e.supported, reg_mod.target_api)) continue;
        const zig = try extIdent(a, e.name);
        try buf.print(a, "    /// `{s}`\n    {s},\n", .{ e.name, zig });
    }

    try buf.print(a,
        \\
        \\    pub fn info(self: Extension) ExtensionInfo {{
        \\        return extension_info[@intFromEnum(self)];
        \\    }}
        \\
        \\    pub fn name(self: Extension) [:0]const u8 {{
        \\        return extension_info[@intFromEnum(self)].name;
        \\    }}
        \\}};
        \\
        \\pub const ExtensionKind = enum {{ instance, device, unknown }};
        \\
        \\pub const ExtensionInfo = struct {{
        \\    name: [:0]const u8,
        \\    number: u32,
        \\    kind: ExtensionKind,
        \\    promoted_to: ?[]const u8 = null,
        \\    deprecated_by: ?[]const u8 = null,
        \\    platform: ?[]const u8 = null,
        \\    depends: ?[]const u8 = null,
        \\}};
        \\
        \\const extension_info = [_]ExtensionInfo{{
        \\
    , .{});

    for (reg.extensions.items) |e| {
        if (!reg_mod.csvContains(e.supported, reg_mod.target_api)) continue;
        try buf.print(a, "    .{{ .name = \"{s}\", .number = {d}, .kind = .{s}", .{
            e.name, e.number, @tagName(e.kind),
        });
        if (e.promoted_to) |p| try buf.print(a, ", .promoted_to = \"{s}\"", .{p});
        if (e.deprecated_by) |d| try buf.print(a, ", .deprecated_by = \"{s}\"", .{d});
        if (e.platform) |p| try buf.print(a, ", .platform = \"{s}\"", .{p});
        if (e.depends) |d| try buf.print(a, ", .depends = \"{s}\"", .{d});
        try buf.print(a, " }},\n", .{});
    }
    try buf.print(a, "}};\n\n", .{});
}

fn emitConfig(buf: *std.ArrayList(u8), a: Allocator) !void {
    try buf.print(a,
        \\pub const Config = struct {{
        \\    api_version: ApiVersion = .@"1_0",
        \\
        \\    extensions: []const Extension = &.{{}},
        \\
        \\    strict_load: bool = true,
        \\
        \\    pub const everything: Config = .{{
        \\        .api_version = .@"1_4",
        \\        .extensions = all_extensions,
        \\    }};
        \\
        \\    pub fn has(comptime self: Config, comptime ext: Extension) bool {{
        \\        return self.enabledSet().contains(ext);
        \\    }}
        \\
        \\    pub fn enabledSet(comptime self: Config) std.EnumSet(Extension) {{
        \\        comptime {{
        \\            @setEvalBranchQuota(200 * self.extensions.len + 100000);
        \\            var set: std.EnumSet(Extension) = .initEmpty();
        \\            for (self.extensions) |e| set.insert(e);
        \\            return set;
        \\        }}
        \\    }}
        \\
        \\    pub fn missingDependencies(comptime self: Config) []const []const u8 {{
        \\        comptime {{
        \\            @setEvalBranchQuota(100000);
        \\            const enabled = self.enabledSet();
        \\            var missing: []const []const u8 = &.{{}};
        \\            for (self.extensions) |e| {{
        \\                const dep = extension_info[@intFromEnum(e)].depends orelse continue;
        \\                if (std.mem.indexOfAny(u8, dep, ",()") != null) continue;
        \\                var it = std.mem.splitScalar(u8, dep, '+');
        \\                while (it.next()) |term| {{
        \\                    if (!std.mem.startsWith(u8, term, "VK_")) continue;
        \\                    if (std.mem.startsWith(u8, term, "VK_VERSION_")) continue;
        \\                    var found = false;
        \\                    for (all_extensions) |cand| {{
        \\                        if (std.mem.eql(u8, extension_info[@intFromEnum(cand)].name, term)) {{
        \\                            found = enabled.contains(cand);
        \\                            break;
        \\                        }}
        \\                    }}
        \\                    if (!found) missing = missing ++ [_][]const u8{{term}};
        \\                }}
        \\            }}
        \\            return missing;
        \\        }}
        \\    }}
        \\}};
        \\
        \\pub const all_extensions = blk: {{
        \\    var list: [extension_info.len]Extension = undefined;
        \\    for (&list, 0..) |*slot, i| slot.* = @enumFromInt(i);
        \\    const frozen = list;
        \\    break :blk &frozen;
        \\}};
        \\
        \\
    , .{});
}

fn emitCommandTables(buf: *std.ArrayList(u8), a: Allocator, reg: *Registry) !void {
    var origin: std.StringArrayHashMapUnmanaged(Origin) = .empty;
    defer origin.deinit(a);

    for (reg.features.items) |f| {
        for (f.requires) |r| {
            for (r.commands) |c| {
                const gop = try origin.getOrPut(a, c);
                if (!gop.found_existing) gop.value_ptr.* = .{};
                if (gop.value_ptr.core == null) gop.value_ptr.core = f.number;
            }
        }
    }
    for (reg.extensions.items) |e| {
        if (!reg_mod.csvContains(e.supported, reg_mod.target_api)) continue;
        for (e.requires) |r| {
            for (r.commands) |c| {
                const gop = try origin.getOrPut(a, c);
                if (!gop.found_existing) gop.value_ptr.* = .{};
                if (gop.value_ptr.ext == null) gop.value_ptr.ext = e.name;
            }
        }
    }

    try buf.print(a,
        \\pub const CommandSource = union(enum) {{
        \\    core: ApiVersion,
        \\    extension: Extension,
        \\}};
        \\
        \\pub const CommandDecl = struct {{
        \\    c_name: [:0]const u8,
        \\    field: [:0]const u8,
        \\    source: CommandSource,
        \\}};
        \\
        \\
    , .{});

    const levels = [_]struct { level: reg_mod.DispatchLevel, name: []const u8 }{
        .{ .level = .base, .name = "base" },
        .{ .level = .instance, .name = "instance" },
        .{ .level = .device, .name = "device" },
    };

    for (levels) |lv| {
        try buf.print(a, "pub const {s}_commands = [_]CommandDecl{{\n", .{lv.name});
        for (reg.live_commands.keys()) |name| {
            const c = reg.commands.getPtr(name) orelse continue;
            if (c.level != lv.level) continue;
            const o = origin.get(name) orelse Origin{};
            const field = try naming.commandName(a, name);
            if (o.core) |num| {
                var it = std.mem.splitScalar(u8, num, '.');
                const major = it.next() orelse "1";
                const minor = it.next() orelse "0";
                try buf.print(
                    a,
                    "    .{{ .c_name = \"{s}\", .field = \"{s}\", .source = .{{ .core = .@\"{s}_{s}\" }} }},\n",
                    .{ name, field, major, minor },
                );
            } else if (o.ext) |ext| {
                try buf.print(
                    a,
                    "    .{{ .c_name = \"{s}\", .field = \"{s}\", .source = .{{ .extension = .{s} }} }},\n",
                    .{ name, field, try extIdent(a, ext) },
                );
            } else {
                try buf.print(
                    a,
                    "    .{{ .c_name = \"{s}\", .field = \"{s}\", .source = .{{ .core = .@\"1_0\" }} }},\n",
                    .{ name, field },
                );
            }
        }
        try buf.print(a, "}};\n\n", .{});
    }
}

const Origin = struct {
    core: ?[]const u8 = null,
    ext: ?[]const u8 = null,
};

fn emitDispatch(buf: *std.ArrayList(u8), a: Allocator) !void {
    try buf.print(a,
        \\pub fn selects(comptime cfg: Config, comptime src: CommandSource) bool {{
        \\    return switch (src) {{
        \\        .core => |v| cfg.api_version.atLeast(v),
        \\        .extension => |e| cfg.enabledSet().contains(e),
        \\    }};
        \\}}
        \\
        \\fn Table(comptime cfg: Config, comptime decls: []const CommandDecl) type {{
        \\    @setEvalBranchQuota(200 * decls.len + 100000);
        \\    const enabled = comptime cfg.enabledSet();
        \\    comptime var names: []const [:0]const u8 = &.{{}};
        \\    comptime var types: []const type = &.{{}};
        \\    comptime var attrs: []const std.builtin.Type.StructField.Attributes = &.{{}};
        \\
        \\    inline for (decls) |d| {{
        \\        const selected = switch (d.source) {{
        \\            .core => |v| cfg.api_version.atLeast(v),
        \\            .extension => |e| enabled.contains(e),
        \\        }};
        \\        if (!selected) continue;
        \\        const Pfn = @field(raw, "Pfn" ++ pfnSuffix(d.c_name));
        \\        const Opt = ?Pfn;
        \\        const default: Opt = null;
        \\        names = names ++ [_][:0]const u8{{d.field}};
        \\        types = types ++ [_]type{{Opt}};
        \\        attrs = attrs ++ [_]std.builtin.Type.StructField.Attributes{{
        \\            .{{ .default_value_ptr = @as(*const anyopaque, @ptrCast(&default)) }},
        \\        }};
        \\    }}
        \\
        \\    return @Struct(.auto, null, names, types[0..names.len], attrs[0..names.len]);
        \\}}
        \\
        \\fn pfnSuffix(comptime c_name: []const u8) []const u8 {{
        \\    return if (std.mem.startsWith(u8, c_name, "vk")) c_name[2..] else c_name;
        \\}}
        \\
        \\pub const LoadError = error{{CommandLoadFailure}};
        \\
        \\fn loadInto(
        \\    comptime cfg: Config,
        \\    comptime decls: []const CommandDecl,
        \\    table: anytype,
        \\    ctx: anytype,
        \\    get: anytype,
        \\) LoadError!void {{
        \\    @setEvalBranchQuota(200 * decls.len + 100000);
        \\    const enabled = comptime cfg.enabledSet();
        \\    inline for (decls) |d| {{
        \\        const selected = comptime switch (d.source) {{
        \\            .core => |v| cfg.api_version.atLeast(v),
        \\            .extension => |e| enabled.contains(e),
        \\        }};
        \\        if (!selected) continue;
        \\        const ptr = get(ctx, d.c_name.ptr);
        \\        if (ptr) |p| {{
        \\            @field(table, d.field) = @ptrCast(p);
        \\        }} else if (cfg.strict_load) {{
        \\            switch (d.source) {{
        \\                .extension => |ext| std.log.scoped(.zvk).err(
        \\                    "failed to load {{s}}, provided by {{s}} — is that extension in the " ++
        \\                        "create-info's enabled-extension list? Selecting it in `Config` " ++
        \\                        "is only half of it.",
        \\                    .{{ d.c_name, comptime extension_info[@intFromEnum(ext)].name }},
        \\                ),
        \\                .core => |v| std.log.scoped(.zvk).err(
        \\                    "failed to load {{s}}, core since Vulkan {{s}} — does the instance or " ++
        \\                        "device actually support that version?",
        \\                    .{{ d.c_name, comptime @tagName(v) }},
        \\                ),
        \\            }}
        \\            return error.CommandLoadFailure;
        \\        }}
        \\    }}
        \\}}
        \\
        \\pub fn BaseDispatch(comptime cfg: Config) type {{
        \\    return struct {{
        \\        table: Table(cfg, &base_commands) = .{{}},
        \\
        \\        pub fn load(get_instance_proc_addr: raw.PfnGetInstanceProcAddr) LoadError!@This() {{
        \\            var self: @This() = .{{}};
        \\            try loadInto(cfg, &base_commands, &self.table, get_instance_proc_addr, struct {{
        \\                fn get(g: raw.PfnGetInstanceProcAddr, name: [*:0]const u8) ?raw.PfnVoidFunction {{
        \\                    return g(.null_handle, name);
        \\                }}
        \\            }}.get);
        \\            return self;
        \\        }}
        \\    }};
        \\}}
        \\
        \\pub fn InstanceDispatch(comptime cfg: Config) type {{
        \\    return struct {{
        \\        table: Table(cfg, &instance_commands) = .{{}},
        \\
        \\        pub fn load(
        \\            instance: raw.Instance,
        \\            get_instance_proc_addr: raw.PfnGetInstanceProcAddr,
        \\        ) LoadError!@This() {{
        \\            var self: @This() = .{{}};
        \\            const Ctx = struct {{ inst: raw.Instance, g: raw.PfnGetInstanceProcAddr }};
        \\            try loadInto(cfg, &instance_commands, &self.table, Ctx{{
        \\                .inst = instance,
        \\                .g = get_instance_proc_addr,
        \\            }}, struct {{
        \\                fn get(c: Ctx, name: [*:0]const u8) ?raw.PfnVoidFunction {{
        \\                    return c.g(c.inst, name);
        \\                }}
        \\            }}.get);
        \\            return self;
        \\        }}
        \\        pub fn deviceProcAddr(self: @This()) raw.PfnGetDeviceProcAddr {{
        \\            return self.table.getDeviceProcAddr.?;
        \\        }}
        \\    }};
        \\}}
        \\
        \\pub fn DeviceDispatch(comptime cfg: Config) type {{
        \\    return struct {{
        \\        table: Table(cfg, &device_commands) = .{{}},
        \\
        \\        pub fn load(
        \\            device: raw.Device,
        \\            get_device_proc_addr: raw.PfnGetDeviceProcAddr,
        \\        ) LoadError!@This() {{
        \\            var self: @This() = .{{}};
        \\            const Ctx = struct {{ dev: raw.Device, g: raw.PfnGetDeviceProcAddr }};
        \\            try loadInto(cfg, &device_commands, &self.table, Ctx{{
        \\                .dev = device,
        \\                .g = get_device_proc_addr,
        \\            }}, struct {{
        \\                fn get(c: Ctx, name: [*:0]const u8) ?raw.PfnVoidFunction {{
        \\                    return c.g(c.dev, name);
        \\                }}
        \\            }}.get);
        \\            return self;
        \\        }}
        \\    }};
        \\}}
        \\
    , .{});
}

fn extIdent(a: Allocator, ext_name: []const u8) ![]const u8 {
    const body = if (std.mem.startsWith(u8, ext_name, "VK_")) ext_name[3..] else ext_name;
    const out = try a.alloc(u8, body.len);
    for (body, 0..) |c, i| out[i] = std.ascii.toLower(c);
    return out;
}
