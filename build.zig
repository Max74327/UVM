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

    const decoder = b.createModule(.{
        .root_source_file = b.path("src/interpreter/decoder.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "isa", .module = isa },
        },
    });

    const vm = b.createModule(.{
        .root_source_file = b.path("src/interpreter/vm.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "isa", .module = isa },
            .{ .name = "decoder", .module = decoder },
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

    const interpreter = b.addExecutable(.{
        .name = "interpreter",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/interpreter/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "isa", .module = isa },
                .{ .name = "vm", .module = vm },
            },
        }),
    });

    b.installArtifact(assembler);
    b.installArtifact(interpreter);

    addRunStep(b, assembler, "run", "Run the assembler");

    addRunStep(
        b,
        interpreter,
        "interpret",
        "Run the interpreter",
    );

    const test_step = b.step("test", "Run unit tests");

    for ([_]*std.Build.Module{
        isa,
        parser,
        encoder,
        decoder,
        vm,
    }) |mod| {
        const unit_tests = b.addTest(.{
            .root_module = mod,
        });

        const run_tests = b.addRunArtifact(unit_tests);
        test_step.dependOn(&run_tests.step);
    }
}

fn addRunStep(
    b: *std.Build,
    exe: *std.Build.Step.Compile,
    name: []const u8,
    description: []const u8,
) void {
    const run_cmd = b.addRunArtifact(exe);

    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();

    const run_step = b.step(name, description);
    run_step.dependOn(&run_cmd.step);
}
