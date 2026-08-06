//! The typed model of `vk.xml`: resolves types, enums, commands, features, and
//! extensions into the reachable API surface, and owns every decision about what
//! the registry means so the emitters need make none.

const std = @import("std");
const xml = @import("xml.zig");
const Allocator = std.mem.Allocator;

pub const target_api = "vulkan";

pub const Category = enum {
    include,
    define,
    basetype,
    bitmask,
    handle,
    enumeration,
    funcpointer,
    structure,
    onion,
    external,
};

pub const Decl = struct {
    type_name: []const u8,
    ptr_depth: u8 = 0,
    is_const: bool = false,
    inner_const: bool = false,
    array: []const []const u8 = &.{},
    bits: ?u8 = null,
};

pub const Member = struct {
    decl: Decl,
    name: []const u8,
    optional: ?[]const u8 = null,
    len: ?[]const u8 = null,
    altlen: ?[]const u8 = null,
    no_auto_validity: bool = false,
    values: ?[]const u8 = null,
    api: ?[]const u8 = null,

    pub fn isArrayPtr(self: Member) bool {
        return self.decl.ptr_depth > 0 and self.len != null;
    }

    pub fn isOptional(self: Member) bool {
        const o = self.optional orelse return false;
        return std.mem.startsWith(u8, o, "true");
    }

    pub fn isNullTerminated(self: Member) bool {
        const l = self.len orelse return false;
        return std.mem.indexOf(u8, l, "null-terminated") != null;
    }

    pub fn lenCount(self: Member) ?[]const u8 {
        const l = self.len orelse return null;
        var it = std.mem.splitScalar(u8, l, ',');
        while (it.next()) |part| {
            if (!std.mem.eql(u8, part, "null-terminated")) return part;
        }
        return null;
    }
};

pub const Struct = struct {
    members: []const Member,
    extends: []const []const u8 = &.{},
    returned_only: bool = false,
};

pub const Handle = struct {
    dispatchable: bool,
    parent: ?[]const u8,
    object_type: ?[]const u8,
};

pub const Bitmask = struct {
    bits_enum: ?[]const u8,
    width: u16,
};

pub const FuncPointer = struct {
    return_decl: Decl,
    params: []const Member,
};

pub const BaseType = struct {
    underlying: ?[]const u8,
    ptr_depth: u8 = 0,
};

pub const Type = struct {
    name: []const u8,
    category: Category,
    alias: ?[]const u8 = null,
    api: ?[]const u8 = null,
    requires: ?[]const u8 = null,
    comment: ?[]const u8 = null,
    data: union(enum) {
        none,
        basetype: BaseType,
        bitmask: Bitmask,
        handle: Handle,
        structure: Struct,
        funcpointer: FuncPointer,
    } = .none,
};

pub const EnumValue = struct {
    name: []const u8,
    value: ?i64 = null,
    bitpos: ?u7 = null,
    alias: ?[]const u8 = null,
    api: ?[]const u8 = null,
    deprecated: ?[]const u8 = null,
    comment: ?[]const u8 = null,
    origin: ?[]const u8 = null,
};

pub const EnumGroup = struct {
    name: []const u8,
    kind: enum { constants, enumeration, bitmask },
    bitwidth: u16 = 32,
    values: std.ArrayList(EnumValue) = .empty,
};

pub const DispatchLevel = enum { base, instance, device };

pub const Command = struct {
    name: []const u8,
    alias: ?[]const u8 = null,
    return_decl: Decl = .{ .type_name = "void" },
    params: []const Member = &.{},
    success_codes: []const []const u8 = &.{},
    error_codes: []const []const u8 = &.{},
    api: ?[]const u8 = null,
    level: DispatchLevel = .base,

    pub fn returnsResult(self: Command) bool {
        return std.mem.eql(u8, self.return_decl.type_name, "VkResult");
    }

    pub fn successIsTrivial(self: Command) bool {
        return self.success_codes.len <= 1 and
            (self.success_codes.len == 0 or
                std.mem.eql(u8, self.success_codes[0], "VK_SUCCESS"));
    }
};

