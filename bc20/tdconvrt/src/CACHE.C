/* opts: -mm -O -d */
/*
 * The input and the temporary file go through this cache. The far memory that is left over keeps their
 * blocks of 512 bytes, the last used first.
 */
#include <stdio.h>
#include <io.h>
#include <dos.h>
#include <mem.h>
#include "TDCONVRT.H"

#define BLOCK_SIZE	512
#define BLOCK_SHIFT	9
#define FEWEST		4		/* giveUpBlock() leaves so many blocks */
#define FEWEST_PARAGRAPHS	0x100		/* with less memory the program does not start */
#define KEEP_FREE	0x40		/* paragraphs that initCache() does not use */

struct BLOCK {
	char data[BLOCK_SIZE];
	struct BLOCK far *next;
	union {
		struct {
			int number;	/* in the file */
			int file;	/* -1 when it has none */
		} s;
		void far *both;
	} id;
	char changed;
};

struct BLOCK far *first = 0;
char transfer[BLOCK_SIZE];		/* DOS reads and writes here */

/* makes a block the first in the list, as the last one used */
static void near pascal toFront(struct BLOCK far *block)
{
	struct BLOCK far *b;
	struct BLOCK far *before;

	if (block != first) {
		for (b = first; b != block; b = b->next)
			before = b;
		before->next = b->next;
		b->next = first;
		first = b;
	}
}

/* bug: does not notice a full disk */
static void near pascal writeBlock(struct BLOCK far *block)
{
	if (block->changed) {
		farMemmove(transfer, block->data, BLOCK_SIZE);
		lseek(block->id.s.file, (long)block->id.s.number << BLOCK_SHIFT, SEEK_SET);
		write(block->id.s.file, transfer, BLOCK_SIZE);
		block->changed = 0;
	}
}

/* NULL when it is not in memory. The first block is then the one to read it into. */
struct BLOCK far *findBlock(register int file, register int number)
{
	struct BLOCK far *b;
	struct BLOCK far *before;

	for (b = first, before = 0; b; before = b, b = b->next)
		if (b->id.s.number == number && b->id.s.file == file) {
			toFront(b);
			return first;
		}
	toFront(before);
	if (first->changed)
		writeBlock(first);
	first->id.both = MK_FP(file, number);
	return 0;
}

/* n more empty blocks, or as many as there is memory for */
static void near pascal addBlocks(register unsigned n)
{
	struct BLOCK far *b;

	while (n--) {
		if ((b = tryFarAllocate(sizeof *b)) == 0)
			break;
		b->changed = 0;
		b->id.s.file = -1;
		b->next = first;
		first = b;
	}
}

/* writes what has to be written and gives up the memory */
void endCache(void)
{
	struct BLOCK far *b;

	for (b = first; b; b = b->next) {
		if (b->id.s.file != -1)
			writeBlock(b);
		farRelease(b);		/* bug: b->next is read after this */
	}
}

/* writes what is changed of a file, and forgets its blocks */
void flushFile(register int file)
{
	struct BLOCK far *b;

	for (b = first; b; b = b->next)
		if (b->id.s.file == file) {
			writeBlock(b);
			b->id.s.file = -1;
		}
}

/* its name, for a message */
char *pascal fileName(register int file)
{
	if (file == inFile)
		return inName;
	if (file == outFile && !outIsTemporary)
		return outName;
	return "temporary work file";
}

/* makes a block the first, and reads it when it is not in memory */
static void near pascal readBlock(register int file, int number)
{
	register int n;

	if (findBlock(file, number) == 0) {
		lseek(first->id.s.file, (long)first->id.s.number << BLOCK_SHIFT, SEEK_SET);
		if ((n = read(first->id.s.file, transfer, BLOCK_SIZE)) != BLOCK_SIZE) {
			if (n < 0)
				fatal("Error reading from file: %s", fileName(file));
			setmem(transfer + n, BLOCK_SIZE - n, 0);
		}
		farMemmove(first->data, transfer, BLOCK_SIZE);
	}
}

/* N is at most BLOCK_SIZE */
void cachedRead(int file, unsigned long offset, void *to, register int n)
{
	register int left;		/* in the block, from the offset on */
	int number;
	int at;
	int twoBlocks;

	asm mov	dx, word ptr offset + 2
	asm mov	ax, word ptr offset
	asm mov	bx, BLOCK_SIZE
	asm div	bx
	asm mov	number, ax
	asm mov	at, dx
	twoBlocks = (left = BLOCK_SIZE - at) < n;
	readBlock(file, number);
	farMemmove(to, first->data + at, twoBlocks ? left : n);
	if (twoBlocks) {
		readBlock(file, number + 1);
		farMemmove((char *)to + left, first->data, n - left);
	}
}

/* n is at most the size of a block, so that no more than two are touched */
void cachedWrite(int file, long offset, void *from, register int n)
{
	register int left;
	int number;
	int at;
	int twoBlocks;

	number = offset / BLOCK_SIZE;
	at = offset % BLOCK_SIZE;
	twoBlocks = (left = BLOCK_SIZE - at) < n;
	readBlock(file, number);
	farMemmove(first->data + at, from, twoBlocks ? left : n);
	first->changed = 1;
	if (twoBlocks) {
		readBlock(file, number + 1);
		farMemmove(first->data, (char *)from + left, n - left);
		first->changed = 1;
	}
}

/* takes the memory that is free now */
void initCache(void)
{
	register unsigned size;		/* in paragraphs */

	/* so much cannot be had: DOS returns the size of the largest free block */
	if ((size = allocmem(0xFFFF, 0)) > FEWEST_PARAGRAPHS)
		addBlocks((size - KEEP_FREE) >> (BLOCK_SHIFT - 4));
	else
		fatal(noFarMemory);
}

/* gives the last block's memory to farAllocate() */
void giveUpBlock(void)
{
	struct BLOCK far *b;
	struct BLOCK far *before;
	register unsigned n;

	b = first;
	before = 0;
	n = 0;
	while (b->next) {
		before = b;
		b = b->next;
		n++;
	}
	if (n > FEWEST) {
		writeBlock(b);
		farRelease(b);
		before->next = 0;
	} else
		fatal(noFarMemory);
}
