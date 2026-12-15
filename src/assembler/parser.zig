const std = @import("std");
const isa = @import("isa");

pub const ParseError = error{
    UnknownInstruction,
    InvalidArgumentCount,
    InvalidCharacter,
    Overflow,
};

fn parseInt(comptime T: type, text: []const u8) ParseError!T {
    return std.fmt.parseInt(T, text, 0);
}

pub fn parseLine(line: []const u8) ParseError!?isa.Instruction {
    const end = std.mem.indexOfScalar(u8, line, ';') orelse line.len;
    const code = std.mem.trim(u8, line[0..end], " \t\r");

    if (code.len == 0) return null;

    const split = std.mem.indexOfAny(u8, code, " \t") orelse code.len;
    const mnemonic = code[0..split];

    const opcode = std.meta.stringToEnum(isa.Opcode, mnemonic) orelse return error.UnknownInstruction;

    const operands = std.mem.trim(u8, code[split..], " \t");

    var args: [3][]const u8 = undefined;
    var count: usize = 0;
    var iter = std.mem.splitScalar(u8, operands, ',');

    while (iter.next()) |arg| {
        if (count == args.len)
            return error.InvalidArgumentCount;

        const value = std.mem.trim(u8, arg, " \t");

        if (value.len == 0)
            return error.InvalidArgumentCount;

        args[count] = value;
        count += 1;
    }

    const expected: usize = switch (opcode) {
        .write => 3,
        else => 2,
    };

    if (count != expected)
        return error.InvalidArgumentCount;

    return switch (opcode) {
        .load => .{ .load = .{
            .value = try parseInt(isa.Immediate, args[0]),
            .dst = try parseInt(isa.Address, args[1]),
        } },
        .read => .{ .read = .{
            .dst = try parseInt(isa.Address, args[0]),
            .src = try parseInt(isa.Address, args[1]),
        } },
        .write => .{ .write = .{
            .src = try parseInt(isa.Address, args[0]),
            .offset = try parseInt(isa.Offset, args[1]),
            .dst = try parseInt(isa.Address, args[2]),
        } },
        .bswap => .{ .bswap = .{
            .dst = try parseInt(isa.Address, args[0]),
            .src = try parseInt(isa.Address, args[1]),
        } },
    };
}

test "parse load instruction" {
    const inst = (try parseLine("load 246, 920")).?;

    try std.testing.expectEqual(
        isa.Instruction{
            .load = .{
                .value = 246,
                .dst = 920,
            },
        },
        inst,
    );
}

test "parse read instruction" {
    const inst = (try parseLine("read 113, 450")).?;

    try std.testing.expectEqual(
        isa.Instruction{
            .read = .{
                .dst = 113,
                .src = 450,
            },
        },
        inst,
    );
}

test "parse write instruction" {
    const inst = (try parseLine("write 702, 161, 368")).?;

    try std.testing.expectEqual(
        isa.Instruction{
            .write = .{
                .src = 702,
                .offset = 161,
                .dst = 368,
            },
        },
        inst,
    );
}

test "parse bswap instruction" {
    const inst = (try parseLine("bswap 285, 832")).?;

    try std.testing.expectEqual(
        isa.Instruction{
            .bswap = .{
                .dst = 285,
                .src = 832,
            },
        },
        inst,
    );
}

test "ignore empty lines and comments" {
    for ([_][]const u8{
        "",
        " \t\r",
        "; comment",
        "  ; comment",
    }) |line| {
        try std.testing.expect(
            (try parseLine(line)) == null,
        );
    }
}

test "parse whitespace and inline comments" {
    const inst = (try parseLine(
        "  load\t246 , 920 ; comment\r",
    )).?;

    try std.testing.expectEqual(
        @as(isa.Immediate, 246),
        inst.load.value,
    );

    try std.testing.expectEqual(
        @as(isa.Address, 920),
        inst.load.dst,
    );
}

test "parse hexadecimal and binary literals" {
    const inst = (try parseLine(
        "load 0b11110110, 0x398",
    )).?;

    try std.testing.expectEqual(
        @as(isa.Immediate, 246),
        inst.load.value,
    );

    try std.testing.expectEqual(
        @as(isa.Address, 920),
        inst.load.dst,
    );
}

test "reject unknown instructions" {
    try std.testing.expectError(
        error.UnknownInstruction,
        parseLine("mov 1, 2"),
    );
}

test "reject invalid argument count" {
    for ([_][]const u8{
        "load",
        "load 1",
        "load 1, 2, 3",
        "load 1,",
        "load ,2",
        "write 1, 2",
    }) |line| {
        try std.testing.expectError(
            error.InvalidArgumentCount,
            parseLine(line),
        );
    }
}

test "reject invalid integers" {
    try std.testing.expectError(
        error.InvalidCharacter,
        parseLine("load abc, 0"),
    );
}

test "reject overflowing operands" {
    for ([_][]const u8{
        "load 2048, 0",
        "load 1, 4294967296",
        "write 0, 16384, 0",
    }) |line| {
        try std.testing.expectError(
            error.Overflow,
            parseLine(line),
        );
    }
}

test "accept maximum operand values" {
    const load = (try parseLine(
        "load 2047, 4294967295",
    )).?;

    try std.testing.expectEqual(
        std.math.maxInt(isa.Immediate),
        load.load.value,
    );

    try std.testing.expectEqual(
        std.math.maxInt(isa.Address),
        load.load.dst,
    );

    const write = (try parseLine(
        "write 0, 16383, 0",
    )).?;

    try std.testing.expectEqual(
        std.math.maxInt(isa.Offset),
        write.write.offset,
    );
}