pub const Require = struct {
    types: []const []const u8,
    commands: []const []const u8,
    enums: []const AddedEnum,
    depends: ?[]const u8,
};

pub const AddedEnum = struct {
    group: ?[]const u8,
    value: EnumValue,
};

pub const Feature = struct {
    name: []const u8,
    number: []const u8,
    internal: bool,
    depends: ?[]const u8,
    requires: []const Require,
    removes: []const Require,
};

pub const Extension = struct {
    name: []const u8,
    number: u32,
    kind: enum { instance, device, unknown },
    supported: []const u8,
    platform: ?[]const u8,
    depends: ?[]const u8,
    promoted_to: ?[]const u8,
    deprecated_by: ?[]const u8,
    obsoleted_by: ?[]const u8,
    provisional: bool,
    requires: []const Require,
    removes: []const Require,
};

pub const Platform = struct {
    name: []const u8,
    protect: []const u8,
};

pub const Constant = struct {
    name: []const u8,
    raw: []const u8,
    c_type: ?[]const u8,
    alias: ?[]const u8,
};

pub const Registry = struct {
    arena: std.heap.ArenaAllocator,
    doc: xml.Document,

    types: std.StringArrayHashMapUnmanaged(Type) = .empty,
    commands: std.StringArrayHashMapUnmanaged(Command) = .empty,
    groups: std.StringArrayHashMapUnmanaged(EnumGroup) = .empty,
    constants: std.ArrayList(Constant) = .empty,
    features: std.ArrayList(Feature) = .empty,
    extensions: std.ArrayList(Extension) = .empty,
    platforms: std.ArrayList(Platform) = .empty,
    tags: std.ArrayList([]const u8) = .empty,

    live_types: std.StringArrayHashMapUnmanaged(void) = .empty,
    live_commands: std.StringArrayHashMapUnmanaged(void) = .empty,

    header_version: []const u8 = "0",

    pub fn deinit(self: *Registry) void {
        self.doc.deinit();
        self.arena.deinit();
    }

    pub fn gpa(self: *Registry) Allocator {
        return self.arena.allocator();
    }

    pub fn resolveType(self: *const Registry, name: []const u8) ?*const Type {
        var cur = name;
        var hops: u8 = 0;
        while (hops < 16) : (hops += 1) {
            const t = self.types.getPtr(cur) orelse return null;
            const a = t.alias orelse return t;
            cur = a;
        }
        return null;
    }

    pub fn isLiveType(self: *const Registry, name: []const u8) bool {
        return self.live_types.contains(name);
    }
};

pub const Error = error{
    NotARegistry,
    MalformedType,
    MalformedCommand,
    MalformedEnum,
    UnknownCategory,
} || Allocator.Error || xml.ParseError;

pub fn parse(backing: Allocator, source: []const u8) Error!Registry {
    var reg: Registry = .{
        .arena = std.heap.ArenaAllocator.init(backing),
        .doc = try xml.parse(backing, source),
    };
    errdefer reg.deinit();

    const a = reg.gpa();
    const root = reg.doc.root;
    if (!std.mem.eql(u8, root.name, "registry")) return error.NotARegistry;

    try parsePlatformsAndTags(&reg, root, a);
    try parseTypes(&reg, root, a);
    try parseEnumGroups(&reg, root, a);
    try parseCommands(&reg, root, a);
    try parseFeatures(&reg, root, a);
    try parseExtensions(&reg, root, a);
    try computeClosure(&reg, a);
    classify(&reg);

    return reg;
}

