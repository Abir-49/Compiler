#!/usr/bin/env bash
set -u

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT_DIR" || exit 1

FAILURES=0

run_case() {
    local file="$1"
    local expected="$2"
    local output
    local rc

    output="$(./banglang_compiler "$file" 2>&1)"
    rc=$?

    if [[ "$expected" == "pass" ]]; then
        if [[ $rc -ne 0 ]]; then
            echo "[FAIL] expected pass but failed: $file"
            echo "$output"
            FAILURES=$((FAILURES + 1))
            return
        fi
        if echo "$output" | grep -Eq "^Error:"; then
            echo "[FAIL] expected pass but emitted errors: $file"
            echo "$output"
            FAILURES=$((FAILURES + 1))
            return
        fi
        echo "[PASS] $file"
        return
    fi

    if [[ $rc -eq 0 ]]; then
        echo "[FAIL] expected fail but exited 0: $file"
        echo "$output"
        FAILURES=$((FAILURES + 1))
        return
    fi

    if ! echo "$output" | grep -Eq "Error:|Unknown character|Unterminated"; then
        echo "[FAIL] expected diagnostics but got none: $file"
        echo "$output"
        FAILURES=$((FAILURES + 1))
        return
    fi

    echo "[PASS] $file (expected failure)"
}

echo "[INFO] Rebuilding compiler"
make clean >/dev/null 2>&1
make all >/dev/null

if ! make check-grammar >/tmp/banglang_grammar_check.log 2>&1; then
    echo "[FAIL] Grammar check command failed"
    cat /tmp/banglang_grammar_check.log
    exit 1
fi

if grep -Eq "warning:|conflict" /tmp/banglang_grammar_check.log; then
    echo "[FAIL] Grammar diagnostics are not clean"
    cat /tmp/banglang_grammar_check.log
    exit 1
fi

echo "[INFO] Running valid stress cases"
for file in tests/stress/valid/*.bgl; do
    run_case "$file" "pass"
done

echo "[INFO] Running invalid stress cases"
for file in tests/stress/invalid/*.bgl; do
    run_case "$file" "fail"
done

if [[ $FAILURES -ne 0 ]]; then
    echo "[RESULT] $FAILURES stress test(s) failed"
    exit 1
fi

echo "[RESULT] All stress tests passed"
exit 0
