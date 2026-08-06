//! Emitter for `src/generated/wrappers.zig`, the Layer 1 surface: one idiomatic
//! method per reachable command on a proxy type, with per-command error sets,
//! status enums, slice parameters, and two-call enumeration helpers.

const std = @import("std");
const reg_mod = @import("registry.zig");
const naming = @import("naming.zig");
const ctype = @import("ctype.zig");

const Registry = reg_mod.Registry;
const Command = reg_mod.Command;
const Decl = reg_mod.Decl;
const Member = reg_mod.Member;
const Allocator = std.mem.Allocator;

pub const EmitError = error{
    UnclassifiableCommand,
    MissingResultEnum,
} || ctype.Error;

pub const Stats = struct {
    total: usize = 0,
    aliases: usize = 0,
    plain: usize = 0,
    two_call: usize = 0,
    two_call_multi_array: usize = 0,
    status_returning: usize = 0,
    slice_taking: usize = 0,
    promoted_return: usize = 0,
    raw_pointer_fallback: usize = 0,
    error_sets: usize = 0,
    status_enums: usize = 0,
    functions: usize = 0,
    base: usize = 0,
    instance: usize = 0,
    device: usize = 0,
};

const Proxy = struct {
    handle: ?[]const u8,
    name: []const u8,
    table: []const u8,
    level: reg_mod.DispatchLevel,
    commands: std.ArrayList([]const u8) = .empty,
};

const Emitter = struct {
    a: Allocator,
    reg: *Registry,
    buf: std.ArrayList(u8) = .empty,
    tags: naming.Tags,
    ct: ctype.Ctx,
    stats: Stats = .{},
    proxies: std.ArrayList(Proxy) = .empty,
    canon: std.StringHashMapUnmanaged([]const u8) = .empty,
    values: std.StringHashMapUnmanaged(i64) = .empty,

    fn w(self: *Emitter, comptime fmt: []const u8, args: anytype) !void {
        try self.buf.print(self.a, fmt, args);
    }

    fn p(self: *Emitter, comptime fmt: []const u8, args: anytype) ![]const u8 {
        return std.fmt.allocPrint(self.a, fmt, args);
    }

    fn render(self: *Emitter, d: Decl, opts: ctype.TypeOpts) ![]const u8 {
        return ctype.renderType(&self.ct, d, opts);
    }
};

fn indexResults(e: *Emitter) !void {
    const group = e.reg.groups.getPtr("VkResult") orelse return error.MissingResultEnum;
    for (group.values.items) |v| {
        var cur = v.name;
        var hops: u8 = 0;
        while (hops < 8) : (hops += 1) {
            var next: ?[]const u8 = null;
            for (group.values.items) |o| {
                if (!std.mem.eql(u8, o.name, cur)) continue;
                next = o.alias;
                break;
            }
            cur = next orelse break;
        }
        try e.canon.put(e.a, v.name, cur);
        if (v.alias == null) {
            if (v.value) |val| try e.values.put(e.a, v.name, val);
        }
    }
}

fn canonical(e: *Emitter, code: []const u8) []const u8 {
    return e.canon.get(code) orelse code;
}

fn isNegative(e: *Emitter, code: []const u8) bool {
    const v = e.values.get(canonical(e, code)) orelse return false;
    return v < 0;
}

fn errorName(e: *Emitter, code: []const u8) ![]const u8 {
    return naming.errorName(e.a, e.tags, code);
}

fn resultField(e: *Emitter, code: []const u8) ![]const u8 {
    const c = canonical(e, code);
    return naming.escapeIdent(e.a, try naming.enumValueName(e.a, e.tags, "VkResult", c, false));
}

fn canonList(e: *Emitter, codes: []const []const u8) ![]const []const u8 {
    var out: std.ArrayList([]const u8) = .empty;
    for (codes) |raw_code| {
        const c = canonical(e, raw_code);
        if (!e.values.contains(c)) continue;
        var dup = false;
        for (out.items) |o| {
            if (std.mem.eql(u8, o, c)) dup = true;
        }
        if (!dup) try out.append(e.a, c);
    }
    return out.toOwnedSlice(e.a);
}

const Kind = enum {
    self_handle,
    elided,
    slice,
    string,
    ret_out,
    tc_count,
    tc_array,
    plain,
};

const PInfo = struct {
    m: Member,
    kind: Kind = .plain,
    name: []const u8 = "",
    ty: []const u8 = "",
    raw_ty: []const u8 = "",
    arg: []const u8 = "",
    elem: []const u8 = "",
    void_elem: bool = false,
    optional: bool = false,
    alloc_cb: bool = false,
};

const TwoCall = struct {
    count: usize,
    arrays: []const usize,
};

const Wrapper = struct {
    c_name: []const u8,
    zig_name: []const u8,
    pascal: []const u8,
    target: *const Command,
    is_alias: bool,
    proxy: usize,
    has_self: bool,
    params: []PInfo,
    ret_out: ?usize = null,
    two_call: ?TwoCall = null,
    asserts: []const []const u8 = &.{},
    returns_result: bool = false,
    trivial_success: bool = false,
    success: []const []const u8 = &.{},
    errors: []const []const u8 = &.{},
    payload: []const u8 = "void",
};

fn findParam(params: []const Member, name: []const u8) ?usize {
    for (params, 0..) |p, i| {
        if (std.mem.eql(u8, p.name, name)) return i;
    }
    return null;
}

fn allDigits(s: []const u8) bool {
    if (s.len == 0) return false;
    for (s) |c| {
        if (!std.ascii.isDigit(c)) return false;
    }
    return true;
}

fn outerConst(d: Decl) bool {
    if (d.ptr_depth == 0) return false;
    return if (d.ptr_depth == 1) d.is_const else d.inner_const;
}

