/* in 3.0: 52 at 0000 */
/* opts in 3.0: -y */
/* POOLS.C: pools: blocks of data that are known by their number. In 2.0 these functions are in PROJITEM.C, which has the description; 3.0 takes them
   apart, and tells the caller when a pool cannot grow any further */
#include <dos.h>
#include "VERSION.H"
#include "NAMES30.H"
#include "RTL.H"
#include "HEAP.H"
#include "OVL.H"
#include "IDEMEM.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "PROJECT.H"

#define LEAST_ROOM	6
#define FREE		0xFFFF
#define FIRST_SIZE	1024		/* bytes of a new pool */
#define MORE_ROOM	256
#define NO_OFFSET	0xFFF0		/* above every offset, and the largest size */
#define AT(p, offset)		ADDRESS(FP_SEG(p), (unsigned)(offset))		/* the pool is locked at p */

/* adds a place at the end and returns the offset */
unsigned pushPlace(unsigned pool, unsigned offset)
{
	unsigned far *p = (unsigned far *)handleAddress(pool);

	++p[0];
	p[p[0]] = offset;
	return offset;
}

/* takes the last place away, and the free ones before it, and returns its offset: the lowest. The caller pushes the new lowest offset */
unsigned popLowestOffset(unsigned pool)
{
	unsigned offset;
	unsigned far *p = (unsigned far *)handleAddress(pool);

	offset = p[p[0]];
	p[0]--;
	while (offset == FREE) {
		offset = p[p[0]];
		p[0]--;
	}
	return offset;
}

/* the data up to `from` have moved. Of the distance only the low word counts, so that it can be below 0 */
void shiftAllPlaces(unsigned pool, unsigned from, long distance)
{
	unsigned far *p = (unsigned far *)handleAddress(pool);
	unsigned i;

	for (i = p[0]; p[i] != 0; i--)
		if (p[i] > 0 && p[i] <= from) p[i] += distance;
}

/* a free place, or a new one, for an offset */
unsigned findEmptySlot(unsigned pool, unsigned offset)
{
	unsigned i;
	unsigned far *p = (unsigned far *)handleAddress(pool);

	for (i = p[0]; p[i] != 0; i--)
		if (p[i] == FREE) {
			p[i] = offset;
			return i;
		}
	pushPlace(pool, offset);
	return *(unsigned far *)handleAddress(pool);
}

/* copies the data into a pool and returns their place, or 0 when a block cannot hold them; makes the pool when there is none, and enlarges it when
   places and data meet. Without data there is only the room for them */
unsigned putIntoData(unsigned *pool, void far *data, unsigned size)
{
	unsigned oldSize, lowest;
	char far *base;
	unsigned far *p;
	unsigned handle;
	char owner;

	if (*pool == 0) {
		owner = GET_DEFAULT_OWNER_TAG();
		SET_DEFAULT_OWNER_TAG(ideOwner);
		handle = *pool = allocHandle(FIRST_SIZE);
		unlockHandle(handle);
		SET_DEFAULT_OWNER_TAG(owner);
		*(int far *)handleAddress(handle) = 0;
		pushPlace(handle, 0);
		pushPlace(handle, FIRST_SIZE);
	}
	else handle = *pool;
	lowest = popLowestOffset(handle);
	p = (unsigned far *)(base = handleAddress(handle));
	if (p[0] * 2 + size + LEAST_ROOM >= lowest) {
		oldSize = blockSize(handle);
		if ((unsigned long)oldSize + MORE_ROOM > NO_OFFSET) {
			pushPlace(handle, lowest);
			return 0;
		}
		resizeHandle(handle, oldSize + MORE_ROOM);
		p = (unsigned far *)(base = handleAddress(handle));
		RTL_MEMMOVE(AT(p, lowest + MORE_ROOM), AT(p, lowest), oldSize - lowest);
		pushPlace(handle, lowest);
		shiftAllPlaces(handle, oldSize + MORE_ROOM, (long)MORE_ROOM);
		return putIntoData(pool, data, size);
	}
	if (data != 0) RTL_MEMMOVE(base + (lowest - size), data, size);
	oldSize = findEmptySlot(handle, lowest - size);		/* the place: the variable is free here */
	pushPlace(handle, lowest - size);
	return oldSize;
}

/* gives back what is free between the places and the data */
void reducePoolRoom(unsigned pool)
{
	unsigned lowest;
	unsigned far *p;

	if (pool == 0) return;
	lowest = popLowestOffset(pool);
	p = (unsigned far *)handleAddress(pool);
	RTL_MEMMOVE(AT(p, p[0] * 2 + 4), AT(p, lowest), blockSize(pool) - lowest);
	shiftAllPlaces(pool, blockSize(pool), (unsigned long)(p[0] * 2 + 4 - lowest));
	pushPlace(pool, *(unsigned far *)handleAddress(pool) * 2 + 4);
	resizeHandle(pool, blockSize(pool) - (lowest - (p[0] * 2 + 2)));
}

/* frees the data of a place, and moves the lower data over its own */
void releaseData(unsigned pool, unsigned place)
{
	unsigned far *p;
	unsigned next, i;
	unsigned offset;

	if (place == 0 || pool == 0) return;
	p = (unsigned far *)handleAddress(pool);
	if ((offset = p[place]) == FREE) return;
	for (i = p[0] - 1, next = NO_OFFSET; p[i] != 0; i--)
		if (p[i] > offset && p[i] < next && p[i] != FREE) next = p[i];
	if (next == NO_OFFSET) next = blockSize(pool);
	next -= offset;
	RTL_MEMMOVE(AT(p, p[p[0]] + next), AT(p, p[p[0]]), p[place] - p[p[0]]);
	shiftAllPlaces(pool, p[place], (long)next);
	((unsigned far *)handleAddress(pool))[place] = FREE;
}

/* gives a place a larger copy of its data: takes a new place, exchanges the offsets and frees the new one. 1: there is no room */
int growInPool(unsigned pool, unsigned place, unsigned size, unsigned oldSize)
{
	unsigned far *p;
	unsigned new;

	new = putIntoData(&pool, 0L, size);
	if (!new) return 1;
	p = (unsigned far *)handleAddress(pool);
	RTL_MEMMOVE(AT(p, p[new]), AT(p, p[place]), oldSize > size ? size : oldSize);
	size = p[new];
	p[new] = p[place];
	p[place] = size;
	releaseData(pool, new);
	return 0;
}

/* the place *number from the end, or the next one that is used; -1 when there is none */
int nextUsedInPool(unsigned pool, unsigned *number)
{
	unsigned far *p;

	if (pool == 0) return -1;
	++*number;
	p = (unsigned far *)handleAddress(pool);
	if (p[0] - *number > 0) {
		if (p[p[0] - *number] == 0) return -1;
		if (p[p[0] - *number] == FREE) return nextUsedInPool(pool, number);
	}
	return p[0] - *number;
}

/* where the data of a place are */
unsigned offsetInPool(unsigned pool, unsigned place)
{
	unsigned far *p = (unsigned far *)handleAddress(pool);

	return p[place];
}
