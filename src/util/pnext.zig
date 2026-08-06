//! Layer 2 `pNext` chain construction, type-checked at comptime against the
//! registry `structextends` metadata that the Layer 0 emitter carries into every
//! generated structure.

const std = @import("std");

const raw = @import("../generated/raw.zig");

pub inline fn chain(base: anytype, extensions: anytype) void {
    const Base = comptime basePointee(@TypeOf(base));
    comptime requirePNext(Base, "base");

    const fields = comptime tupleFields(@TypeOf(extensions));

    comptime checkDistinct(Base, @TypeOf(extensions));

    if (fields.len == 0) {
        base.p_next = null;
        return;
    }

    inline for (fields, 0..) |field, i| {
        const ext = @field(extensions, field.name);
        const Ext = comptime extPointee(@TypeOf(ext), i);
        comptime requirePNext(Ext, "extension");
        comptime validate(Base, Ext);

        if (i == 0) {
            base.p_next = @ptrCast(ext);
        } else {
            @field(extensions, fields[i - 1].name).p_next = @ptrCast(ext);
        }
        if (i == fields.len - 1) ext.p_next = null;
    }
}

pub fn canChain(comptime Base: type, comptime Ext: type) bool {
    comptime requireStruct(Base, "base");
    comptime requireStruct(Ext, "extension");

    if (!@hasDecl(Base, "c_name")) return false;
    if (!@hasDecl(Ext, "extends")) return false;

    return comptime found: {
        for (Ext.extends) |target| {
            if (std.mem.eql(u8, target, Base.c_name)) break :found true;
        }
        break :found false;
    };
}

pub fn validate(comptime Base: type, comptime Ext: type) void {
    if (comptime canChain(Base, Ext)) return;

    const base_name = comptime registryName(Base) ++ " (" ++ @typeName(Base) ++ ")";
    const ext_name = comptime registryName(Ext);
    const ext_full = comptime ext_name ++ " (" ++ @typeName(Ext) ++ ")";
    const targets = comptime if (@hasDecl(Ext, "extends")) targetList(Ext) else "";

    if (!@hasDecl(Ext, "extends")) @compileError(
        "zvk: " ++ ext_full ++ " cannot be chained onto " ++ base_name ++ ":\n" ++
            "  it has no `structextends` in vk.xml, so it is a root structure and may " ++
            "only ever start a pNext chain, never appear in one.\n" ++
            "  (source: no `structextends` in vk.xml, so Layer 0 emits no `extends` " ++
            "declaration on this struct)",
    );

    @compileError(
        "zvk: " ++ ext_full ++ " cannot be chained onto " ++ base_name ++ ".\n" ++
            "  " ++ ext_name ++ " may only be chained onto: " ++ targets ++ ".\n" ++
            "  (source: `structextends` in vk.xml, emitted by Layer 0 as this " ++
            "struct's `extends` declaration)",
    );
}

fn registryName(comptime T: type) []const u8 {
    return if (@hasDecl(T, "c_name")) T.c_name else @typeName(T);
}

fn targetList(comptime Ext: type) []const u8 {
    return comptime joined: {
        var text: []const u8 = "";
        for (Ext.extends, 0..) |target, i| {
            text = text ++ (if (i == 0) "" else ", ") ++ target;
        }
        break :joined text;
    };
}

fn requireStruct(comptime T: type, comptime role: []const u8) void {
    if (@typeInfo(T) != .@"struct") @compileError(
        "zvk: pNext " ++ role ++ " must be a Vulkan structure, found `" ++
            @typeName(T) ++ "`.",
    );
}

fn requirePNext(comptime T: type, comptime role: []const u8) void {
    if (!@hasField(T, "p_next")) @compileError(
        "zvk: pNext " ++ role ++ " `" ++ @typeName(T) ++ "` has no `p_next` field, " ++
            "so it cannot take part in a pNext chain.",
    );
}

