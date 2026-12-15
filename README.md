# UVM

Assembler and interpreter for an educational virtual machine (UVM), implemented in Zig.

RTU MIREA — Configuration Management, practical assignment No. 3, variant 20.

## Overview

The project implements a complete toolchain for an educational virtual machine:

- **Assembler** — translates assembly source code into binary machine code.
- **Interpreter** — decodes and executes machine instructions.
- **Instruction set architecture** — defines instruction formats, operand types and opcodes shared by both components.
- **Testing infrastructure** — provides unit tests, integration tests and example assembly programs.

The project is implemented without external Zig dependencies.

## Features

- Custom assembly language.
- Typed intermediate representation.
- Variable-length machine instructions.
- Arbitrary-width integer operands.
- Little-endian binary encoding and decoding.
- Separate instruction and data memory.
- Sparse 32-bit data memory.
- Direct and indirect memory addressing.
- Addressing with an offset.
- Byte-order reversal.
- Configurable JSON memory dumps.
- Command-line interfaces.
- Input validation and error reporting.
- Unit and integration testing.

## Requirements

### Build requirements

- Zig 0.17.1
- GNU Make (optional)

### Integration testing requirements

- POSIX-compatible shell
- Standard Linux utilities: `mktemp`, `cmp`, `diff`, `rm`, `cat`, `dirname`

### Development tools

- Git

## Building

Build both executables:

```sh
make
```

Alternatively, use the Zig build system directly:

```sh
zig build
```

The resulting executables are placed in:

```text
zig-out/bin/assembler
zig-out/bin/interpreter
```

### Optimization

The project supports the standard Zig optimization modes.

```sh
zig build -Doptimize=debug
zig build -Doptimize=safe
zig build -Doptimize=fast
zig build -Doptimize=small
```

Build options can also be passed through the Makefile:

```sh
make ZIG_FLAGS="-Doptimize=fast"
```

A custom Zig executable can be selected using:

```sh
make ZIG=/usr/local/bin/zig
```

## Quick start

Build the project:

```sh
make
```

Assemble an example program:

```sh
./zig-out/bin/assembler \
    tests/programs/vector_01.asm \
    vector.bin
```

Execute the resulting binary:

```sh
./zig-out/bin/interpreter \
    vector.bin \
    vector.dump.json \
    100:109
```

Display the resulting memory dump:

```sh
cat vector.dump.json
```

Run all automated tests:

```sh
make test
```

## Project structure

```text
.
├── .gitignore
├── Makefile
├── README.md
├── build.zig
├── build.zig.zon
├── src/
│   ├── isa.zig
│   ├── assembler/
│   │   ├── main.zig
│   │   ├── parser.zig
│   │   └── encoder.zig
│   └── interpreter/
│       ├── main.zig
│       ├── decoder.zig
│       └── vm.zig
└── tests/
    ├── integration.sh
    ├── expected/
    │   ├── bswap.json
    │   ├── copy.json
    │   ├── vector_01.json
    │   ├── vector_02.json
    │   └── vector_03.json
    └── programs/
        ├── specification.asm
        ├── bswap.asm
        ├── copy.asm
        ├── vector_01.asm
        ├── vector_02.asm
        └── vector_03.asm
```

### Source modules

| Module | Description |
|---|---|
| `isa.zig` | Shared instruction set architecture and data types |
| `assembler/main.zig` | Assembler CLI and file operations |
| `assembler/parser.zig` | Assembly parsing and operand validation |
| `assembler/encoder.zig` | Machine instruction encoding |
| `interpreter/main.zig` | Interpreter CLI and JSON memory dump generation |
| `interpreter/decoder.zig` | Machine instruction decoding and validation |
| `interpreter/vm.zig` | Virtual machine state and instruction execution |

### Test files