fn parsePlatformsAndTags(reg: *Registry, root: xml.Node, a: Allocator) !void {
    if (root.child("platforms")) |ps| {
        var it = ps.childIterator("platform");
        while (it.next()) |p| try reg.platforms.append(a, .{
            .name = p.attr("name") orelse continue,
            .protect = p.attr("protect") orelse continue,
        });
    }
    if (root.child("tags")) |ts| {
        var it = ts.childIterator("tag");
        while (it.next()) |t| try reg.tags.append(a, t.attr("name") orelse continue);
    }
}

fn flattenDecl(a: Allocator, node: xml.Node) ![]u8 {
    var buf: std.ArrayList(u8) = .empty;
    errdefer buf.deinit(a);
    try buf.appendSlice(a, node.runs[0]);
    for (node.children, 0..) |c, i| {
        if (!std.mem.eql(u8, c.name, "comment")) {
            const sub = try c.allText(a);
            try buf.appendSlice(a, sub);
        }
        try buf.appendSlice(a, node.runs[i + 1]);
    }
    return buf.toOwnedSlice(a);
}

fn parseDecl(a: Allocator, node: xml.Node) !struct { decl: Decl, name: []const u8 } {
    const flat = try flattenDecl(a, node);
    const type_name = if (node.child("type")) |t| std.mem.trim(u8, t.text, " \t\n\r") else "";
    const name = if (node.child("name")) |n| std.mem.trim(u8, n.text, " \t\n\r") else "";

    var decl: Decl = .{ .type_name = type_name };

    const t_at = std.mem.indexOf(u8, flat, type_name) orelse 0;
    const t_end = t_at + type_name.len;
    const n_at = if (name.len > 0)
        (std.mem.indexOfPos(u8, flat, t_end, name) orelse t_end)
    else
        flat.len;

    const before = flat[0..t_at];
    const middle = flat[t_end..n_at];
    const after = if (n_at + name.len <= flat.len) flat[n_at + name.len ..] else "";

    decl.is_const = std.mem.indexOf(u8, before, "const") != null;
    decl.ptr_depth = @intCast(std.mem.count(u8, middle, "*"));
    decl.inner_const = std.mem.indexOf(u8, middle, "const") != null;

    if (std.mem.indexOfScalar(u8, after, ':')) |c| {
        const digits = std.mem.trim(u8, after[c + 1 ..], " \t\n\r");
        decl.bits = std.fmt.parseInt(u8, digits, 10) catch null;
    }
    if (std.mem.indexOfScalar(u8, after, '[') != null) {
        var dims: std.ArrayList([]const u8) = .empty;
        var rest = after;
        while (std.mem.indexOfScalar(u8, rest, '[')) |open| {
            const close = std.mem.indexOfScalarPos(u8, rest, open, ']') orelse break;
            const dim = std.mem.trim(u8, rest[open + 1 .. close], " \t\n\r");
            if (dim.len > 0) try dims.append(a, dim);
            rest = rest[close + 1 ..];
        }
        decl.array = try dims.toOwnedSlice(a);
    }

    return .{ .decl = decl, .name = name };
}

fn parseMember(a: Allocator, node: xml.Node) !Member {
    const d = try parseDecl(a, node);
    return .{
        .decl = d.decl,
        .name = d.name,
        .optional = node.attr("optional"),
        .len = node.attr("len"),
        .altlen = node.attr("altlen"),
        .no_auto_validity = node.attr("noautovalidity") != null,
        .values = node.attr("values"),
        .api = node.attr("api"),
    };
}