fn basePointee(comptime P: type) type {
    const info = switch (@typeInfo(P)) {
        .pointer => |p| p,
        else => @compileError(
            "zvk: `chain` needs a pointer to the base structure, found `" ++
                @typeName(P) ++ "` passed by value. Write `chain(&base, ...)`.",
        ),
    };
    if (info.size != .one) @compileError(
        "zvk: `chain` needs a single-item pointer to the base structure, found `" ++
            @typeName(P) ++ "`.",
    );
    if (info.is_const) @compileError(
        "zvk: the base structure must be mutable — `chain` writes its `p_next`. " ++
            "Found `" ++ @typeName(P) ++ "`.",
    );
    requireStruct(info.child, "base");
    return info.child;
}

fn extPointee(comptime P: type, comptime index: usize) type {
    const pos = std.fmt.comptimePrint("{d}", .{index});
    const info = switch (@typeInfo(P)) {
        .pointer => |p| p,
        else => @compileError(
            "zvk: pNext chain element " ++ pos ++ " is `" ++ @typeName(P) ++
                "` passed by value. Chain elements must be pointers — the chain stores " ++
                "their addresses, so a copy would dangle. Write `&value` instead.",
        ),
    };
    if (info.size != .one) @compileError(
        "zvk: pNext chain element " ++ pos ++ " must be a single-item pointer, found `" ++
            @typeName(P) ++ "`.",
    );
    if (info.is_const) @compileError(
        "zvk: pNext chain element " ++ pos ++ " is `" ++ @typeName(P) ++
            "`, but chain elements must be mutable — linking them writes each " ++
            "element's own `p_next`.",
    );
    requireStruct(info.child, "extension");
    return info.child;
}

fn tupleFields(comptime T: type) []const std.builtin.Type.StructField {
    return switch (@typeInfo(T)) {
        .@"struct" => |s| s.fields,
        else => @compileError(
            "zvk: `chain` takes a tuple of pointers as its second argument, e.g. " ++
                "`.{ &a, &b }`. Found `" ++ @typeName(T) ++ "`.",
        ),
    };
}

fn defaultSType(comptime T: type) ?i64 {
    if (!@hasField(T, "s_type")) return null;
    return comptime value: {
        for (@typeInfo(T).@"struct".fields) |field| {
            if (!std.mem.eql(u8, field.name, "s_type")) continue;
            const default = field.defaultValue() orelse break :value null;
            break :value switch (@typeInfo(@TypeOf(default))) {
                .@"enum" => @intFromEnum(default),
                .int => @as(i64, default),
                else => null,
            };
        }
        break :value null;
    };
}

fn checkDistinct(comptime Base: type, comptime Extensions: type) void {
    comptime {
        const fields = tupleFields(Extensions);
        var members: [fields.len + 1]type = undefined;
        members[0] = Base;
        for (fields, 0..) |field, i| members[i + 1] = extPointee(field.type, i);

        for (members, 0..) |a, i| {
            for (members[i + 1 ..], i + 1..) |b, j| {
                const where = "position " ++ describePosition(i) ++ " and position " ++
                    describePosition(j);
                if (a == b) @compileError(
                    "zvk: `" ++ registryName(a) ++ "` appears twice in one pNext chain (" ++
                        where ++ "). The Vulkan spec forbids two structures of the same " ++
                        "sType in a single chain.",
                );
                const sa = defaultSType(a) orelse continue;
                const sb = defaultSType(b) orelse continue;
                if (sa == sb) @compileError(
                    "zvk: `" ++ registryName(a) ++ "` and `" ++ registryName(b) ++
                        "` share an sType but both appear in one pNext chain (" ++ where ++
                        "). The Vulkan spec forbids duplicate sTypes in a single chain.",
                );
            }
        }
    }
}

fn describePosition(comptime i: usize) []const u8 {
    return if (i == 0) "base" else std.fmt.comptimePrint("{d}", .{i - 1});
}

const testing = std.testing;

fn collectSTypes(base: anytype, out: []raw.StructureType) []raw.StructureType {
    const Header = extern struct {
        s_type: raw.StructureType,
        p_next: ?*const anyopaque,
    };

    var n: usize = 0;
    var cursor: ?*const anyopaque = base.p_next;
    while (cursor) |node| {
        const header: *const Header = @ptrCast(@alignCast(node));
        out[n] = header.s_type;
        n += 1;
        cursor = header.p_next;
    }
    return out[0..n];
}

