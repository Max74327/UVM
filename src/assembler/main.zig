const std = @import("std");
const isa = @import("isa");
const parser = @import("parser");

const usage =
    \\Usage: assembler <input> <output> [--test]
    \\
    \\Arguments:
    \\  input     Assembly source file
    \\  output    Binary output file
    \\  --test    Print intermediate representation
    \\
;

const Options = struct {
    input: []const u8,
    output: []const u8,
    test_mode: bool,
};

fn parseArgs(args: []const []const u8) !Options {
    if (args.len != 3 and args.len != 4)
        return error.InvalidArguments;

    if (args.len == 4 and
        !std.mem.eql(u8, args[3], "--test"))
        return error.InvalidArguments;

    return .{
        .input = args[1],
        .output = args[2],
        .test_mode = args.len == 4,
    };
}

fn printInstruction(
    writer: *std.Io.Writer,
    instruction: isa.Instruction,
) !void {
    switch (instruction) {
        .load => |inst| try writer.print(
            "A=19, B={d}, C={d}\n",
            .{ inst.value, inst.dst },
        ),
        .read => |inst| try writer.print(
            "A=5, B={d}, C={d}\n",
            .{ inst.dst, inst.src },
        ),
        .write => |inst| try writer.print(
            "A=24, B={d}, C={d}, D={d}\n",
            .{ inst.src, inst.offset, inst.dst },
        ),
        .bswap => |inst| try writer.print(
            "A=18, B={d}, C={d}\n",
            .{ inst.dst, inst.src },
        ),
    }
}

pub fn main(init: std.process.Init) !u8 {
    const io = init.io;
    const allocator = init.arena.allocator();

    const args = try init.minimal.args.toSlice(allocator);

    var stdout_buffer: [4096]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(
        io,
        &stdout_buffer,
    );
    const stdout = &stdout_writer.interface;

    var stderr_buffer: [1024]u8 = undefined;
    var stderr_writer = std.Io.File.stderr().writer(
        io,
        &stderr_buffer,
    );
    const stderr = &stderr_writer.interface;

    if (args.len == 2 and
        std.mem.eql(u8, args[1], "--help"))
    {
        try stdout.writeAll(usage);
        try stdout.flush();
        return 0;
    }

    const options = parseArgs(args) catch {
        try stderr.writeAll(usage);
        try stderr.flush();
        return 1;
    };

    const source = std.Io.Dir.cwd().readFileAlloc(
        io,
        options.input,
        allocator,
        .limited(16 * 1024 * 1024),
    ) catch |err| {
        try stderr.print(
            "{s}: {s}\n",
            .{ options.input, @errorName(err) },
        );
        try stderr.flush();
        return 1;
    };

    var instructions: std.ArrayList(isa.Instruction) = .empty;
    defer instructions.deinit(allocator);

    var lines = std.mem.splitScalar(u8, source, '\n');
    var line_number: usize = 0;

    while (lines.next()) |line| {
        line_number += 1;

        const instruction = parser.parseLine(line) catch |err| {
            try stderr.print(
                "{s}:{d}: {s}\n",
                .{
                    options.input,
                    line_number,
                    @errorName(err),
                },
            );
            try stderr.flush();
            return 1;
        };

        if (instruction) |inst| {
            try instructions.append(allocator, inst);
        }
    }

    if (options.test_mode) {
        for (instructions.items) |instruction| {
            try printInstruction(stdout, instruction);
        }
    }

    try stdout.flush();
    return 0;
}
