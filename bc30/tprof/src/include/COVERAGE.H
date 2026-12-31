/* COVERAGE.H: the coverage analysis of Turbo Profiler 3.0: which blocks of the program have been reached */
#ifndef COVERAGE_H
#define COVERAGE_H

#include "WINDOWS.H"

/* ---- BLKCOUNT.C: the counts. Blocks are numbered from 1; AREALIST.C has the memory */
extern unsigned blockTotal;
extern unsigned char countBits;		/* the size of each count: 1, 8 or 16 */
extern unsigned mostCount;		/* a block that was reached so often is done: its INT 3 goes */
extern unsigned char far *blockCounts;
extern unsigned char far *blockBytes;	/* the program's byte where the INT 3 is */
extern unsigned far *blockOrder;	/* numbers of blocks, as sortBlocks() has put them */

int far plantBlock(int block, address *at);	/* these two are for visitBlocks() */
int far liftUnlessDone(int block, address *at);

/* ---- walks through the blocks. VISIT gives 0 when it is not to go on */
typedef int (far *blockVisitor)(int block, address *at);
void far pascal visitBlocks(blockVisitor visit, int unused);		/* those of all modules that have areas */
int far pascal visitBlocksOfModule(int module, blockVisitor visit, int unused);

/* ---- the Coverage window */
extern char staleCoverage;		/* the Coverage window has to count again */
int far pascal newCoverageWindow(place *size, int tile);	/* 0 when there is no memory for it; SIZE can be 0 */
int far pascal blockAt(address *at, int planted);	/* the number of the block that begins there; 0: none does */
int far countBlock(int block);			/* 1: that is enough, and the INT 3 can be taken away */
char far byteOfBlock(int block);		/* the program's, where the INT 3 is */
void far pascal setByteOfBlock(int block, char c);
void far liftBlock(int block, address *at);	/* puts the program's byte back */
void far findMostHits(void);		/* how often the block was reached that was reached most */

#endif
