#pragma once
#include <stdint.h>

#if !defined(__wasm64__) || !defined(__wasm_exception_handling__)
#error This setjmp ABI requires WASM64 exception handling and -mllvm -wasm-enable-sjlj
#endif

#ifdef __cplusplus
extern "C" {
#endif

// Private storage for LLVM's native WebAssembly SjLj lowering, not a saved
// machine register context. Keep this layout in sync with sjlj.c.
typedef struct jai_wasm_jump_buffer {
    void *invocation;
    uint32_t label;
    struct { void *environment; int value; } thrown;
} jmp_buf[1];

int setjmp(jmp_buf) __attribute__((returns_twice));
__attribute__((noreturn)) void longjmp(jmp_buf, int);

#ifdef __cplusplus
}
#endif
