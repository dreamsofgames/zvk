//! Minimal DOM-style XML parser sufficient for the Vulkan registry, parsing a
//! whole document into an arena that frees in one call.

const std = @import("std");
const Allocator = std.mem.Allocator;

pub const Attr = struct {
    name: []const u8,
    value: []const u8,
};

pub const Node = struct {
    name: []const u8,
    attrs: []const Attr,
    children: []const Node,
    text: []const u8,

    runs: []const []const u8,

    pub fn attr(self: Node, name: []const u8) ?[]const u8 {
        for (self.attrs) |a| {
            if (std.mem.eql(u8, a.name, name)) return a.value;
        }
        return null;
    }

    pub fn child(self: Node, name: []const u8) ?*const Node {
        for (self.children) |*c| {
            if (std.mem.eql(u8, c.name, name)) return c;
        }
        return null;
    }

    pub fn childIterator(self: Node, name: []const u8) ChildIterator {
        return .{ .children = self.children, .name = name };
    }

    pub fn allText(self: Node, gpa: Allocator) ![]u8 {
        var buf: std.ArrayList(u8) = .empty;
        errdefer buf.deinit(gpa);
        try self.appendAllText(gpa, &buf);
        return buf.toOwnedSlice(gpa);
    }

    fn appendAllText(self: Node, gpa: Allocator, buf: *std.ArrayList(u8)) Allocator.Error!void {
        try buf.appendSlice(gpa, self.runs[0]);
        for (self.children, 0..) |c, i| {
            try c.appendAllText(gpa, buf);
            try buf.appendSlice(gpa, self.runs[i + 1]);
        }
    }
};

pub const ChildIterator = struct {
    children: []const Node,
    name: []const u8,
    index: usize = 0,

    pub fn next(self: *ChildIterator) ?*const Node {
        while (self.index < self.children.len) {
            const c = &self.children[self.index];
            self.index += 1;
            if (std.mem.eql(u8, c.name, self.name)) return c;
        }
        return null;
    }
};

pub const Document = struct {
    root: Node,
    arena: *std.heap.ArenaAllocator,

    pub fn deinit(self: *Document) void {
        const gpa = self.arena.child_allocator;
        self.arena.deinit();
        gpa.destroy(self.arena);
        self.* = undefined;
    }
};

pub const ParseError = error{
    UnexpectedEof,
    MismatchedCloseTag,
    MalformedAttribute,
    UnexpectedCharacter,
    InvalidName,
    UnknownEntity,
    InvalidCharacterReference,
    UnterminatedComment,
    UnterminatedCdata,
    UnterminatedProcessingInstruction,
    NoRootElement,
    TrailingContent,
    MaxDepthExceeded,
} || Allocator.Error;

pub const max_depth = 256;

pub fn parse(gpa: Allocator, source: []const u8) ParseError!Document {
    const arena = try gpa.create(std.heap.ArenaAllocator);
    errdefer gpa.destroy(arena);
    arena.* = .init(gpa);
    errdefer arena.deinit();

    var p: Parser = .{
        .src = source,
        .arena = arena.allocator(),
        .gpa = gpa,
    };

    p.skipMisc() catch |err| return err;
    if (p.pos >= p.src.len or p.src[p.pos] != '<') return error.NoRootElement;
    if (p.pos + 1 >= p.src.len or !isNameStart(p.src[p.pos + 1])) return error.NoRootElement;

    const root = try p.parseElement(0);

    try p.skipMisc();
    if (p.pos < p.src.len) return error.TrailingContent;

    return .{ .root = root, .arena = arena };
}

fn isSpace(c: u8) bool {
    return c == ' ' or c == '\t' or c == '\n' or c == '\r';
}

fn isNameStart(c: u8) bool {
    return switch (c) {
        'a'...'z', 'A'...'Z', '_', ':' => true,
        else => c >= 0x80,
    };
}

fn isNameChar(c: u8) bool {
    return switch (c) {
        'a'...'z', 'A'...'Z', '0'...'9', '_', '-', '.', ':' => true,
        else => c >= 0x80,
    };
}

