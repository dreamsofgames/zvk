//! Emitter for `src/generated/raw.zig`, the C-ABI-faithful Layer 0 surface:
//! constants, base types, handles, enums, bitmasks, structs, unions, and command
//! function-pointer types.

const std = @import("std");
const reg_mod = @import("registry.zig");
const naming = @import("naming.zig");
const ctype = @import("ctype.zig");

const Registry = reg_mod.Registry;
const Decl = reg_mod.Decl;
const Member = reg_mod.Member;
const Allocator = std.mem.Allocator;

pub const Stats = struct {
    handles: usize = 0,
    enums: usize = 0,
    bitmasks: usize = 0,
    structs: usize = 0,
    unions: usize = 0,
    funcpointers: usize = 0,
    basetypes: usize = 0,
    constants: usize = 0,
    commands: usize = 0,
    command_aliases: usize = 0,
    type_aliases: usize = 0,
    enum_values: usize = 0,
    extensions: usize = 0,
    external_refs: usize = 0,
};

pub const EmitError = error{
    UnmappedType,
    BitfieldRunNotWord,
    NameCollision,
} || Allocator.Error;

pub const Emitter = struct {
    a: Allocator,
    reg: *Registry,
    buf: std.ArrayList(u8) = .empty,
    tags: naming.Tags,
    spec_major: []const u8 = "1",
    spec_minor: []const u8 = "0",
    stats: Stats = .{},
    ct: ctype.Ctx,

    fn w(self: *Emitter, comptime fmt: []const u8, args: anytype) !void {
        try self.buf.print(self.a, fmt, args);
    }
};

const TypeOpts = ctype.TypeOpts;
const primitive = ctype.primitive;
const memberOpts = ctype.memberOpts;

fn renderType(e: *Emitter, d: Decl, opts: TypeOpts) EmitError![]const u8 {
    return ctype.renderType(&e.ct, d, opts);
}

fn arrayPtrNullable(s: reg_mod.Struct, m: Member) bool {
    if (m.decl.ptr_depth == 0) return false;
    const count_name = m.lenCount() orelse return false;
    for (s.members) |other| {
        if (!std.mem.eql(u8, other.name, count_name)) continue;
        return other.isOptional();
    }
    return false;
}

pub fn emit(a: Allocator, reg: *Registry, spec_version: []const u8, date: []const u8) ![]u8 {
    var tag_list: std.ArrayList([]const u8) = .empty;
    for (reg.tags.items) |t| try tag_list.append(a, t);

    var e: Emitter = .{
        .a = a,
        .reg = reg,
        .tags = .{ .list = tag_list.items },
        .ct = .{ .a = a, .reg = reg },
    };

    {
        var it = std.mem.splitScalar(u8, spec_version, '.');
        if (it.next()) |ma| e.spec_major = ma;
        if (it.next()) |mi| e.spec_minor = mi;
    }

    try emitHeader(&e, spec_version, date);
    try emitConstants(&e);
    try emitBaseTypes(&e);
    try emitHandles(&e);
    try emitEnums(&e);
    try emitBitmasks(&e);
    try emitFuncPointers(&e);
    try emitStructs(&e);
    try emitCommandTypes(&e);

    e.stats.external_refs = e.ct.external_refs;
    return e.buf.toOwnedSlice(a);
}

fn emitHeader(e: *Emitter, spec_version: []const u8, date: []const u8) !void {
    try e.w(
        \\//! Layer 0 of zvk: the C-ABI-faithful Vulkan bindings, generated from
        \\//! `vk.xml` {s} on {s}. Regenerate with `zig build generate`
        \\//! rather than editing this file.
        \\
        \\const std = @import("std");
        \\const platform = @import("platform.zig");
        \\
        \\
    , .{ spec_version, date });
}

