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