| File | Description |
|---|---|
| `specification.asm` | Instruction encoding examples from the UVM specification |
| `copy.asm` | Array copying using memory instructions |
| `bswap.asm` | Byte-order reversal and operation reversibility |
| `vector_01.asm` | Vector processing with sequential values |
| `vector_02.asm` | Vector processing with boundary values |
| `vector_03.asm` | Vector processing with hexadecimal values |
| `integration.sh` | Automated end-to-end testing |
| `expected/*.json` | Reference memory dumps |

## Architecture

The assembler and interpreter share a common instruction set architecture.

```text
                  Assembly source
                         |
                         v
                  +-------------+
                  |    Parser   |
                  +-------------+
                         |
                         v
              Intermediate representation
                         |
                         v
                  +-------------+
                  |   Encoder   |
                  +-------------+
                         |
                         v
                    Binary file
                         |
                         v
                  +-------------+
                  |   Decoder   |
                  +-------------+
                         |
                         v
              Intermediate representation
                         |
                         v
                  +-------------+
                  |     VM      | <--> Data memory
                  +-------------+
                         |
                         v
                  JSON memory dump
```

### Intermediate representation

Instructions are represented using a tagged union containing packed structures.

Each instruction structure describes its binary layout using arbitrary-width integer types.

The intermediate representation is shared by:

- The assembly parser.
- The binary encoder.
- The binary decoder.
- The virtual machine.

This approach avoids duplicating instruction definitions between the assembler and interpreter.

### Binary representation

Machine instructions have variable lengths determined by their opcodes.

Encoding is performed by converting packed instruction structures into unsigned integers of the corresponding bit width and serializing them in little-endian byte order.

Decoding performs the reverse operation.

The binary program consists of consecutive machine instructions without additional headers or separators.

## Assembler

The assembler translates textual assembly instructions into binary machine code.

Assembly is performed in two stages:

1. Parse the source program into the intermediate representation.
2. Encode instructions and write the resulting binary file.

The entire source program is parsed before the output file is written.

### Usage

```sh
./zig-out/bin/assembler <input> <output> [--test]
```

| Argument | Description |
|---|---|
| `input` | Path to the assembly source file |
| `output` | Path to the binary output file |
| `--test` | Print encoded instructions in hexadecimal notation |

Display usage information:

```sh
./zig-out/bin/assembler --help
```

The assembler can also be executed through the Zig build system:

```sh
zig build run -- input.asm output.bin --test
```

### Output

After successful execution, the assembler prints the number of assembled instructions.

```text
Assembled instructions: 30
```

In test mode, the encoded byte sequence of each instruction is printed before the instruction count.

Diagnostics are written to standard error.

## Assembly language

The assembly language uses a case-sensitive, line-oriented syntax.

Each instruction consists of a mnemonic followed by comma-separated operands.

```asm
mnemonic operand1, operand2, ...
```

### Syntax rules

- Each instruction occupies a separate line.
- Mnemonics are lowercase.
- Operands are separated by commas.
- Leading and trailing whitespace is ignored.
- Empty lines are ignored.
- Comments begin with `;` and continue to the end of the line.
- Integer operands are unsigned.
- Operand values must fit their respective bit widths.

### Comments

```asm
; This is a comment

load 42, 100 ; Initialize a memory cell
```

### Integer literals

Decimal, hexadecimal and binary integer literals are supported.

```asm
load 246, 920
load 0xF6, 0x398
load 0b11110110, 920
```

All three instructions are equivalent.

### Operand and value types

| Type | Zig type | Minimum | Maximum |
|---|---|---:|---:|
| Opcode | `u5` | 0 | 31 |
| Immediate | `u11` | 0 | 2047 |
| Offset | `u14` | 0 | 16383 |
| Address | `u32` | 0 | 4294967295 |
| Memory value | `u32` | 0 | 4294967295 |

The immediate operand width limits the values that can be loaded directly using the `load` instruction.

Memory cells can contain values larger than the maximum immediate operand.

## Instruction set architecture

The virtual machine implements the four instructions defined in the variant 20 specification.