fn emitConstants(e: *Emitter) !void {
    for (e.reg.constants.items) |c| {
        if (c.alias != null) continue;
        const name = naming.constantName(c.name);
        const zig_type = if (c.c_type) |t| primitive(t) orelse "u32" else "u32";
        const value = try cLiteralToZig(e.a, c.raw, zig_type);
        try e.w("/// `{s}`\npub const {s}: {s} = {s};\n", .{ c.name, name, zig_type, value });
        e.stats.constants += 1;
    }
    try e.w(
        \\
        \\/// `VK_HEADER_VERSION`
        \\pub const HEADER_VERSION: u32 = {s};
        \\
        \\/// `VK_HEADER_VERSION_COMPLETE`
        \\pub const HEADER_VERSION_COMPLETE: u32 =
        \\    (@as(u32, {s}) << 22) | (@as(u32, {s}) << 12) | HEADER_VERSION;
        \\
        \\
    , .{ e.reg.header_version, e.spec_major, e.spec_minor });

    for (e.reg.constants.items) |c| {
        const target = c.alias orelse continue;
        try e.w("/// `{s}`\npub const {s} = {s};\n", .{
            c.name, naming.constantName(c.name), naming.constantName(target),
        });
    }
    try e.w("\n", .{});
}

fn cLiteralToZig(a: Allocator, raw: []const u8, zig_type: []const u8) ![]const u8 {
    var s = std.mem.trim(u8, raw, " \t");
    while (s.len >= 2 and s[0] == '(' and s[s.len - 1] == ')') {
        s = std.mem.trim(u8, s[1 .. s.len - 1], " \t");
    }
    const complement = s.len > 0 and s[0] == '~';
    if (complement) s = s[1..];

    var end = s.len;
    while (end > 0) {
        const c = s[end - 1];
        if (c == 'U' or c == 'u' or c == 'L' or c == 'l' or c == 'F' or c == 'f') {
            end -= 1;
        } else break;
    }
    s = s[0..end];

    if (complement) {
        return std.fmt.allocPrint(a, "~@as({s}, {s})", .{ zig_type, s });
    }
    if (std.mem.eql(u8, zig_type, "f32") and std.mem.indexOfScalar(u8, s, '.') == null) {
        return std.fmt.allocPrint(a, "{s}.0", .{s});
    }
    return a.dupe(u8, s);
}

fn emitBaseTypes(e: *Emitter) !void {
    for (e.reg.live_types.keys()) |name| {
        const t = e.reg.types.getPtr(name) orelse continue;
        if (t.category != .basetype or t.alias != null) continue;
        const bt = switch (t.data) {
            .basetype => |b| b,
            else => continue,
        };
        const under = bt.underlying orelse {
            continue;
        };
        const z = primitive(under) orelse continue;
        if (bt.ptr_depth > 0) {
            const pointee = if (std.mem.eql(u8, z, "void")) "anyopaque" else z;
            try e.w("/// `{s}`\npub const {s} = ?*{s};\n", .{ name, naming.typeName(name), pointee });
            e.stats.basetypes += 1;
            continue;
        }
        try e.w("/// `{s}`\npub const {s} = {s};\n", .{ name, naming.typeName(name), z });
        e.stats.basetypes += 1;
    }
    try e.w("\n", .{});
}

fn emitHandles(e: *Emitter) !void {
    for (e.reg.live_types.keys()) |name| {
        const t = e.reg.types.getPtr(name) orelse continue;
        if (t.category != .handle or t.alias != null) continue;
        const h = switch (t.data) {
            .handle => |h| h,
            else => continue,
        };
        const backing = if (h.dispatchable) "usize" else "u64";
        try e.w(
            \\/// `{s}`
            \\pub const {s} = enum({s}) {{ null_handle = 0, _ }};
            \\
        , .{
            name,
            naming.typeName(name),
            backing,
        });
        e.stats.handles += 1;
    }
    try emitAliasesFor(e, .handle);
    try e.w("\n", .{});
}

