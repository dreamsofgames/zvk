//! Build script for zvk: declares the consumable `zvk` module, the `vk.xml`
//! code generator, the example programs, and the test suite of unit, tool, and
//! negative compile tests.

const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const registry_path = b.option(
        []const u8,
        "registry",
        "Path to vk.xml used by `zig build generate`",
    );

    const generation_date = b.option(
        []const u8,
        "generation-date",
        "Date stamped into generated file headers (YYYY-MM-DD)",
    ) orelse "unknown";

    const integration = b.option(
        bool,
        "integration",
        "Require a Vulkan ICD: integration tests fail rather than skip when none is present",
    ) orelse false;

    const zvk_mod = b.addModule("zvk", .{
        .root_source_file = b.path("src/zvk.zig"),
        .target = target,
        .optimize = optimize,
    });

    const gen_options = b.addOptions();
    gen_options.addOption([]const u8, "generation_date", generation_date);

    const gen_mod = b.createModule(.{
        .root_source_file = b.path("tools/generate.zig"),
        .target = b.graph.host,
        .optimize = .Debug,
    });
    gen_mod.addOptions("build_options", gen_options);

    const generator = b.addExecutable(.{
        .name = "zvk-generate",
        .root_module = gen_mod,
    });

    const gen_step = b.step("generate", "Regenerate src/generated/ from vk.xml");
    if (registry_path) |path| {
        const run_gen = b.addRunArtifact(generator);
        run_gen.addFileArg(b.path(path));
        run_gen.addArg(b.pathFromRoot("src/generated"));

        const fmt_gen = b.addSystemCommand(&.{ b.graph.zig_exe, "fmt" });
        fmt_gen.addArg(b.pathFromRoot("src/generated"));
        fmt_gen.step.dependOn(&run_gen.step);

        gen_step.dependOn(&fmt_gen.step);
    } else {
        gen_step.dependOn(&b.addFail(
            "`zig build generate` needs a registry: pass -Dregistry=<path to vk.xml>",
        ).step);
    }

    const example_names = [_][]const u8{
        "01-instance",
        "02-devices-and-queues",
        "03-compute",
        "04-headless-triangle",
    };
    const examples_step = b.step("examples", "Build all examples");
    for (example_names) |name| {
        const ex_mod = b.createModule(.{
            .root_source_file = b.path(b.fmt("examples/{s}.zig", .{name})),
            .target = target,
            .optimize = optimize,
        });
        ex_mod.addImport("zvk", zvk_mod);
        ex_mod.link_libc = true;

        const ex = b.addExecutable(.{ .name = name, .root_module = ex_mod });
        examples_step.dependOn(&b.addInstallArtifact(ex, .{}).step);

        const run = b.addRunArtifact(ex);
        run.step.dependOn(&b.addInstallArtifact(ex, .{}).step);
        if (b.args) |args| run.addArgs(args);
        b.step(
            b.fmt("run-{s}", .{name}),
            b.fmt("Run the {s} example", .{name}),
        ).dependOn(&run.step);
    }

    const test_step = b.step("test", "Run all tests");

    test_step.dependOn(examples_step);

    const tool_tests = [_][]const u8{
        "tools/xml.zig",
        "tools/naming.zig",
        "tools/registry.zig",
        "tools/report.zig",
        "tools/emit_wrappers.zig",
    };
    for (tool_tests) |path| {
        const t = b.addTest(.{
            .root_module = b.createModule(.{
                .root_source_file = b.path(path),
                .target = b.graph.host,
                .optimize = optimize,
            }),
        });
        test_step.dependOn(&b.addRunArtifact(t).step);
    }

    const lib_test_options = b.addOptions();
    lib_test_options.addOption(bool, "integration", integration);

    const test_filter = b.option(
        []const u8,
        "test-filter",
        "Only run tests whose name contains this substring",
    );

    const lib_test_mod = b.createModule(.{
        .root_source_file = b.path("src/zvk.zig"),
        .target = target,
        .optimize = optimize,
    });
    lib_test_mod.addOptions("test_options", lib_test_options);

    lib_test_mod.link_libc = true;

    const lib_tests = b.addTest(.{
        .root_module = lib_test_mod,
        .filters = if (test_filter) |f| &.{f} else &.{},
    });
    test_step.dependOn(&b.addRunArtifact(lib_tests).step);

    const negative_cases = [_]struct { file: []const u8, expect: []const u8 }{
        .{
            .file = "test/negative/pnext_illegal_chain.zig",
            .expect = "cannot be chained onto VkBufferCreateInfo (generated.raw.BufferCreateInfo).",
        },
        .{
            .file = "test/negative/pnext_root_struct.zig",
            .expect = "so it is a root structure and may only ever start a pNext chain, never appear in one.",
        },
        .{
            .file = "test/negative/pnext_duplicate_stype.zig",
            .expect = "The Vulkan spec forbids two structures of the same sType in a single chain.",
        },
    };
    for (negative_cases) |case| {
        const neg_mod = b.createModule(.{
            .root_source_file = b.path(case.file),
            .target = target,
            .optimize = optimize,
        });
        neg_mod.addImport("zvk", zvk_mod);
        const neg = b.addObject(.{ .name = "negative", .root_module = neg_mod });
        neg.expect_errors = .{ .contains = case.expect };
        test_step.dependOn(&neg.step);
    }
}
