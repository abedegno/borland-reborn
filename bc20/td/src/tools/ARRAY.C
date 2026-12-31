/* target: seg037 */
/* tprof: seg020 */
/* tdw: seg021_0D08 */
/* td286: seg071 */
/* td286 bc30: seg075 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg025 */
/* tdw bc30: seg025_1252 */
/* tprofw bc30: seg020_0486 */
/* td bc30: seg036 */
/* ARRAY.C: arrays that grow. A structure whose first members are an array's can be used as one */
#include "TD.H"

#define GROW_BY		10

/* a new array with room for ROOM elements of ITEMSIZE bytes, under a header of HEADERSIZE; 0 without memory */
void * far pascal newArray(int room, int headerSize, int itemSize)
{
	array *a;

	a = newZeroed(headerSize);
	if (a && room) {
		if ((a->items = newZeroed(itemSize * room)) != 0)
			a->room = room;
		else {
			dispose(a);
			a = 0;
		}
	}
	return a;
}

/* make room for MORE elements; at least GROW_BY more when it has to grow */
int far pascal growArray(array *a, int more, int itemSize)
{
	char *items;
#ifdef BC30
	int full;

	if ((full = a->count + more > a->room) != 0 || a->items == 0) {
#else
	int full = a->count + more > a->room;

	if (full || a->items == 0) {
#endif
		if (full)
			a->room += larger(GROW_BY, more);
		items = newZeroed(itemSize * a->room);
		if (items) {
			if (a->count > 0) {
				movmem(a->items, items, itemSize * a->count);
				dispose(a->items);
			}
			a->items = items;
		} else
			return 0;
	}
	return 1;
}
