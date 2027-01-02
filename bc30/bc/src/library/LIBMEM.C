/* in 3.0: 68 at 0A5D */
/* cc in 3.0: BC20 */
/* opts in 3.0: -mm -2 -p -Y- -O -Z -d- -y */
/* LIBMEM.C: the librarian's memory. It is taken from the handles of the IDE in parts of nearly 64 KB, and everything that is left is given back at the end.
   A part is a chain of blocks in the order of their addresses; each begins with a struct block, whose addresses are offsets in the part. */
#include <dos.h>
#include "LIBRARY.H"

/* nothing reads these three */
static unsigned allocations = 0;
static unsigned releases = 0;
static unsigned lastOperation = 0;
#define RELEASED	1
#define ALLOCATED	2

struct block {
	unsigned next;			/* 0: the last one */
	unsigned previous;		/* 0: the first one */
	unsigned size;			/* with this struct, for a block in use; odd: the block is free */
};
#define FREE		1

#define PART_SIZE	0xFFDC
#define MOST_PARTS	1500

static unsigned parts;			/* a handle: the handles of the parts, and a 0 behind them */

/* stops in the debugger when a block reaches into the next one */
#define CHECK(b)	if ((b)->next && (b)->size > (b)->next - FP_OFF(b)) geninterrupt(3)

/* a new part with one free block: its handle. The first 6 bytes stay empty */
static unsigned near newPart(void)
{
	unsigned handle;
	void far *part;
	struct block far *b;

	handle = allocHandle(PART_SIZE);
	part = fixHandle(handle);
	RTL_MEMSET(part, 0, 2 * sizeof(struct block));
	b = part;
	b++;
	b->size = PART_SIZE - 2 * sizeof(struct block) + 5;
	return handle;
}

/* Makes a block free, and one with its neighbours that are free.
   bug (read, not run): the block behind does not learn that the one before it is another now. */
static void near release(void far *memory)
{
	struct block far *b;
	struct block far *previous = NULL;
	struct block far *next = NULL;

	b = (struct block far *)memory - 1;
	if (b->previous) previous = MK_FP(FP_SEG(memory), b->previous);
	if (b->next) next = MK_FP(FP_SEG(memory), b->next);
	if (previous && previous->size & FREE) {
		previous->next = b->next;
		previous->size += b->size;
		b = previous;
	}
	if (next && next->size & FREE) {
		b->next = next->next;
		b->size += next->size;
	}
	if (!(b->size & FREE)) b->size--;
}

/* SIZE bytes, with the struct, of the part HANDLE: its memory, or NULL */
static void far *near takeFrom(unsigned handle, unsigned size)
{
	struct block far *b;
	struct block far *rest;
	struct block far *other = NULL;

	b = handleAddress(handle);
	b++;
	while (b) {
		if (b->next) {
			if (b->previous > b->next) geninterrupt(3);
			if (b->next == FP_OFF(b)) geninterrupt(3);
			if (b->size > b->next - FP_OFF(b)) geninterrupt(3);
		}
		if (b->size & FREE && b->size > size) {
			if (b->size - size < 32) {		/* too little would be left */
				b->size--;
				return b + 1;
			}
			rest = (struct block far *)((char far *)b + size + 1);
			rest->size = b->size - size - 2;
			rest->next = b->next;
			rest->previous = FP_OFF(b);
			b->size = size;
			b->next = FP_OFF(rest);
			if (rest->next) {
				other = MK_FP(FP_SEG(rest), rest->next);
				other->previous = FP_OFF(rest);
			}
			CHECK(b);
			CHECK(rest);
			if (other) CHECK(other);
			if (b->previous) {
				other = MK_FP(FP_SEG(b), b->previous);
				if (other->size > other->next - FP_OFF(other)) geninterrupt(3);	/* OTHER has a next one: B */
			}
			return b + 1;
		}
		if (b->next) b = MK_FP(FP_SEG(b), b->next);
		else b = NULL;
	}
	return NULL;
}

/* the same from any part, or from a new one */
static void far *near take(unsigned size)
{
	void far *memory = NULL;
	unsigned far *part;

	part = handleAddress(parts);
	size += sizeof(struct block);
	while (!memory) {
		memory = takeFrom(*part, size);
		if (!memory) {
			part++;
			if (!*part && !(*part = newPart())) libraryMessage(ERROR, LM_NO_MEMORY);
		}
	}
	return memory;
}

void startMemory(void)
{
	unsigned far *part;

	parts = allocHandle(MOST_PARTS * sizeof(unsigned));
	if (parts == NO_HANDLE) libraryMessage(ERROR, LM_NO_MEMORY);
	part = handleAddress(parts);
	RTL_MEMSET(part, 0, MOST_PARTS * sizeof(unsigned));
	*part = newPart();
}

void endMemory(void)
{
	unsigned far *part;

	for (part = handleAddress(parts); *part; part++) freeHandle(*part);
	freeHandle(parts);
}

/* only for a block that getMemory(, THE_MOST) made: the same block while SIZE fits into it, else NULL */
void far *growMemory(void far *block, unsigned size)
{
	if (size < 0xE9FC) return block;
	return NULL;
}

void far *getMemory(unsigned size, char kind)
{
	void far *memory;

	if (kind == THE_MOST) return take(0xFFC4);
	if (size & 1) size++;
	memory = take(size);
	if (kind == ZEROED) RTL_MEMSET(memory, 0, size);
	allocations++;
	lastOperation = ALLOCATED;
	return memory;
}

void freeMemory(void far *block)
{
	release(block);
	releases++;
	lastOperation = RELEASED;
}
