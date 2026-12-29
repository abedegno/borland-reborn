/* target: ovr153 */
/* tprof: ovr105 */
/* tdw: seg021_0DDC */
/* td286: seg072 */
/* opts: -mm -O -d -Y -Z */
/* PAIRS.C: lists of pairs of pointers */
#include "MEMORY.H"
#include "LISTS.H"

pairs * far pascal newPairList(register int room)
{
	return newArray(room, sizeof(pairs), sizeof(pair));
}

void far pascal freeListOfPairs(register pairs *l)
{
	if (l) {
		dispose(l->items);
		dispose(l);
	}
}

int far disposePairMembers(register pair *p)
{
	dispose(p->first);
	dispose(p->second);
	return 1;
}

/* dispose of what the pairs point to, and leave the list empty */
void far pascal emptyPairList(register pairs *l)
{
	if (l) {
		visitPairs(l, (pairVisitor)disposePairMembers, 0);
		l->count = l->room = 0;
		dispose(l->items);
		l->items = 0;
	}
}

/* put FIRST and SECOND at the end; the pair's number, or 0 */
int far pascal addPair(register pairs *l, void *first, register void *second)
{
	if (l && first && second && growArray((array *)l, 1, sizeof(pair))) {
		l->items[l->count].first = first;
		l->items[l->count++].second = second;
		return l->count;
	}
	return 0;
}

/* call VISIT for every pair until it gives back 0; 1 when it never did */
int far pascal visitPairs(register pairs *l, pairVisitor visit, void *context)
{
	pair *p;
	unsigned n;

	if (l) {
		p = l->items;
		for (n = 0; l->count > n; n++, p++)
			if (visit(p, context) == 0)
				return 0;
	}
	return 1;
}
