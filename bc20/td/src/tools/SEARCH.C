/* target: ovr140 */
/* tprof: seg012 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg014 */
/* td bc30: ovr147 */
/* SEARCH.C: looks for a key in an array, one element after the other or by halves */
#include "LISTS.H"

#if defined(BC30) && !defined(TD286)
extern void far *lastProbe;		/* the last element that findSorted() looked at. ADDRLOOK.C has it */
#else
/* variables that the headers declare */
void far *lastProbe;
long unusedLong;			/* nothing was found that uses it */
#endif

/* the first of COUNT elements that compare() finds equal to KEY, or 0 */
void far * far pascal findFirst(void *key, char far *element, int count, int size, comparison compare)
{
	int i;

	for (i = 0; i < count; i++, element += size)
		if (compare(key, element) == 0)
			return element;
	return 0;
}

/* the same in a sorted array. lastProbe is left at the last element it looked at */
void far * far pascal findSorted(void *key, char far *array, int count, int size, comparison compare)
{
	int left = count, half;
	char far *base, far *probe;
	int order;

	lastProbe = 0;
	if (left > 0)
		base = array;
	while (left > 0) {
		half = left >> 1;
		probe = base + half * size;
		lastProbe = probe;
		order = compare(key, probe);
		if (order == 0)
			return probe;
		if (order < 0)
			left = half;
		else {
			base = probe + size;
			left = left - half - 1;
		}
	}
	return 0;
}

#if defined(PROFILER) && !defined(TDW)	/* SYMRECS.C has it in the programs for Windows */
#include "SYMTAB.H"

/* the record of a segment in the symbol table; nothing of a search, but it is in this segment */
segmentRecord far * far pascal codeSegmentNumber(int number)
{
	return recordAt(number, T_SEGMENTS);
}
#endif