fn emitAliasesFor(e: *Emitter, cat: reg_mod.Category) !void {
    for (e.reg.live_types.keys()) |name| {
        const t = e.reg.types.getPtr(name) orelse continue;
        const target = t.alias orelse continue;
        if (t.category != cat) continue;
        if (!e.reg.live_types.contains(target)) continue;
        const from = if (cat == .funcpointer) try naming.funcPointerName(e.a, name) else naming.typeName(name);
        const to = if (cat == .funcpointer) try naming.funcPointerName(e.a, target) else naming.typeName(target);
        try e.w("/// `{s}`\npub const {s} = {s};\n", .{ name, from, to });
        e.stats.type_aliases += 1;
    }
}

fn flagsTypeFor(e: *Emitter, name: []const u8) ?[]const u8 {
    const group = e.reg.groups.getPtr(name) orelse return null;
    if (group.kind != .bitmask) return null;
    for (e.reg.live_types.keys()) |other| {
        const t = e.reg.types.getPtr(other) orelse continue;
        if (t.category != .bitmask or t.alias != null) continue;
        switch (t.data) {
            .bitmask => |bm| {
                const be = bm.bits_enum orelse continue;
                if (std.mem.eql(u8, be, name)) return other;
            },
            else => {},
        }
    }
    return null;
}

fn emitEnums(e: *Emitter) !void {
    for (e.reg.live_types.keys()) |name| {
        const t = e.reg.types.getPtr(name) orelse continue;
        if (t.category != .enumeration or t.alias != null) continue;
        if (flagsTypeFor(e, name)) |flags_name| {
            try e.w("/// `{s}`\npub const {s} = {s};\n\n", .{
                name, naming.typeName(name), naming.typeName(flags_name),
            });
            e.stats.type_aliases += 1;
            continue;
        }

        const group = e.reg.groups.getPtr(name) orelse {
            try e.w("/// `{s}`\npub const {s} = enum(i32) {{ _ }};\n\n", .{ name, naming.typeName(name) });
            e.stats.enums += 1;
            continue;
        };

        try e.w("/// `{s}`\npub const {s} = enum(i32) {{\n", .{ name, naming.typeName(name) });

        var seen_values: std.AutoArrayHashMapUnmanaged(i64, []const u8) = .empty;
        defer seen_values.deinit(e.a);
        var deferred: std.ArrayList(reg_mod.EnumValue) = .empty;
        defer deferred.deinit(e.a);

        for (group.values.items) |v| {
            if (v.alias != null) {
                try deferred.append(e.a, v);
                continue;
            }
            const val = v.value orelse continue;
            if (seen_values.get(val) != null) {
                try deferred.append(e.a, v);
                continue;
            }
            const field = try naming.escapeIdent(e.a, try naming.enumValueName(e.a, e.tags, name, v.name, false));
            try seen_values.put(e.a, val, field);
            try e.w("    /// `{s}`\n    {s} = {d},\n", .{ v.name, field, val });
            e.stats.enum_values += 1;
        }
        try e.w("    _,\n", .{});

        for (deferred.items) |v| {
            const field = try naming.escapeIdent(e.a, try naming.enumValueName(e.a, e.tags, name, v.name, false));
            const target: ?[]const u8 = if (v.alias) |al|
                try naming.escapeIdent(e.a, try naming.enumValueName(e.a, e.tags, name, al, false))
            else if (v.value) |val| seen_values.get(val) else null;
            const tgt = target orelse continue;
            if (std.mem.eql(u8, tgt, field)) continue;
            try e.w("    /// `{s}`\n    pub const {s}: @This() = .{s};\n", .{ v.name, field, tgt });
        }
        try e.w("}};\n\n", .{});
        e.stats.enums += 1;
    }
    try emitAliasesFor(e, .enumeration);
    try e.w("\n", .{});
}

fn emitBitmasks(e: *Emitter) !void {
    for (e.reg.live_types.keys()) |name| {
        const t = e.reg.types.getPtr(name) orelse continue;
        if (t.category != .bitmask or t.alias != null) continue;
        const bm = switch (t.data) {
            .bitmask => |b| b,
            else => continue,
        };
        try emitOneBitmask(e, name, bm);
        e.stats.bitmasks += 1;
    }
    try emitAliasesFor(e, .bitmask);
    try e.w("\n", .{});
}

