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
extern int outputOn;			/* 0: out() and outChar() write nothing */
extern long fileOffset;			/* -b: where in the file to start */
extern FILE *inFile;
extern FILE *outputFile;

void fatal(char *format, ...);
void checkMemory(void *p, char *what);
void out(char *format, ...);		/* control characters that start the format are
					   numbers of spaces */
void outChar(char c);
char *yesNo(int flag);
char *pascalString(unsigned char *p);
char *timeText(struct ftime *t);
void dumpBytes(unsigned char *p, int count);
void outWord(char *label, unsigned value);
void outLong(char *label, unsigned long value);

void dumpExe(FILE *f);			/* OLDEXE.C */
void dumpDebugInfo(FILE *f, int windows);	/* TDINFO.C */
void dumpCodeView(FILE *f);		/* CODEVIEW.C */
char *readName(FILE *f);
void dumpPlink(FILE *f);		/* PLINK.C */
void dumpAscii(FILE *f);		/* ASCII.C */
void dumpObj(FILE *f);			/* OBJDUMP.C */
void dumpHex(FILE *f, FILE *to);	/* HEXDUMP.C */
void dumpNewExe(FILE *f);		/* NEWEXE.C */
int setRecordFilter(char *name, int wanted);	/* RECNAMES.C */
int recordWanted(unsigned char type);
void setAllRecords(int wanted);
int unmangle(char *name, char *buffer, int size, char *className, char *member,
	int arguments);			/* UNMANGLE.C */
void dumpYalta(FILE *f);		/* YALTA.C */