fn parseTypes(reg: *Registry, root: xml.Node, a: Allocator) !void {
    const types = root.child("types") orelse return error.NotARegistry;
    var it = types.childIterator("type");
    while (it.next()) |t| {
        if (!apiMatches(t.attr("api"))) continue;

        const cat_s = t.attr("category");

        const name = t.attr("name") orelse blk: {
            if (t.child("name")) |n| break :blk std.mem.trim(u8, n.text, " \t\n\r");
            if (t.child("proto")) |p| {
                if (p.child("name")) |n| break :blk std.mem.trim(u8, n.text, " \t\n\r");
            }
            continue;
        };
        if (name.len == 0) continue;

        const category: Category = if (cat_s) |c| blk: {
            if (std.mem.eql(u8, c, "include")) break :blk .include;
            if (std.mem.eql(u8, c, "define")) break :blk .define;
            if (std.mem.eql(u8, c, "basetype")) break :blk .basetype;
            if (std.mem.eql(u8, c, "bitmask")) break :blk .bitmask;
            if (std.mem.eql(u8, c, "handle")) break :blk .handle;
            if (std.mem.eql(u8, c, "enum")) break :blk .enumeration;
            if (std.mem.eql(u8, c, "funcpointer")) break :blk .funcpointer;
            if (std.mem.eql(u8, c, "struct")) break :blk .structure;
            if (std.mem.eql(u8, c, "union")) break :blk .onion;
            break :blk .external;
        } else .external;

        var ty: Type = .{
            .name = name,
            .category = category,
            .alias = t.attr("alias"),
            .api = t.attr("api"),
            .requires = t.attr("requires"),
            .comment = t.attr("comment"),
        };

        if (ty.alias == null) switch (category) {
            .structure, .onion => {
                var members: std.ArrayList(Member) = .empty;
                var mit = t.childIterator("member");
                while (mit.next()) |m| {
                    const mem = try parseMember(a, m.*);
                    if (!apiMatches(mem.api)) continue;
                    try members.append(a, mem);
                }
                var extends: []const []const u8 = &.{};
                if (t.attr("structextends")) |se| extends = try splitCommas(a, se);
                ty.data = .{ .structure = .{
                    .members = try members.toOwnedSlice(a),
                    .extends = extends,
                    .returned_only = t.attr("returnedonly") != null,
                } };
            },
            .handle => {
                const macro = if (t.child("type")) |m| std.mem.trim(u8, m.text, " \t\n\r") else "";
                ty.data = .{ .handle = .{
                    .dispatchable = std.mem.eql(u8, macro, "VK_DEFINE_HANDLE"),
                    .parent = firstCsv(t.attr("parent")),
                    .object_type = t.attr("objtypeenum"),
                } };
            },
            .bitmask => {
                const under = if (t.child("type")) |u| std.mem.trim(u8, u.text, " \t\n\r") else "VkFlags";
                ty.data = .{ .bitmask = .{
                    .bits_enum = t.attr("bitvalues") orelse t.attr("requires"),
                    .width = if (std.mem.eql(u8, under, "VkFlags64")) 64 else 32,
                } };
            },
            .basetype => {
                const under = if (t.child("type")) |u| std.mem.trim(u8, u.text, " \t\n\r") else null;
                var depth: u8 = 0;
                if (under != null) {
                    const flat = try flattenDecl(a, t.*);
                    if (std.mem.indexOf(u8, flat, under.?)) |at| {
                        const rest = flat[at + under.?.len ..];
                        const stop = std.mem.indexOf(u8, rest, name) orelse rest.len;
                        depth = @intCast(std.mem.count(u8, rest[0..stop], "*"));
                    }
                }
                ty.data = .{ .basetype = .{ .underlying = under, .ptr_depth = depth } };
            },
            .funcpointer => {
                var params: std.ArrayList(Member) = .empty;
                var pit = t.childIterator("param");
                while (pit.next()) |p| try params.append(a, try parseMember(a, p.*));
                const proto = t.child("proto");
                const ret: Decl = if (proto) |pr|
                    (try parseDecl(a, pr.*)).decl
                else
                    .{ .type_name = "void" };
                ty.data = .{ .funcpointer = .{
                    .return_decl = ret,
                    .params = try params.toOwnedSlice(a),
                } };
            },
            else => {},
        };

        try reg.types.put(a, name, ty);
    }
}