fn isOutput(e: *Emitter, m: Member) bool {
    if (m.decl.ptr_depth == 0) return false;
    if (outerConst(m.decl)) return false;
    if (m.lenCount()) |l| {
        if (!allDigits(l)) return false;
    }
    if (m.decl.ptr_depth == 1) {
        if (std.mem.eql(u8, m.decl.type_name, "void")) return false;
        if (ctype.primitive(m.decl.type_name) == null) {
            if (e.reg.types.getPtr(m.decl.type_name)) |t| {
                const opaque_platform = t.category == .external or
                    (t.category == .basetype and switch (t.data) {
                        .basetype => |b| b.underlying == null,
                        else => false,
                    });
                if (opaque_platform) return false;
            }
        }
    }
    return true;
}

fn splitMemberRef(l: []const u8) ?struct { param: []const u8, member: []const u8 } {
    const sep = std.mem.indexOf(u8, l, "->") orelse std.mem.indexOf(u8, l, "::") orelse return null;
    return .{ .param = l[0..sep], .member = l[sep + 2 ..] };
}

fn sliceElem(e: *Emitter, m: Member) !struct { elem: []const u8, is_const: bool, void_elem: bool } {
    if (m.decl.ptr_depth == 1 and std.mem.eql(u8, m.decl.type_name, "void")) {
        return .{ .elem = "u8", .is_const = m.decl.is_const, .void_elem = true };
    }
    var inner = m.decl;
    inner.ptr_depth -= 1;
    inner.array = &.{};
    const elem = try e.render(inner, .{ .null_terminated = m.isNullTerminated() });
    return .{ .elem = elem, .is_const = outerConst(m.decl), .void_elem = false };
}

fn analyze(e: *Emitter, c_name: []const u8, proxy: usize, has_self: bool) !Wrapper {
    const cmd = e.reg.commands.getPtr(c_name).?;
    const target = if (cmd.alias) |al| e.reg.commands.getPtr(al).? else cmd;
    const params = target.params;

    var infos = try e.a.alloc(PInfo, params.len);
    for (params, 0..) |m, i| {
        infos[i] = .{
            .m = m,
            .name = try naming.escapeIdent(e.a, try naming.paramName(e.a, m.name)),
            .raw_ty = try e.render(m.decl, ctype.memberOpts(m)),
            .optional = m.isOptional(),
        };
        infos[i].ty = infos[i].raw_ty;
        infos[i].arg = infos[i].name;

        if (m.decl.ptr_depth == 0 and m.decl.array.len == 0 and
            std.mem.eql(u8, m.decl.type_name, "VkBool32"))
        {
            infos[i].ty = "bool";
            infos[i].arg = try e.p("@intFromBool({s})", .{infos[i].name});
        }
    }

    var w: Wrapper = .{
        .c_name = c_name,
        .zig_name = try naming.escapeIdent(e.a, try naming.commandName(e.a, c_name)),
        .pascal = naming.pfnName(c_name),
        .target = target,
        .is_alias = cmd.alias != null,
        .proxy = proxy,
        .has_self = has_self,
        .params = infos,
        .returns_result = target.returnsResult(),
    };
    w.success = try canonList(e, target.success_codes);
    w.errors = try canonList(e, target.error_codes);
    if (w.returns_result and w.success.len == 0) w.success = &.{"VK_SUCCESS"};
    w.trivial_success = w.success.len <= 1 and
        (w.success.len == 0 or std.mem.eql(u8, w.success[0], "VK_SUCCESS"));

    const start: usize = if (has_self) 1 else 0;
    if (has_self) {
        infos[0].kind = .self_handle;
        infos[0].arg = "self.handle";
    }

    if (params.len >= 2) tc: {
        const last = params[params.len - 1];
        if (!last.isOptional()) break :tc;
        const count_name = last.lenCount() orelse break :tc;
        const ci = findParam(params, count_name) orelse break :tc;
        if (ci < start) break :tc;
        const cp = params[ci];
        if (cp.decl.ptr_depth != 1) break :tc;
        const opt = cp.optional orelse break :tc;
        if (!std.mem.eql(u8, opt, "false,true")) break :tc;

        var arrays: std.ArrayList(usize) = .empty;
        for (params, 0..) |m, i| {
            if (i == ci or m.decl.ptr_depth == 0) continue;
            const l = m.lenCount() orelse continue;
            if (!std.mem.eql(u8, l, count_name)) continue;
            infos[i].kind = .tc_array;
            const se = try sliceElem(e, m);
            infos[i].elem = se.elem;
            infos[i].void_elem = se.void_elem;
            infos[i].ty = try e.p("[]{s}", .{se.elem});
            try arrays.append(e.a, i);
        }
        infos[ci].kind = .tc_count;
        if (arrays.items.len > 1) {
            for (arrays.items) |i| infos[i].ty = try e.p("?[]{s}", .{infos[i].elem});
        }
        w.two_call = .{ .count = ci, .arrays = try arrays.toOwnedSlice(e.a) };
    }

    for (infos[start..]) |*pi| {
        if (pi.kind != .plain) continue;
        const m = pi.m;

        if (m.decl.ptr_depth == 1 and m.decl.is_const and
            std.mem.eql(u8, m.decl.type_name, "VkAllocationCallbacks"))
        {
            pi.alloc_cb = true;
            continue;
        }

        if (m.decl.ptr_depth >= 1 and std.mem.eql(u8, m.decl.type_name, "char") and
            m.isNullTerminated() and m.lenCount() == null)
        {
            pi.kind = .string;
            pi.ty = if (pi.optional) "?[:0]const u8" else "[:0]const u8";
            continue;
        }

        const l = m.lenCount() orelse continue;
        if (m.decl.ptr_depth == 0) continue;
        if (allDigits(l)) continue;

        var resolvable = false;
        if (splitMemberRef(l) != null) {
            resolvable = true;
        } else if (findParam(params, l)) |ci| {
            resolvable = params[ci].decl.ptr_depth == 0;
        }
        if (!resolvable) {
            e.stats.raw_pointer_fallback += 1;
            continue;
        }

        pi.kind = .slice;
        const se = try sliceElem(e, m);
        pi.elem = se.elem;
        pi.void_elem = se.void_elem;
        const base = try e.p("[]{s}{s}", .{ if (se.is_const) "const " else "", se.elem });
        pi.ty = if (pi.optional) try e.p("?{s}", .{base}) else base;
    }

    var asserts: std.ArrayList([]const u8) = .empty;
    for (infos[start..]) |*pi| {
        if (pi.kind != .plain or pi.m.decl.ptr_depth != 0 or pi.alloc_cb) continue;

        var governed: std.ArrayList(usize) = .empty;
        for (infos, 0..) |*other, j| {
            if (other.kind != .slice) continue;
            const l = other.m.lenCount() orelse continue;
            if (!std.mem.eql(u8, l, pi.m.name)) continue;
            try governed.append(e.a, j);
        }
        if (governed.items.len == 0) continue;

        var base: usize = governed.items[0];
        for (governed.items) |j| {
            if (!infos[j].optional) {
                base = j;
                break;
            }
        }
        pi.kind = .elided;
        pi.arg = if (infos[base].optional)
            try e.p("@intCast(if ({s}) |v| v.len else 0)", .{infos[base].name})
        else
            try e.p("@intCast({s}.len)", .{infos[base].name});

        for (governed.items) |j| {
            if (j == base) continue;
            const stmt = if (infos[j].optional)
                try e.p("if ({s}) |v| std.debug.assert(v.len == {s}.len);", .{ infos[j].name, infos[base].name })
            else if (infos[base].optional)
                try e.p("if ({s}) |v| std.debug.assert(v.len == {s}.len);", .{ infos[base].name, infos[j].name })
            else
                try e.p("std.debug.assert({s}.len == {s}.len);", .{ infos[j].name, infos[base].name });
            try asserts.append(e.a, stmt);
        }
    }

    for (infos) |*pi| {
        if (pi.kind != .slice or pi.optional) continue;
        const l = pi.m.lenCount() orelse continue;
        const ref = splitMemberRef(l) orelse continue;
        const ri = findParam(params, ref.param) orelse continue;
        if (infos[ri].optional or infos[ri].kind != .plain) continue;
        const field = try naming.escapeIdent(e.a, try naming.fieldName(e.a, ref.member));
        try asserts.append(e.a, try e.p(
            "std.debug.assert({s}.len == {s}.{s});",
            .{ pi.name, infos[ri].name, field },
        ));
    }
    w.asserts = try asserts.toOwnedSlice(e.a);

    if (std.mem.eql(u8, target.return_decl.type_name, "void") or w.returns_result) {
        var candidate: ?usize = null;
        var n_out: usize = 0;
        for (infos[start..], start..) |*pi, i| {
            if (pi.kind != .plain or pi.alloc_cb) continue;
            if (!isOutput(e, pi.m)) continue;
            n_out += 1;
            candidate = i;
        }
        if (n_out == 1 and candidate.? == params.len - 1) {
            const i = candidate.?;
            infos[i].kind = .ret_out;
            w.ret_out = i;
            var pointee = infos[i].m.decl;
            pointee.ptr_depth -= 1;
            pointee.array = &.{};
            w.payload = try e.render(pointee, .{});
            infos[i].arg = if (std.mem.startsWith(u8, infos[i].raw_ty, "[*]") or
                std.mem.startsWith(u8, infos[i].raw_ty, "?[*]"))
                "@ptrCast(&out)"
            else
                "&out";
            e.stats.promoted_return += 1;
        }
    }
    if (std.mem.eql(u8, w.payload, "void") and w.two_call == null and
        !std.mem.eql(u8, target.return_decl.type_name, "void") and !w.returns_result)
    {
        const rd = target.return_decl;
        const ret_is_fnptr = rd.ptr_depth == 0 and blk: {
            const t = e.reg.resolveType(rd.type_name) orelse break :blk false;
            break :blk t.category == .funcpointer;
        };
        w.payload = if (ret_is_fnptr)
            try e.p("?{s}", .{try e.render(rd, .{})})
        else
            try e.render(rd, .{});
    }

    for (infos) |*pi| switch (pi.kind) {
        .slice => {
            if (pi.optional) {
                pi.arg = try e.p("{s}_ptr", .{trimEscape(pi.name)});
            } else if (pi.void_elem) {
                pi.arg = try e.p("@ptrCast({s}.ptr)", .{pi.name});
            } else {
                pi.arg = try e.p("{s}.ptr", .{pi.name});
            }
        },
        .string => {
            pi.arg = if (pi.optional)
                try e.p("if ({s}) |v| v.ptr else null", .{pi.name})
            else
                try e.p("{s}.ptr", .{pi.name});
        },
        else => {},
    };

    return w;
}

