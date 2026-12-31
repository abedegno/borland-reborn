/* target: seg054 */
/* tprof: seg053 */
/* tdw: seg043_0C90 */
/* td286: seg129 */
/* td286 bc30: seg136 */
/* compiler: TC201 */
/* opts: -mm -d */
/* tprof bc30: seg061 */
/* tdw bc30: seg055_16D6 */
/* tprofw bc30: seg042_0000 */
/* td bc30: seg055 */
/* LDPOW10.C: multiply a long double by a power of ten.
   BCC.EXE of Borland C++ 2.0 has RPOW10.ASM in ../bcc/src/float, which does the same with other instructions */
#include "LONGDBL.H"

#define MAX_POWER	4999

static unsigned long smallPowers[] = { 1, 10, 100, 1000, 10000, 100000, 1000000, 10000000 };
static long double largePowers[] = {
	1e8L, 1e16L, 1e32L, 1e64L, 1e128L, 1e256L, 1e512L, 1e1024L, 1e2048L, 1e4096L
};

/* *x times 10 to the POWER: 10 to the POWER mod 8 out of one table, then a factor of the other for each bit above */
void far pascal scaleByPowerOf10(int power, extended far *x)
{
	extended factor;

	asm mov	si, power
	asm or	si, si
	asm je	done
	asm jns	positive
	asm neg	si
positive:
	asm cmp	si, MAX_POWER
	asm jbe	inRange
	asm mov	si, MAX_POWER
inRange:
#ifdef TD286				/* an older form: the calls are written in assembler, too */
	asm mov	bx, 7
	asm and	bx, si
	asm shl	bx, 1
	asm shl	bx, 1
	asm add	bx, offset DGROUP:smallPowers
	asm push	word ptr [bx+2]
	asm push	word ptr [bx]
	asm lea	ax, factor
	asm push	ss
	asm push	ax
	asm call	far ptr unsignedToExtended
#else
	unsignedToExtended(smallPowers[_SI & 7], &factor);
#endif
	asm mov	cl, 3
	asm shr	si, cl
	asm mov	di, offset DGROUP:largePowers
nextBit:
	asm or	si, si
	asm je	apply
	asm shr	si, 1
	asm jae	notThisOne
#ifdef TD286
	asm lea	ax, factor
	asm push	ss
	asm push	ax
	asm push	ds
	asm push	di
	asm call	far ptr multiplyExtended
#else
	multiplyExtended(&factor, (extended *)_DI);
#endif
notThisOne:
	asm add	di, 10
	asm jmp	nextBit
apply:
#ifdef TD286
	asm les	ax, x
	asm push	es
	asm push	ax
	asm lea	ax, factor
	asm push	ss
	asm push	ax
	asm cmp	power, 0
	asm jns	multiply
	asm call	far ptr divideExtended
	asm jmp	short done
multiply:
	asm call	far ptr multiplyExtended
#else
	if (power >= 0)
		multiplyExtended(x, &factor);
	else
		divideExtended(x, &factor);
#endif
done:
	return;
}