fn parseEnumGroups(reg: *Registry, root: xml.Node, a: Allocator) !void {
    var it = root.childIterator("enums");
    while (it.next()) |es| {
        const name = es.attr("name") orelse continue;
        const type_s = es.attr("type") orelse "";

        if (std.mem.eql(u8, name, "API Constants")) {
            var vit = es.childIterator("enum");
            while (vit.next()) |v| {
                if (!apiMatches(v.attr("api"))) continue;
                try reg.constants.append(a, .{
                    .name = v.attr("name") orelse continue,
                    .raw = v.attr("value") orelse "",
                    .c_type = v.attr("type"),
                    .alias = v.attr("alias"),
                });
            }
            continue;
        }

        var group: EnumGroup = .{
            .name = name,
            .kind = if (std.mem.eql(u8, type_s, "bitmask")) .bitmask else .enumeration,
            .bitwidth = if (es.attr("bitwidth")) |b|
                std.fmt.parseInt(u16, b, 10) catch 32
            else
                32,
        };

        var vit = es.childIterator("enum");
        while (vit.next()) |v| {
            if (!apiMatches(v.attr("api"))) continue;
            try group.values.append(a, .{
                .name = v.attr("name") orelse continue,
                .value = if (v.attr("value")) |s| parseCInt(s) else null,
                .bitpos = if (v.attr("bitpos")) |s| (std.fmt.parseInt(u7, s, 10) catch null) else null,
                .alias = v.attr("alias"),
                .api = v.attr("api"),
                .deprecated = v.attr("deprecated"),
                .comment = v.attr("comment"),
            });
        }

        const gop = try reg.groups.getOrPut(a, name);
        if (gop.found_existing) {
            try gop.value_ptr.values.appendSlice(a, group.values.items);
        } else {
            gop.value_ptr.* = group;
        }
    }
}

fn parseCommands(reg: *Registry, root: xml.Node, a: Allocator) !void {
    const cmds = root.child("commands") orelse return error.NotARegistry;
    var it = cmds.childIterator("command");
    while (it.next()) |c| {
        if (!apiMatches(c.attr("api"))) continue;

        if (c.attr("alias")) |target| {
            const name = c.attr("name") orelse continue;
            try reg.commands.put(a, name, .{
                .name = name,
                .alias = target,
                .api = c.attr("api"),
            });
            continue;
        }

        const proto = c.child("proto") orelse return error.MalformedCommand;
        const pd = try parseDecl(a, proto.*);
        if (pd.name.len == 0) return error.MalformedCommand;

        var params: std.ArrayList(Member) = .empty;
        var pit = c.childIterator("param");
        while (pit.next()) |p| {
            const m = try parseMember(a, p.*);
            if (!apiMatches(m.api)) continue;
            try params.append(a, m);
        }

        try reg.commands.put(a, pd.name, .{
            .name = pd.name,
            .return_decl = pd.decl,
            .params = try params.toOwnedSlice(a),
            .success_codes = if (c.attr("successcodes")) |s| try splitCommas(a, s) else &.{},
            .error_codes = if (c.attr("errorcodes")) |s| try splitCommas(a, s) else &.{},
            .api = c.attr("api"),
        });
    }
}

