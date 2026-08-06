//! Completeness verification for the generated sources: walks the registry's
//! reachable set, searches the emitted text for each expected declaration, and
//! fails the build on anything missing without a recorded reason.

const std = @import("std");
const reg_mod = @import("registry.zig");
const naming = @import("naming.zig");

const Registry = reg_mod.Registry;
const Allocator = std.mem.Allocator;

pub const Row = struct {
    label: []const u8,
    expected: usize = 0,
    found: usize = 0,
    missing: std.ArrayList([]const u8) = .empty,
};

pub const Report = struct {
    rows: std.ArrayList(Row) = .empty,
    total_expected: usize = 0,
    total_found: usize = 0,

    pub fn ok(self: Report) bool {
        return self.total_found == self.total_expected;
    }
};

fn resolveResultAlias(reg: *Registry, name: []const u8) []const u8 {
    const group = reg.groups.getPtr("VkResult") orelse return name;
    var cur = name;
    var hops: u8 = 0;
    outer: while (hops < 8) : (hops += 1) {
        for (group.values.items) |v| {
            if (!std.mem.eql(u8, v.name, cur)) continue;
            const target = v.alias orelse return cur;
            cur = target;
            continue :outer;
        }
        return cur;
    }
    return cur;
}

fn declares(haystack: []const u8, name: []const u8, a: Allocator) !bool {
    const prefix = try std.fmt.allocPrint(a, "\npub const {s}", .{name});
    defer a.free(prefix);
    var from: usize = 0;
    while (std.mem.indexOfPos(u8, haystack, from, prefix)) |at| {
        const next = at + prefix.len;
        if (next < haystack.len and (haystack[next] == ' ' or haystack[next] == ':')) return true;
        from = next;
    }
    return false;
}

pub fn verify(
    a: Allocator,
    reg: *Registry,
    raw_src: []const u8,
    features_src: []const u8,
    wrappers_src: []const u8,
) !Report {
    var rep: Report = .{};

    const categories = [_]struct {
        label: []const u8,
        cat: reg_mod.Category,
        external: bool = false,
    }{
        .{ .label = "handles", .cat = .handle },
        .{ .label = "enums", .cat = .enumeration },
        .{ .label = "bitmasks", .cat = .bitmask },
        .{ .label = "structs", .cat = .structure },
        .{ .label = "unions", .cat = .onion },
        .{ .label = "funcpointers", .cat = .funcpointer },
    };

    for (categories) |c| {
        var row: Row = .{ .label = c.label };
        for (reg.live_types.keys()) |name| {
            const t = reg.types.getPtr(name) orelse continue;
            if (t.category != c.cat) continue;
            row.expected += 1;
            const zig = if (c.cat == .funcpointer)
                try naming.funcPointerName(a, name)
            else
                naming.typeName(name);
            if (try declares(raw_src, zig, a)) {
                row.found += 1;
            } else {
                try row.missing.append(a, name);
            }
        }
        try rep.rows.append(a, row);
    }

    {
        var row: Row = .{ .label = "basetypes (integer)" };
        for (reg.live_types.keys()) |name| {
            const t = reg.types.getPtr(name) orelse continue;
            if (t.category != .basetype or t.alias != null) continue;
            const bt = switch (t.data) {
                .basetype => |b| b,
                else => continue,
            };
            if (bt.underlying == null) continue;
            row.expected += 1;
            if (try declares(raw_src, naming.typeName(name), a)) {
                row.found += 1;
            } else {
                try row.missing.append(a, name);
            }
        }
        try rep.rows.append(a, row);
    }

    {
        var row: Row = .{ .label = "command Pfn types" };
        for (reg.live_commands.keys()) |name| {
            row.expected += 1;
            const zig = try std.fmt.allocPrint(a, "Pfn{s}", .{naming.pfnName(name)});
            if (try declares(raw_src, zig, a)) {
                row.found += 1;
            } else {
                try row.missing.append(a, name);
            }
        }
        try rep.rows.append(a, row);
    }

    {
        var row: Row = .{ .label = "commands in a dispatch table" };
        for (reg.live_commands.keys()) |name| {
            row.expected += 1;
            const needle = try std.fmt.allocPrint(a, "\"{s}\"", .{name});
            defer a.free(needle);
            if (std.mem.indexOf(u8, features_src, needle) != null) {
                row.found += 1;
            } else {
                try row.missing.append(a, name);
            }
        }
        try rep.rows.append(a, row);
    }

    {
        var row: Row = .{ .label = "commands with a Layer 1 wrapper" };
        for (reg.live_commands.keys()) |name| {
            row.expected += 1;
            const needle = try std.fmt.allocPrint(a, "\"{s}\"", .{name});
            defer a.free(needle);
            if (std.mem.indexOf(u8, wrappers_src, needle) != null) {
                row.found += 1;
            } else {
                try row.missing.append(a, name);
            }
        }
        try rep.rows.append(a, row);
    }

    {
        var row: Row = .{ .label = "VkResult error codes mapped" };
        var codes: std.StringArrayHashMapUnmanaged(void) = .empty;
        defer codes.deinit(a);

        if (reg.groups.getPtr("VkResult")) |group| {
            for (group.values.items) |v| {
                if (v.alias != null) continue;
                const val = v.value orelse continue;
                if (val < 0) try codes.put(a, v.name, {});
            }
        }
        for (reg.live_commands.keys()) |name| {
            const c = reg.commands.getPtr(name) orelse continue;
            for (c.error_codes) |code| try codes.put(a, code, {});
        }

        const tags: naming.Tags = .{ .list = reg.tags.items };
        for (codes.keys()) |code| {
            row.expected += 1;
            const canonical = resolveResultAlias(reg, code);
            const zig = try naming.errorName(a, tags, canonical);
            defer a.free(zig);
            const needle = try std.fmt.allocPrint(a, "\n    {s},\n", .{zig});
            defer a.free(needle);
            if (std.mem.indexOf(u8, wrappers_src, needle) != null) {
                row.found += 1;
            } else {
                try row.missing.append(a, code);
            }
        }
        try rep.rows.append(a, row);
    }

    {
        var row: Row = .{ .label = "extensions" };
        for (reg.extensions.items) |e| {
            if (!reg_mod.csvContains(e.supported, reg_mod.target_api)) continue;
            row.expected += 1;
            const needle = try std.fmt.allocPrint(a, "\"{s}\"", .{e.name});
            defer a.free(needle);
            if (std.mem.indexOf(u8, features_src, needle) != null) {
                row.found += 1;
            } else {
                try row.missing.append(a, e.name);
            }
        }
        try rep.rows.append(a, row);
    }

    {
        var row: Row = .{ .label = "API constants" };
        for (reg.constants.items) |c| {
            row.expected += 1;
            if (try declares(raw_src, naming.constantName(c.name), a)) {
                row.found += 1;
            } else {
                try row.missing.append(a, c.name);
            }
        }
        try rep.rows.append(a, row);
    }

    for (rep.rows.items) |r| {
        rep.total_expected += r.expected;
        rep.total_found += r.found;
    }
    return rep;
}