All instructions contain a 5-bit opcode.

Unused high-order bits are set to zero by the assembler and validated by the interpreter.

| Instruction | Opcode | Size | Operation |
|---|---:|---:|---|
| `load` | 19 | 6 bytes | Load a constant |
| `read` | 5 | 9 bytes | Indirect memory read |
| `write` | 24 | 11 bytes | Indirect memory write with offset |
| `bswap` | 18 | 9 bytes | Reverse byte order |

In the following descriptions, `mem[address]` denotes a value stored in data memory.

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

Result:

```text
mem[920] = 246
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

If `mem[450] = 100` and `mem[100] = 42`, the instruction stores `42` in `mem[113]`.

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

If `mem[368] = 1000` and `mem[702] = 42`, the instruction stores `42` in `mem[1161]`.

Address arithmetic is checked for overflow.

### Byte swap

Syntax:

```asm
bswap dst, src
```

Operation:

```text
mem[mem[dst]] = bswap(mem[src])
```

The instruction reverses the order of the four bytes of a 32-bit unsigned integer.

The order of bits within each byte remains unchanged.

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

If `mem[285] = 100` and `mem[832] = 0x12345678`, the instruction stores `0x78563412` in `mem[100]`.

Byte-order reversal is implemented using the Zig `@byteSwap` builtin.

Applying the operation twice restores the original value.

```text
bswap(bswap(x)) = x
```

The instruction supports both separate destination cells and in-place transformations.

## Interpreter

The interpreter executes binary programs generated by the assembler.

### Usage

```sh
./zig-out/bin/interpreter <input> <dump> <start:end>
```

| Argument | Description |
|---|---|
| `input` | Path to the binary program |
| `dump` | Path to the output JSON memory dump |
| `start:end` | Inclusive memory address range |

Example:

```sh
./zig-out/bin/interpreter program.bin memory.dump.json 100:109
```

Display usage information:

```sh
./zig-out/bin/interpreter --help
```

The interpreter can also be executed through the Zig build system:

```sh
zig build interpret -- program.bin memory.dump.json 100:109
```

After successful execution, the interpreter prints the number of executed instructions.

```text
Executed instructions: 30
```

### Virtual machine state

The virtual machine maintains the following state:

| Field | Description |
|---|---|
| `program` | Read-only instruction memory |
| `memory` | Mutable data memory |
| `pc` | Current instruction byte offset |
| `executed` | Number of successfully executed instructions |

Instruction memory and data memory are logically separated.

### Execution cycle

The interpreter executes instructions sequentially.

```text
Initialize virtual machine

while program counter != program size:
    Read opcode
    Determine instruction size
    Decode instruction
    Execute instruction
    Advance program counter
    Increment executed instruction count

