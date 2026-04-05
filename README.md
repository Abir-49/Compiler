# Banglang Compiler

This project implements a Bangla-inspired language frontend using Flex (lexer) and Bison (parser) with TAC-like intermediate output.

It now also supports a minimal AST display mode for explanation/demo.

## Current Status

- WSL build and test flow is working (`make`, `bison`, `flex`, `gcc` installed).
- Grammar diagnostics are clean under `make check-grammar` (no shift/reduce conflicts).
- Core and edge tests execute successfully under `make test-all`.
- Invalid loop-control usage (`sesh`, `cholte_thako` outside loops) is reported as parser errors.

## Build and Test

Run from WSL in the project directory:

```bash
make clean
make check-grammar
make test-all
```

If `make` is unavailable on Windows PowerShell, build manually:

```powershell
bison -d banglang.y
flex banglang.l
gcc banglang.tab.c lex.yy.c -o banglang_compiler.exe
```

## Run Modes

Use the compiler with one of these flags:

```bash
./banglang_compiler test_showcase.bgl --tac
./banglang_compiler test_showcase.bgl --ast
./banglang_compiler test_showcase.bgl --run
```

For Windows executable:

```powershell
.\banglang_compiler.exe .\test_showcase.bgl --tac
.\banglang_compiler.exe .\test_showcase.bgl --ast
.\banglang_compiler.exe .\test_showcase.bgl --run
```

Mode behavior:
- `--tac`: prints TAC-like intermediate output (default behavior).
- `--ast`: prints a minimal parser-level AST view (indented statements), useful for viva explanation.
- `--run`: executes Banglang source via a lightweight runtime backend after successful parse validation.

## Revised Project Plan

The ambiguity-cleanup phase is complete. The plan has been updated accordingly.

1. Stabilization (completed)
- Resolve parser ambiguity and remove Bison conflicts.
- Normalize empty productions using `%empty` for warning-free grammar checks.

2. Validation (completed)
- Run full core + edge matrix in WSL via Makefile.
- Confirm operator, nested-control, literal, and invalid-loop-control behaviors.

3. Quality hardening (next)
- Improve TAC/control-flow generation quality for nested `if/else` and loops.
- Add targeted negative tests for malformed blocks and unfinished literals.

4. Usability and maintenance (next)
- Add `.gitignore` for generated artifacts (`banglang.tab.c`, `banglang.tab.h`, `lex.yy.c`, binaries).
- Expand user-facing language notes and examples for supported syntax.

## Notes on Grammar Behavior

To remove parsing ambiguity, standalone generic expression statements were removed from `statement` rules. Expressions are still fully supported in declarations, assignments, conditions, function arguments, and print calls.
