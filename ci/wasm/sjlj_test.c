#include <setjmp.h>

__attribute__((noinline)) static void jump_from_callee(jmp_buf target, int value) {
    longjmp(target, value);
}

__attribute__((noinline)) static int skip_inner_handler(jmp_buf outer) {
    jmp_buf inner;
    if (setjmp(inner)) return -1;
    jump_from_callee(outer, 37);
    return -2;
}

// Exercises a real nonlocal jump, C's longjmp(..., 0) => 1 rule, unchanged
// volatile state and rethrow past another function's active setjmp handler.
int jai_test_sjlj(void) {
    jmp_buf buffer;
    volatile int state = 0;
    int value = setjmp(buffer);
    if (!value) {
        state = 123;
        jump_from_callee(buffer, 0);
        return 1;
    }
    if (value != 1 || state != 123) return 2;

    value = setjmp(buffer);
    if (!value) {
        skip_inner_handler(buffer);
        return 3;
    }
    if (value != 37) return 4;
    return 0;
}
