/* target: seg001_0842 */
/* tprof: seg001_072D */
/* tprof part: 072D-07AF */
/* part: 0842-08C4 */
/* tdw: seg001_0409 */
/* tdw bc30: seg001_0409 */
/* tprofw bc30: seg001_0409 */
/* tdw opts: -ms -O -d -Z */
/* td286: seg119 */
/* td286 bc30: seg126 */
/* opts: -ms -O -d -Z */
/* XCVT.C: the digits of a floating point number, for REALCVT.C. A part of the library's segment, and a module of its own: its
   relocations are in the order that the compiler gives them, and REALCVT.C's would be in TASM's.
   ../../../rtl/lib/math/XCVT.C is the released version, which uses the coprocessor or its emulator. This one takes the digits from
   the long double library of LDTOTEXT.C, which needs neither. It was compiled in the small model: only so is
   the copying of the structure a near call, and only so does the code go into _TEXT, the library's segment */
#include "LONGDBL.H"

#define F_4BYTE		1		/* TYPE: float */
#define F_8BYTE		6		/* double; any other is long double */
#define NO_NUMBER	0x7FFE		/* the result; SPECIAL is an infinity then */

#ifdef TD286				/* there it is a module of the medium model like any other, with a segment of its own */
#define MODEL
#else
#define MODEL	near
#endif

/* the digits of *VALUE in TO, and the place of the point, as extendedToDigits() has them */
int MODEL pascal __xcvt(void *value, int digits, int *sign, char *to, int type)
{
	extended x;
#if defined(TDW) && defined(BC30)	/* match: 3.0's compiler gives the registers the other way round */
	register int point;
#else
	int point;
#endif

	if (type == F_4BYTE)
		floatToExtended(value, &x);
	else if (type == F_8BYTE)
		doubleToExtended(value, &x);
	else
		x = *(extended *)value;
	/* a float's or a double's infinity comes out as no number, because of the bug in FLTTOLD.C */
#if defined(TDW) && defined(BC30)
	if ((point = extendedToDigits(&x, digits, sign, to)) == SPECIAL
#else
	point = extendedToDigits(&x, digits, sign, to);
	if (point == SPECIAL
#endif
			&& (x.m0 != 0 || x.m1 != 0 || x.m2 != 0 || x.m3 != 0x8000))
		point = NO_NUMBER;
	return point;
}
