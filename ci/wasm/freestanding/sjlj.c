#include <stddef.h>
#include <setjmp.h>

// LLVM's -wasm-enable-sjlj replaces calls to setjmp/longjmp with these
// entry points. Tag 1 is LLVM's C_LONGJMP, not a JS exception or a WASI import.
void __wasm_setjmp(void *environment, unsigned label, void *invocation) {
    if (!environment || !invocation || !label) __builtin_trap();
    struct jai_wasm_jump_buffer *buffer = environment;
    buffer->invocation = invocation;
    buffer->label = label;
}

unsigned __wasm_setjmp_test(void *environment, void *invocation) {
    if (!environment || !invocation) __builtin_trap();
    struct jai_wasm_jump_buffer *buffer = environment;
    if (!buffer->label) __builtin_trap();
    return buffer->invocation == invocation ? buffer->label : 0;
}

__attribute__((noreturn)) void __wasm_longjmp(void *environment, int value) {
    if (!environment) __builtin_trap();
    struct jai_wasm_jump_buffer *buffer = environment;
    buffer->thrown.environment = environment;
    buffer->thrown.value = value ? value : 1;
    __builtin_wasm_throw(1, &buffer->thrown);
}

_Static_assert(sizeof(void *) == 8, "WASM64 only");
_Static_assert(offsetof(struct jai_wasm_jump_buffer, thrown) == 16,
               "LLVM SjLj payload must be pointer aligned");
