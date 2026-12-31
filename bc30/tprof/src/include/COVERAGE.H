/* COVERAGE.H: the coverage analysis of Turbo Profiler 3.0: which blocks of the program have been reached. A block is known by its
   number in the symbol table, from 1 */
#ifndef COVERAGE_H
#define COVERAGE_H

#include "AREAS.H"
#include "SYMTAB.H"
#include "WINDOWS.H"

#define blockTotal	debugExtra.coverageOffsets

/* gets each block's number, where it begins, and what the caller of the walk has for it. 0: do not go on */
typedef int (far *blockVisitor)();

/* ---- BLKCOUNT.C: the counts. AREALIST.C has the memory for them */
extern unsigned char countBits;		/* the size of each count: 1, 8 or 16 */
extern unsigned mostCount;		/* a block that was reached so often is done: its INT 3 goes */

int far pascal hasUnreachedBlock(address *at, unsigned length);
unsigned far blockCount(unsigned block);	/* how often it was reached */
int far countBlock(unsigned block);		/* 1: that is enough, and the INT 3 can be taken away */
int far plantBlock(int block, address *at);	/* a blockVisitor, as the next */
int far liftUnlessDone(int block, address *at);
void far clearBlockCounts(void);
int far isBlockDone(int block);			/* reached so often that it is not counted any more */
char far byteOfBlock(int block);		/* the program's, where the INT 3 is */
void far liftBlock(int block, address *at);	/* puts the program's byte back */
unsigned far mostHits(void);			/* how often the block was reached that was reached most */
void far numberBlocks(int first, int count);
void far pascal setByteOfBlock(int block, char c);
void far sortBlocks(int count);
unsigned far blockInOrder(int place);		/* from 1 */

/* ---- BLOCKS.C: finding blocks in the symbol table */
unsigned far blocksOfProgram(void);
int far pascal visitBlocksOfModule(int module, blockVisitor visit, void *context);	/* 0 when VISIT gave that */
int far pascal visitBlocksFrom(int module, unsigned first, blockVisitor visit, void *context);	/* the same from block FIRST on */
int far pascal blockAt(address *at, int next);	/* the number of the block that AT is in, or with NEXT the first one that does not
						   begin before it. AT becomes where it begins. 0: there is none */
int far blocksInModule(int module);
void far pascal countBlocksOfRoutine(address *at, unsigned *blocks, unsigned *reached);
void far findShownGlobals(void);		/* for the next three: which global routines the window has */
int far shownGlobal(unsigned number);		/* the symbol of routine NUMBER of these; 0: there are not so many */
int far countShownGlobals(void);
int far pascal shownRoutine(unsigned number, int *module);	/* the same for all routines; MODULE becomes 0 for a global one */
int far routinesCountedIn(int module);

void far pascal printCoverage(window *w);	/* the first of ovr149's functions */

/* ---- COVERWIN.C: the Coverage window. The upper pane says which modules are looked at, the lower one shows their blocks, routines or
   themselves */
extern char staleCoverage;		/* the window has to count again */
int far pascal newCoverageWindow(place *size, int height);	/* 0 when there is no memory for it. SIZE can be 0; with a HEIGHT below 0 it
								   takes half the screen */
int far hasBlocks(void);		/* 0, and a message, when the program was not linked for this */
int far placeOfModule(int module);	/* among those that are looked at, from 1, or 0 */
void far coverModule(int module);	/* looks at this one alone; 0: at all */
int far pascal selectedBlockAddress(window *w, address *to);	/* of the selected line; 0 when there is none */
int far setMostCount(unsigned most);	/* 1 when the memory for the counts has to be another */
void far selectBlockAt(address *at);
void far findMostHits(void);		/* after a run: the bars have to be drawn anew */

/* its panes */
void far showCoverageSpecs(window *w, int what);
void far showCoverage(window *w, int what);
int far specKeyPressed(window *w, int key);
int far coverageKeyPressed(window *w, int key);
int far markSpec(window *w, int what);
int far markCoverageLine(window *w, int what);
void far disposeCoverage(window *w);
void far placeCoveragePanes(window *w);
char * far specLine(int n);
int far countSpecs(void);
int far findUnreachedBlock(int block, address *at, address *to);	/* a blockVisitor, as findShownBlock() */
void far pascal unreachedAddress(unsigned number, address *to);	/* where block NUMBER of those begins that were never reached */
char * far pascal unreachedLine(int n);
int far findShownBlock(int block, address *at, address *to);
void far pascal shownBlockAddress(unsigned number, address *to);	/* the same for all blocks of the modules */
char * far coverageLine(int n, window *w);
int far countCoverageLines(void);

/* printing, and the files .tfa. Their records are: */
#define AR_COVERAGE		0x9000	/* empty: these begin */
#define AR_COVERAGE_SPEC	0x9001	/* a coverageSpec */
#define AR_COVERAGE_MOST	0x9002	/* mostCount */
#define AR_COVERAGE_END		0x9003	/* empty */
void far pascal printCoverage(window *w);
int far pascal readCoverageSpecs(int file);	/* 1 when something was wrong */
int far pascal saveCoverageSpecs(int file);	/* 1 when it went well */

/* the counts for the window */
void far pascal visitBlocks(blockVisitor visit, void *context);	/* those of all modules that are looked at */
int far specCount(void);
void far refreshCoverage(void);		/* counts again, when something has changed */

#endif