fn emitOneBitmask(e: *Emitter, name: []const u8, bm: reg_mod.Bitmask) !void {
    const width = bm.width;
    const zig_name = naming.typeName(name);

    var bits: [64]?[]const u8 = @splat(null);
    var bit_c_names: [64]?[]const u8 = @splat(null);
    var combos: std.ArrayList(struct { name: []const u8, value: i64 }) = .empty;
    defer combos.deinit(e.a);
    var aliases: std.ArrayList(struct { name: []const u8, target: []const u8 }) = .empty;
    defer aliases.deinit(e.a);

    var claimed: std.StringHashMapUnmanaged([]const u8) = .empty;
    defer claimed.deinit(e.a);

    if (bm.bits_enum) |group_name| {
        if (e.reg.groups.getPtr(group_name)) |group| {
            for (group.values.items) |v| {
                const field = try naming.escapeIdent(
                    e.a,
                    try naming.enumValueName(e.a, e.tags, group_name, v.name, true),
                );
                const meaning = if (v.alias) |al|
                    al
                else if (v.bitpos) |bp|
                    try std.fmt.allocPrint(e.a, "bit{d}", .{bp})
                else if (v.value) |val|
                    try std.fmt.allocPrint(e.a, "val{d}", .{val})
                else
                    continue;

                if (claimed.get(field)) |prev| {
                    if (!std.mem.eql(u8, prev, meaning) and
                        !aliasesAgree(e, group_name, prev, meaning))
                    {
                        std.debug.print(
                            "emit_raw: {s}: name '{s}' claimed by two different values ({s} vs {s})\n",
                            .{ name, field, prev, meaning },
                        );
                        return error.NameCollision;
                    }
                    continue;
                }
                try claimed.put(e.a, field, meaning);

                if (v.alias) |al| {
                    try aliases.append(e.a, .{
                        .name = field,
                        .target = try naming.escapeIdent(
                            e.a,
                            try naming.enumValueName(e.a, e.tags, group_name, al, true),
                        ),
                    });
                } else if (v.bitpos) |bp| {
                    if (bp < width and bits[bp] == null) {
                        bits[bp] = field;
                        bit_c_names[bp] = v.name;
                        e.stats.enum_values += 1;
                    }
                } else if (v.value) |val| {
                    try combos.append(e.a, .{ .name = field, .value = val });
                }
            }
        }
    }

    try e.w("/// `{s}`\npub const {s} = packed struct({s}) {{\n", .{
        name, zig_name, if (width == 64) "u64" else "u32",
    });

    var i: u16 = 0;
    while (i < width) {
        if (bits[i]) |field| {
            if (bit_c_names[i]) |c_name| try e.w("    /// `{s}`\n", .{c_name});
            try e.w("    {s}: bool = false,\n", .{field});
            i += 1;
        } else {
            const start = i;
            while (i < width and bits[i] == null) i += 1;
            try e.w("    _reserved_{d}: u{d} = 0,\n", .{ start, i - start });
        }
    }

    for (combos.items) |c| {
        try e.w("    pub const {s}: @This() = @bitCast(@as(u{d}, {d}));\n", .{ c.name, width, c.value });
    }
    for (aliases.items) |al| {
        if (std.mem.eql(u8, al.name, al.target)) continue;
        var target_is_bit = false;
        for (bits) |b| {
            if (b) |field| {
                if (std.mem.eql(u8, field, al.target)) target_is_bit = true;
            }
        }
        if (target_is_bit) {
            try e.w("    pub const {s}: @This() = .{{ .{s} = true }};\n", .{ al.name, al.target });
        } else {
            try e.w("    pub const {s}: @This() = {s};\n", .{ al.name, al.target });
        }
    }

    try e.w("}};\n", .{});
}