fn trimEscape(name: []const u8) []const u8 {
    if (name.len > 3 and name[0] == '@' and name[1] == '"') return name[2 .. name.len - 1];
    return name;
}

pub fn emit(a: Allocator, reg: *Registry, spec_version: []const u8, date: []const u8) ![]u8 {
    var tag_list: std.ArrayList([]const u8) = .empty;
    for (reg.tags.items) |t| try tag_list.append(a, t);

    var e: Emitter = .{
        .a = a,
        .reg = reg,
        .tags = .{ .list = tag_list.items },
        .ct = .{ .a = a, .reg = reg, .prefix = "raw." },
    };

    try indexResults(&e);
    try buildProxies(&e);

    try emitHeader(&e, spec_version, date);
    try emitPrelude(&e);
    try emitErrorUnion(&e);

    var wrappers: std.ArrayList(Wrapper) = .empty;
    for (e.proxies.items, 0..) |*px, pi| {
        for (px.commands.items) |c_name| {
            const cmd = e.reg.commands.getPtr(c_name).?;
            const target = if (cmd.alias) |al| e.reg.commands.getPtr(al).? else cmd;
            const has_self = px.handle != null and target.params.len > 0 and
                std.mem.eql(u8, target.params[0].decl.type_name, px.handle.?);
            try wrappers.append(a, try analyze(&e, c_name, pi, has_self));
        }
    }

    try emitTypes(&e, wrappers.items);

    for (e.proxies.items, 0..) |*px, pi| {
        try emitProxy(&e, px, pi, wrappers.items);
    }

    return e.buf.toOwnedSlice(a);
}

