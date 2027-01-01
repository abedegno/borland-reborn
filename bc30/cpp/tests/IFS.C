/* conditions, and the arithmetic in them */
#define TWO 2
#if TWO == 2 && defined(TWO) && !defined THREE
right_1
#elif 1
wrong
#else
wrong
#endif
#if (1 ? 10 : 20) + 3 * 4 - 6 / 2 % 2 == 21 && (1 << 4 | 3 ^ 1) == 18
right_2
#endif
#if -1 > 0u
unsigned_compare
#endif
#if 0x12345L * 3 == 223695 && 'A' == 65 && '\n' == 10 && 017 == 15 && ~0 == -1
right_3
#endif
#if !0x10000
Borlands_mistake
#endif
#if 0
#if 1
wrong
#else
wrong
#endif
#error not here
#else
right_4
#endif
#ifdef TWO
#ifndef THREE
right_5
#endif
#endif
