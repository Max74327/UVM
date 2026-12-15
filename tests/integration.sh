#!/bin/sh

set -eu

cd "$(dirname "$0")/.."

ASSEMBLER="${ASSEMBLER:-./zig-out/bin/assembler}"
INTERPRETER="${INTERPRETER:-./zig-out/bin/interpreter}"

TEMP_DIR="$(mktemp -d)"

trap 'rm -rf "$TEMP_DIR"' EXIT
trap 'exit 1' HUP INT TERM

PASSED=0
FAILED=0

run_test() {
    name="$1"
    range="$2"

    source="tests/programs/$name.asm"
    expected="tests/expected/$name.json"

    binary="$TEMP_DIR/$name.bin"
    dump="$TEMP_DIR/$name.dump.json"
    log="$TEMP_DIR/$name.log"

    printf '%-20s' "$name"

    if ! "$ASSEMBLER" "$source" "$binary" >"$log" 2>&1; then
        printf 'FAIL (assembler)\n'
        cat "$log"
        FAILED=$((FAILED + 1))
        return
    fi

    if ! "$INTERPRETER" "$binary" "$dump" "$range" >"$log" 2>&1; then
        printf 'FAIL (interpreter)\n'
        cat "$log"
        FAILED=$((FAILED + 1))
        return
    fi

    if cmp -s "$expected" "$dump"; then
        printf 'PASS\n'
        PASSED=$((PASSED + 1))
    else
        printf 'FAIL (memory mismatch)\n'
        diff -u "$expected" "$dump" || true
        FAILED=$((FAILED + 1))
    fi
}

run_test copy      200:204
run_test bswap     200:201
run_test vector_01 100:109
run_test vector_02 100:109
run_test vector_03 100:109

printf '\nPassed: %d\nFailed: %d\n' "$PASSED" "$FAILED"

if [ "$FAILED" -ne 0 ]; then
    exit 1
fi