fn buildProxies(e: *Emitter) !void {
    const seed = [_]Proxy{
        .{ .handle = null, .name = "BaseWrapper", .table = "BaseDispatch", .level = .base },
        .{ .handle = "VkInstance", .name = "Instance", .table = "InstanceDispatch", .level = .instance },
        .{ .handle = "VkPhysicalDevice", .name = "PhysicalDevice", .table = "InstanceDispatch", .level = .instance },
        .{ .handle = "VkDevice", .name = "Device", .table = "DeviceDispatch", .level = .device },
        .{ .handle = "VkQueue", .name = "Queue", .table = "DeviceDispatch", .level = .device },
        .{ .handle = "VkCommandBuffer", .name = "CommandBuffer", .table = "DeviceDispatch", .level = .device },
    };
    for (seed) |s| try e.proxies.append(e.a, s);

    for (e.reg.live_commands.keys()) |name| {
        const cmd = e.reg.commands.getPtr(name) orelse continue;
        const target = if (cmd.alias) |al| e.reg.commands.getPtr(al) orelse continue else cmd;

        var idx: ?usize = null;
        if (cmd.level != .base and target.params.len > 0) {
            const first = target.params[0].decl.type_name;
            if (e.reg.resolveType(first)) |t| {
                if (t.category == .handle and levelForHandle(e.reg, first) == cmd.level) {
                    idx = try proxyFor(e, t.name, cmd.level);
                }
            }
        }
        if (idx == null) idx = canonicalProxy(e, cmd.level) orelse return error.UnclassifiableCommand;

        try e.proxies.items[idx.?].commands.append(e.a, name);
        switch (cmd.level) {
            .base => e.stats.base += 1,
            .instance => e.stats.instance += 1,
            .device => e.stats.device += 1,
        }
    }
}

fn proxyFor(e: *Emitter, handle: []const u8, level: reg_mod.DispatchLevel) !usize {
    for (e.proxies.items, 0..) |px, i| {
        const h = px.handle orelse continue;
        if (std.mem.eql(u8, h, handle)) return i;
    }
    try e.proxies.append(e.a, .{
        .handle = handle,
        .name = naming.typeName(handle),
        .table = if (level == .device) "DeviceDispatch" else "InstanceDispatch",
        .level = level,
    });
    return e.proxies.items.len - 1;
}

fn canonicalProxy(e: *Emitter, level: reg_mod.DispatchLevel) ?usize {
    for (e.proxies.items, 0..) |px, i| {
        if (px.level != level) continue;
        return switch (level) {
            .base => i,
            .instance => if (px.handle != null and std.mem.eql(u8, px.handle.?, "VkInstance")) i else continue,
            .device => if (px.handle != null and std.mem.eql(u8, px.handle.?, "VkDevice")) i else continue,
        };
    }
    return null;
}

fn levelForHandle(reg: *const Registry, type_name: []const u8) reg_mod.DispatchLevel {
    var cur = type_name;
    var hops: u8 = 0;
    while (hops < 8) : (hops += 1) {
        const t = reg.resolveType(cur) orelse return .base;
        if (t.category != .handle) return .base;
        if (std.mem.eql(u8, t.name, "VkDevice")) return .device;
        if (std.mem.eql(u8, t.name, "VkInstance")) return .instance;
        if (std.mem.eql(u8, t.name, "VkPhysicalDevice")) return .instance;
        const h = switch (t.data) {
            .handle => |x| x,
            else => return .base,
        };
        cur = h.parent orelse return .instance;
    }
    return .instance;
}

fn emitHeader(e: *Emitter, spec_version: []const u8, date: []const u8) !void {
    try e.w(
        \\//! Layer 1 of zvk: the idiomatic Vulkan wrappers — one method per command
        \\//! on a proxy type, with error unions, slices, and optionals over Layer 0,
        \\//! generated from `vk.xml` {s} on {s}. Regenerate with
        \\//! `zig build generate` rather than editing this file.
        \\
        \\const std = @import("std");
        \\const Allocator = std.mem.Allocator;
        \\const raw = @import("raw.zig");
        \\const platform = @import("platform.zig");
        \\const features = @import("features.zig");
        \\
        \\pub const Config = features.Config;
        \\
        \\
    , .{ spec_version, date });
}

fn emitPrelude(e: *Emitter) !void {
    try e.w(
        \\inline fn tbl(dispatch: anytype) @TypeOf(&dispatch.table) {{
        \\    return &dispatch.table;
        \\}}
        \\
        \\fn assertSelected(comptime T: type, comptime field: []const u8, comptime c_name: []const u8) void {{
        \\    if (!@hasField(T, field)) @compileError(
        \\        "zvk: " ++ c_name ++ " is not in this Config's dispatch table — " ++
        \\            "add the extension that provides it to `Config.extensions`, or raise `Config.api_version`",
        \\    );
        \\}}
        \\
        \\
    , .{});
}

fn emitErrorUnion(e: *Emitter) !void {
    const group = e.reg.groups.getPtr("VkResult") orelse return error.MissingResultEnum;

    try e.w(
        \\pub const Error = error{{
        \\
    , .{});

    var seen: std.StringHashMapUnmanaged(void) = .empty;
    for (group.values.items) |v| {
        if (v.alias != null) continue;
        const val = v.value orelse continue;
        if (val >= 0) continue;
        const nm = try errorName(e, v.name);
        if (seen.contains(nm)) continue;
        try seen.put(e.a, nm, {});
        try e.w("    /// `{s}`\n    {s},\n", .{ v.name, nm });
    }
    for (e.reg.live_commands.keys()) |name| {
        const cmd = e.reg.commands.getPtr(name) orelse continue;
        const target = if (cmd.alias) |al| e.reg.commands.getPtr(al) orelse continue else cmd;
        for (target.error_codes) |code| {
            if (isNegative(e, code)) continue;
            const nm = try errorName(e, canonical(e, code));
            if (seen.contains(nm)) continue;
            try seen.put(e.a, nm, {});
            try e.w("    /// `{s}`\n    {s},\n", .{ code, nm });
        }
    }
    try e.w(
        \\    CommandNotLoaded,
        \\}};
        \\
        \\
    , .{});
}

