# UVM

An assembler and interpreter for an educational virtual machine, implemented in Zig.

The project is developed as part of the Configuration Management course at RTU MIREA, according to variant 20.

## Architecture

The virtual machine uses separate instruction and data memory.

Its instruction set consists of four instructions with variable-length binary encoding.

| Instruction | Opcode | Size |
|---|---:|---:|
| Load constant | 19 | 6 bytes |
| Read memory | 5 | 9 bytes |
| Write memory | 24 | 11 bytes |
| Byte swap | 18 | 9 bytes |

Instructions use 5-bit opcodes and 32-bit memory addresses.

The assembler uses a traditional mnemonic-based assembly language. The interpreter exports memory dumps in JSON format.

## Requirements

- Zig 0.17.1
- GNU Make (optional)
- Git

## Building

Using Make:

```sh
make
```

Using Zig directly:

```sh
zig build
```

## Testing

```sh
make test
```

Alternatively:

```sh
zig build test
```

## Code formatting

Format source files:

```sh
make fmt
```

Check formatting without modifying files:

```sh
make fmt-check
```

## Cleaning

Remove local build artifacts:

```sh
make clean
```

## Development stages

- [ ] Stage 1: Assembly parsing and intermediate representation.
- [ ] Stage 2: Machine code generation.
- [ ] Stage 3: Interpreter and memory operations.
- [ ] Stage 4: Arithmetic logic unit.
- [ ] Stage 5: Example programs and final validation.

Each stage is developed in a separate Git branch and merged into `main` upon completion.

Commit messages follow the Conventional Commits specification.

## Project status

The project is currently under development. Assembly language syntax, command-line interfaces and usage examples will be documented as the corresponding development stages are completed.
## Assembly language

The assembly language is case-sensitive. Each instruction occupies a separate line and consists of a mnemonic followed by comma-separated operands.

Comments start with `;` and continue to the end of the line. Empty lines are ignored.

Integer operands support decimal, hexadecimal (`0x`) and binary (`0b`) notation.

### Instruction set

| Syntax | Operation |
|---|---|
| `load value, dst` | `mem[dst] = value` |
| `read dst, src` | `mem[dst] = mem[mem[src]]` |
| `write src, offset, dst` | `mem[mem[dst] + offset] = mem[src]` |
| `bswap dst, src` | `mem[mem[dst]] = bswap(mem[src])` |

### Operand ranges

| Operand type | Bit width | Range |
|---|---:|---:|
| Opcode | 5 | 0–31 |
| Immediate | 11 | 0–2047 |
| Offset | 14 | 0–16383 |
| Address | 32 | 0–4294967295 |

Operands outside their respective ranges are rejected by the assembler.

## Assembler usage

```sh
./zig-out/bin/assembler input.asm output.bin [--test]
```

The `--test` option prints the intermediate representation of the source program.

Example:

```sh
zig build run -- tests/programs/specification.asm output.bin --test
```

Expected output:

```text
A=19, B=246, C=920
A=5, B=113, C=450
A=24, B=702, C=161, D=368
A=18, B=285, C=832
```

During stage 1, the output file argument is accepted, but binary code generation is not yet implemented.
