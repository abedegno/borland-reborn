/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* Powers of ten, for pow10, pow10l and the conversions between numbers and text. */
#include <math.h>
#include <_math.h>

static float    small[8]  = { 1.0e0, 1.0e1, 1.0e2, 1.0e3, 1.0e4, 1.0e5, 1.0e6, 1.0e7 };
static float    e8        = 1.0e8;
static double   e16       = 1.0e16;
/* long doubles, as TC's own constants are not exact enough that far out */
static unsigned e32[5]    = { 0xB59E, 0x2B70, 0xADA8, 0x9DC5, 0x4069 };
static unsigned e64[5]    = { 0xA6D5, 0xFFCF, 0x1F49, 0xC278, 0x40D3 };
static unsigned e128[5]   = { 0x8CE0, 0x80E9, 0x47C9, 0x93BA, 0x41A8 };
static unsigned e256[5]   = { 0xDE8E, 0x9DF9, 0xEBFB, 0xAA7E, 0x4351 };
static unsigned e512[5]   = { 0x91C7, 0xA60E, 0xA0AE, 0xE319, 0x46A3 };
static unsigned e1024[5]  = { 0x0C17, 0x8175, 0x7586, 0xC976, 0x4D48 };
static unsigned e2048[5]  = { 0x5DE5, 0xC53D, 0x3B5D, 0x9E8B, 0x5A92 };
static unsigned e4096[5]  = { 0x979B, 0x8A20, 0x5202, 0xC460, 0x7525 };
static unsigned infinity[2] = { 0, 0x7F80 };                    /* a float */

/* the factor when the exponent's lowest bit, shifted out, is 1 */
#define FACTOR(name, next) asm jnc next; asm fld tbyte ptr name; asm fmul;

/* __pow10: 10 to the power p, as a long double on the 8087's stack; leaves BX, CX and DX alone */
long double near pascal __pow10(int p)
{
#ifdef __HUGE__
    asm mov     ax, seg small
    asm mov     ds, ax
#endif
    asm mov     ax, p
    asm cmp     ax, -4932
    asm jge     not_tiny
    asm fldz
    asm jmp     end
not_tiny:
    asm cmp     ax, 4932
    asm jle     not_huge
    asm fld     dword ptr infinity
    asm jmp     end
not_huge:
    asm or      ax, ax
    asm jnz     not_zero
    asm fld1
    asm jmp     end
not_zero:
    asm or      ax, ax
    asm jge     positive
    asm neg     ax
positive:
    asm mov     si, 7
    asm and     si, ax
    asm shl     si, 1
    asm shl     si, 1
    asm fld     dword ptr small[si]
    asm shr     ax, 1
    asm shr     ax, 1
    asm shr     ax, 1
    asm shr     ax, 1
    asm jnc     no_8
    asm fmul    dword ptr e8
no_8:
    asm jnz     not_done
    asm jmp     invert
not_done:
    asm shr     ax, 1
    asm jnc     no_16
    asm fmul    qword ptr e16
no_16:
    asm shr     ax, 1
    FACTOR(e32, no_32)
no_32:
    asm shr     ax, 1
    FACTOR(e64, no_64)
no_64:
    asm shr     ax, 1
    FACTOR(e128, no_128)
no_128:
    asm shr     ax, 1
    FACTOR(e256, no_256)
no_256:
    asm shr     ax, 1
    FACTOR(e512, no_512)
no_512:
    asm shr     ax, 1
    FACTOR(e1024, no_1024)
no_1024:
    asm shr     ax, 1
    FACTOR(e2048, no_2048)
no_2048:
    asm shr     ax, 1
    FACTOR(e4096, invert)
invert:
    asm test    byte ptr p+1, 80h
    asm jz      end
    asm fdivr   dword ptr small         /* 1 / it */
end: ;
}