Generate memory dump
```

The execution logic is divided into three methods:

- `execute()` — executes an instruction represented in the intermediate representation.
- `step()` — decodes and executes one machine instruction.
- `run()` — repeatedly calls `step()` until the program terminates.

Execution terminates when the program counter reaches the end of instruction memory.

The instruction set does not contain explicit jump or halt instructions.

### Data memory

Data memory is implemented as a sparse address space using `std.AutoHashMap`.

Both memory addresses and memory values are represented by 32-bit unsigned integers.

The logical memory capacity is 2^32 cells, equivalent to 16 GiB of densely allocated 32-bit values.

However, the interpreter does not allocate the entire address space.

Memory semantics:

- All memory cells initially contain zero.
- Reading an absent cell returns zero.
- Writing a nonzero value creates or updates a cell.
- Writing zero removes the corresponding entry.
- Addresses identify individual memory cells rather than byte offsets.
- Address arithmetic is checked for overflow.

Sparse memory allows programs to access the complete 32-bit address space without allocating a large contiguous memory region.

Memory reads and writes have average constant-time complexity.

### Memory dump

After successful program execution, the interpreter writes the requested memory range to a JSON file.

The dump contains a JSON object whose keys represent memory addresses and whose values represent memory contents.

Example:

```json
{
  "100": 42,
  "101": 15,
  "102": 0
}
```

Addresses are written in ascending order.

Both addresses and values are represented in decimal notation.

The specified address range is inclusive. Uninitialized cells are included in the dump with zero values.

The dump is generated using buffered streaming output, without constructing the entire JSON document in memory.

## Error handling

Both executables validate their input and report errors to standard error.

### Assembler errors

The assembler detects:

- Invalid command-line arguments.
- Unknown instruction mnemonics.
- Invalid operand counts.
- Invalid integer literals.
- Operand overflow.
- Input and output file errors.

Parsing diagnostics include the source file path and line number.

Example:

```asm
load 2048, 100
```

Expected diagnostic:

```text
invalid.asm:1: Overflow
```

The instruction is rejected because `2048` exceeds the range of an 11-bit unsigned integer.

### Interpreter errors

The interpreter detects:

- Invalid command-line arguments.
- Invalid memory dump ranges.
- Unknown opcodes.
- Truncated machine instructions.
- Nonzero instruction padding.
- Address arithmetic overflow.
- Memory allocation errors.
- Input and output file errors.

Instruction execution diagnostics include the binary file path and byte offset.

Example:

```text
program.bin: byte offset 12: UnknownOpcode
```

The interpreter terminates when an instruction cannot be decoded or executed.

### Exit status

Both executables return zero on successful execution and a nonzero exit status on failure.

## Testing

The project provides two levels of automated testing:

- Unit testing of individual Zig modules.
- Integration testing of the complete assembler and interpreter toolchain.

Run all tests:

```sh
make test
```

### Unit tests

Run Zig unit tests:

```sh
make unit-test
```

Alternatively:

```sh
zig build test
```

Unit tests cover:

#### Instruction set architecture

- Instruction bit widths.
- Packed instruction layouts.

#### Assembly parser

- Parsing of all supported instructions.
- Whitespace and comment handling.
- Integer literal representations.
- Invalid mnemonics.
- Invalid operand counts.
- Invalid integer literals.
- Operand overflow.
- Maximum operand values.

#### Binary encoder

- Encoding of all four instructions.
- Comparison with reference byte sequences from the UVM specification.

#### Binary decoder

- Decoding of all four instructions.
- Instruction length detection.
- Unknown opcode rejection.
- Truncated instruction rejection.
- Empty input rejection.
- Invalid padding rejection.

#### Virtual machine

- Zero-initialized memory.
- Access to the complete address space.
- Sparse memory behavior.
- Constant loading.
- Indirect memory reads.
- Indirect memory writes with offsets.
- Address overflow detection.
- Binary program execution.
- Byte-order reversal.
- In-place byte-order reversal.
- Boundary values.
- Byte-order reversal reversibility.

### Integration tests

Run the integration test suite:

```sh
make integration-test
```

The integration test script performs the following operations for each test program:

1. Assemble the source program.
2. Execute the resulting binary.
3. Generate a JSON memory dump.
4. Compare the dump with the reference file.
5. Report the test result.

Temporary files are created in an isolated directory and removed automatically when the script terminates.

The test suite includes five programs.

| Test | Purpose | Dump range |
|---|---|---|
| `copy` | Array copying | `200:204` |
| `bswap` | Byte-order reversal | `200:201` |
| `vector_01` | Sequential vector values | `100:109` |
| `vector_02` | Boundary vector values | `100:109` |
| `vector_03` | Hexadecimal vector values | `100:109` |

Expected output:

```text
copy                PASS
bswap               PASS
vector_01           PASS
vector_02           PASS
vector_03           PASS

