#include "rt.h"
static const i64 V[] = {0,1,-1,3,0x7fffffff,0x80000000,0xffffffff,0x7fffffffffffffff,0x8000000000000000,0x123456789abcdef0,-12345,255,65535};
#define N 13
int main(void) {
    i64 r;
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, lsl #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, lsl #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, lsl #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, lsl #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, lsl #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, lsr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, lsr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, lsr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, lsr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, lsr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, asr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, asr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, asr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, asr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %2, asr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, lsl #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, lsl #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, lsl #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, lsl #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, lsl #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, lsr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, lsr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, lsr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, lsr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, lsr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, asr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, asr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, asr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, asr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %2, asr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, lsl #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, lsl #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, lsl #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, lsl #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, lsl #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, lsr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, lsr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, lsr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, lsr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, lsr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, asr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, asr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, asr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, asr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, asr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, ror #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, ror #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, ror #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, ror #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, %2, ror #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, lsl #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, lsl #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, lsl #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, lsl #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, lsl #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, lsr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, lsr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, lsr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, lsr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, lsr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, asr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, asr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, asr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, asr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, asr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, ror #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, ror #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, ror #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, ror #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %0, %1, %2, ror #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, lsl #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, lsl #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, lsl #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, lsl #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, lsl #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, lsr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, lsr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, lsr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, lsr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, lsr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, asr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, asr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, asr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, asr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, asr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, ror #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, ror #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, ror #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, ror #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %0, %1, %2, ror #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, lsl #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, lsl #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, lsl #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, lsl #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, lsl #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, lsr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, lsr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, lsr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, lsr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, lsr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, asr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, asr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, asr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, asr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, asr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, ror #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, ror #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, ror #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, ror #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bic %0, %1, %2, ror #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, lsl #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, lsl #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, lsl #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, lsl #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, lsl #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, lsr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, lsr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, lsr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, lsr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, lsr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, asr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, asr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, asr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, asr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, asr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, ror #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, ror #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, ror #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, ror #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orn %0, %1, %2, ror #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, lsl #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, lsl #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, lsl #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, lsl #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, lsl #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, lsr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, lsr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, lsr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, lsr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, lsr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, asr #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, asr #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, asr #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, asr #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, asr #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, ror #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, ror #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, ror #7" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, ror #31" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eon %0, %1, %2, ror #63" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, uxtb #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, uxtb #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, uxth #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, uxth #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, uxtw #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, uxtw #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, sxtb #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, sxtb #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, sxth #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, sxth #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, sxtw #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, %w2, sxtw #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, uxtb #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, uxtb #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, uxth #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, uxth #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, uxtw #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, uxtw #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, sxtb #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, sxtb #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, sxth #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, sxth #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, sxtw #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, %w2, sxtw #2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("mul %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sdiv %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("udiv %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("lsl %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("lsr %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("asr %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("ror %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("smulh %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("umulh %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("mneg %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("smull %0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("umull %0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("madd %0, %1, %2, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("msub %0, %1, %2, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("smaddl %0, %w1, %w2, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("umaddl %0, %w1, %w2, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("umsubl %0, %w1, %w2, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("smsubl %0, %w1, %w2, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("clz %0, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("rbit %0, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("rev %0, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("rev16 %0, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("rev32 %0, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cls %0, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("clz %w0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("rbit %w0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("rev %w0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("rev16 %w0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cls %w0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("orr %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("mul %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sdiv %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("udiv %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("lsl %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("lsr %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("asr %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("ror %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, #0" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, #1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, #4095" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, #4095" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("add %0, %1, #4096" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sub %0, %1, #4096" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("ubfx %0, %1, #3, #9" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sbfx %0, %1, #5, #20" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("ubfx %w0, %w1, #4, #12" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sbfx %w0, %w1, #2, #11" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sxtb %0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sxth %0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("sxtw %0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("uxtb %w0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("uxth %w0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("lsl %0, %1, #13" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("lsr %0, %1, #13" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("asr %0, %1, #13" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("ror %0, %1, #13" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("lsl %w0, %w1, #13" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("lsr %w0, %w1, #13" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("asr %w0, %w1, #13" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("ror %w0, %w1, #13" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("extr %0, %1, %2, #17" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("extr %w0, %w1, %w2, #9" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bfi %0, %1, #8, #16" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("bfxil %0, %1, #4, #8" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %0, %1, #0xff00ff00ff00ff00" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("eor %w0, %w1, #0xaaaaaaaa" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("and %w0, %w1, #0x3" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("mvn %0, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("neg %0, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("negs %0, %1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("mvn %w0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("neg %w0, %w1" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, eq" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, eq" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, eq" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, eq" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, eq" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, eq\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, eq\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, ne" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, ne" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, ne" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, ne" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, ne" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, ne\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, ne\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, hs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, hs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, hs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, hs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, hs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, hs\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, hs\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, lo\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, lo\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, mi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, mi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, mi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, mi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, mi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, mi\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, mi\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, pl" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, pl" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, pl" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, pl" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, pl" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, pl\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, pl\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, vs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, vs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, vs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, vs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, vs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, vs\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, vs\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, vc" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, vc" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, vc" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, vc" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, vc" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, vc\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, vc\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, hi\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, hi\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, ls" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, ls" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, ls" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, ls" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, ls" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, ls\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, ls\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, ge" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, ge" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, ge" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, ge" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, ge" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, ge\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, ge\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, lt" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, lt" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, lt" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, lt" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, lt" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, lt\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, lt\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, gt" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, gt" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, gt" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, gt" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, gt" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, gt\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, gt\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csel %0, %1, %2, le" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n csinc %w0, %w1, %w2, le" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmn %1, %2\n csinv %0, %1, %2, le" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n csneg %0, %1, %2, le" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n cset %0, le" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmp %2, %1, #5, le\n cset %0, hi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n ccmn %2, #3, #2, le\n cset %0, lo" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("adds %0, %1, %2\n cset %0, vs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("adds %0, %1, %2\n cset %0, cs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("subs %0, %1, %2\n cset %0, cc" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("adds %w0, %w1, %w2\n cset %0, cs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("adds %w0, %w1, %w2\n cset %0, vs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("subs %w0, %w1, %w2\n cset %0, vs" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n adc %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %1, %2\n sbc %0, %1, %2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n adc %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("cmp %w1, %w2\n sbc %w0, %w1, %w2" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("tst %1, %2\n cset %0, eq" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    for (int a = 0; a < N; a++) for (int b = 0; b < N; b++) { i64 x = V[a], y = V[b]; r = 7; __asm__("ands %0, %1, #0x8000000000000000\n cset %0, mi" : "+r"(r) : "r"(x), "r"(y) : "cc"); puti(r); nl(); }
    return 0;
}
