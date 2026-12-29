/* target: seg018 */
/* tprof: seg030 */
/* tdw: seg024_0000 */
/* td286: seg086 */
/* opts: -mm -O -d -Y -Z */
/* LIST.C: lists of pointers, which grow as needed (ARRAY.C): windows, panes, lines, histories, search results. The first element is
   number 1; 0 stands for none */
#include "CLIB.H"
#include "MEMORY.H"
#include "LISTS.H"
#include "STRINGS.H"

#define TO_THE_END	999			/* more elements than such a list has */

/* only the list, not what the elements point to */
void far pascal disposeList(register list *l)
{
	if (l) {
		dispose(l->items);
		dispose(l);
	}
}

void far disposeItem(register void *item)
{
	dispose(item);
}

/* dispose of what the elements point to, and leave the list empty. disposeItem returns nothing, but
   the 1 of dispose is still in AX, so forEach goes on */
void far pascal disposeItems(register list *l)
{
	if (l) {
		forEach(l, (visitor)disposeItem, 0);
		l->room = l->count = 0;
		dispose(l->items);
		l->items = 0;
	}
}

void far pascal disposeListAndItems(register list *l)
{
	if (l) {
		disposeItems(l);
		dispose(l);
	}
}

/* with memory for ROOM elements at first; or 0 */
list * far pascal newList(register int room)
{
	return newArray(room, sizeof(list), sizeof(void *));
}

/* element N, or 0 when there is none */
void * far pascal listItem(register list *l, register int n)
{
	if (l == 0 || n < 1 || l->count < n)
		return 0;
	return l->items[n - 1];
}

/* take ITEM out; the number it had */
int far pascal removeItem(register list *l, register void *item)
{
	register int n;

	if ((n = findItem(l, item)) != 0) {
		movmem(l->items + n, l->items + n - 1, (l->count - n) * sizeof(void *));
		l->count--;
	}
	return n;
}

/* put a copy of S at the end; 0 without memory */
int far pascal addString(register list *l, register char *s)
{
	register char *copy;

	if ((copy = copyText(s)) != 0) {
		if (addItem(l, copy))
			return 1;
		dispose(copy);
	}
	return 0;
}

/* put ITEM at the end; its number */
int far pascal addItem(register list *l, register void *item)
{
	if (l && item && growArray((array *)l, 1, sizeof(void *))) {
		l->items[l->count++] = item;
		return l->count;
	}
	return 0;
}

/* the number of ITEM, or 0 */
int far pascal findItem(register list *l, register void *item)
{
	register void **p;
	register int n;

	p = l->items;
	for (n = 1; l->count >= n; n++, p++)
		if (*p == item)
			return n;
	return 0;
}

/* call VISIT for every element until it gives back 0; 1 when it never did */
int far pascal forEach(register list *l, visitor visit, void *context)
{
	void **p;
	int n;

	if (l) {
		p = l->items;
		for (n = 1; l->count >= n; n++, p++)
			if (visit(*p, context, n) == 0)
				return 0;
	}
	return 1;
}

int far pascal listCount(register list *l)
{
	return l ? l->count : 0;
}

/* move the elements of FROM into L behind element AT, or in front of all with 0, and dispose of FROM */
int far pascal insertList(register list *l, register list *from, register unsigned at)
{
	void **place;

	if (from) {
		if (growArray((array *)l, from->count, sizeof(void *))) {
			place = l->items + at;
			if (l->count > at)
				movmem(place, place + from->count, (l->count - at) * sizeof(void *));
			movmem(from->items, place, from->count * sizeof(void *));
			l->count += from->count;
			disposeList(from);
		} else
			return 0;
	}
	return 1;
}

/* put ITEM in behind element AT, or in front of all with 0 */
int far pascal insertItem(register list *l, void *item, unsigned at)
{
	register void **place;

	if (growArray((array *)l, 1, sizeof(void *))) {
		place = l->items + at;
		if (l->count > at)
			movmem(place, place + 1, (l->count - at) * sizeof(void *));
		*place = item;
		l->count++;
		return 1;
	}
	return 0;
}

/* take N elements out, from number FIRST on, or as many as there are; with DISPOSETHEM, dispose of them, too */
void far pascal removeRange(register list *l, register int first, int n, int disposeThem)
{
	void **place, **p;

	if (n > 0) {
		if (first < 1)
			first = 1;
		first--;
		place = l->items + first;
		if (first + n > l->count)
			n = l->count - first;
		if (n > 0) {
			if (disposeThem)
				for (p = place; place + n > p; p++)
					dispose(*p);
			if ((l->count -= n) > 0)
				movmem(place + n, place, (l->count - first) * sizeof(void *));
		}
	}
}

/* put ITEM in front; a full list loses its last element */
static void near pascal pushItem(register list *l, register void *item, register int limit, register int disposeLast)
{
	if (l->count == limit)
		removeRange(l, l->count, 1, disposeLast);
	insertItem(l, item, 0);
}

void far pascal pushAndDispose(register list *l, register void *item, register int limit)
{
	pushItem(l, item, limit, 1);
}

void far pascal pushAndForget(register list *l, register void *item, register int limit)
{
	pushItem(l, item, limit, 0);
}

/* put MORE into L. With DROP above 0 it goes to the end, and the first DROP elements are disposed of; else it goes in front, and those
   beyond LIMIT are disposed of */
void far pascal joinLists(register list *l, register list *more, int drop, int limit)
{
	if (drop > 0) {
		removeRange(l, 1, drop, 1);
		insertList(l, more, listCount(l));
	} else {
		removeRange(l, limit - listCount(more) + 1, TO_THE_END, 1);
		insertList(l, more, 0);
	}
}

/* sort by COMPARE, which gets pointers to two elements */
void far sortList(register list *l, int (far *compare)(void *a, void *b))
{
	quickSort(l->items, l->count, sizeof(void *), compare);
}