const Parser = struct {
    src: []const u8,
    pos: usize = 0,
    arena: Allocator,
    gpa: Allocator,

    fn rest(p: *const Parser) []const u8 {
        return p.src[p.pos..];
    }

    fn startsWith(p: *const Parser, prefix: []const u8) bool {
        return std.mem.startsWith(u8, p.rest(), prefix);
    }

    fn skipSpace(p: *Parser) void {
        while (p.pos < p.src.len and isSpace(p.src[p.pos])) p.pos += 1;
    }

    fn skipMisc(p: *Parser) ParseError!void {
        while (true) {
            p.skipSpace();
            if (p.startsWith("<!--")) {
                try p.skipComment();
            } else if (p.startsWith("<?")) {
                try p.skipProcessingInstruction();
            } else if (p.startsWith("<!")) {
                try p.skipDoctype();
            } else return;
        }
    }

    fn skipComment(p: *Parser) ParseError!void {
        p.pos += "<!--".len;
        const end = std.mem.indexOfPos(u8, p.src, p.pos, "-->") orelse
            return error.UnterminatedComment;
        p.pos = end + "-->".len;
    }

    fn skipProcessingInstruction(p: *Parser) ParseError!void {
        p.pos += "<?".len;
        const end = std.mem.indexOfPos(u8, p.src, p.pos, "?>") orelse
            return error.UnterminatedProcessingInstruction;
        p.pos = end + "?>".len;
    }

    fn skipDoctype(p: *Parser) ParseError!void {
        p.pos += "<!".len;
        var bracket = false;
        while (p.pos < p.src.len) : (p.pos += 1) {
            switch (p.src[p.pos]) {
                '[' => bracket = true,
                ']' => bracket = false,
                '>' => if (!bracket) {
                    p.pos += 1;
                    return;
                },
                else => {},
            }
        }
        return error.UnexpectedEof;
    }

    fn readName(p: *Parser) ParseError![]const u8 {
        if (p.pos >= p.src.len) return error.UnexpectedEof;
        if (!isNameStart(p.src[p.pos])) return error.InvalidName;
        const start = p.pos;
        while (p.pos < p.src.len and isNameChar(p.src[p.pos])) p.pos += 1;
        return p.src[start..p.pos];
    }

    fn parseElement(p: *Parser, depth: usize) ParseError!Node {
        if (depth >= max_depth) return error.MaxDepthExceeded;
        std.debug.assert(p.src[p.pos] == '<');
        p.pos += 1;
        const name = try p.readName();

        var attrs: std.ArrayList(Attr) = .empty;
        defer attrs.deinit(p.gpa);

        var self_closing = false;
        while (true) {
            const had_space = p.pos < p.src.len and isSpace(p.src[p.pos]);
            p.skipSpace();
            if (p.pos >= p.src.len) return error.UnexpectedEof;
            switch (p.src[p.pos]) {
                '>' => {
                    p.pos += 1;
                    break;
                },
                '/' => {
                    p.pos += 1;
                    if (p.pos >= p.src.len) return error.UnexpectedEof;
                    if (p.src[p.pos] != '>') return error.UnexpectedCharacter;
                    p.pos += 1;
                    self_closing = true;
                    break;
                },
                else => {
                    if (!had_space) return error.MalformedAttribute;
                    try attrs.append(p.gpa, try p.parseAttr());
                },
            }
        }

        const attrs_owned = try p.arena.dupe(Attr, attrs.items);

        if (self_closing) {
            const empty_text: []const u8 = "";
            const runs = try p.arena.alloc([]const u8, 1);
            runs[0] = empty_text;
            return .{
                .name = try p.arena.dupe(u8, name),
                .attrs = attrs_owned,
                .children = &.{},
                .text = empty_text,
                .runs = runs,
            };
        }

        var text: std.ArrayList(u8) = .empty;
        defer text.deinit(p.gpa);
        var children: std.ArrayList(Node) = .empty;
        defer children.deinit(p.gpa);
        var ends: std.ArrayList(usize) = .empty;
        defer ends.deinit(p.gpa);

        while (true) {
            if (p.pos >= p.src.len) return error.UnexpectedEof;
            if (p.src[p.pos] != '<') {
                const stop = std.mem.indexOfScalarPos(u8, p.src, p.pos, '<') orelse p.src.len;
                try p.appendDecoded(&text, p.src[p.pos..stop]);
                p.pos = stop;
                continue;
            }
            if (p.startsWith("</")) {
                p.pos += "</".len;
                const close = try p.readName();
                if (!std.mem.eql(u8, close, name)) return error.MismatchedCloseTag;
                p.skipSpace();
                if (p.pos >= p.src.len) return error.UnexpectedEof;
                if (p.src[p.pos] != '>') return error.UnexpectedCharacter;
                p.pos += 1;
                break;
            }
            if (p.startsWith("<!--")) {
                try p.skipComment();
                continue;
            }
            if (p.startsWith("<![CDATA[")) {
                p.pos += "<![CDATA[".len;
                const end = std.mem.indexOfPos(u8, p.src, p.pos, "]]>") orelse
                    return error.UnterminatedCdata;
                try text.appendSlice(p.gpa, p.src[p.pos..end]);
                p.pos = end + "]]>".len;
                continue;
            }
            if (p.startsWith("<?")) {
                try p.skipProcessingInstruction();
                continue;
            }
            if (p.startsWith("<!")) {
                try p.skipDoctype();
                continue;
            }
            if (p.pos + 1 >= p.src.len) return error.UnexpectedEof;
            if (!isNameStart(p.src[p.pos + 1])) return error.UnexpectedCharacter;
            const node = try p.parseElement(depth + 1);
            try ends.append(p.gpa, text.items.len);
            try children.append(p.gpa, node);
        }

        const text_owned = try p.arena.dupe(u8, text.items);
        const children_owned = try p.arena.dupe(Node, children.items);
        const runs = try p.arena.alloc([]const u8, children_owned.len + 1);
        var start: usize = 0;
        for (ends.items, 0..) |end, i| {
            runs[i] = text_owned[start..end];
            start = end;
        }
        runs[children_owned.len] = text_owned[start..];

        return .{
            .name = try p.arena.dupe(u8, name),
            .attrs = attrs_owned,
            .children = children_owned,
            .text = text_owned,
            .runs = runs,
        };
    }

    fn parseAttr(p: *Parser) ParseError!Attr {
        const name = p.readName() catch |err| switch (err) {
            error.InvalidName => return error.MalformedAttribute,
            else => return err,
        };
        p.skipSpace();
        if (p.pos >= p.src.len) return error.UnexpectedEof;
        if (p.src[p.pos] != '=') return error.MalformedAttribute;
        p.pos += 1;
        p.skipSpace();
        if (p.pos >= p.src.len) return error.UnexpectedEof;
        const quote = p.src[p.pos];
        if (quote != '"' and quote != '\'') return error.MalformedAttribute;
        p.pos += 1;
        const end = std.mem.indexOfScalarPos(u8, p.src, p.pos, quote) orelse
            return error.UnexpectedEof;
        const raw = p.src[p.pos..end];
        p.pos = end + 1;

        var value: std.ArrayList(u8) = .empty;
        defer value.deinit(p.gpa);
        try p.appendDecoded(&value, raw);

        return .{
            .name = try p.arena.dupe(u8, name),
            .value = try p.arena.dupe(u8, value.items),
        };
    }

    fn appendDecoded(p: *Parser, out: *std.ArrayList(u8), raw: []const u8) ParseError!void {
        var i: usize = 0;
        while (std.mem.indexOfScalarPos(u8, raw, i, '&')) |amp| {
            try out.appendSlice(p.gpa, raw[i..amp]);
            const semi = std.mem.indexOfScalarPos(u8, raw, amp + 1, ';') orelse
                return error.UnknownEntity;
            const body = raw[amp + 1 .. semi];
            if (std.mem.eql(u8, body, "lt")) {
                try out.append(p.gpa, '<');
            } else if (std.mem.eql(u8, body, "gt")) {
                try out.append(p.gpa, '>');
            } else if (std.mem.eql(u8, body, "amp")) {
                try out.append(p.gpa, '&');
            } else if (std.mem.eql(u8, body, "apos")) {
                try out.append(p.gpa, '\'');
            } else if (std.mem.eql(u8, body, "quot")) {
                try out.append(p.gpa, '"');
            } else if (body.len >= 2 and body[0] == '#') {
                const hex = body[1] == 'x' or body[1] == 'X';
                const digits = if (hex) body[2..] else body[1..];
                if (digits.len == 0) return error.InvalidCharacterReference;
                const cp = std.fmt.parseUnsigned(u21, digits, if (hex) 16 else 10) catch
                    return error.InvalidCharacterReference;
                var utf8: [4]u8 = undefined;
                const len = std.unicode.utf8Encode(cp, &utf8) catch
                    return error.InvalidCharacterReference;
                try out.appendSlice(p.gpa, utf8[0..len]);
            } else {
                return error.UnknownEntity;
            }
            i = semi + 1;
        }
        try out.appendSlice(p.gpa, raw[i..]);
    }
};

