/* target: ovr154 */
/* tprof: ovr106 */
/* tdw: seg021_0F24 */
/* td286: seg073 */
/* opts: -mm -O -d -Y -Z */
/* PAIRSORT.C: more functions for the lists of pairs of PAIRS.C. The first pair is number 1 */
#include "CLIB.H"
#include "LISTS.H"

void * far pascal secondOf(register pairs *l, register int n)
{
	if (n < 1 || l->count < n)
		return 0;
	return l->items[n - 1].second;
}

void * far pascal firstOfPair(register pairs *l, register int n)
{
	if (n < 1 || l->count < n)
		return 0;
	return l->items[n - 1].first;
}

void far sortPairList(register pairs *l, int (far *compare)(void *a, void *b))
{
	quickSort(l->items, l->count, sizeof(pair), compare);
}

/* take N pairs out, from number FIRST on; what they point to stays.
   bug (read, not run): L is used before the test whether it is 0. This only reads the word at address 4 then */
void far pascal cutPairs(register pairs *l, int first, int n)
{
	register pair *place;

	place = l->items + first - 1;
	if (l && (l->count -= n) > 0)
		movmem(place + n, place, (l->count - (first - 1)) * sizeof(pair));
}
