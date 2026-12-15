# UVM

Assembler and interpreter for an educational virtual machine (UVM), implemented in Zig.

RTU MIREA — Configuration Management, practical assignment No. 3, variant 20.

## Overview

The project consists of two main components:

- **Assembler** — translates assembly source code into binary machine code using a typed intermediate representation.
- **Interpreter** — executes machine instructions using a virtual machine with separate instruction and data memory.

The project is implemented without external dependencies.

## Requirements

- Zig 0.17.1
- GNU Make (optional)
- Git

## Building

Build the project:

```sh
make
```

Alternatively, use the Zig build system directly:

```sh
zig build
```

Build artifacts are placed in `zig-out/bin/`.

An optimized build can be created using:

```sh
zig build -Doptimize=fast
```

## Project structure

```text
.
├── build.zig
├── build.zig.zon
├── Makefile
├── README.md
├── src/
│   ├── isa.zig
│   └── assembler/
│       ├── main.zig
│       ├── parser.zig
│       └── encoder.zig
└── tests/
    └── programs/
        └── specification.asm
```

| File | Description |
|---|---|
| `isa.zig` | Shared instruction set architecture and operand types |
| `assembler/main.zig` | Command-line interface and file operations |
| `assembler/parser.zig` | Assembly parsing and operand validation |
| `assembler/encoder.zig` | Binary instruction encoding |
| `specification.asm` | Assembly program containing specification test cases |
| `build.zig` | Build configuration and test targets |
| `Makefile` | Wrapper around the Zig build system |

## Assembler

The assembler translates source code into machine code in two stages:

```text
Assembly source
      |
      v
    Parser
      |
      v
Intermediate representation
      |
      v
    Encoder
      |
      v
 Binary file
```

The intermediate representation is implemented as a tagged union containing packed instruction structures.

Operand widths are enforced by Zig's arbitrary-width integer types. Binary encoding is performed using bit casting and explicit little-endian serialization.

The entire source program is parsed before the output file is written.

### Usage

```sh
./zig-out/bin/assembler <input> <output> [--test]
```

Arguments:

| Argument | Description |
|---|---|
| `input` | Path to the assembly source file |
| `output` | Path to the binary output file |
| `--test` | Print encoded instructions in hexadecimal notation |
| `--help` | Display usage information when used alone |

The assembler prints the number of assembled instructions after successful execution.

Diagnostics are written to standard error.

### Exit codes

| Code | Description |
|---:|---|
| 0 | Successful execution |
| 1 | Invalid arguments, parsing error or file operation error handled by the CLI |

## Assembly language

The assembly language uses a case-sensitive, line-oriented syntax.

Each instruction consists of a mnemonic followed by comma-separated operands:

```asm
mnemonic operand1, operand2, ...
```

Syntax rules:

- Each instruction occupies a separate line.
- Mnemonics are lowercase.
- Operands are separated by commas.
- Leading and trailing whitespace is ignored.
- Empty lines are ignored.
- Comments begin with `;` and continue to the end of the line.
- Integer operands are unsigned.
- Operand values must fit their respective bit widths.

### Integer literals

The following integer representations are supported:

```asm
load 246, 920
load 0xF6, 0x398
load 0b11110110, 920
```

All three instructions are equivalent.

### Operand types

| Type | Zig type | Minimum | Maximum |
|---|---|---:|---:|
| Opcode | `u5` | 0 | 31 |
| Immediate | `u11` | 0 | 2047 |
| Offset | `u14` | 0 | 16383 |
| Address | `u32` | 0 | 4294967295 |

## Instruction set architecture

The virtual machine uses variable-length instructions with a 5-bit opcode.

All instructions are encoded in little-endian byte order. Unused high-order bits are set to zero by the assembler.

Instruction and data memory are logically separated.

In the following descriptions, `mem[address]` denotes a value stored in data memory.

| Instruction | Opcode | Size |
|---|---:|---:|
| `load` | 19 | 6 bytes |
| `read` | 5 | 9 bytes |
| `write` | 24 | 11 bytes |
| `bswap` | 18 | 9 bytes |

### Load constant

Syntax:

```asm
load value, dst
```

Operation:

```text
mem[dst] = value
```

Binary format:

| Field | Bits | Width | Description |
|---|---|---:|---|
| A | 0–4 | 5 | Opcode (19) |
| B | 5–15 | 11 | Immediate value |
| C | 16–47 | 32 | Destination address |

Instruction size: 48 bits (6 bytes).

Example:

```asm
load 246, 920
```

Encoded instruction:

```text
0xD3, 0x1E, 0x98, 0x03, 0x00, 0x00
```

### Read memory

Syntax:

```asm
read dst, src
```

Operation:

```text
mem[dst] = mem[mem[src]]
```

Binary format:

| Field | Bits | Width | Description |
|---|---|---:|---|
| A | 0–4 | 5 | Opcode (5) |
| B | 5–36 | 32 | Destination address |
| C | 37–68 | 32 | Indirect source address |
| Padding | 69–71 | 3 | Unused bits |

Instruction size: 72 bits (9 bytes).

Example:

```asm
read 113, 450
```

Encoded instruction:

```text
0x25, 0x0E, 0x00, 0x00, 0x40, 0x38, 0x00, 0x00, 0x00
```

### Write memory

Syntax:

```asm
write src, offset, dst
```

Operation:

```text
mem[mem[dst] + offset] = mem[src]
```

Binary format:

