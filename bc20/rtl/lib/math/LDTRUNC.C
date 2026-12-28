/* opts: -B -O -Z -zR* -zTDATA */
/* library: MATH */
/* Long double to double or float. */
#include <errno.h>
#include <math.h>
#include <_math.h>

/* __ldtrunc: x as a double (is_double not 0) or a float. Too large a number becomes infinity, too
   small a one 0, with x's sign, and errno says ERANGE; an infinite x stays as it is. */
double near pascal __ldtrunc(int is_double, long double x, double infinity)
{
    unsigned control, chop;

    (void) &x;                          /* match: no code, only the reference to __turboFloat */

    asm xor     cx, cx
    asm mov     ax, 43FEh               /* the exponents of the largest */
    asm mov     bx, 3BCDh               /* and the smallest double */
    asm cmp     word ptr is_double, 0
    asm jne     limits
    asm mov     ax, 407Eh               /* and of the floats */
    asm mov     bx, 3F6Ah
limits:
    asm mov     dx, word ptr x+8
    asm shl     dx, 1
    asm rcl     cx, 1                   /* the sign */
    asm shr     dx, 1
    asm cmp     dx, 7FFFh
    asm je      as_is
    asm cmp     dx, ax
    asm je      largest
    asm jle     fits
    asm fld     qword ptr infinity
    asm jmp     range_error
largest:                                /* round towards 0, not up to infinity */
    asm fstcw   control
    asm mov     ax, 0C00h
    asm fwait
    asm or      ax, control
    asm mov     chop, ax
    asm fldcw   chop
    asm fld     tbyte ptr x
    asm cmp     word ptr is_double, 0
    asm jne     to_double
    asm fstp    dword ptr infinity
    asm fld     dword ptr infinity
    asm jmp     short restore
to_double:
    asm fstp    qword ptr infinity
    asm fld     qword ptr infinity
restore:
    asm fldcw   control
    return;
fits:
    asm mov     ax, dx
    asm or      ax, word ptr x+6
    asm or      ax, word ptr x+4
    asm or      ax, word ptr x+2
    asm or      ax, word ptr x
    asm jz      as_is
    asm cmp     dx, bx
    asm jge     as_is
    asm fldz
range_error:
    asm or      cx, cx
    asm jz      positive
    asm fchs
positive:
    errno = ERANGE;
    return;
as_is:
    asm fld     tbyte ptr x
}
