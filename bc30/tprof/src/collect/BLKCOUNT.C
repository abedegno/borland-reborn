/* tprof bc30: ovr097 */
/* opts: -mm -O -d -Y -Z */
/* BLKCOUNT.C: the coverage analysis: how often each block of the program was reached, and the INT 3 at its beginning.

   A block is a piece of code that runs from its first to its last instruction, whatever happens. The symbol table has where each
   one begins, and its number here is the one that it has there, from 1. A count is one bit, a byte or a word (countBits), as
   large as mostCount needs. When a block was reached that often its INT 3 goes, so that the program is not stopped there again */
#include "AREALIST.H"
#include "BREAKS.H"
#include "CLIB.H"
#include "CONFIG.H"
#include "COVERAGE.H"
#include "OVERLAYS.H"
#include "PROGRAM.H"
#include "TIMES.H"

#define WORD_COUNTS	((unsigned far *)blockCounts)

unsigned far blockCount(unsigned block)
{
	unsigned bits;

	switch (countBits) {
	case 16:
		return WORD_COUNTS[block];
	case 8:
		return blockCounts[block];
	}
	bits = blockCounts[block / 8];
	bits >>= block & 7;
	return bits & 1;
}

int far countBlock(unsigned block)
{
	int bit;

	switch (countBits) {
	case 16:
		return ++WORD_COUNTS[block] == mostCount ? 1 : 0;
	case 8:
		return ++blockCounts[block] == mostCount ? 1 : 0;
	}
	bit = 1;
	bit <<= block & 7;
	blockCounts[block / 8] |= bit;
	return 1;
}

int far isBlockDone(int block)
{
	return blockCount(block) == mostCount ? 1 : 0;
}

int far plantBlock(int block, address *at)
{
	address here;

	if (!isBlockDone(block)) {
		here = *at;
		if (adjustSegment(&here.segment)) {
			blockBytes[block] = readByte(&here);
			if (plantedOne())
				writeByte(&here, INT3);
		}
	}
	return 1;
}

char far byteOfBlock(int block)
{
	return blockBytes[block];
}

void far pascal setByteOfBlock(int block, char c)
{
	blockBytes[block] = c;
}

void far liftBlock(int block, address *at)
{
	address here;

	here = *at;
	if (adjustSegment(&here.segment))
		writeByte(&here, blockBytes[block]);
}

/* the others have no INT 3 any more */
int far liftUnlessDone(int block, address *at)
{
	if (!isBlockDone(block))
		liftBlock(block, at);
	return 1;
}

void far clearBlockCounts(void)
{
	if (profileMode == MODE_COVERAGE && blockCounts)
		farMemset(blockCounts, 0, (long)blockTotal * countBits / 8 + 1);
}

/* the greatest of all counts; 0 when they have only one bit, for which nothing is drawn. So the look at countBits in the loop is
   always in vain */
unsigned far mostHits(void)
{
	unsigned most = 0;
	unsigned block;
	unsigned count;

	if (countBits != 1)
		for (block = 1; block <= blockTotal; block++)
			if (countBits == 1) {
				if (blockCount(block)) {
					most = 1;
					break;
				}
			} else {
				count = countBits == 16 ? WORD_COUNTS[block] : blockCounts[block];
				if (count > most)
					most = count;
			}
	return most;
}

/* 1 when one of the LENGTH bytes from AT on begins a block that was never reached */
int far pascal hasUnreachedBlock(address *at, unsigned length)
{
	address here;
	unsigned end;
	int block;

	if (length) {
		here = *at;
		end = here.offset + length;
		for (;;) {
			block = blockAt(&here, 1);
			if (!block || here.offset >= end)
				break;
			if (!blockCount(block))
				return 1;
			here.offset++;
		}
	}
	return 0;
}

/* ---- the blocks by their counts */

/* writes the numbers of the COUNT blocks behind FIRST into blockOrder. countShownBlocks() does that for one module after the other.
   bugs (read, not run): each of them begins at the start of blockOrder, over the last one, so that with several modules the window
   shows only some of the blocks in this order; and there is one number too many */
void far numberBlocks(int first, int count)
{
	unsigned far *to = blockOrder;
	unsigned n;

	count = first + count + 1;
	for (n = first + 1; n <= count; n++, to++)
		*to = n;
}

/* for farQuickSort(): the one that was reached most often comes first */
int far compareBlockCounts(unsigned far *a, unsigned far *b)
{
	return blockCount(*b) - blockCount(*a);
}

/* sorts the first COUNT blocks of blockOrder, unless none was reached yet */
void far sortBlocks(int count)
{
	int left;
	char far *p;

	left = (long)blockTotal * countBits / 8 + 1;
	p = blockCounts;
	while (left-- && !*p++)
		;
	if (left != -1)
		farQuickSort(blockOrder, count, sizeof(unsigned), (farComparison)compareBlockCounts);
}

unsigned far blockInOrder(int place)
{
	return *(blockOrder + place - 1);
}
