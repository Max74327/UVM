const std = @import("std");
const isa = @import("isa");
const decoder = @import("decoder");

pub const ExecuteError = error{
    AddressOverflow,
    UnsupportedInstruction,
} || std.mem.Allocator.Error;

pub const RunError = ExecuteError || decoder.DecodeError;

pub const VM = struct {
    const Self = @This();

    memory: std.AutoHashMap(isa.Address, isa.Value),
    program: []const u8,
    pc: usize = 0,
    executed: usize = 0,

    pub fn init(
        allocator: std.mem.Allocator,
        program: []const u8,
    ) Self {
        return .{
            .memory = std.AutoHashMap(
                isa.Address,
                isa.Value,
            ).init(allocator),
            .program = program,
        };
    }

    pub fn deinit(self: *Self) void {
        self.memory.deinit();
    }

    pub fn read(
        self: *const Self,
        address: isa.Address,
    ) isa.Value {
        return self.memory.get(address) orelse 0;
    }

    pub fn write(
        self: *Self,
        address: isa.Address,
        value: isa.Value,
    ) std.mem.Allocator.Error!void {
        if (value == 0) {
            _ = self.memory.remove(address);
            return;
        }

        try self.memory.put(address, value);
    }

    pub fn execute(
        self: *Self,
        instruction: isa.Instruction,
    ) ExecuteError!void {
        switch (instruction) {
            .load => |inst| {
                try self.write(inst.dst, inst.value);
            },

            .read => |inst| {
                const address = self.read(inst.src);
                const value = self.read(address);

                try self.write(inst.dst, value);
            },

            .write => |inst| {
                const base = self.read(inst.dst);

                const address = std.math.add(
                    isa.Address,
                    base,
                    inst.offset,
                ) catch return error.AddressOverflow;

                const value = self.read(inst.src);

                try self.write(address, value);
            },

            .bswap => return error.UnsupportedInstruction,
        }
    }

    pub fn step(self: *Self) RunError!bool {
        if (self.pc == self.program.len)
            return false;

        const decoded = try decoder.decode(
            self.program[self.pc..],
        );

        try self.execute(decoded.instruction);

        self.pc += decoded.size;
        self.executed += 1;

        return true;
    }

    pub fn run(self: *Self) RunError!void {
        while (try self.step()) {}
    }
};
test "uninitialized memory contains zero" {
    var machine = VM.init(std.testing.allocator, &.{});
    defer machine.deinit();

    try std.testing.expectEqual(
        @as(isa.Value, 0),
        machine.read(100),
    );
}

test "full address space is accessible" {
    var machine = VM.init(std.testing.allocator, &.{});
    defer machine.deinit();

    const address = std.math.maxInt(isa.Address);

    try machine.write(address, 42);

    try std.testing.expectEqual(
        @as(isa.Value, 42),
        machine.read(address),
    );
}

test "zero values are not stored" {
    var machine = VM.init(std.testing.allocator, &.{});
    defer machine.deinit();

    try machine.write(100, 42);
    try machine.write(100, 0);

    try std.testing.expectEqual(
        @as(usize, 0),
        @as(usize, machine.memory.count()),
    );
}

test "execute load" {
    var machine = VM.init(std.testing.allocator, &.{});
    defer machine.deinit();

    try machine.execute(.{
        .load = .{
            .value = 246,
            .dst = 920,
        },
    });

    try std.testing.expectEqual(
        @as(isa.Value, 246),
        machine.read(920),
    );
}

test "execute indirect read" {
    var machine = VM.init(std.testing.allocator, &.{});
    defer machine.deinit();

    try machine.write(10, 100);
    try machine.write(100, 42);

    try machine.execute(.{
        .read = .{
            .dst = 30,
            .src = 10,
        },
    });

    try std.testing.expectEqual(
        @as(isa.Value, 42),
        machine.read(30),
    );
}

test "execute indirect write with offset" {
    var machine = VM.init(std.testing.allocator, &.{});
    defer machine.deinit();

    try machine.write(10, 100);
    try machine.write(30, 42);

    try machine.execute(.{
        .write = .{
            .src = 30,
            .offset = 2,
            .dst = 10,
        },
    });

    try std.testing.expectEqual(
        @as(isa.Value, 42),
        machine.read(102),
    );
}

test "reject address overflow" {
    var machine = VM.init(std.testing.allocator, &.{});
    defer machine.deinit();

    try machine.write(10, std.math.maxInt(isa.Address));

    try std.testing.expectError(
        error.AddressOverflow,
        machine.execute(.{
            .write = .{
                .src = 30,
                .offset = 1,
                .dst = 10,
            },
        }),
    );
}

test "execute binary program" {
    const program = [_]u8{
        0xD3, 0x1E, 0x98, 0x03, 0x00, 0x00,
        0xD3, 0x1E, 0x99, 0x03, 0x00, 0x00,
    };

    var machine = VM.init(std.testing.allocator, &program);
    defer machine.deinit();

    try machine.run();

    try std.testing.expectEqual(
        @as(usize, 2),
        machine.executed,
    );

    try std.testing.expectEqual(
        @as(usize, program.len),
        machine.pc,
    );

    try std.testing.expectEqual(
        @as(isa.Value, 246),
        machine.read(920),
    );

    try std.testing.expectEqual(
        @as(isa.Value, 246),
        machine.read(921),
    );
}

test "bswap is not implemented in stage 3" {
    var machine = VM.init(std.testing.allocator, &.{});
    defer machine.deinit();

    try std.testing.expectError(
        error.UnsupportedInstruction,
        machine.execute(.{
            .bswap = .{
                .dst = 10,
                .src = 20,
            },
        }),
    );
}