const testing = std.testing;

test "nested elements and attributes" {
    var doc = try parse(testing.allocator,
        \\<?xml version="1.0" encoding="UTF-8"?>
        \\<root a="1" b='two'>
        \\  <kid n="x"/>
        \\  <kid n="y">hello</kid>
        \\</root>
    );
    defer doc.deinit();

    try testing.expectEqualStrings("root", doc.root.name);
    try testing.expectEqualStrings("1", doc.root.attr("a").?);
    try testing.expectEqualStrings("two", doc.root.attr("b").?);
    try testing.expectEqual(@as(?[]const u8, null), doc.root.attr("c"));
    try testing.expectEqual(@as(usize, 2), doc.root.children.len);

    const first = doc.root.child("kid").?;
    try testing.expectEqualStrings("x", first.attr("n").?);
    try testing.expectEqualStrings("", first.text);
    try testing.expectEqual(@as(?*const Node, null), doc.root.child("nope"));

    var it = doc.root.childIterator("kid");
    try testing.expectEqualStrings("x", it.next().?.attr("n").?);
    const second = it.next().?;
    try testing.expectEqualStrings("y", second.attr("n").?);
    try testing.expectEqualStrings("hello", second.text);
    try testing.expectEqual(@as(?*const Node, null), it.next());
}