| Field | Bits | Width | Description |
|---|---|---:|---|
| A | 0–4 | 5 | Opcode (24) |
| B | 5–36 | 32 | Source address |
| C | 37–50 | 14 | Address offset |
| D | 51–82 | 32 | Indirect destination address |
| Padding | 83–87 | 5 | Unused bits |

Instruction size: 88 bits (11 bytes).

Example:

```asm
write 702, 161, 368
```

Encoded instruction:

```text
0xD8, 0x57, 0x00, 0x00, 0x20, 0x14, 0x80, 0x0B, 0x00, 0x00, 0x00
```

### Byte swap

Syntax:

```asm
bswap dst, src
```

Operation:

```text
mem[mem[dst]] = bswap(mem[src])
```

The operation reverses the byte order of the source value and stores the result using indirect addressing.

Binary format:

| Field | Bits | Width | Description |
|---|---|---:|---|
| A | 0–4 | 5 | Opcode (18) |
| B | 5–36 | 32 | Indirect destination address |
| C | 37–68 | 32 | Source address |
| Padding | 69–71 | 3 | Unused bits |

Instruction size: 72 bits (9 bytes).

Example:

```asm
bswap 285, 832
```

Encoded instruction:

```text
0xB2, 0x23, 0x00, 0x00, 0x00, 0x68, 0x00, 0x00, 0x00
```

## Testing

Run all unit tests:

```sh
make test
```

Alternatively:

```sh
zig build test
```

The unit tests cover:

- Instruction bit widths.
- Parsing of all supported instructions.
- Whitespace and comment handling.
- Integer literal representations.
- Invalid mnemonics.
- Invalid operand counts.
- Invalid integer literals.
- Operand overflow.
- Maximum operand values.
- Binary encoding of all specification test cases.

### Specification test program

The file `tests/programs/specification.asm` contains the following program:

```asm
; Variant 20 specification tests

load 246, 920
read 113, 450
write 702, 161, 368
bswap 285, 832
```

Run the assembler in test mode:

```sh
zig build run -- tests/programs/specification.asm output.bin --test
```

Expected output:

```text
0xD3, 0x1E, 0x98, 0x03, 0x00, 0x00
0x25, 0x0E, 0x00, 0x00, 0x40, 0x38, 0x00, 0x00, 0x00
0xD8, 0x57, 0x00, 0x00, 0x20, 0x14, 0x80, 0x0B, 0x00, 0x00, 0x00
0xB2, 0x23, 0x00, 0x00, 0x00, 0x68, 0x00, 0x00, 0x00
Assembled instructions: 4
```

The resulting binary file contains 35 bytes.

Inspect the binary file:

```sh
hexdump -C output.bin
```

Expected output:

```text
00000000  d3 1e 98 03 00 00 25 0e  00 00 40 38 00 00 00 d8
00000010  57 00 00 20 14 80 0b 00  00 00 00 b2 23 00 00 00
00000020  68 00 00
00000023
```

### Binary verification

The generated binary file can be compared directly with the reference byte sequence:

```sh
printf '%s' \
    'd31e98030000250e00004038000000' \
    'd85700002014800b000000' \
    'b22300000068000000' |
    xxd -r -p |
    cmp - output.bin
```

An exit code of zero indicates that the generated binary matches the reference sequence.

### Error handling example

Create an invalid assembly program:

```sh
printf 'load 2048, 0\n' > /tmp/invalid.asm
```

Run the assembler:

```sh
./zig-out/bin/assembler /tmp/invalid.asm output.bin --test
```

Expected diagnostic:

```text
/tmp/invalid.asm:1: Overflow
```

The assembler rejects the instruction because the immediate value exceeds the range of an 11-bit unsigned integer.

## Development tools

The Makefile provides the following targets:

| Target | Description |
|---|---|
| `make` | Build the project |
| `make build` | Build the project |
| `make test` | Run unit tests |
| `make fmt` | Format Zig source files |
| `make fmt-check` | Check source formatting |
| `make clean` | Remove local build artifacts and cache |
| `make help` | Display available targets |

Additional build options can be passed using `ZIG_FLAGS`:

```sh
make ZIG_FLAGS="-Doptimize=fast"
```

A custom Zig executable can be selected using `ZIG`:

```sh
make ZIG=/usr/local/bin/zig
```

## Development stages

- [x] Stage 1 — Assembly parsing and intermediate representation.
- [x] Stage 2 — Machine code generation.
- [ ] Stage 3 — Interpreter and memory operations.
- [ ] Stage 4 — Arithmetic logic unit.
- [ ] Stage 5 — Example programs and final validation.

## Git workflow

Each development stage is implemented in a dedicated Git branch.

| Branch | Purpose |
|---|---|
| `main` | Integrated project |
| `stage/01` | Assembly parsing and intermediate representation |
| `stage/02` | Machine code generation |
| `stage/03` | Interpreter and memory operations |
| `stage/04` | Arithmetic logic unit |
| `stage/05` | Example programs and final validation |

Each stage branch is created from the preceding completed stage.

Stage branches are retained and merged into `main` sequentially using explicit merge commits during project demonstration.

Commit messages follow the Conventional Commits specification:

```text
type(scope): description
```

Examples:

```text
chore: initialize Zig project
feat(assembler): implement assembly parsing and IR
feat(assembler): implement machine code generation
```

## Current status

The assembler supports parsing and binary encoding of all four instructions defined in the variant 20 specification.

The interpreter, data memory model and instruction execution are not yet implemented.