fn parseRequire(a: Allocator, node: xml.Node, ext_number: ?u32, origin: ?[]const u8) !Require {
    var types: std.ArrayList([]const u8) = .empty;
    var commands: std.ArrayList([]const u8) = .empty;
    var enums: std.ArrayList(AddedEnum) = .empty;

    for (node.children) |ch| {
        if (!apiMatches(ch.attr("api"))) continue;
        const nm = ch.attr("name") orelse continue;
        if (std.mem.eql(u8, ch.name, "type")) {
            try types.append(a, nm);
        } else if (std.mem.eql(u8, ch.name, "command")) {
            try commands.append(a, nm);
        } else if (std.mem.eql(u8, ch.name, "enum")) {
            var ev: EnumValue = .{
                .name = nm,
                .alias = ch.attr("alias"),
                .api = ch.attr("api"),
                .deprecated = ch.attr("deprecated"),
                .comment = ch.attr("comment"),
                .origin = origin,
            };
            if (ch.attr("bitpos")) |b| {
                ev.bitpos = std.fmt.parseInt(u7, b, 10) catch null;
            } else if (ch.attr("offset")) |off_s| {
                const en: i64 = if (ch.attr("extnumber")) |e|
                    (std.fmt.parseInt(i64, e, 10) catch 0)
                else
                    @intCast(ext_number orelse 0);
                const off = std.fmt.parseInt(i64, off_s, 10) catch 0;
                var v: i64 = 1_000_000_000 + (en - 1) * 1000 + off;
                if (ch.attr("dir")) |d| {
                    if (std.mem.eql(u8, d, "-")) v = -v;
                }
                ev.value = v;
            } else if (ch.attr("value")) |v| {
                ev.value = parseCInt(v);
            }
            try enums.append(a, .{ .group = ch.attr("extends"), .value = ev });
        }
    }

    return .{
        .types = try types.toOwnedSlice(a),
        .commands = try commands.toOwnedSlice(a),
        .enums = try enums.toOwnedSlice(a),
        .depends = node.attr("depends"),
    };
}

fn parseRequireList(a: Allocator, parent: xml.Node, tag: []const u8, num: ?u32, origin: ?[]const u8) ![]const Require {
    var list: std.ArrayList(Require) = .empty;
    var it = parent.childIterator(tag);
    while (it.next()) |r| {
        if (!apiMatches(r.attr("api"))) continue;
        try list.append(a, try parseRequire(a, r.*, num, origin));
    }
    return list.toOwnedSlice(a);
}

fn parseFeatures(reg: *Registry, root: xml.Node, a: Allocator) !void {
    var it = root.childIterator("feature");
    while (it.next()) |f| {
        const api_s = f.attr("api") orelse continue;
        if (!csvContains(api_s, target_api)) continue;
        const name = f.attr("name") orelse continue;
        try reg.features.append(a, .{
            .name = name,
            .number = f.attr("number") orelse "0",
            .internal = if (f.attr("apitype")) |t| std.mem.eql(u8, t, "internal") else false,
            .depends = f.attr("depends"),
            .requires = try parseRequireList(a, f.*, "require", null, name),
            .removes = try parseRequireList(a, f.*, "remove", null, name),
        });
    }
}

fn parseExtensions(reg: *Registry, root: xml.Node, a: Allocator) !void {
    const exts = root.child("extensions") orelse return;
    var it = exts.childIterator("extension");
    while (it.next()) |e| {
        const supported = e.attr("supported") orelse "disabled";
        const name = e.attr("name") orelse continue;
        const number = std.fmt.parseInt(u32, e.attr("number") orelse "0", 10) catch 0;
        const kind_s = e.attr("type") orelse "";
        try reg.extensions.append(a, .{
            .name = name,
            .number = number,
            .kind = if (std.mem.eql(u8, kind_s, "instance"))
                .instance
            else if (std.mem.eql(u8, kind_s, "device"))
                .device
            else
                .unknown,
            .supported = supported,
            .platform = e.attr("platform"),
            .depends = e.attr("depends"),
            .promoted_to = e.attr("promotedto"),
            .deprecated_by = e.attr("deprecatedby"),
            .obsoleted_by = e.attr("obsoletedby"),
            .provisional = if (e.attr("provisional")) |p| std.mem.eql(u8, p, "true") else false,
            .requires = try parseRequireList(a, e.*, "require", number, name),
            .removes = try parseRequireList(a, e.*, "remove", number, name),
        });
    }
}

