//! Root module of zvk: re-exports the three layers — the generated `raw`
//! bindings, the generated `wrappers`, and the hand-written `util` conveniences
//! — alongside the comptime `Config` surface selector, the dispatch tables, the
//! runtime `Loader`, and the API-version encode/decode helpers.

const std = @import("std");

pub const raw = @import("generated/raw.zig");

pub const platform = @import("generated/platform.zig");

const features = @import("generated/features.zig");

pub const Loader = @import("loader.zig").Loader;
pub const default_loader_names = @import("loader.zig").default_names;

pub const Config = features.Config;
pub const ApiVersion = features.ApiVersion;
pub const Extension = features.Extension;
pub const ExtensionInfo = features.ExtensionInfo;
pub const ExtensionKind = features.ExtensionKind;

pub const BaseDispatch = features.BaseDispatch;
pub const InstanceDispatch = features.InstanceDispatch;
pub const DeviceDispatch = features.DeviceDispatch;
pub const LoadError = features.LoadError;

pub fn makeApiVersion(variant: u3, major: u7, minor: u10, patch: u12) u32 {
    return (@as(u32, variant) << 29) |
        (@as(u32, major) << 22) |
        (@as(u32, minor) << 12) |
        @as(u32, patch);
}

pub fn apiVersionVariant(v: u32) u3 {
    return @truncate(v >> 29);
}
pub fn apiVersionMajor(v: u32) u7 {
    return @truncate(v >> 22);
}
pub fn apiVersionMinor(v: u32) u10 {
    return @truncate(v >> 12);
}
pub fn apiVersionPatch(v: u32) u12 {
    return @truncate(v);
}

pub fn cstr(field: anytype) []const u8 {
    return std.mem.sliceTo(field, 0);
}

pub fn fmtApiVersion(version: u32) std.fmt.Alt(u32, formatApiVersion) {
    return .{ .data = version };
}

fn formatApiVersion(version: u32, writer: *std.Io.Writer) std.Io.Writer.Error!void {
    try writer.print("{d}.{d}.{d}", .{
        apiVersionMajor(version),
        apiVersionMinor(version),
        apiVersionPatch(version),
    });
}

test "cstr trims NUL padding" {
    var buf: [8]u8 = @splat(0);
    @memcpy(buf[0..3], "abc");
    try std.testing.expectEqualStrings("abc", cstr(&buf));
}

test "fmtApiVersion renders major.minor.patch" {
    var out: [32]u8 = undefined;
    const s2 = try std.fmt.bufPrint(&out, "{f}", .{fmtApiVersion(makeApiVersion(0, 1, 3, 280))});
    try std.testing.expectEqualStrings("1.3.280", s2);
}

test {
    _ = raw;
    _ = platform;
    _ = features;
    _ = @import("abi_test.zig");
    _ = @import("abi_conformance_test.zig");
    _ = @import("dispatch_test.zig");
    _ = @import("wrappers_test.zig");
    _ = @import("loader.zig");
    _ = @import("smoke_test.zig");
    _ = @import("chain_test.zig");
    _ = @import("integration_test.zig");
    _ = util;
}

test "version encode/decode round-trips" {
    const v = makeApiVersion(0, 1, 3, 280);
    try std.testing.expectEqual(@as(u7, 1), apiVersionMajor(v));
    try std.testing.expectEqual(@as(u10, 3), apiVersionMinor(v));
    try std.testing.expectEqual(@as(u12, 280), apiVersionPatch(v));
    try std.testing.expectEqual(@as(u3, 0), apiVersionVariant(v));
    try std.testing.expectEqual(makeApiVersion(0, 1, 3, 0), ApiVersion.@"1_3".apiVersion());
}

pub const util = @import("util.zig");

pub const wrappers = @import("generated/wrappers.zig");
