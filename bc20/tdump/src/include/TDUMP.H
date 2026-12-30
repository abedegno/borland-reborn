/* TDUMP.H: what TDUMP's modules share */

/* how the parts that follow a program start */
#define DEBUG_MAGIC	0x52FB		/* Turbo Debugger's symbols */
#define FBOV		0x564F4246L	/* Borland's overlays, */
#define FBRS		0x53524246L	/* and another part; both have their size next */

/* TDUMP.C: the options, and writing to the output file */
extern char *languages[];
extern char *memoryModels[];
extern char asciiMode;			/* -a; 2 for -a7 */
extern char exeMode;			/* -e */
extern char showRelocations;		/* 0: -er */
extern char showLines;			/* 0: -el */
extern char showNewExe;			/* 0: -ex */
extern char hexMode;			/* -h */
extern char objMode;			/* -o, -l */
extern char checkCrc;			/* -oc */
extern char debugSelf;			/* -= (not in the help) */
extern char verbose;			/* -v */
extern char demangle;			/* 0: -m */
#ifdef BC30
extern char outputOn;			/* 0: out() and outChar() write nothing */
#else
extern int outputOn;
#endif
extern long fileOffset;			/* -b: where in the file to start */
extern FILE *inFile;
extern FILE *outputFile;

void fatal(char *format, ...);
void checkMemory(void *p, char *what);
void out(char *format, ...);		/* control characters that start the format are
					   numbers of spaces */
void outChar(char c);
char *yesNo(int flag);
#ifdef BC30
char *longYesNo(long flag);
#endif
char *pascalString(unsigned char *p);
char *timeText(struct ftime *t);
void dumpBytes(unsigned char *p, int count);
void outWord(char *label, unsigned value);
void outLong(char *label, unsigned long value);

void dumpExe(FILE *f);			/* OLDEXE.C */
void outDebugInfo(FILE *f, int windows);	/* TDINFO.C */
void printCodeView(FILE *f);		/* CODEVIEW.C */
char *readPascalString(FILE *f);
void dumpPlink(FILE *f);		/* PLINK.C */
void dumpAscii(FILE *f);		/* ASCII.C */
#ifdef BC30
#define dumpObj		dumpObjText	/* match: this name gives its place among the overlay's entries */
#endif
void dumpObj(FILE *f);			/* OBJDUMP.C */
void dumpHex(FILE *f, FILE *to);	/* HEXDUMP.C */
#ifdef BC30
void dumpNewExe(FILE *f, long base);	/* NEWEXE.C */
void dumpLinFile(FILE *f, unsigned long base);	/* LINEXE.C */
void dumpMapSym(FILE *f);		/* MAPSYM.C */
int setRecordFilter(char *name, char wanted);	/* RECNAMES.C */
#else
void dumpNewExe(FILE *f);		/* NEWEXE.C */
int setRecordFilter(char *name, int wanted);	/* RECNAMES.C */
#endif
int recordWanted(unsigned char type);
#ifdef BC30
void setAllRecords(char wanted);
#else
void setAllRecords(int wanted);
#endif
int unmangle(char *name, char *buffer, int size, char *className, char *member,
	int arguments);			/* UNMANGLE.C */
void dumpYalta(FILE *f);		/* YALTA.C */
