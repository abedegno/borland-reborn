/* target: seg008 */
/* tprof: seg033 */
/* td286: seg094 */
/* opts: -mm -O -d -Y -Z */
/* MINMAX.C: the larger, the smaller, and limits */
#include "TD.H"

/* put *N between LEAST and MOST, LEAST winning; 1 when that changed it */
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

int far pascal larger(register int a, register int b)
{
	return a > b ? a : b;
}

unsigned long far pascal largerLong(long a, long b)
{
	return a > b ? a : b;
}

int far pascal smaller(register int a, register int b)
{
	return a < b ? a : b;
}

unsigned long far pascal smallerLong(long a, long b)
{
	return a < b ? a : b;
}

int far pascal between(register int n, register int least, register int most)
{
	return n >= least && n <= most;
}
