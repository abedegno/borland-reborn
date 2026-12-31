/* target: seg008 */
/* tprof: seg033 */
/* tdw: seg026_16BA */
/* td286: seg094 */
/* td286 bc30: seg098 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg038 */
/* tdw bc30: seg034_19A0 */
/* tprofw bc30: seg030_0BB6 */
/* td bc30: seg008 */
/* MINMAX.C: the larger and the smaller of two numbers, and limits */
#include "TD.H"

/* puts *N between LEAST and MOST. When these are the wrong way round, LEAST counts. Gives 1 when *N was changed */
int far pascal clamp(int *n, int least, int most)
{
	if (most < least)
		most = least;
	if (*n < least)
		*n = least;
	else if (*n > most)
		*n = most;
	else
		return 0;
	return 1;
}

int far pascal larger(int a, int b)
{
	return a > b ? a : b;
}

/* these two compare with the sign, though the result has none */
unsigned long far pascal largerLong(long a, long b)
{
	return a > b ? a : b;
}

int far pascal smaller(int a, int b)
{
	return a < b ? a : b;
}

unsigned long far pascal smallerLong(long a, long b)
{
	return a < b ? a : b;
}

int far pascal between(int n, int least, int most)
{
	return n >= least && n <= most;
}
