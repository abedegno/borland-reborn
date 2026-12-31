/* target: ovr154 */
/* tprof: ovr106 */
/* tdw: seg021_0F24 */
/* td286: seg073 */
/* td286 bc30: seg077 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr114 */
/* tdw bc30: seg025_1472 */
/* tprofw bc30: seg020_06A6 */
/* td bc30: ovr162 */
/* PAIRSORT.C: more functions for the lists of pairs of PAIRS.C. The first pair is number 1 */
#include "CLIB.H"
#include "LISTS.H"

void * far pascal secondOf(pairs *l, int n)
{
	if (n < 1 || l->count < n)
		return 0;
	return l->items[n - 1].second;
}

void * far pascal firstOfPair(pairs *l, int n)
{
	if (n < 1 || l->count < n)
		return 0;
	return l->items[n - 1].first;
}

void far sortPairList(pairs *l, int (far *compare)(void *a, void *b))
{
	quickSort(l->items, l->count, sizeof(pair), compare);
}

/* take N pairs out, from number FIRST on; what they point to stays.
   bug (read, not run): L is used before the test whether it is 0. This only reads the word at address 4 then */
void far pascal cutPairs(pairs *l, int first, int n)
{
	pair *place;

	place = l->items + first - 1;
	if (l && (l->count -= n) > 0)
		movmem(place + n, place, (l->count - (first - 1)) * sizeof(pair));
}