fn aliasesAgree(e: *Emitter, group_name: []const u8, a_name: []const u8, b_name: []const u8) bool {
    const group = e.reg.groups.getPtr(group_name) orelse return false;
    const resolve = struct {
        fn f(g: *const reg_mod.EnumGroup, start: []const u8) []const u8 {
            var cur = start;
            var hops: u8 = 0;
            outer: while (hops < 8) : (hops += 1) {
                for (g.values.items) |v| {
                    if (!std.mem.eql(u8, v.name, cur)) continue;
                    if (v.alias) |al| {
                        cur = al;
                        continue :outer;
                    }
                    if (v.bitpos) |bp| return std.fmt.allocPrint(
                        std.heap.page_allocator,
                        "bit{d}",
                        .{bp},
                    ) catch cur;
                    return cur;
                }
                return cur;
            }
            return cur;
        }
    }.f;
    return std.mem.eql(u8, resolve(group, a_name), resolve(group, b_name));
}

fn renderReturnType(e: *Emitter, d: Decl) EmitError![]const u8 {
    const rendered = try renderType(e, d, .{});
    if (d.ptr_depth == 0) {
        if (e.reg.resolveType(d.type_name)) |t| {
            if (t.category == .funcpointer) {
                return std.fmt.allocPrint(e.a, "?{s}", .{rendered});
            }
        }
    }
    return rendered;
}

fn emitFuncPointers(e: *Emitter) !void {
    for (e.reg.live_types.keys()) |name| {
        const t = e.reg.types.getPtr(name) orelse continue;
        if (t.category != .funcpointer or t.alias != null) continue;
        const fp = switch (t.data) {
            .funcpointer => |f| f,
            else => continue,
        };
        try e.w("/// `{s}`\npub const {s} = *const fn (", .{ name, try naming.funcPointerName(e.a, name) });
        for (fp.params, 0..) |p, i| {
            if (i > 0) try e.w(", ", .{});
            var opts = memberOpts(p);
            if (p.decl.ptr_depth > 0) opts.optional = true;
            const ty = try renderType(e, p.decl, opts);
            try e.w("{s}", .{ty});
        }
        const ret = try renderReturnType(e, fp.return_decl);
        try e.w(") callconv(.c) {s};\n", .{ret});
        e.stats.funcpointers += 1;
    }
    try e.w("\n", .{});
}

fn emitStructs(e: *Emitter) !void {
    for (e.reg.live_types.keys()) |name| {
        const t = e.reg.types.getPtr(name) orelse continue;
        if (t.alias != null) continue;
        switch (t.category) {
            .structure => try emitStruct(e, name, t.data.structure, false),
            .onion => try emitStruct(e, name, t.data.structure, true),
            else => continue,
        }
    }
    try emitAliasesFor(e, .structure);
    try emitAliasesFor(e, .onion);
    try e.w("\n", .{});
}