Passed: 5
Failed: 0
```

The integration test script returns a nonzero exit status if any test fails.

Memory dumps are compared byte-for-byte with reference JSON files. Therefore, both memory contents and deterministic output formatting are verified.

Custom executable paths can be provided using environment variables:

```sh
ASSEMBLER=./zig-out/bin/assembler \
INTERPRETER=./zig-out/bin/interpreter \
sh tests/integration.sh
```

## Specification test program

The file `tests/programs/specification.asm` contains the instruction examples provided in the variant 20 specification.

```asm
; Variant 20 specification tests

load 246, 920
read 113, 450
write 702, 161, 368
bswap 285, 832
```

Run the assembler in test mode:

```sh
./zig-out/bin/assembler \
    tests/programs/specification.asm \
    specification.bin \
    --test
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
hexdump -C specification.bin
```

The generated binary can also be compared directly with the reference byte sequence:

```sh
printf '%s' \
    'd31e98030000250e00004038000000' \
    'd85700002014800b000000' \
    'b22300000068000000' |
    xxd -r -p |
    cmp - specification.bin
```

An exit status of zero indicates that the generated binary matches the reference sequence.

## Memory operations example

The file `tests/programs/copy.asm` demonstrates copying an array from one memory region to another.

The source array occupies addresses `100–104`.

The destination array occupies addresses `200–204`.

The program uses indirect reads, indirect writes with offsets and a temporary memory cell.

```text
Source:       [11, 22, 33, 44, 55]
Destination:  [11, 22, 33, 44, 55]
```

Assemble and execute the program:

```sh
./zig-out/bin/assembler tests/programs/copy.asm copy.bin

./zig-out/bin/interpreter copy.bin copy.dump.json 200:204
```

Expected memory dump:

```json
{
  "200": 11,
  "201": 22,
  "202": 33,
  "203": 44,
  "204": 55
}
```

The program contains 21 instructions.

## Arithmetic logic unit example

The file `tests/programs/bswap.asm` demonstrates byte-order reversal and its reversibility.

```asm
load 0x102, 100

load 200, 10
load 201, 11

bswap 10, 100
bswap 11, 200
```

The first operation reverses the byte order of the original value.

The second operation restores the original value.

```text
0x00000102
     |
   bswap
     |
0x02010000
     |
   bswap
     |
0x00000102
```

Assemble and execute the program:

```sh
./zig-out/bin/assembler tests/programs/bswap.asm bswap.bin

./zig-out/bin/interpreter bswap.bin bswap.dump.json 200:201
```

Expected memory dump:

```json
{
  "200": 33619968,
  "201": 258
}
```

The program contains five instructions.

## Individual assignment

The individual assignment for variant 20 requires applying the `bswap` operation to every element of a vector containing ten elements.

The results must be stored in the original vector.

### Algorithm

The algorithm can be expressed using the following pseudocode:

```text
for i = 0 .. 9:
    vector[i] = bswap(vector[i])
```

Since the instruction set does not provide conditional jumps or general-purpose arithmetic instructions, the loop is statically unrolled.

### Memory layout

| Address range | Purpose |
|---|---|
| `10–19` | Pointers to vector elements |
| `100–109` | Vector elements |

Each pointer contains the address of the corresponding vector element.

For example:

```asm
load 42, 100
load 100, 10