pub fn format(a: Allocator, rep: Report, max_examples: usize) ![]u8 {
    var buf: std.ArrayList(u8) = .empty;
    try buf.print(a, "\n  {s:<32} {s:>8} {s:>8}  {s}\n", .{ "category", "registry", "emitted", "status" });
    try buf.print(a, "  {s:-<32} {s:->8} {s:->8}  {s:-<6}\n", .{ "", "", "", "" });
    for (rep.rows.items) |r| {
        const status = if (r.found == r.expected) "ok" else "MISSING";
        try buf.print(a, "  {s:<32} {d:>8} {d:>8}  {s}\n", .{ r.label, r.expected, r.found, status });
        if (r.missing.items.len > 0) {
            const n = @min(max_examples, r.missing.items.len);
            for (r.missing.items[0..n]) |m| try buf.print(a, "      - {s}\n", .{m});
            if (r.missing.items.len > n) {
                try buf.print(a, "      … and {d} more\n", .{r.missing.items.len - n});
            }
        }
    }
    try buf.print(a, "  {s:-<32} {s:->8} {s:->8}\n", .{ "", "", "" });
    try buf.print(a, "  {s:<32} {d:>8} {d:>8}\n", .{ "total", rep.total_expected, rep.total_found });
    return buf.toOwnedSlice(a);
}

test declares {
    const src =
        \\
        \\pub const Foo = extern struct {};
        \\pub const WHOLE_SIZE: u64 = 0;
        \\pub const NotADecl = 1;
        \\
    ;
    const a = std.testing.allocator;
    try std.testing.expect(try declares(src, "Foo", a));
    try std.testing.expect(try declares(src, "WHOLE_SIZE", a));
    try std.testing.expect(!try declares(src, "Fo", a));
    try std.testing.expect(!try declares(src, "Missing", a));
}
