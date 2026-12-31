/* SYMLOAD.H: reading the symbol table of a program (SYMLOAD.C).
   The compiler puts the functions of an overlay, and the variables of a file, in the order of a sum over their names. That is
   why some of the names here and in the other headers are odd */
#ifndef SYMLOAD_H
#define SYMLOAD_H

#include "SYMTAB.H"

/* ---- what loadTheTable() gives */
#define SYMBOLS_LOADED	0
#define SYMBOLS_BAD	1		/* "Program has invalid symbol table" */
#define SYMBOLS_NO_ROOM	2
#define SYMBOLS_NO_FILE	3
#define SYMBOLS_NEWER	4		/* "Program linked with wrong linker version" */
#define SYMBOLS_NONE	5

void far forgetSymbols(void);
#ifdef TDW
void far disposeTables(void);			/* the lists of the tables' blocks; the memory of the blocks stays */
#endif
int far pascal hasSymbolFile(char *program);
int far pascal loadTheTable(char *program);
void far reserveSymbolMemory(void);		/* as much as option -sm says */
int far pascal readTableQuietly(char *program);	/* SYMBOLS_, or nothing but in TD286.EXE; nothing calls it, and nothing looks at its flag */
void far pascal addSourceDirectory(char *name);

/* ---- where the program is */
void far pascal shiftSymbols(unsigned by);		/* add it to all segments, or fill selectors[] for a Windows program */
void far pascal setLoadSegmentTo(unsigned segment);	/* the program has moved there */

/* ---- sorting */
int far sortingNames(void);			/* 1 while the task still sorts the names */
#ifdef BC30
int far sortingGlobals(void);			/* 1 while it is still at the global ones, which come first */
#endif
#if defined(BC30) && !defined(TD286)
extern int sorting;				/* what the task does: SORTING_, or 0 when there is none */
#endif

void far setOwnTypes(void);				/* an empty table, but for the types that every program has */

/* ---- functions that do nothing. What they were for is not known, and nothing calls them */
void far noOp1(void);
void far nothing(void);
#if !defined(BC30) || defined(TD286)
int far always1(void);
void far nothingNeeded(void);
#endif

void far selectorToNumber(address *at, address *to);	/* a selector becomes its segment's number */
long far findSymbolsPosition(int file);			/* where the symbol table begins in an open file, or the file's length */
void far returnMemory(void);				/* what reserveSymbolMemory() took */
void far fetchSelectors(char *program);			/* fill selectors[] from the module of that name */
typedef void (far *selectorVisitor)(unsigned selector, int number, int context);
void far everySelector(selectorVisitor visit, int context);

extern char hasSymbolTable;					/* a table was loaded */
#ifndef TDW
#if !defined(BC30) || defined(TD286)
int far pascal compareModule(unsigned far *a, unsigned far *b);	/* the order of the names of two modules */
#endif
#endif

#endif