test "entities in text and attributes" {
    var doc = try parse(testing.allocator,
        \\<r msg="a &lt; b &amp;&amp; c &gt; d" q="&quot;hi&quot; &apos;yo&apos;">
        \\1 &lt; 2 &amp; 3 &gt; 0 &quot;q&quot; &apos;a&apos; &#65;&#x42;</r>
    );
    defer doc.deinit();

    try testing.expectEqualStrings("a < b && c > d", doc.root.attr("msg").?);
    try testing.expectEqualStrings("\"hi\" 'yo'", doc.root.attr("q").?);
    try testing.expectEqualStrings("\n1 < 2 & 3 > 0 \"q\" 'a' AB", doc.root.text);
}

test "comments and CDATA" {
    var doc = try parse(testing.allocator,
        \\<!-- leading
        \\     multi-line comment with -- adjacent dashes -->
        \\<r><!-- inner -->a<![CDATA[ raw <tag> & ]]>b<!-- x --><c/></r>
        \\<!-- trailing -->
    );
    defer doc.deinit();

    try testing.expectEqualStrings("a raw <tag> & b", doc.root.text);
    try testing.expectEqual(@as(usize, 1), doc.root.children.len);
    try testing.expectEqualStrings("c", doc.root.children[0].name);
}

test "whitespace preserved and self-closing root" {
    var doc = try parse(testing.allocator, "<r>  padded  </r>");
    defer doc.deinit();
    try testing.expectEqualStrings("  padded  ", doc.root.text);

    var doc2 = try parse(testing.allocator, "  <r attr='v' />  ");
    defer doc2.deinit();
    try testing.expectEqualStrings("r", doc2.root.name);
    try testing.expectEqualStrings("v", doc2.root.attr("attr").?);
    try testing.expectEqual(@as(usize, 0), doc2.root.children.len);
}

test "allText on mixed content" {
    var doc = try parse(testing.allocator,
        \\<member>const <type>VkFoo</type>* <name>pBar</name>[4]</member>
    );
    defer doc.deinit();

    const all = try doc.root.allText(testing.allocator);
    defer testing.allocator.free(all);
    try testing.expectEqualStrings("const VkFoo* pBar[4]", all);

    try testing.expectEqualStrings("const * [4]", doc.root.text);
}

test "allText recurses through grandchildren" {
    var doc = try parse(testing.allocator,
        \\<a>1<b>2<c>3</c>4</b>5<d/>6</a>
    );
    defer doc.deinit();

    const all = try doc.root.allText(testing.allocator);
    defer testing.allocator.free(all);
    try testing.expectEqualStrings("123456", all);
}

test "malformed input yields errors" {
    const gpa = testing.allocator;
    try testing.expectError(error.MismatchedCloseTag, parse(gpa, "<a><b></a></b>"));
    try testing.expectError(error.UnexpectedEof, parse(gpa, "<a><b></b>"));
    try testing.expectError(error.MalformedAttribute, parse(gpa, "<a x=1/>"));
    try testing.expectError(error.MalformedAttribute, parse(gpa, "<a x/>"));
    try testing.expectError(error.UnknownEntity, parse(gpa, "<a>&nbsp;</a>"));
    try testing.expectError(error.NoRootElement, parse(gpa, "<!-- only a comment -->"));
    try testing.expectError(error.TrailingContent, parse(gpa, "<a/>junk"));
    try testing.expectError(error.UnterminatedComment, parse(gpa, "<a><!-- oops </a>"));
    try testing.expectError(error.UnterminatedCdata, parse(gpa, "<a><![CDATA[ oops </a>"));
}
