/* target: ovr184 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 59 at 0000 */
/* TEXTLIST.C: long texts in linked blocks: a text on its way from one window into another (movedBlockText, EDITOR.H), as the lines of the
   message window for the clipboard, and the notes of a project between its file and their window */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "TEXTLIST.H"

#define NO_BLOCK	(-1)
#define LARGEST_BLOCK	32000
#define HEADER		((int)sizeof(struct textBlock))
#define BLOCK(handle)	((struct textBlock far *)handleAddress(handle))

/* an empty block for SIZE bytes, or 0 */
int allocTextBlock(int size)
{
	int block;
	struct textBlock far *p;

	if ((block = allocHandle(size + HEADER)) == NO_BLOCK) return 0;
	p = BLOCK(block);
	p->end = HEADER;
	p->start = HEADER;
	p->next = 0;
	return block;
}

/* SIZE bytes from the start of the block *POOL go to the end of the list, into its last block or a new one. Gives SIZE, or 0 when
   there is no memory. With SIZE 0 it only makes the list.
   The text is put at the offset `end', which takeOutputAt() lowers with each part that it takes: this holds only as long as nothing
   has been taken from the last block (read, not run: whether a caller appends after it has taken a part is not followed) */
int appendOutputList(int *list, unsigned far *pool, unsigned size)
{
	int block = *list;

	if (!block) {
		if ((*list = block = allocTextBlock(size)) == 0) return 0;
	} else {
		int other;

		while (BLOCK(block)->next) {
			other = block;
			block = BLOCK(block)->next;
			unlockHandle(other);
		}
		if (BLOCK(block)->end + size > LARGEST_BLOCK) {
			if ((other = allocTextBlock(size)) == 0) return 0;
			BLOCK(block)->next = other;
			block = other;
		}
	}
	if (resizeHandle(block, BLOCK(block)->end + size)) return 0;
	RTL_MEMMOVE(ADDRESS(FP_SEG(BLOCK(block)), (unsigned)BLOCK(block)->end), ADDRESS(*pool, 0), size);
	BLOCK(block)->end += size;
	unlockHandle(block);
	return size;
}

/* Up to SIZE bytes from the front of the list go to the block *TO, from OFFSET on; gives how many. What is taken leaves the list, and
   blocks that are empty are freed. The only callers are takeOutput(), with the offset 0, and this function itself for the rest from
   the next block.
   bug (seen by running): that call passes PART, not OFFSET + PART. The two are the same for the second block, but text from a third one is
   put too low, over that of the second. It takes three small blocks: a project file made by hand had its notes in three sections */
int takeOutputAt(int *list, unsigned far *to, unsigned size, unsigned offset)
{
	struct textBlock far *p;
	int old;
	int block, part;

	if (!list) return 0;
	block = *list;
	while (block && (p = BLOCK(block))->end <= HEADER) {
		old = block;
		block = p->next;
		freeHandle(old);
	}
	*list = block;
	if (!block) return 0;
	part = p->end - sizeof(struct textBlock);
	part = size > part ? part : size;
	RTL_MEMMOVE(ADDRESS(*to, offset), ADDRESS(FP_SEG(p), (unsigned)p->start), part);
	if (((p = BLOCK(block))->end -= part) <= HEADER) {
		old = block;
		block = p->next;
		freeHandle(old);
		*list = block;
	} else {
		p->start += part;
		unlockHandle(block);
	}
	size -= part;
	if (size) return part + takeOutputAt(list, to, size, part);
	return part;
}

/* up to SIZE bytes from the front of the list, to the start of the block *TO; gives how many */
int takeOutput(int *list, unsigned far *to, unsigned size)
{
	return takeOutputAt(list, to, size, 0);
}

/* frees all blocks; the list is empty */
void clearOutputList(int *list)
{
	int block, next;

	if (list) {
		block = *list;
		while (block) {
			next = BLOCK(block)->next;
			freeHandle(block);
			block = next;
		}
		*list = 0;
	}
}

/* The first block leaves the list and is the caller's: its handle as the segment, and the offset of its text. The list must not
   be empty */
char far *detachFirstBlock(int *list)
{
	int block;

	if (list) {
		block = *list;
		*list = BLOCK(block)->next;
		unlockHandle(block);
		return MK_FP(block, HEADER);
	}
	return 0;
}

/* A new block of SIZE bytes at the end of the list, counted as full; the caller fills it. Gives its handle as the segment, and the
   offset of the text; 0 when there is no memory */
char far *extendOutputList(int *list, int size)
{
	int block, other;

	if (!list) return 0;
	block = *list;
	if (!block) {
		if ((*list = block = allocTextBlock(size)) == 0) return 0;
	} else {
		while ((other = BLOCK(block)->next) != 0) {
			unlockHandle(block);
			block = other;
		}
		other = block;
		if ((block = allocTextBlock(size)) == 0) return 0;
		BLOCK(other)->next = block;
	}
	BLOCK(block)->end += size;
	return ADDRESS((unsigned)block, (unsigned)BLOCK(block)->start);
}
