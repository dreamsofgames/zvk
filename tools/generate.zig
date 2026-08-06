//! Entry point of the code generator behind `zig build generate`: reads
//! `vk.xml`, builds the registry model, runs the three emitters into
//! `src/generated/`, and prints the completeness report.

const std = @import("std");
const registry = @import("registry.zig");
const emit_raw = @import("emit_raw.zig");
const emit_features = @import("emit_features.zig");
const emit_wrappers = @import("emit_wrappers.zig");
const report = @import("report.zig");

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    var args = std.process.Args.Iterator.init(init.minimal.args);
    _ = args.skip();
    const xml_path = args.next() orelse fatal("usage: generate <vk.xml> <out-dir>", .{});
    const out_dir_path = args.next() orelse fatal("usage: generate <vk.xml> <out-dir>", .{});

    const source = std.Io.Dir.cwd().readFileAlloc(io, xml_path, gpa, .limited(64 * 1024 * 1024)) catch |err|
        fatal("cannot read {s}: {t}", .{ xml_path, err });
    defer gpa.free(source);

    var reg = registry.parse(gpa, source) catch |err|
        fatal("cannot parse {s}: {t}", .{ xml_path, err });
    defer reg.deinit();

    var arena_state = std.heap.ArenaAllocator.init(gpa);
    defer arena_state.deinit();
    const arena = arena_state.allocator();

    const spec_version = try specVersion(arena, &reg);

    const raw_src = emit_raw.emit(arena, &reg, spec_version, build_date) catch |err|
        fatal("emitting raw.zig failed: {t}", .{err});

    const features_src = emit_features.emit(arena, &reg, spec_version, build_date) catch |err|
        fatal("emitting features.zig failed: {t}", .{err});

    const wrappers_src = emit_wrappers.emit(arena, &reg, spec_version, build_date) catch |err|
        fatal("emitting wrappers.zig failed: {t}", .{err});

    var out_dir = std.Io.Dir.cwd().openDir(io, out_dir_path, .{}) catch |err|
        fatal("cannot open output dir {s}: {t}", .{ out_dir_path, err });
    defer out_dir.close(io);

    try out_dir.writeFile(io, .{ .sub_path = "raw.zig", .data = raw_src });
    try out_dir.writeFile(io, .{ .sub_path = "features.zig", .data = features_src });
    try out_dir.writeFile(io, .{ .sub_path = "wrappers.zig", .data = wrappers_src });

    std.log.info("zvk: Vulkan {s}: raw.zig {d} B, features.zig {d} B, wrappers.zig {d} B", .{
        spec_version, raw_src.len, features_src.len, wrappers_src.len,
    });

    const rep = try report.verify(arena, &reg, raw_src, features_src, wrappers_src);
    const table = try report.format(arena, rep, 5);
    var stderr_buf: [4096]u8 = undefined;
    var stderr = std.Io.File.stderr().writerStreaming(io, &stderr_buf);
    stderr.interface.writeAll(table) catch {};
    stderr.interface.flush() catch {};
    if (!rep.ok()) {
        fatal("generated surface is incomplete: {d} of {d} symbols missing", .{
            rep.total_expected - rep.total_found, rep.total_expected,
        });
    }
}

const build_date = @import("build_options").generation_date;

fn specVersion(a: std.mem.Allocator, reg: *registry.Registry) ![]const u8 {
    var major: []const u8 = "1";
    var minor: []const u8 = "0";
    for (reg.features.items) |f| {
        if (f.internal) continue;
        var it = std.mem.splitScalar(u8, f.number, '.');
        const ma = it.next() orelse continue;
        const mi = it.next() orelse continue;
        major = ma;
        minor = mi;
    }
    return std.fmt.allocPrint(a, "{s}.{s}.{s}", .{ major, minor, reg.header_version });
}

fn fatal(comptime fmt: []const u8, args: anytype) noreturn {
    std.log.err(fmt, args);
    std.process.exit(1);
}
