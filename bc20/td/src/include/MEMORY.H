/* MEMORY.H: memory: blocks in DGROUP and far ones (MEMORY.C), and far strings, blocks and files (FARMEM.C) */
#ifndef MEMORY_H
#define MEMORY_H

/* ---- memory (MEMORY.C) */
void * far pascal newZeroed(unsigned size);
void * far pascal newBlock(unsigned size);
int far pascal dispose(void *block);
int far pascal enoughMemory(int size);
int far haveMemory(void);
void far * far newFarBlock(unsigned long size);		/* MEMORY.C */
void far freeLostMemory(void);
extern void far *startOfHeap;		/* MEMORY.C: the symbols and everything else that is not in DGROUP begin here */
void far startFarBlocks(void);
void far disposeFarBlocks(void);
#ifdef TDW
void far freeFarBlock(void far *block);	/* MEMORY.C: farfree(), but 0 ends the debugger with "Null far free" */
#else
#define freeFarBlock	farfree		/* the library's; TD286.EXE has one of its own in MEMORY.C, which ends the debugger for 0 */
#endif
int far largestDosBlock(void);
unsigned far freeMemory(void);		/* NEARHEAP.ASM: what malloc() can still give */
#ifdef TD286
#define memoryMessageShows memoryBoxUp	/* match: the name that puts it in its place there */
#endif
extern char memoryMessageShows;
extern void far *_brklvl;		/* the library's: where the far heap ends now */

/* ---- far memory and files (FARMEM.C) */
int far pascal farStrcmp(char far *a, char far *b);
int far pascal farStrlen(char far *s);
int far pascal farMemcmp(void far *a, void far *b, int n);
void far pascal farStrcpy(char far *to, char far *from);
void far pascal farMemmove(void far *to, void far *from, unsigned n);
void far pascal fillWords(void *to, int value, unsigned n);
void far pascal farFillWords(void far *to, int value, unsigned n);
void far pascal farMemset(void far *to, char value, unsigned n);
int far pascal farRead(int file, void far *to, long n);
int far pascal farWrite(int file, void far *from, long n);

#endif