bswap 10, 100
```

The result is written directly to address `100`, replacing the original value.

Each example program contains:

- 10 instructions for initializing vector elements.
- 10 instructions for initializing pointers.
- 10 instructions for applying `bswap`.

Total instruction count: 30.

Total binary size: 210 bytes.

### Example 1 — Sequential values

Source file:

```text
tests/programs/vector_01.asm
```

Input vector:

```text
[1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
```

Expected results:

| Address | Input | Output (hexadecimal) | Output (decimal) |
|---:|---:|---|---:|
| 100 | 1 | `0x01000000` | 16777216 |
| 101 | 2 | `0x02000000` | 33554432 |
| 102 | 3 | `0x03000000` | 50331648 |
| 103 | 4 | `0x04000000` | 67108864 |
| 104 | 5 | `0x05000000` | 83886080 |
| 105 | 6 | `0x06000000` | 100663296 |
| 106 | 7 | `0x07000000` | 117440512 |
| 107 | 8 | `0x08000000` | 134217728 |
| 108 | 9 | `0x09000000` | 150994944 |
| 109 | 10 | `0x0A000000` | 167772160 |

Reference dump:

```text
tests/expected/vector_01.json
```

### Example 2 — Boundary values

Source file:

```text
tests/programs/vector_02.asm
```

Input vector:

```text
[0, 1, 255, 256, 257, 258, 511, 512, 1024, 2047]
```

This example verifies zero values, byte boundaries and the maximum immediate operand.

Expected results:

| Address | Input | Output (hexadecimal) | Output (decimal) |
|---:|---:|---|---:|
| 100 | 0 | `0x00000000` | 0 |
| 101 | 1 | `0x01000000` | 16777216 |
| 102 | 255 | `0xFF000000` | 4278190080 |
| 103 | 256 | `0x00010000` | 65536 |
| 104 | 257 | `0x01010000` | 16842752 |
| 105 | 258 | `0x02010000` | 33619968 |
| 106 | 511 | `0xFF010000` | 4278255616 |
| 107 | 512 | `0x00020000` | 131072 |
| 108 | 1024 | `0x00040000` | 262144 |
| 109 | 2047 | `0xFF070000` | 4278648832 |

Reference dump:

```text
tests/expected/vector_02.json
```

### Example 3 — Hexadecimal values

Source file:

```text
tests/programs/vector_03.asm
```

Input vector:

```text
[0x123, 0x456, 0x789, 0x101, 0x202,
 0x303, 0x404, 0x505, 0x606, 0x707]
```

This example verifies different byte combinations and hexadecimal operand parsing.

Expected results:

| Address | Input | Output (hexadecimal) | Output (decimal) |
|---:|---|---|---:|
| 100 | `0x123` | `0x23010000` | 587268096 |
| 101 | `0x456` | `0x56040000` | 1443102720 |
| 102 | `0x789` | `0x89070000` | 2298937344 |
| 103 | `0x101` | `0x01010000` | 16842752 |
| 104 | `0x202` | `0x02020000` | 33685504 |
| 105 | `0x303` | `0x03030000` | 50528256 |
| 106 | `0x404` | `0x04040000` | 67371008 |
| 107 | `0x505` | `0x05050000` | 84213760 |
| 108 | `0x606` | `0x06060000` | 101056512 |
| 109 | `0x707` | `0x07070000` | 117899264 |

Reference dump:

```text
tests/expected/vector_03.json
```

### Running all examples

```sh
for n in 01 02 03; do
    ./zig-out/bin/assembler \
        "tests/programs/vector_${n}.asm" \
        "vector_${n}.bin" || break

    ./zig-out/bin/interpreter \
        "vector_${n}.bin" \
        "vector_${n}.dump.json" \
        100:109 || break

    cat "vector_${n}.dump.json"
done
```

The expected instruction count for each program is:

```text
Assembled instructions: 30
Executed instructions: 30
```

The resulting memory dumps can be compared with the reference files:

```sh
for n in 01 02 03; do
    diff -u \
        "tests/expected/vector_${n}.json" \
        "vector_${n}.dump.json" || break
done
```

Alternatively, use the automated integration test suite:

```sh
make integration-test
```

## Implementation limitations

The following limitations are determined by the instruction set or implementation choices:

- The instruction set contains only four instructions.
- Programs are executed sequentially.
- Conditional and unconditional jumps are not supported.
- Labels, macros and symbolic addresses are not supported.
- Immediate operands are limited to 11 bits.
- Memory values and addresses are limited to 32 bits.
- The assembler limits input source files to 16 MiB.
- The interpreter limits binary program files to 64 MiB.
- Memory dumps contain every cell in the requested range, including zero-valued cells.
- Large memory dump ranges may require significant execution time and disk space.

These limitations do not prevent the implementation of the individual assignment.

## Development tools

The Makefile provides the following targets:

| Target | Description |
|---|---|
| `make` | Build the project |
| `make build` | Build both executables |
| `make test` | Run unit and integration tests |
| `make unit-test` | Run Zig unit tests |
| `make integration-test` | Build the project and run integration tests |
| `make fmt` | Format Zig source files |
| `make fmt-check` | Check source formatting |
| `make clean` | Remove build artifacts and local cache |
| `make help` | Display available targets |

### Formatting

Format source files:

```sh
make fmt
```

Check formatting without modifying source files:

```sh
make fmt-check
```

### Clean build

Remove generated build artifacts:

```sh
make clean
```

Rebuild and test the project:

```sh
make clean
make fmt-check
make test
```

## Development stages

The project is divided into five development stages according to the assignment requirements.

- [x] Stage 1 — Assembly parsing and intermediate representation.
- [x] Stage 2 — Machine code generation.
- [x] Stage 3 — Interpreter and memory operations.
- [x] Stage 4 — Arithmetic logic unit.
- [x] Stage 5 — Individual assignment and final validation.

### Stage 1

- Define the instruction set architecture.
- Implement the assembly language parser.
- Implement the assembler command-line interface.
- Create the intermediate representation.
- Validate parsed instruction fields.

### Stage 2

- Implement binary instruction encoding.
- Generate binary program files.
- Implement hexadecimal test output.
- Verify instruction encoding against the specification.

### Stage 3

- Implement binary instruction decoding.
- Implement the virtual machine state.
- Implement separate instruction and data memory.
- Implement the interpretation cycle.
- Implement constant loading and memory operations.
- Implement JSON memory dumps.
- Create an array copying test program.

### Stage 4

- Implement byte-order reversal.
- Verify arithmetic logic unit behavior.
- Test boundary values and in-place execution.
- Create a byte-order reversal test program.

### Stage 5

- Implement the individual assignment.
- Create three vector processing examples.
- Prepare reference memory dumps.
- Implement automated integration testing.
- Finalize project documentation.

## Git workflow

Each development stage is implemented in a dedicated Git branch.

| Branch | Purpose |
|---|---|
| `main` | Integrated project |
| `stage/01` | Assembly parsing and intermediate representation |
| `stage/02` | Machine code generation |
| `stage/03` | Interpreter and memory operations |
| `stage/04` | Arithmetic logic unit |
| `stage/05` | Individual assignment and final validation |

Each stage branch is created from the preceding completed stage.

```text
main
  |
  +-- stage/01
        |
        +-- stage/02
              |
              +-- stage/03
                    |
                    +-- stage/04
                          |
                          +-- stage/05
```

Stage branches are retained for project demonstration.

The completed stages are integrated into `main` sequentially using explicit merge commits.

```sh
git switch main

git merge --no-ff stage/01
git merge --no-ff stage/02
git merge --no-ff stage/03
git merge --no-ff stage/04
git merge --no-ff stage/05
```

### Commit conventions

Commit messages follow the Conventional Commits specification.

```text
type(scope): description
```

Development stage commits:

```text
chore: initialize Zig project
feat(assembler): implement assembly parsing and IR
feat(assembler): implement machine code generation
feat(interpreter): implement VM and memory operations
feat(interpreter): implement bswap operation
test(uvm): add vector programs and integration tests
```

### Repository contents

The repository contains source code, build configuration, documentation, assembly programs and reference test data.

Generated binaries, memory dumps, build caches, logs and editor-specific files are excluded from version control.

## Project status

All five development stages are implemented.

The assembler supports all four instructions defined in the variant 20 specification.

The interpreter supports binary instruction decoding, memory operations, byte-order reversal and JSON memory dumps.

The individual assignment is implemented using three assembly programs that perform in-place byte-order reversal of ten-element vectors.

Unit tests and integration tests are provided to verify the correctness of the implementation.
