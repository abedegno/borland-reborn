/* TDCONVRT.H: what the files of TDCONVRT share */

#include "DEBUGTAB.H"

/* CACHE.C */
void endCache(void);
void flushFile(int file);
char *pascal fileName(int file);
void cachedRead(int file, unsigned long offset, void *to, int n);
void cachedWrite(int file, long offset, void *from, int n);
void initCache(void);
void giveUpBlock(void);

/* READER.C */
extern long symbolsAt;
extern unsigned entryCount;
extern char isNB02;
extern char isNewExe;

long typeAddress(long base, int number);
void openSymbols(void);

/* TDCONVRT.C */
extern char untranslatable[];
extern char badSymbols[];
extern char silent;
extern char separate;
extern char fromDbg;
extern char tempName[];
extern char bySegment;

extern int inFile, tmpFile, outFile;
extern char *inName;
extern char *outName;
extern char outIsTemporary;

void warning(char *format, ...);
void fatal(char *format, ...);
void message(char *format, ...);

/* MEMORY.C */
extern char noMemory[];
extern char noFarMemory[];

void release(void *p);
void *allocate(unsigned n);
void far *tryFarAllocate(long n);
void far *farAllocate(long n);
void farRelease(void far *p);
void *resize(void *old, unsigned oldSize, unsigned newSize);

/* NAMES.C */
void initNames(long size);
unsigned nameNumber(char far *name);
void addName(char far *name);
unsigned numberNames(void);
int writeNames(int file);

/* LISTS.C */
#define LAST_SEGMENT	0xFFFF	/* ends every list */

struct COUNT {
	unsigned segment;
	int n;
	int used;		/* records that are converted already */
};

struct LIST {
	struct COUNT *counts;
	unsigned n;
};

extern unsigned numberOfLists;
extern struct LIST *lists;

struct LIST *newList(void);
void initList(struct LIST *list);
void countRecord(struct LIST *list, unsigned segment);
int totalOf(struct LIST *list);

/* READNAME.C */
char far *readName(int length, long offset);

/* CONVERT.C */
void writeOutput(void);

/* where each table is in a file */
struct PLACES {
	long symbols;
	long modules;
	long files;
	long lines;
	long scopes;
	long segments;
	long correlations;
	long types;
	long members;
	long names;
	long end;
	char unused[110];		/* what it was for is not known */
};

extern struct DEBUG_HEADER header;
extern struct PLACES places;

void pascal sort(int first, unsigned n, int far pascal (*compare)(int, int), void far pascal (*swap)(int, int));
void initHeader(void);
void placeTemp(void);
void placeTables(void);
unsigned long readNumber(long *at);
void convert(void);

/* where record I of a table is, from 0 */
#define RECORD(table, i, type)	(table + (i) * sizeof(type))

#define DOS_MAGIC	0x5A4D

/* FARMEM.C */
int farStrcmp(char far *a, char far *b);
int farStrlen(char far *s);
void farMemmove(void far *to, void far *from, int n);
void farMemset(void far *to, unsigned n, char value);
int farRead(int file, void far *to, long n);
int writeFar(int file, void far *from, unsigned n);
int farWrite(int file, void far *from, long n);