fn emitTypes(e: *Emitter, wrappers: []const Wrapper) !void {
    for (wrappers) |w| {
        if (w.returns_result) {
            try e.w("/// `{s}`\npub const {s}Error = error{{\n", .{ w.c_name, w.pascal });
            var seen: std.StringHashMapUnmanaged(void) = .empty;
            for (w.errors) |code| {
                var is_success = false;
                for (w.success) |s| {
                    if (std.mem.eql(u8, s, code)) is_success = true;
                }
                if (is_success) continue;
                const nm = try errorName(e, code);
                if (seen.contains(nm)) continue;
                try seen.put(e.a, nm, {});
                try e.w("    /// `{s}`\n    {s},\n", .{ code, nm });
            }
            if (!seen.contains("Unknown")) {
                try e.w(
                    \\    Unknown,
                    \\
                , .{});
            }
            try e.w("    CommandNotLoaded,\n}};\n", .{});
            e.stats.error_sets += 1;
        }

        if (w.returns_result and !w.trivial_success) {
            try e.w("/// `{s}`\npub const {s}Status = enum {{\n", .{ w.c_name, w.pascal });
            for (w.success) |code| {
                try e.w("    /// `{s}`\n    {s},\n", .{ code, try resultField(e, code) });
            }
            try e.w("}};\n", .{});
            e.stats.status_enums += 1;
        }

        const payload = try callPayload(e, w);
        if (w.returns_result and !w.trivial_success and !std.mem.eql(u8, payload, "void")) {
            try e.w(
                "/// `{s}`\npub const {s}Result = struct {{\n    value: {s},\n    status: {s}Status,\n}};\n",
                .{ w.c_name, w.pascal, payload, w.pascal },
            );
        }

        if (w.two_call) |tc| {
            if (tc.arrays.len > 1) {
                try e.w("/// `{s}`\npub const {s}Arrays = struct {{\n", .{ w.c_name, w.pascal });
                for (tc.arrays) |ai| {
                    try e.w("    {s}: []{s},\n", .{ w.params[ai].name, w.params[ai].elem });
                }
                try e.w("}};\n", .{});
            }
        }
        try e.w("\n", .{});
    }
}

fn callPayload(e: *Emitter, w: Wrapper) ![]const u8 {
    if (w.two_call) |tc| {
        if (tc.arrays.len > 1) {
            var cd = w.params[tc.count].m.decl;
            cd.ptr_depth -= 1;
            return e.render(cd, .{});
        }
        return e.p("[]{s}", .{w.params[tc.arrays[0]].elem});
    }
    return w.payload;
}

