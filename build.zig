const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const isa = b.createModule(.{
        .root_source_file = b.path("src/isa.zig"),
        .target = target,
        .optimize = optimize,
    });

    const parser = b.createModule(.{
        .root_source_file = b.path("src/assembler/parser.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "isa", .module = isa },
        },
    });

    const encoder = b.createModule(.{
        .root_source_file = b.path("src/assembler/encoder.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "isa", .module = isa },
        },
    });

    const assembler = b.addExecutable(.{
        .name = "assembler",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/assembler/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "isa", .module = isa },
                .{ .name = "parser", .module = parser },
                .{ .name = "encoder", .module = encoder },
            },
        }),
    });

    b.installArtifact(assembler);

    const run_cmd = b.addRunArtifact(assembler);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();

    const run_step = b.step("run", "Run the assembler");
    run_step.dependOn(&run_cmd.step);

    const test_step = b.step("test", "Run unit tests");

    for ([_]*std.Build.Module{ isa, parser, encoder }) |mod| {
        const unit_tests = b.addTest(.{
            .root_module = mod,
        });

        const run_tests = b.addRunArtifact(unit_tests);
        test_step.dependOn(&run_tests.step);
    }
}
