pub const Opcode = enum(u5) {
    load = 19,
    read = 5,
    write = 24,
    bswap = 18,
};
pub const Value = u32;

pub const Address = u32;
pub const Immediate = u11;
pub const Offset = u14;

pub const Load = packed struct(u48) {
    opcode: Opcode = .load,
    value: Immediate,
    dst: Address,
};

pub const Read = packed struct(u72) {
    opcode: Opcode = .read,
    dst: Address,
    src: Address,
    padding: u3 = 0,
};

pub const Write = packed struct(u88) {
    opcode: Opcode = .write,
    src: Address,
    offset: Offset,
    dst: Address,
    padding: u5 = 0,
};

pub const Bswap = packed struct(u72) {
    opcode: Opcode = .bswap,
    dst: Address,
    src: Address,
    padding: u3 = 0,
};

pub const Instruction = union(Opcode) {
    load: Load,
    read: Read,
    write: Write,
    bswap: Bswap,
};

test "instruction bit sizes" {
    const std = @import("std");

    try std.testing.expectEqual(
        @as(usize, 48),
        @bitSizeOf(Load),
    );

    try std.testing.expectEqual(
        @as(usize, 72),
        @bitSizeOf(Read),
    );

    try std.testing.expectEqual(
        @as(usize, 88),
        @bitSizeOf(Write),
    );

    try std.testing.expectEqual(
        @as(usize, 72),
        @bitSizeOf(Bswap),
    );
}
