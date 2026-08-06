//! C declarator to Zig type rendering, shared by the Layer 0 and Layer 1
//! emitters so that both spell every generated type identically.

const std = @import("std");
const reg_mod = @import("registry.zig");
const naming = @import("naming.zig");

const Registry = reg_mod.Registry;
const Decl = reg_mod.Decl;
const Member = reg_mod.Member;
const Allocator = std.mem.Allocator;

pub const Error = error{UnmappedType} || Allocator.Error;

pub const Ctx = struct {
    a: Allocator,
    reg: *Registry,
    prefix: []const u8 = "",
    externals: std.StringArrayHashMapUnmanaged(void) = .empty,
    external_refs: usize = 0,
};

pub fn primitive(c_name: []const u8) ?[]const u8 {
    const table = .{
        .{ "void", "void" },
        .{ "char", "u8" },
        .{ "uint8_t", "u8" },
        .{ "int8_t", "i8" },
        .{ "uint16_t", "u16" },
        .{ "int16_t", "i16" },
        .{ "uint32_t", "u32" },
        .{ "int32_t", "i32" },
        .{ "uint64_t", "u64" },
        .{ "int64_t", "i64" },
        .{ "size_t", "usize" },
        .{ "int", "c_int" },
        .{ "float", "f32" },
        .{ "double", "f64" },
    };
    inline for (table) |row| {
        if (std.mem.eql(u8, c_name, row[0])) return row[1];
    }
    return null;
}

pub fn baseType(ctx: *Ctx, c_name: []const u8, behind_pointer: bool) ![]const u8 {
    if (primitive(c_name)) |p| {
        if (behind_pointer and std.mem.eql(u8, p, "void")) return "anyopaque";
        return p;
    }
    if (ctx.reg.types.getPtr(c_name)) |t| {
        const is_platform = t.category == .external or
            (t.category == .basetype and switch (t.data) {
                .basetype => |b| b.underlying == null,
                else => false,
            });
        if (!is_platform) {
            const bare = if (t.category == .funcpointer)
                try naming.funcPointerName(ctx.a, c_name)
            else
                naming.typeName(c_name);
            if (ctx.prefix.len == 0) return bare;
            return std.fmt.allocPrint(ctx.a, "{s}{s}", .{ ctx.prefix, bare });
        }
        return std.fmt.allocPrint(ctx.a, "platform.{s}", .{naming.typeName(c_name)});
    }

    if (!ctx.externals.contains(c_name)) {
        try ctx.externals.put(ctx.a, c_name, {});
        ctx.external_refs += 1;
    }
    return try std.fmt.allocPrint(ctx.a, "platform.{s}", .{naming.typeName(c_name)});
}

pub const TypeOpts = struct {
    optional: bool = false,
    many: bool = false,
    null_terminated: bool = false,
};

pub fn renderType(ctx: *Ctx, d: Decl, opts: TypeOpts) Error![]const u8 {
    var cur = try baseType(ctx, d.type_name, d.ptr_depth > 0);
    const is_char = std.mem.eql(u8, d.type_name, "char");
    const is_void = std.mem.eql(u8, d.type_name, "void");

    if (d.ptr_depth == 0 and d.array.len == 0 and opts.optional) {
        if (ctx.reg.resolveType(d.type_name)) |t| {
            if (t.category == .funcpointer) return std.fmt.allocPrint(ctx.a, "?{s}", .{cur});
        }
    }

    var level: u8 = 0;
    while (level < d.ptr_depth) : (level += 1) {
        const innermost = level == 0;
        const outermost = level == d.ptr_depth - 1;

        const is_const = if (innermost) d.is_const else d.inner_const;
        const c = if (is_const) "const " else "";

        if (innermost and is_void) {
            cur = try std.fmt.allocPrint(ctx.a, "*{s}anyopaque", .{c});
        } else if (innermost and is_char and (opts.null_terminated or !opts.many)) {
            cur = try std.fmt.allocPrint(ctx.a, "[*:0]{s}u8", .{c});
        } else if (opts.many and outermost and isOpaqueElem(ctx, d.type_name)) {
            cur = try std.fmt.allocPrint(ctx.a, "*{s}anyopaque", .{c});
        } else if (opts.many and outermost) {
            cur = try std.fmt.allocPrint(ctx.a, "[*]{s}{s}", .{ c, cur });
        } else if (!innermost) {
            cur = try std.fmt.allocPrint(ctx.a, "[*]{s}{s}", .{ c, cur });
        } else {
            cur = try std.fmt.allocPrint(ctx.a, "*{s}{s}", .{ c, cur });
        }

        if (outermost and opts.optional) {
            cur = try std.fmt.allocPrint(ctx.a, "?{s}", .{cur});
        }
    }

    var i = d.array.len;
    while (i > 0) {
        i -= 1;
        const dim = d.array[i];
        const dim_z = if (std.ascii.isDigit(dim[0]))
            dim
        else
            try std.fmt.allocPrint(ctx.a, "{s}", .{naming.constantName(dim)});
        cur = try std.fmt.allocPrint(ctx.a, "[{s}]{s}", .{ dim_z, cur });
    }

    return cur;
}

fn isOpaqueElem(ctx: *Ctx, c_name: []const u8) bool {
    if (primitive(c_name) != null) return false;
    const t = ctx.reg.types.getPtr(c_name) orelse return true;
    if (t.category == .external) return true;
    if (t.category == .basetype) {
        return switch (t.data) {
            .basetype => |b| b.underlying == null,
            else => false,
        };
    }
    return false;
}

fn noAutoValidityNullable(m: Member) bool {
    return m.decl.ptr_depth > 0 and m.no_auto_validity;
}

pub fn memberOpts(m: Member) TypeOpts {
    return .{
        .optional = m.isOptional() or noAutoValidityNullable(m),
        .many = m.lenCount() != null,
        .null_terminated = m.isNullTerminated(),
    };
}
