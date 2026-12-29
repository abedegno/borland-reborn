/* TEXTLIST.H: long texts kept in blocks that are linked. The list is the handle of its first block, 0 for an empty one */
#ifndef TEXTLIST_H
#define TEXTLIST_H

struct textBlock {
	int next;		/* handle of the next block, or 0 */
	int end;		/* offset after the last character; takeOutputAt() takes from it what it has taken, and frees the block
				   when no more is left than the header */
	int start;		/* offset of the first one that nobody has taken yet */
};				/* the characters follow */

/* the first three are 0 when there is no memory. POOL and TO are the segment word of a block of the heap */
extern int appendOutputList(int *list, unsigned far *pool, unsigned size);
extern char far *extendOutputList(int *list, int size);				/* the place for SIZE characters, segment = handle */
extern int allocTextBlock(int size);
extern int takeOutputAt(int *list, unsigned far *to, unsigned size, unsigned offset);	/* how many it could take */
extern int takeOutput(int *list, unsigned far *to, unsigned size);
extern char far *detachFirstBlock(int *list);					/* the first block, out of the list; segment = handle */
extern void clearOutputList(int *list);

#endif
