/* target: ovr137 */
/* opts: -mm -O -d -Y -Z */
/* also at: 0000 0072 */
/* PASFUNC.C: functions of Turbo Pascal that expressions have: MemAvail, MaxAvail, Succ and Pred; and the check of ranges */
#include "TD.H"
#include "E1.H"
#include "A2.H"
#include "A4.H"
#include "E8.H"
#include "E3.H"
#include "E2.H"
#include "E4.H"
#include "E5.H"

/* Turbo Pascal's heap grows up from HeapOrg to HeapPtr. The list of free blocks lies at the other end and grows down: it
   begins at FreePtr and ends at the end of the segment, so the offset 0 means that it is empty */
typedef struct {
	address start, end;		/* the end is the first address behind the block */
} freeBlock;
#define SEGMENT_PARAGRAPHS	0x1000	/* of 64K */

typedef void (near pascal *blockVisitor)(address *at);

static address found;			/* 979Ch: not an address but a size: paragraphs, and bytes up to 15 */

/* adds the size of the free block at *AT to `found' */
static void near pascal addBlock(register address *at)
{
	found.segment += wordAt(at->segment, at->offset + 6) - wordAt(at->segment, at->offset + 2);
	if ((int)(found.offset += wordAt(at->segment, at->offset + 4)) > 16) {
		found.offset -= 16;
		found.segment++;
	}
	if ((int)(found.offset -= wordAt(at->segment, at->offset)) < 0) {
		found.offset += 16;
		found.segment--;
	}
}

/* makes `found' the size of the free block at *AT when that is larger */
static void near pascal keepLargest(register address *at)
{
	address size;

	if ((size.segment = wordAt(at->segment, at->offset + 6) - wordAt(at->segment, at->offset + 2)) >= found.segment) {
		/* bug: the number has no sign, so this is never true, and a block whose end has the smaller offset comes out
		   64K larger than it is (read, not run) */
		if ((size.offset = wordAt(at->segment, at->offset + 4) - wordAt(at->segment, at->offset)) < 0) {
			size.offset += 16;
			size.segment--;
		}
		if (size.segment > found.segment || size.segment == found.segment && size.offset > found.offset)
			found = size;
	}
}

/* the room between the end of the heap and the list of free blocks, and then VISIT for each block of the list. Gives `found'
   in bytes, 0 when the program is not one of Turbo Pascal */
static long near pascal visitHeap(register blockVisitor visit)
{
	address at, heapEnd, free, blocks;
	register unsigned least;		/* bytes that the program wants to keep between the two */

	found.segment = found.offset = 0;
	if (lookInSystemName(&at, "FREEMIN") != -1) {
		least = readWord(&at);
		if (lookInSystemName(&at, "HEAPPTR") != -1) {
			readBlock(&heapEnd, &at, sizeof(address));
			if (lookInSystemName(&at, "FREEPTR") != -1) {
				readBlock(&free, &at, sizeof(address));
				blocks = free;
				if (free.offset == 0) {
					if (free.segment != 0) {
						blocks.segment += SEGMENT_PARAGRAPHS;
						if (least == 0)
							free.segment += SEGMENT_PARAGRAPHS;
						else
							free.offset -= least;
					}
				} else if (free.offset > least)
					free.offset -= least;
				else
					free.offset = 0;
				free.segment += free.offset >> 4;
				free.offset &= 15;
				if (heapEnd.segment <= free.segment) {
					found.segment = free.segment - heapEnd.segment;
					if ((int)(found.offset = free.offset - heapEnd.offset) < 0) {
						if (found.segment) {
							found.segment--;
							found.offset += 16;
						} else
							found.segment = found.offset = 0;
					}
				}
				for (free = blocks; free.offset; free.offset += sizeof(freeBlock))
					visit(&free);
			}
		}
	}
	return ((unsigned long)found.segment << 4) + found.offset;
}

/* MemAvail: all that is free */
long far freeMemory(void)
{
	return visitHeap(addBlock);
}

/* MaxAvail: the largest free block */
long far largestFreeBlock(void)
{
	return visitHeap(keepLargest);
}

/* 1 when N is a value of TYPE.
   bug: when rangeValues() does not know the type, N is compared with variables that have no value (read, not run) */
int far pascal isInRange(register int type, long n)
{
	long first, count;

	/* match: the UL makes the compiler subtract 1; with 1 it adds -1 */
	if (rangeValues(type, &first, &count) && n < first || n > (long)(first + count - 1UL))
		return 0;
	return 1;
}

/* Succ and Pred, by OP: P gets the next or the previous value */
void far pascal stepValue(register node *p, register int op)
{
	long count, first;

	if (rangeValues(p->type, &first, &count)) {
		if (op == OP_PRED) {
			p->v.n--;
			return;
		}
		if (op == OP_SUCC) {
			p->v.n++;
			return;
		}
	}
	noteMistakeOnce(ERROR_WITH_INTEGER);
}
