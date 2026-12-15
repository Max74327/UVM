const std = @import("std");
const isa = @import("isa");

pub const DecodeError = error{
    UnexpectedEndOfInput,
    UnknownOpcode,
    InvalidPadding,
};

pub const Decoded = struct {
    instruction: isa.Instruction,
    size: usize,
};

fn decodePacked(
    comptime T: type,
    bytes: []const u8,
) DecodeError!T {
    const bit_count = @bitSizeOf(T);
    const byte_count = @divExact(bit_count, 8);

    if (bytes.len < byte_count)
        return error.UnexpectedEndOfInput;

    const Word = @Int(.unsigned, bit_count);

    const word = std.mem.readInt(
        Word,
        bytes[0..byte_count],
        .little,
    );

    const instruction: T = @bitCast(word);

    if (@hasField(T, "padding")) {
        if (instruction.padding != 0)
            return error.InvalidPadding;
    }

    return instruction;
}

pub fn decode(bytes: []const u8) DecodeError!Decoded {
    if (bytes.len == 0)
        return error.UnexpectedEndOfInput;

    const opcode: u5 = @truncate(bytes[0]);

    return switch (opcode) {
        19 => .{
            .instruction = .{
                .load = try decodePacked(isa.Load, bytes),
            },
            .size = @divExact(@bitSizeOf(isa.Load), 8),
        },
        5 => .{
            .instruction = .{
                .read = try decodePacked(isa.Read, bytes),
            },
            .size = @divExact(@bitSizeOf(isa.Read), 8),
        },
        24 => .{
            .instruction = .{
                .write = try decodePacked(isa.Write, bytes),
            },
            .size = @divExact(@bitSizeOf(isa.Write), 8),
        },
        18 => .{
            .instruction = .{
                .bswap = try decodePacked(isa.Bswap, bytes),
            },
            .size = @divExact(@bitSizeOf(isa.Bswap), 8),
        },
        else => error.UnknownOpcode,
    };
}
test "decode load instruction" {
    const result = try decode(&.{
        0xD3, 0x1E, 0x98, 0x03, 0x00, 0x00,
    });

    try std.testing.expectEqual(
        isa.Instruction{
            .load = .{
                .value = 246,
                .dst = 920,
            },
        },
        result.instruction,
    );

    try std.testing.expectEqual(@as(usize, 6), result.size);
}

test "decode read instruction" {
    const result = try decode(&.{
        0x25, 0x0E, 0x00, 0x00, 0x40,
        0x38, 0x00, 0x00, 0x00,
    });

    try std.testing.expectEqual(
        isa.Instruction{
            .read = .{
                .dst = 113,
                .src = 450,
            },
        },
        result.instruction,
    );

    try std.testing.expectEqual(@as(usize, 9), result.size);
}

test "decode write instruction" {
    const result = try decode(&.{
        0xD8, 0x57, 0x00, 0x00, 0x20,
        0x14, 0x80, 0x0B, 0x00, 0x00,
        0x00,
    });

    try std.testing.expectEqual(
        isa.Instruction{
            .write = .{
                .src = 702,
                .offset = 161,
                .dst = 368,
            },
        },
        result.instruction,
    );

    try std.testing.expectEqual(@as(usize, 11), result.size);
}

test "decode bswap instruction" {
    const result = try decode(&.{
        0xB2, 0x23, 0x00, 0x00, 0x00,
        0x68, 0x00, 0x00, 0x00,
    });

    try std.testing.expectEqual(
        isa.Instruction{
            .bswap = .{
                .dst = 285,
                .src = 832,
            },
        },
        result.instruction,
    );

    try std.testing.expectEqual(@as(usize, 9), result.size);
}

test "reject unknown opcode" {
    try std.testing.expectError(
        error.UnknownOpcode,
        decode(&.{0xFF}),
    );
}

test "reject truncated instruction" {
    try std.testing.expectError(
        error.UnexpectedEndOfInput,
        decode(&.{ 0xD3, 0x1E }),
    );
}

test "reject empty input" {
    try std.testing.expectError(
        error.UnexpectedEndOfInput,
        decode(&.{}),
    );
}

test "reject nonzero padding" {
    try std.testing.expectError(
        error.InvalidPadding,
        decode(&.{
            0x25, 0x0E, 0x00, 0x00, 0x40,
            0x38, 0x00, 0x00, 0x80,
        }),
    );
}