test "valid chain links in order" {
    var f2 = std.mem.zeroInit(raw.PhysicalDeviceFeatures2, .{});
    var v13 = std.mem.zeroInit(raw.PhysicalDeviceVulkan13Features, .{});
    var v12 = std.mem.zeroInit(raw.PhysicalDeviceVulkan12Features, .{});

    chain(&f2, .{ &v13, &v12 });

    try testing.expectEqual(@as(?*anyopaque, @ptrCast(&v13)), f2.p_next);
    try testing.expectEqual(@as(?*anyopaque, @ptrCast(&v12)), v13.p_next);
    try testing.expectEqual(@as(?*anyopaque, null), v12.p_next);

    var buf: [8]raw.StructureType = undefined;
    try testing.expectEqualSlices(raw.StructureType, &.{
        .physical_device_vulkan_1_3_features,
        .physical_device_vulkan_1_2_features,
    }, collectSTypes(&f2, &buf));

    try testing.expectEqual(raw.StructureType.physical_device_features_2, f2.s_type);
    try testing.expectEqual(raw.StructureType.physical_device_vulkan_1_3_features, v13.s_type);
}

test "chaining onto DeviceCreateInfo, whose p_next is const" {
    try testing.expectEqual(?*const anyopaque, @FieldType(raw.DeviceCreateInfo, "p_next"));
    try testing.expectEqual(?*anyopaque, @FieldType(raw.PhysicalDeviceFeatures2, "p_next"));

    var dci = std.mem.zeroInit(raw.DeviceCreateInfo, .{});
    var v13 = std.mem.zeroInit(raw.PhysicalDeviceVulkan13Features, .{});
    var group = std.mem.zeroInit(raw.DeviceGroupDeviceCreateInfo, .{});

    chain(&dci, .{ &v13, &group });

    try testing.expectEqual(@as(?*const anyopaque, @ptrCast(&v13)), dci.p_next);
    try testing.expectEqual(@as(?*anyopaque, @ptrCast(&group)), v13.p_next);
    try testing.expectEqual(@as(?*const anyopaque, null), group.p_next);

    var buf: [8]raw.StructureType = undefined;
    try testing.expectEqualSlices(raw.StructureType, &.{
        .physical_device_vulkan_1_3_features,
        .device_group_device_create_info,
    }, collectSTypes(&dci, &buf));
}

test "single-element chain" {
    var f2 = std.mem.zeroInit(raw.PhysicalDeviceFeatures2, .{});
    var v13 = std.mem.zeroInit(raw.PhysicalDeviceVulkan13Features, .{});

    chain(&f2, .{&v13});

    try testing.expectEqual(@as(?*anyopaque, @ptrCast(&v13)), f2.p_next);
    try testing.expectEqual(@as(?*anyopaque, null), v13.p_next);
}

test "empty extension list leaves p_next null" {
    var f2 = std.mem.zeroInit(raw.PhysicalDeviceFeatures2, .{});
    chain(&f2, .{});
    try testing.expectEqual(@as(?*anyopaque, null), f2.p_next);

    var v13 = std.mem.zeroInit(raw.PhysicalDeviceVulkan13Features, .{});
    chain(&f2, .{&v13});
    try testing.expect(f2.p_next != null);
    chain(&f2, .{});
    try testing.expectEqual(@as(?*anyopaque, null), f2.p_next);
}

test "chain is rewritten end to end" {
    var f2 = std.mem.zeroInit(raw.PhysicalDeviceFeatures2, .{});
    var v13 = std.mem.zeroInit(raw.PhysicalDeviceVulkan13Features, .{});
    var v12 = std.mem.zeroInit(raw.PhysicalDeviceVulkan12Features, .{});

    chain(&f2, .{ &v13, &v12 });
    chain(&f2, .{&v12});

    var buf: [8]raw.StructureType = undefined;
    try testing.expectEqualSlices(
        raw.StructureType,
        &.{.physical_device_vulkan_1_2_features},
        collectSTypes(&f2, &buf),
    );
    try testing.expectEqual(@as(?*anyopaque, null), v12.p_next);
}

