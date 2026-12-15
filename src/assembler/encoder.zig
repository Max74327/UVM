const std = @import("std");
const isa = @import("isa");

pub const max_instruction_size = 11;

fn encodePacked(
    instruction: anytype,
    buffer: *[max_instruction_size]u8,
) usize {
    const bit_count = @bitSizeOf(@TypeOf(instruction));
    const byte_count = @divExact(bit_count, 8);

    const Word = @Int(.unsigned, bit_count);
    const word: Word = @bitCast(instruction);

    std.mem.writeInt(
        Word,
        buffer[0..byte_count],
        word,
        .little,
    );

    return byte_count;
}

pub fn encode(
    instruction: isa.Instruction,
    buffer: *[max_instruction_size]u8,
) []const u8 {
    const size = switch (instruction) {
        inline else => |inst| encodePacked(inst, buffer),
    };

    return buffer[0..size];
}

test "encode load instruction" {
    var buffer: [max_instruction_size]u8 = undefined;

    const result = encode(.{
        .load = .{
            .value = 246,
            .dst = 920,
        },
    }, &buffer);

    try std.testing.expectEqualSlices(
        u8,
        &.{ 0xD3, 0x1E, 0x98, 0x03, 0x00, 0x00 },
        result,
    );
}

test "encode read instruction" {
    var buffer: [max_instruction_size]u8 = undefined;

    const result = encode(.{
        .read = .{
            .dst = 113,
            .src = 450,
        },
    }, &buffer);

    try std.testing.expectEqualSlices(
        u8,
        &.{
            0x25, 0x0E, 0x00, 0x00, 0x40,
            0x38, 0x00, 0x00, 0x00,
        },
        result,
    );
}

test "encode write instruction" {
    var buffer: [max_instruction_size]u8 = undefined;

    const result = encode(.{
        .write = .{
            .src = 702,
            .offset = 161,
            .dst = 368,
        },
    }, &buffer);

    try std.testing.expectEqualSlices(
        u8,
        &.{
            0xD8, 0x57, 0x00, 0x00, 0x20,
            0x14, 0x80, 0x0B, 0x00, 0x00,
            0x00,
        },
        result,
    );
}

test "encode bswap instruction" {
    var buffer: [max_instruction_size]u8 = undefined;

    const result = encode(.{
        .bswap = .{
            .dst = 285,
            .src = 832,
        },
    }, &buffer);

    try std.testing.expectEqualSlices(
        u8,
        &.{
            0xB2, 0x23, 0x00, 0x00, 0x00,
            0x68, 0x00, 0x00, 0x00,
        },
        result,
    );
}