fn emitStruct(e: *Emitter, name: []const u8, s: reg_mod.Struct, is_union: bool) !void {
    const zig_name = naming.typeName(name);
    const kw = if (is_union) "extern union" else "extern struct";
    try e.w("/// `{s}`\npub const {s} = {s} {{\n", .{ name, zig_name, kw });

    var idx: usize = 0;
    var run_index: usize = 0;
    while (idx < s.members.len) {
        const m = s.members[idx];
        if (m.decl.bits != null) {
            const start = idx;
            var total: u16 = 0;
            while (idx < s.members.len) : (idx += 1) {
                const b = s.members[idx].decl.bits orelse break;
                if (total + b > 32) break;
                total += b;
            }
            if (total != 32) {
                std.debug.print(
                    "emit_raw: {s}: bitfield run of {d} bits is not a 32-bit word\n",
                    .{ name, total },
                );
                return error.BitfieldRunNotWord;
            }
            try e.w("    bits_{d}: packed struct(u32) {{\n", .{run_index});
            for (s.members[start..idx]) |bf| {
                const fname = try naming.escapeIdent(e.a, try naming.fieldName(e.a, bf.name));
                try e.w("        /// `{s}`\n        {s}: u{d} = 0,\n", .{ bf.name, fname, bf.decl.bits.? });
            }
            try e.w("    }} = .{{}},\n", .{});
            run_index += 1;
            continue;
        }

        const fname = try naming.escapeIdent(e.a, try naming.fieldName(e.a, m.name));
        var opts = memberOpts(m);
        if (!opts.optional and arrayPtrNullable(s, m)) opts.optional = true;
        const ty = try renderType(e, m.decl, opts);

        var default: ?[]const u8 = null;
        if (!is_union) {
            if (m.values) |v| {
                var it = std.mem.splitScalar(u8, v, ',');
                const first = it.next().?;
                const ev = try naming.escapeIdent(
                    e.a,
                    try naming.enumValueName(e.a, e.tags, m.decl.type_name, first, false),
                );
                default = try std.fmt.allocPrint(e.a, ".{s}", .{ev});
            } else if (ty.len > 0 and ty[0] == '?') {
                default = "null";
            } else if (m.decl.ptr_depth == 0 and m.decl.array.len == 0 and
                std.mem.eql(u8, m.decl.type_name, "VkBool32"))
            {
                default = "FALSE";
            } else if (m.isOptional() and m.decl.ptr_depth == 0 and m.decl.array.len == 0) {
                if (primitive(m.decl.type_name)) |p| {
                    if (!std.mem.eql(u8, p, "void")) {
                        default = if (p[0] == 'f') "0.0" else "0";
                    }
                } else if (e.reg.resolveType(m.decl.type_name)) |t| {
                    switch (t.category) {
                        .bitmask => default = ".{}",
                        .handle => default = ".null_handle",
                        .basetype => {
                            const known_int = switch (t.data) {
                                .basetype => |b| if (b.underlying) |u|
                                    primitive(u) != null
                                else
                                    false,
                                else => false,
                            };
                            if (known_int) default = "0";
                        },
                        else => {},
                    }
                }
            }
        }

        if (default) |d| {
            try e.w("    /// `{s}`\n    {s}: {s} = {s},\n", .{ m.name, fname, ty, d });
        } else {
            try e.w("    /// `{s}`\n    {s}: {s},\n", .{ m.name, fname, ty });
        }
        idx += 1;
    }

    try e.w("\n    pub const c_name = \"{s}\";\n", .{name});

    if (s.extends.len > 0) {
        try e.w("\n    pub const extends = [_][]const u8{{", .{});
        for (s.extends, 0..) |x, i| {
            if (i > 0) try e.w(", ", .{});
            try e.w("\"{s}\"", .{x});
        }
        try e.w("}};\n", .{});
    }

    try e.w("}};\n\n", .{});
    if (is_union) e.stats.unions += 1 else e.stats.structs += 1;
}

fn emitCommandTypes(e: *Emitter) !void {
    for (e.reg.live_commands.keys()) |name| {
        const c = e.reg.commands.getPtr(name) orelse continue;
        const target = if (c.alias) |al| e.reg.commands.getPtr(al) orelse continue else c;

        try e.w("/// `{s}`\npub const Pfn{s} = *const fn (", .{ name, naming.pfnName(name) });
        for (target.params, 0..) |p, i| {
            if (i > 0) try e.w(", ", .{});
            const ty = try renderType(e, p.decl, memberOpts(p));
            try e.w("{s}", .{ty});
        }
        const ret = try renderReturnType(e, target.return_decl);
        try e.w(") callconv(.c) {s};\n", .{ret});

        if (c.alias != null) e.stats.command_aliases += 1 else e.stats.commands += 1;
    }
    try e.w("\n", .{});
}

pub fn emitCommandTable(e: *Emitter) !void {
    try e.w(
        \\pub const CommandInfo = struct {{
        \\    name: [:0]const u8,
        \\    Pfn: type,
        \\}};
        \\
        \\
    , .{});
}