test "canChain accepts what the registry permits" {
    try testing.expect(canChain(raw.PhysicalDeviceFeatures2, raw.PhysicalDeviceVulkan13Features));
    try testing.expect(canChain(raw.DeviceCreateInfo, raw.PhysicalDeviceVulkan13Features));
    try testing.expect(canChain(raw.DeviceCreateInfo, raw.PhysicalDeviceVulkan12Features));
    try testing.expect(canChain(raw.DeviceCreateInfo, raw.PhysicalDeviceFeatures2));
    try testing.expect(canChain(raw.DeviceCreateInfo, raw.DeviceGroupDeviceCreateInfo));
    try testing.expect(canChain(raw.BufferCreateInfo, raw.BufferOpaqueCaptureAddressCreateInfo));
}

test "canChain rejects what the registry does not permit" {
    try testing.expect(!canChain(raw.BufferCreateInfo, raw.PhysicalDeviceVulkan13Features));
    try testing.expect(!canChain(raw.ImageCreateInfo, raw.PhysicalDeviceVulkan13Features));

    try testing.expect(!canChain(raw.PhysicalDeviceVulkan13Features, raw.PhysicalDeviceFeatures2));
    try testing.expect(!canChain(raw.PhysicalDeviceVulkan12Features, raw.DeviceCreateInfo));

    try testing.expect(!@hasDecl(raw.DeviceCreateInfo, "extends"));
    try testing.expect(!canChain(raw.PhysicalDeviceFeatures2, raw.DeviceCreateInfo));
    try testing.expect(!canChain(raw.InstanceCreateInfo, raw.BufferCreateInfo));

    try testing.expect(!canChain(raw.PhysicalDeviceFeatures2, raw.PhysicalDeviceFeatures2));
    try testing.expect(!canChain(raw.PhysicalDeviceVulkan13Features, raw.PhysicalDeviceVulkan13Features));
}

test "canChain agrees with the generated metadata" {
    const Ext = raw.PhysicalDeviceVulkan13Features;
    try testing.expectEqual(@as(usize, 2), Ext.extends.len);
    inline for (Ext.extends) |target| {
        try testing.expect(target.len > 2 and std.mem.eql(u8, target[0..2], "Vk"));
    }
    try testing.expectEqualStrings("VkPhysicalDeviceFeatures2", raw.PhysicalDeviceFeatures2.c_name);
}

test "validate accepts a legal pair" {
    comptime validate(raw.PhysicalDeviceFeatures2, raw.PhysicalDeviceVulkan13Features);
    comptime validate(raw.DeviceCreateInfo, raw.PhysicalDeviceVulkan13Features);
    comptime validate(raw.DeviceCreateInfo, raw.DeviceGroupDeviceCreateInfo);
}

test "validate and chain rest on canChain" {
    const pairs = .{
        .{ raw.PhysicalDeviceFeatures2, raw.PhysicalDeviceVulkan13Features },
        .{ raw.DeviceCreateInfo, raw.PhysicalDeviceVulkan12Features },
        .{ raw.DeviceCreateInfo, raw.DeviceGroupDeviceCreateInfo },
    };
    inline for (pairs) |pair| {
        try testing.expect(canChain(pair[0], pair[1]));
        comptime validate(pair[0], pair[1]);
    }
}

test "duplicate sType is statically detectable" {
    try testing.expectEqual(
        defaultSType(raw.PhysicalDeviceVulkan13Features),
        defaultSType(raw.PhysicalDeviceVulkan13Features),
    );
    try testing.expect(defaultSType(raw.PhysicalDeviceVulkan13Features) !=
        defaultSType(raw.PhysicalDeviceVulkan12Features));
    try testing.expectEqual(@as(?i64, null), comptime defaultSType(raw.Offset2D));
    try testing.expectEqual(
        @as(?i64, @intFromEnum(raw.StructureType.device_create_info)),
        comptime defaultSType(raw.DeviceCreateInfo),
    );
}

test "chain costs nothing at comptime-known sites" {
    comptime {
        var f2 = std.mem.zeroInit(raw.PhysicalDeviceFeatures2, .{});
        var v13 = std.mem.zeroInit(raw.PhysicalDeviceVulkan13Features, .{});
        chain(&f2, .{&v13});
        if (f2.p_next == null) @compileError("chain did not link at comptime");
    }
}
