# Python 3.14 Performance Improvements - Reference Links

## Official Python Documentation

### Python 3.14 Release Notes
- **What's New in Python 3.14:** https://docs.python.org/3.14/whatsnew/3.14.html
- **Release Date:** October 7, 2025

### Tail-Call Interpreter (Main Performance Improvement)
- **Documentation:** https://docs.python.org/3.14/whatsnew/3.14.html#a-new-type-of-interpreter
- **Performance Gain:** 3-5% geometric mean on pyperformance benchmark suite
- **How it works:** Uses tail calls between small C functions implementing individual Python opcodes, rather than one large C `case` statement
- **Compiler Support:** Clang 19+ (GCC support expected in future releases)
- **Architectures:** x86-64 and AArch64
- **Build Flag:** `--with-tail-call-interp`

### JIT Compiler (Experimental)
- **PEP 744:** https://peps.python.org/pep-0744/
- **Title:** "JIT Compilation"
- **Merged:** Early 2024 into CPython's main branch
- **Status:** Experimental in 3.13, improved in 3.14
- **Windows/macOS:** Binary releases now support experimental JIT compiler

### Free-Threading Improvements
- **Performance Impact:** Single-threaded penalty reduced to 5-10% (down from higher in 3.13)
- **Documentation:** https://docs.python.org/3.14/whatsnew/3.14.html#free-threaded-mode-improvements

## Related PEPs (Python Enhancement Proposals)

- **PEP 649:** https://peps.python.org/pep-0649/ - Deferred evaluation of annotations
- **PEP 734:** https://peps.python.org/pep-0734/ - Multiple interpreters in stdlib
- **PEP 744:** https://peps.python.org/pep-0744/ - JIT Compilation
- **PEP 749:** https://peps.python.org/pep-0749/ - Annotation improvements
- **PEP 750:** https://peps.python.org/pep-0750/ - Template strings

## GitHub Issues & Pull Requests

- **Tail-Call Interpreter:** https://github.com/python/cpython/issues/128563
- **JIT Compiler Merge:** https://github.com/python/cpython/pull/113465
- **JIT Introspection:** https://github.com/python/cpython/issues/133231

## Performance Benchmarks

- **Official Python Benchmark Suite:** https://github.com/python/pyperformance
- **Benchmark Results:** Geometric mean of 3-5% improvement with tail-call interpreter
- **Baseline:** Python 3.14 built with Clang 19 (without tail-call interpreter)

## Snowflake-Specific

- **Snowflake Python UDF Documentation:** https://docs.snowflake.com/en/developer-guide/udf/python/udf-python
- **Supported Python Versions in Snowflake:**
  - 3.8.x
  - 3.9.x
  - 3.10.x
  - 3.11.x
  - 3.14.x (GA as of 2026)

## Additional Reading

- **CPython Internals:** https://realpython.com/cpython-source-code-guide/
- **Understanding Python Bytecode:** https://docs.python.org/3/library/dis.html
- **Python Performance Tips:** https://wiki.python.org/moin/PythonSpeed/PerformanceTips

## Key Quotes from Python 3.14 Documentation

> "A new type of interpreter has been added to CPython. It uses tail calls between small C functions that implement individual Python opcodes, rather than one large C case statement."

> "Preliminary benchmarks suggest a geometric mean of 3-5% faster on the standard pyperformance benchmark suite, depending on platform and architecture."

> "The performance penalty on single-threaded code in free-threaded mode is now roughly 5-10%, depending on the platform and C compiler used."

## Technical Details

### Tail-Call Dispatch Model

The traditional CPython interpreter uses a giant switch statement:

```c
// Old interpreter (simplified)
while (true) {
    switch (opcode) {
        case LOAD_FAST: /* ... */ break;
        case STORE_FAST: /* ... */ break;
        case BINARY_ADD: /* ... */ break;
        // ... 100+ cases
    }
}
```

Python 3.14's tail-call interpreter:

```c
// New interpreter (conceptual)
void* opcode_LOAD_FAST() {
    // ... implementation
    return next_opcode_handler();  // tail call
}

void* opcode_STORE_FAST() {
    // ... implementation
    return next_opcode_handler();  // tail call
}
```

The compiler converts tail calls into direct jumps, eliminating branch mispredictions.

### Compiler Requirements

- **Clang 19+** with `musttail` attribute support
- **GCC 15+** (expected) with tail-call optimization
- Profile-Guided Optimization (PGO) highly recommended

### Why This Matters for Snowflake UDFs

Snowflake compiles Python UDFs with optimized settings. When Python 3.14 became GA in Snowflake, these tail-call interpreter improvements were automatically enabled for `RUNTIME_VERSION = '3.14'` UDFs.

No code changes required - just change the runtime version to benefit from the performance improvements.

---

*Last updated: August 2, 2026*
