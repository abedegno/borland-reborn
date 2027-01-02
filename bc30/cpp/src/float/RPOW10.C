/* segment: 17 at 18C0 */
/* in BCC: 2 at 37AD */
/* cc: TC201 */
/* opts: -mm -G -O- -Z -r- -p */
/* in 3.0: 64 at 1D80 */
/* cc in 3.0: TC201 */
/* opts in 3.0: -mm -p */
/* RPOW10.C: a long double times a power of ten */
#pragma inline

unsigned long POW10_SMALL[8] = { 1, 10, 100, 1000, 10000, 100000L, 1000000L, 10000000L };
long double POW10_LARGE[] = { 1e8L, 1e16L, 1e32L, 1e64L, 1e128L, 1e256L, 1e512L, 1e1024L, 1e2048L, 1e4096L };
#define MAX_POWER 4999

void far pascal RTL_ULONG_TO_LDOUBLE(unsigned long number, long double far *real);
void far pascal RTL_LDOUBLE_MUL(long double far *a, long double far *b);
void far pascal RTL_LDOUBLE_DIV(long double far *a, long double far *b);

void far pascal RTL_LDOUBLE_SCALE_POW10(int power, long double far *number)
{
    long double factor;

    asm mov     si, power               /* si: the power, without its sign */
    asm or      si, si
    asm jz      done
    asm jns     positive
    asm neg     si
positive:
    if (_SI > MAX_POWER)
        _SI = MAX_POWER;
    RTL_ULONG_TO_LDOUBLE(POW10_SMALL[_SI & 7], &factor);
    asm mov     cl, 3
    asm shr     si, cl
    asm mov     di, offset DGROUP:POW10_LARGE
next_bit:
    asm or      si, si
    asm jz      apply
    asm shr     si, 1
    asm jnc     next
    asm push    ss
    asm lea     ax, factor
    asm push    ax
    asm push    ds
    asm push    di
    asm call    far ptr RTL_LDOUBLE_MUL
next:
    asm add     di, 10                  /* sizeof(long double) */
    asm jmp     next_bit
apply:
    if (power >= 0)
        RTL_LDOUBLE_MUL(number, &factor);
    else
        RTL_LDOUBLE_DIV(number, &factor);
done:
    return;
}
