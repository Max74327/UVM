const std = @import("std");
const isa = @import("isa");
const vm = @import("vm");

const usage =
    \\Usage: interpreter <input> <dump> <start:end>
    \\
    \\Arguments:
    \\  input       Binary program file
    \\  dump        JSON memory dump file
    \\  start:end   Inclusive memory address range
    \\
;

const Range = struct {
    start: isa.Address,
    end: isa.Address,
};

const Options = struct {
    input: []const u8,
    output: []const u8,
    range: Range,
};

fn parseRange(text: []const u8) !Range {
    const separator = std.mem.indexOfScalar(
        u8,
        text,
        ':',
    ) orelse return error.InvalidRange;

    const start = try std.fmt.parseInt(
        isa.Address,
        text[0..separator],
        0,
    );

    const end = try std.fmt.parseInt(
        isa.Address,
        text[separator + 1 ..],
        0,
    );

    if (start > end)
        return error.InvalidRange;

    return .{
        .start = start,
        .end = end,
    };
}

fn parseArgs(args: []const []const u8) !Options {
    if (args.len != 4)
        return error.InvalidArguments;

    return .{
        .input = args[1],
        .output = args[2],
        .range = try parseRange(args[3]),
    };
}

fn dumpMemory(
    machine: *const vm.VM,
    writer: *std.Io.Writer,
    range: Range,
) !void {
    try writer.writeAll("{\n");

    var address = range.start;

    while (true) {
        try writer.print(
            "  \"{d}\": {d}",
            .{ address, machine.read(address) },
        );

        if (address == range.end) {
            try writer.writeAll("\n");
            break;
        }

        try writer.writeAll(",\n");
        address += 1;
    }

    try writer.writeAll("}\n");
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

    const options = parseArgs(args) catch |err| {
        try stderr.print("{s}\n", .{@errorName(err)});
        try stderr.writeAll(usage);
        try stderr.flush();
        return 1;
    };

    const program = std.Io.Dir.cwd().readFileAlloc(
        io,
        options.input,
        allocator,
        .limited(64 * 1024 * 1024),
    ) catch |err| {
        try stderr.print(
            "{s}: {s}\n",
            .{ options.input, @errorName(err) },
        );
        try stderr.flush();
        return 1;
    };

    var machine = vm.VM.init(allocator, program);
    defer machine.deinit();

    machine.run() catch |err| {
        try stderr.print(
            "{s}: byte offset {d}: {s}\n",
            .{
                options.input,
                machine.pc,
                @errorName(err),
            },
        );

        try stderr.flush();
        return 1;
    };

    const file = std.Io.Dir.cwd().createFile(
        io,
        options.output,
        .{},
    ) catch |err| {
        try stderr.print(
            "{s}: {s}\n",
            .{ options.output, @errorName(err) },
        );
        try stderr.flush();
        return 1;
    };
    defer file.close(io);

    var dump_buffer: [4096]u8 = undefined;
    var dump_writer = file.writer(io, &dump_buffer);

    try dumpMemory(
        &machine,
        &dump_writer.interface,
        options.range,
    );

    try dump_writer.interface.flush();

    try stdout.print(
        "Executed instructions: {d}\n",
        .{machine.executed},
    );

    try stdout.flush();
    return 0;
}