fn computeClosure(reg: *Registry, a: Allocator) !void {
    for (reg.features.items) |f| {
        try applyRequires(reg, a, f.requires);
        try applyRemoves(reg, f.removes);
    }
    for (reg.extensions.items) |e| {
        if (!csvContains(e.supported, target_api)) continue;
        try applyRequires(reg, a, e.requires);
        try applyRemoves(reg, e.removes);
    }

    try closeOverReferences(reg, a);

    try extractHeaderVersion(reg, a);
}

fn extractHeaderVersion(reg: *Registry, a: Allocator) !void {
    const types = reg.doc.root.child("types") orelse return;
    var it = types.childIterator("type");
    while (it.next()) |t| {
        const cat = t.attr("category") orelse continue;
        if (!std.mem.eql(u8, cat, "define")) continue;
        if (!apiMatches(t.attr("api"))) continue;
        const nm = t.child("name") orelse continue;
        if (!std.mem.eql(u8, std.mem.trim(u8, nm.text, " \t\n\r"), "VK_HEADER_VERSION")) continue;

        const tail = t.runs[t.children.len];
        const digits = std.mem.trim(u8, tail, " \t\n\r");
        var end: usize = 0;
        while (end < digits.len and std.ascii.isDigit(digits[end])) end += 1;
        if (end > 0) reg.header_version = try a.dupe(u8, digits[0..end]);
        return;
    }
}

fn applyRequires(reg: *Registry, a: Allocator, reqs: []const Require) !void {
    for (reqs) |r| {
        for (r.types) |t| try reg.live_types.put(a, t, {});
        for (r.commands) |c| try reg.live_commands.put(a, c, {});
        for (r.enums) |ae| {
            const g = ae.group orelse continue;
            const gop = try reg.groups.getOrPut(a, g);
            if (!gop.found_existing) {
                gop.value_ptr.* = .{ .name = g, .kind = .enumeration };
            }
            var dup = false;
            for (gop.value_ptr.values.items) |existing| {
                if (std.mem.eql(u8, existing.name, ae.value.name)) {
                    dup = true;
                    break;
                }
            }
            if (!dup) try gop.value_ptr.values.append(a, ae.value);
        }
    }
}

fn applyRemoves(reg: *Registry, rems: []const Require) !void {
    for (rems) |r| {
        for (r.types) |t| _ = reg.live_types.swapRemove(t);
        for (r.commands) |c| _ = reg.live_commands.swapRemove(c);
    }
}

fn closeOverReferences(reg: *Registry, a: Allocator) !void {
    var changed = true;
    while (changed) {
        changed = false;

        var pending: std.ArrayList([]const u8) = .empty;
        defer pending.deinit(a);

        for (reg.live_types.keys()) |name| {
            const t = reg.types.getPtr(name) orelse continue;
            if (t.alias) |al| try pending.append(a, al);
            switch (t.data) {
                .structure => |s| for (s.members) |m| try pending.append(a, m.decl.type_name),
                .funcpointer => |f| {
                    try pending.append(a, f.return_decl.type_name);
                    for (f.params) |p| try pending.append(a, p.decl.type_name);
                },
                .bitmask => |b| if (b.bits_enum) |be| try pending.append(a, be),
                .handle => |h| if (h.parent) |p| try pending.append(a, p),
                else => {},
            }
        }
        for (reg.live_commands.keys()) |name| {
            const c = reg.commands.getPtr(name) orelse continue;
            if (c.alias) |al| try pending.append(a, al);
            try pending.append(a, c.return_decl.type_name);
            for (c.params) |p| try pending.append(a, p.decl.type_name);
        }

        for (pending.items) |n| {
            if (n.len == 0) continue;
            if (reg.live_types.contains(n)) continue;
            if (!reg.types.contains(n) and !reg.commands.contains(n)) continue;
            if (reg.commands.contains(n) and !reg.types.contains(n)) {
                if (!reg.live_commands.contains(n)) {
                    try reg.live_commands.put(a, n, {});
                    changed = true;
                }
                continue;
            }
            try reg.live_types.put(a, n, {});
            changed = true;
        }
    }
}