fn emitProxy(e: *Emitter, px: *Proxy, index: usize, wrappers: []const Wrapper) !void {
    try e.w(
        \\pub fn {s}(comptime cfg: Config) type {{
        \\    return struct {{
        \\
    , .{px.name});

    if (px.handle) |h| {
        try e.w("        handle: raw.{s},\n", .{naming.typeName(h)});
    }
    try e.w("        dispatch: *const features.{s}(cfg),\n\n", .{px.table});
    try e.w("        pub const Dispatch = features.{s}(cfg);\n", .{px.table});
    try e.w("        pub const config = cfg;\n\n", .{});

    if (px.handle) |h| {
        try e.w(
            \\        pub fn init(handle: raw.{s}, dispatch: *const Dispatch) @This() {{
            \\            return .{{ .handle = handle, .dispatch = dispatch }};
            \\        }}
            \\
            \\
        , .{naming.typeName(h)});
    } else {
        try e.w(
            \\        pub fn init(dispatch: *const Dispatch) @This() {{
            \\            return .{{ .dispatch = dispatch }};
            \\        }}
            \\
            \\
        , .{});
    }

    for (e.proxies.items, 0..) |*other, oi| {
        if (oi == index) continue;
        if (!std.mem.eql(u8, other.table, px.table)) continue;
        const oh = other.handle orelse continue;
        const nm = try naming.commandName(e.a, other.name);
        try e.w(
            \\        pub inline fn {s}Proxy(self: @This(), handle: raw.{s}) {s}(cfg) {{
            \\            return .{{ .handle = handle, .dispatch = self.dispatch }};
            \\        }}
            \\
            \\
        , .{ nm, naming.typeName(oh), other.name });
    }

    for (wrappers) |w| {
        if (w.proxy != index) continue;
        try emitWrapper(e, w);
    }

    try e.w("    }};\n}}\n\n", .{});
}

fn signature(e: *Emitter, w: Wrapper, alloc_variant: bool) ![]const u8 {
    var out: std.ArrayList(u8) = .empty;
    try out.appendSlice(e.a, "self: @This()");
    if (alloc_variant) try out.appendSlice(e.a, ", gpa: Allocator");

    for (w.params) |pi| {
        switch (pi.kind) {
            .self_handle, .elided, .ret_out, .tc_count => continue,
            .tc_array => if (alloc_variant) continue,
            else => {},
        }
        if (pi.alloc_cb) continue;
        try out.print(e.a, ", {s}: {s}", .{ pi.name, pi.ty });
    }
    for (w.params) |pi| {
        if (!pi.alloc_cb) continue;
        try out.print(e.a, ", {s}: {s}", .{ pi.name, pi.ty });
    }
    return out.toOwnedSlice(e.a);
}

fn callArgs(e: *Emitter, w: Wrapper, override: []const ?[]const u8) ![]const u8 {
    var out: std.ArrayList(u8) = .empty;
    for (w.params, 0..) |pi, i| {
        if (i > 0) try out.appendSlice(e.a, ", ");
        try out.appendSlice(e.a, override[i] orelse pi.arg);
    }
    return out.toOwnedSlice(e.a);
}

fn emitWrapper(e: *Emitter, w: Wrapper) !void {
    e.stats.total += 1;
    if (w.is_alias) e.stats.aliases += 1;
    if (w.returns_result and !w.trivial_success) e.stats.status_returning += 1;
    for (w.params) |pi| {
        if (pi.kind == .slice or pi.kind == .string) {
            e.stats.slice_taking += 1;
            break;
        }
    }
    if (w.two_call != null) e.stats.two_call += 1 else e.stats.plain += 1;

    if (w.two_call) |tc| {
        try emitTwoCallBuffer(e, w, tc);
        try emitTwoCallAlloc(e, w, tc);
        if (tc.arrays.len > 1) e.stats.two_call_multi_array += 1;
        e.stats.functions += 2;
        return;
    }
    try emitPlain(e, w);
    try emitChainedVariant(e, w);
    e.stats.functions += 1;
}

fn docComment(e: *Emitter, w: Wrapper) !void {
    try e.w("        /// `{s}`\n", .{w.c_name});
}

fn emitLoad(e: *Emitter, w: Wrapper) !void {
    try e.w(
        "            comptime assertSelected(@TypeOf(tbl(self.dispatch).*), \"{s}\", \"{s}\");\n",
        .{ w.zig_name, w.c_name },
    );
    if (w.returns_result) {
        try e.w("            const pfn = tbl(self.dispatch).{s} orelse return error.CommandNotLoaded;\n", .{w.zig_name});
    } else {
        try e.w("            const pfn = tbl(self.dispatch).{s}.?;\n", .{w.zig_name});
    }
}

fn emitAsserts(e: *Emitter, w: Wrapper) !void {
    for (w.asserts) |s| try e.w("            {s}\n", .{s});
}

fn emitOptionalSlicePtrs(e: *Emitter, w: Wrapper) !void {
    for (w.params) |pi| {
        if (pi.kind != .slice or !pi.optional) continue;
        if (pi.void_elem) {
            try e.w(
                "            const {s}_ptr: {s} = if ({s}) |v| @ptrCast(v.ptr) else null;\n",
                .{ trimEscape(pi.name), pi.raw_ty, pi.name },
            );
        } else {
            try e.w(
                "            const {s}_ptr = if ({s}) |v| v.ptr else null;\n",
                .{ trimEscape(pi.name), pi.name },
            );
        }
    }
}

fn hasOptionalSlice(w: Wrapper) bool {
    for (w.params) |pi| {
        if (pi.kind == .slice and pi.optional) return true;
    }
    return false;
}

fn returnType(e: *Emitter, w: Wrapper, payload: []const u8, alloc_variant: bool) ![]const u8 {
    const errs: []const u8 = if (w.returns_result)
        (if (alloc_variant)
            try e.p("({s}Error || Allocator.Error)", .{w.pascal})
        else
            try e.p("{s}Error", .{w.pascal}))
    else if (alloc_variant)
        "Allocator.Error"
    else
        "";

    if (w.returns_result and !w.trivial_success) {
        if (std.mem.eql(u8, payload, "void")) return e.p("{s}!{s}Status", .{ errs, w.pascal });
        if (alloc_variant) return e.p("{s}!{s}", .{ errs, payload });
        return e.p("{s}!{s}Result", .{ errs, w.pascal });
    }
    if (errs.len == 0) return payload;
    return e.p("{s}!{s}", .{ errs, payload });
}

fn emitErrorArms(e: *Emitter, w: Wrapper, indent: []const u8) !void {
    var seen: std.StringHashMapUnmanaged(void) = .empty;
    for (w.errors) |code| {
        var is_success = false;
        for (w.success) |s| {
            if (std.mem.eql(u8, s, code)) is_success = true;
        }
        if (is_success) continue;
        const field = try resultField(e, code);
        if (seen.contains(field)) continue;
        try seen.put(e.a, field, {});
        try e.w("{s}.{s} => return error.{s},\n", .{ indent, field, try errorName(e, code) });
    }
    try e.w("{s}else => return error.Unknown,\n", .{indent});
}

fn emitChainedVariant(e: *Emitter, w: Wrapper) !void {
    if (!hasPromotedOut(w)) return;
    if (w.two_call != null) return;
    if (sTypeDefaultFor(e, w) == null) return;

    const idx = for (w.params, 0..) |pi, i| {
        if (pi.kind == .ret_out) break i;
    } else return;

    var sig: std.ArrayList(u8) = .empty;
    try sig.appendSlice(e.a, "self: @This()");
    for (w.params) |pi| {
        switch (pi.kind) {
            .self_handle, .elided, .ret_out, .tc_count => continue,
            else => {},
        }
        if (pi.alloc_cb) continue;
        try sig.print(e.a, ", {s}: {s}", .{ pi.name, pi.ty });
    }
    for (w.params) |pi| {
        if (!pi.alloc_cb) continue;
        try sig.print(e.a, ", {s}: {s}", .{ pi.name, pi.ty });
    }
    try sig.print(e.a, ", out: *{s}", .{w.payload});

    const ret: []const u8 = if (w.returns_result)
        try e.p("{s}Error!{s}", .{ w.pascal, if (w.trivial_success) "void" else try e.p("{s}Status", .{w.pascal}) })
    else
        "void";

    try e.w("\n", .{});

    try docComment(e, w);
    try e.w("        pub fn {s}Into({s}) {s} {{\n", .{ w.zig_name, sig.items, ret });
    try emitLoad(e, w);
    try emitAsserts(e, w);
    try emitOptionalSlicePtrs(e, w);

    const override = try e.a.alloc(?[]const u8, w.params.len);
    @memset(override, null);
    override[idx] = "out";
    const args = try callArgs(e, w, override);

    if (w.returns_result) {
        try e.w("            const result = pfn({s});\n", .{args});
        try e.w("            switch (result) {{\n", .{});
        if (w.trivial_success) {
            for (w.success) |code| try e.w("                .{s} => {{}},\n", .{try resultField(e, code)});
            if (w.success.len == 0) try e.w("                .success => {{}},\n", .{});
            try emitErrorArms(e, w, "                ");
            try e.w("            }}\n", .{});
        } else {
            for (w.success) |code| {
                try e.w("                .{s} => return .{s},\n", .{ try resultField(e, code), try resultField(e, code) });
            }
            try emitErrorArms(e, w, "                ");
            try e.w("            }}\n", .{});
        }
    } else {
        try e.w("            pfn({s});\n", .{args});
    }
    try e.w("        }}\n", .{});
}

fn emitPlain(e: *Emitter, w: Wrapper) !void {
    const payload = w.payload;
    const ret = try returnType(e, w, payload, false);
    const sig = try signature(e, w, false);

    const pure = !w.returns_result and w.ret_out == null and w.asserts.len == 0 and
        !hasOptionalSlice(w) and !hasPromotedOut(w);

    try docComment(e, w);
    try e.w("        pub {s}fn {s}({s}) {s} {{\n", .{ if (pure) "inline " else "", w.zig_name, sig, ret });
    try emitLoad(e, w);
    try emitAsserts(e, w);
    try emitOptionalSlicePtrs(e, w);

    const override = try e.a.alloc(?[]const u8, w.params.len);
    @memset(override, null);
    if (hasPromotedOut(w)) {
        const st = sTypeDefaultFor(e, w);
        if (st) |field| {
            try e.w("            var out: {s} = undefined;\n", .{payload});
            try e.w("            out.s_type = .{s};\n", .{field});
            try e.w("            out.p_next = null;\n", .{});
        } else {
            try e.w("            var out: {s} = undefined;\n", .{payload});
        }
    }
    const args = try callArgs(e, w, override);

    if (w.returns_result) {
        try e.w("            const result = pfn({s});\n", .{args});
        if (w.trivial_success) {
            try e.w("            switch (result) {{\n", .{});
            for (w.success) |code| {
                try e.w("                .{s} => {{}},\n", .{try resultField(e, code)});
            }
            if (w.success.len == 0) try e.w("                .success => {{}},\n", .{});
            try emitErrorArms(e, w, "                ");
            try e.w("            }}\n", .{});
            if (std.mem.eql(u8, payload, "void")) {
                try e.w("            return;\n", .{});
            } else {
                try e.w("            return out;\n", .{});
            }
        } else {
            try e.w("            const status: {s}Status = switch (result) {{\n", .{w.pascal});
            for (w.success) |code| {
                const f = try resultField(e, code);
                try e.w("                .{s} => .{s},\n", .{ f, f });
            }
            try emitErrorArms(e, w, "                ");
            try e.w("            }};\n", .{});
            if (std.mem.eql(u8, payload, "void")) {
                try e.w("            return status;\n", .{});
            } else {
                try e.w("            return .{{ .value = out, .status = status }};\n", .{});
            }
        }
    } else if (hasPromotedOut(w)) {
        try e.w("            pfn({s});\n            return out;\n", .{args});
    } else if (std.mem.eql(u8, payload, "void")) {
        try e.w("            pfn({s});\n", .{args});
    } else {
        try e.w("            return pfn({s});\n", .{args});
    }
    try e.w("        }}\n\n", .{});
}

fn sTypeDefaultFor(e: *Emitter, w: Wrapper) ?[]const u8 {
    const idx = for (w.params, 0..) |pi, i| {
        if (pi.kind == .ret_out) break i;
    } else return null;
    const c_type = w.target.params[idx].decl.type_name;
    const t = e.reg.resolveType(c_type) orelse return null;
    if (t.category != .structure) return null;
    const st = switch (t.data) {
        .structure => |sd| sd,
        else => return null,
    };
    for (st.members) |m| {
        if (!std.mem.eql(u8, m.name, "sType")) continue;
        const values = m.values orelse return null;
        var it = std.mem.splitScalar(u8, values, ',');
        const first = it.next() orelse return null;
        const ev = naming.enumValueName(e.a, e.tags, m.decl.type_name, first, false) catch return null;
        return naming.escapeIdent(e.a, ev) catch return null;
    }
    return null;
}

fn hasPromotedOut(w: Wrapper) bool {
    for (w.params) |pi| {
        if (pi.kind == .ret_out) return true;
    }
    return false;
}

fn emitTwoCallBuffer(e: *Emitter, w: Wrapper, tc: TwoCall) !void {
    const multi = tc.arrays.len > 1;
    const payload = try callPayload(e, w);
    const ret = try returnType(e, w, payload, false);
    const sig = try signature(e, w, false);

    var cd = w.params[tc.count].m.decl;
    cd.ptr_depth -= 1;
    const cnt_ty = try e.render(cd, .{});

    try docComment(e, w);
    try e.w("        pub fn {s}({s}) {s} {{\n", .{ w.zig_name, sig, ret });
    try emitLoad(e, w);
    try emitAsserts(e, w);
    try emitOptionalSlicePtrs(e, w);

    const override = try e.a.alloc(?[]const u8, w.params.len);
    @memset(override, null);
    override[tc.count] = "&count";

    if (multi) {
        try e.w("            var count: {s} = 0;\n", .{cnt_ty});
        for (tc.arrays, 0..) |ai, k| {
            const pi = w.params[ai];
            const local = try e.p("ptr{d}", .{k});
            try e.w("            const {s}: {s} = if ({s}) |v| {s}v.ptr{s} else null;\n", .{
                local,
                pi.raw_ty,
                pi.name,
                if (pi.void_elem) "@ptrCast(" else "",
                if (pi.void_elem) ")" else "",
            });
            try e.w(
                "            if ({s}) |v| {{\n                if (count == 0) count = @intCast(v.len) else std.debug.assert(v.len == count);\n            }}\n",
                .{pi.name},
            );
            override[ai] = local;
        }
    } else {
        const ai = tc.arrays[0];
        try e.w("            var count: {s} = @intCast({s}.len);\n", .{ cnt_ty, w.params[ai].name });
        override[ai] = if (w.params[ai].void_elem)
            try e.p("@ptrCast({s}.ptr)", .{w.params[ai].name})
        else
            try e.p("{s}.ptr", .{w.params[ai].name});
    }

    const args = try callArgs(e, w, override);
    const value_expr = if (multi)
        "count"
    else
        try e.p("{s}[0..count]", .{w.params[tc.arrays[0]].name});

    if (w.returns_result) {
        try e.w("            const result = pfn({s});\n", .{args});
        if (w.trivial_success) {
            try e.w("            switch (result) {{\n", .{});
            for (w.success) |code| try e.w("                .{s} => {{}},\n", .{try resultField(e, code)});
            try emitErrorArms(e, w, "                ");
            try e.w("            }}\n            return {s};\n", .{value_expr});
        } else {
            try e.w("            const status: {s}Status = switch (result) {{\n", .{w.pascal});
            for (w.success) |code| {
                const f = try resultField(e, code);
                try e.w("                .{s} => .{s},\n", .{ f, f });
            }
            try emitErrorArms(e, w, "                ");
            try e.w("            }};\n", .{});
            try e.w("            return .{{ .value = {s}, .status = status }};\n", .{value_expr});
        }
    } else {
        try e.w("            pfn({s});\n            return {s};\n", .{ args, value_expr });
    }
    try e.w("        }}\n\n", .{});
}

fn emitTwoCallAlloc(e: *Emitter, w: Wrapper, tc: TwoCall) !void {
    const multi = tc.arrays.len > 1;
    const payload = if (multi)
        try e.p("{s}Arrays", .{w.pascal})
    else
        try e.p("[]{s}", .{w.params[tc.arrays[0]].elem});
    const ret = if (w.returns_result)
        try e.p("({s}Error || Allocator.Error)!{s}", .{ w.pascal, payload })
    else
        try e.p("Allocator.Error!{s}", .{payload});
    const sig = try signature(e, w, true);

    var cd = w.params[tc.count].m.decl;
    cd.ptr_depth -= 1;
    const cnt_ty = try e.render(cd, .{});

    var retries = false;
    for (w.success) |code| {
        if (std.mem.eql(u8, code, "VK_INCOMPLETE")) retries = true;
    }

    try docComment(e, w);
    try e.w("        pub fn {s}Alloc({s}) {s} {{\n", .{ w.zig_name, sig, ret });
    try emitLoad(e, w);
    try emitAsserts(e, w);
    try emitOptionalSlicePtrs(e, w);

    const probe = try e.a.alloc(?[]const u8, w.params.len);
    @memset(probe, null);
    probe[tc.count] = "&count";
    for (tc.arrays) |ai| probe[ai] = "null";
    const probe_args = try callArgs(e, w, probe);

    const fill = try e.a.alloc(?[]const u8, w.params.len);
    @memset(fill, null);
    fill[tc.count] = "&n";
    for (tc.arrays) |ai| {
        const b = try bufName(e, ai, multi);
        fill[ai] = if (w.params[ai].void_elem)
            try e.p("@ptrCast({s}.ptr)", .{b})
        else
            try e.p("{s}.ptr", .{b});
    }
    const fill_args = try callArgs(e, w, fill);

    const ind: []const u8 = if (retries) "                " else "            ";
    if (retries) try e.w("            while (true) {{\n", .{});

    try e.w("{s}var count: {s} = 0;\n", .{ ind, cnt_ty });
    if (w.returns_result) {
        try e.w("{s}switch (pfn({s})) {{\n", .{ ind, probe_args });
        for (w.success) |code| try e.w("{s}    .{s} => {{}},\n", .{ ind, try resultField(e, code) });
        try emitErrorArms(e, w, try e.p("{s}    ", .{ind}));
        try e.w("{s}}}\n", .{ind});
    } else {
        try e.w("{s}pfn({s});\n", .{ ind, probe_args });
    }

    for (tc.arrays) |ai| {
        const b = try bufName(e, ai, multi);
        try e.w("{s}const {s} = try gpa.alloc({s}, count);\n", .{ ind, b, w.params[ai].elem });
        try e.w("{s}errdefer gpa.free({s});\n", .{ ind, b });
    }
    try e.w("{s}var n: {s} = count;\n", .{ ind, cnt_ty });

    if (w.returns_result) {
        try e.w("{s}switch (pfn({s})) {{\n", .{ ind, fill_args });
        for (w.success) |code| {
            const f = try resultField(e, code);
            if (retries and std.mem.eql(u8, code, "VK_INCOMPLETE")) {
                try e.w("{s}    .{s} => {{\n", .{ ind, f });
                for (tc.arrays) |ai| try e.w("{s}        gpa.free({s});\n", .{ ind, try bufName(e, ai, multi) });
                try e.w("{s}        continue;\n{s}    }},\n", .{ ind, ind });
            } else {
                try e.w("{s}    .{s} => {{}},\n", .{ ind, f });
            }
        }
        try emitErrorArms(e, w, try e.p("{s}    ", .{ind}));
        try e.w("{s}}}\n", .{ind});
    } else {
        try e.w("{s}pfn({s});\n", .{ ind, fill_args });
    }

    if (multi) {
        for (tc.arrays) |ai| {
            const b = try bufName(e, ai, multi);
            try e.w("{s}const {s}_out = if (n == {s}.len) {s} else try gpa.realloc({s}, n);\n", .{
                ind, b, b, b, b,
            });
        }
        try e.w("{s}return .{{\n", .{ind});
        for (tc.arrays) |ai| {
            try e.w("{s}    .{s} = {s}_out,\n", .{ ind, w.params[ai].name, try bufName(e, ai, multi) });
        }
        try e.w("{s}}};\n", .{ind});
    } else {
        const b = try bufName(e, tc.arrays[0], multi);
        try e.w("{s}if (n == {s}.len) return {s};\n", .{ ind, b, b });
        try e.w("{s}return try gpa.realloc({s}, n);\n", .{ ind, b });
    }

    if (retries) try e.w("            }}\n", .{});
    try e.w("        }}\n\n", .{});
}

fn bufName(e: *Emitter, ai: usize, multi: bool) ![]const u8 {
    return if (multi) e.p("buf{d}", .{ai}) else "buf";
}