pub fn classify(reg: *Registry) void {
    for (reg.commands.values()) |*cmd| {
        var target = cmd;
        if (cmd.alias) |al| {
            if (reg.commands.getPtr(al)) |base| target = base;
        }
        if (target.params.len == 0) {
            cmd.level = .base;
            continue;
        }
        cmd.level = levelForHandle(reg, target.params[0].decl.type_name);
    }

    if (reg.commands.getPtr("vkGetDeviceProcAddr")) |c| c.level = .instance;
}

fn levelForHandle(reg: *const Registry, type_name: []const u8) DispatchLevel {
    var cur = type_name;
    var hops: u8 = 0;
    while (hops < 8) : (hops += 1) {
        const t = reg.resolveType(cur) orelse return .base;
        if (t.category != .handle) return .base;
        if (std.mem.eql(u8, t.name, "VkDevice")) return .device;
        if (std.mem.eql(u8, t.name, "VkInstance")) return .instance;
        if (std.mem.eql(u8, t.name, "VkPhysicalDevice")) return .instance;
        const h = switch (t.data) {
            .handle => |h| h,
            else => return .base,
        };
        cur = h.parent orelse return .instance;
    }
    return .instance;
}

pub fn apiMatches(api: ?[]const u8) bool {
    const s = api orelse return true;
    return csvContains(s, target_api);
}

pub fn csvContains(csv: []const u8, needle: []const u8) bool {
    var it = std.mem.splitScalar(u8, csv, ',');
    while (it.next()) |part| {
        if (std.mem.eql(u8, std.mem.trim(u8, part, " "), needle)) return true;
    }
    return false;
}

fn firstCsv(s: ?[]const u8) ?[]const u8 {
    const v = s orelse return null;
    var it = std.mem.splitScalar(u8, v, ',');
    return it.next();
}

fn splitCommas(a: Allocator, s: []const u8) ![]const []const u8 {
    var list: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, s, ',');
    while (it.next()) |part| {
        const t = std.mem.trim(u8, part, " ");
        if (t.len > 0) try list.append(a, t);
    }
    return list.toOwnedSlice(a);
}

pub fn parseCInt(s_in: []const u8) ?i64 {
    var s = std.mem.trim(u8, s_in, " \t\"");
    if (s.len == 0) return null;
    var neg = false;
    if (s[0] == '-') {
        neg = true;
        s = s[1..];
    } else if (s[0] == '+') s = s[1..];

    var base: u8 = 10;
    if (s.len > 2 and s[0] == '0' and (s[1] == 'x' or s[1] == 'X')) {
        base = 16;
        s = s[2..];
    }
    var end: usize = 0;
    while (end < s.len) : (end += 1) {
        const c = s[end];
        const ok = switch (base) {
            16 => std.ascii.isHex(c),
            else => std.ascii.isDigit(c),
        };
        if (!ok) break;
    }
    if (end == 0) return null;
    const v = std.fmt.parseInt(i64, s[0..end], base) catch return null;
    return if (neg) -v else v;
}

test parseCInt {
    try std.testing.expectEqual(@as(?i64, 0), parseCInt("0"));
    try std.testing.expectEqual(@as(?i64, 255), parseCInt("0xFF"));
    try std.testing.expectEqual(@as(?i64, -1), parseCInt("-1"));
    try std.testing.expectEqual(@as(?i64, 1000), parseCInt("1000U"));
    try std.testing.expectEqual(@as(?i64, 2147483647), parseCInt("0x7FFFFFFF"));
    try std.testing.expectEqual(@as(?i64, null), parseCInt("\"VK_KHR_surface\""));
}

test csvContains {
    try std.testing.expect(csvContains("vulkan,vulkansc", "vulkan"));
    try std.testing.expect(!csvContains("vulkansc", "vulkan"));
    try std.testing.expect(csvContains("vulkan", "vulkan"));
}
