/* LIBRARY.H: what the files of the librarian inside the IDE share. 3.0 makes libraries without TLIB.EXE: this is TLIB's own code (bc20/tlib/src),
   with the messages in the IDE's window, files of its own (BUFFERS.C) and far pointers in the medium model. Most names are those of TLIB's sources. */
#ifndef LIBRARY_H
#define LIBRARY_H

typedef unsigned char byte;
typedef unsigned short word;
typedef char far *farText;

#ifndef NULL
#define NULL	0
#endif

/* one library command: +name adds, -name removes, *name extracts */
#define OP_REMOVE	1
#define OP_ADD		2
#define OP_EXTRACT	4

struct cmd {
	struct cmd far *next;
	int ops;			/* OP_ bits */
	farText path;			/* the .OBJ file as typed, with .OBJ added */
	farText modname;		/* the module name: the path's base name, no extension */
};

/* The table of the public symbols (SYMTAB.C): 256 chains by the low byte of a name's hash. An entry has six bytes of data for its owner:
   the module that defines the symbol, and the symbol's position in the dictionary */
struct entry {
	struct entry far *next;
	byte lo;			/* the hash's low byte: the chain */
	byte hi;			/* the hash's high byte, compared before the name */
	char data[6];
	char name[1];			/* allocated to fit */
};

struct table {
	struct entry far *last;		/* the entry made last */
	int count;
	int (far cdecl *cmp)(farText a, farText b);
	struct entry far *bucket[256];
};

/* a module of the library being written. Its name is in the symbol table with a '!' at the end, and the entry's data points back here */
struct mod {
	struct mod far *next;
	farText sym;			/* the data of its symbol-table entry */
	word page;			/* its first page in the library */
	long size;			/* the total length of its segments */
};

/* the extended dictionary, for TLINK /e: for each module its segments, groups, publics and external references */
struct name {				/* an LNAME or an external name, once each */
	struct name far *next;
	int index;			/* externals: the dictionary position, or -n for the nth unresolved */
	long offset;
	char text[1];
};

struct pub {
	struct pub far *next;
	farText sym;			/* the public's symbol-table data */
	unsigned grp;			/* group and segment index, as PUBDEF gives them */
	unsigned seg;
	word frame;			/* frame number, when both are 0 */
	word offset;
};

struct seg {
	struct seg far *next;
	int name;			/* LNAME numbers (lnameidx()) */
	int class;
	int ovl;
	word frame;
	word len;
	char attr;			/* the SEGDEF attribute byte */
};

struct gitem {				/* one segment of a group */
	struct gitem far *next;
	int seg;
};

struct grp {
	struct grp far *next;
	int name;
	word count;
	struct gitem far *first;
	struct gitem far *last;
};

struct extref {				/* one EXTDEF of a module */
	struct extref far *next;
	struct name far *name;
};

struct ext {				/* one module's part of the extended dictionary */
	struct ext far *next;
	struct grp far *grps;
	struct extref far *exts;
	struct seg far *segs;
	struct pub far *pubs;
	word nexts;
	word npubs;
	word nfix;			/* fixups that need a segment's base */
	word nsegs;
	word ngrps;
	farText mod;			/* the module's own symbol-table data */
	byte ismain;			/* the module has the program's start address */
};

/* ---- LIBVARS.C */
extern char echoon;
extern char makeListing;
extern byte new_library;		/* there is no library yet */
extern char casesens;			/* /C */
extern int in_file;			/* the library being read, 0 for a new one */
extern int outfile;			/* the library being written, 0 when nothing changes */
extern farText listname;		/* the listing file, or NULL */
extern char zeroflag;			/* /0: strip debugging records */
extern byte edict;			/* /E: 1 build the extended dictionary, 2 also seen debug records; 0 when not possible */
extern int pageset;			/* /P was given */
extern struct cmd far *commandlist;
extern struct table far *publics_table;	/* every public and module name in the library */
extern char failed[20];			/* for SET_JUMP: where libraryMessage() goes after an error */

extern word pagesize;			/* the library's page size (/P, or the input library's) */
extern int pageshift;			/* log2 of pagesize */

/* ---- LIBIO.C */
extern byte readByte(int file);
extern word readWord(int file);
extern void writeString(farText text, int file);
extern void writeByte(char c, int file);
extern void writeWord(word w, int file);
extern void addext(farText name, farText extension);
extern farText basename(farText name, farText extension);
extern farText sameText(farText text);	/* does nothing */
extern void cdecl libraryMessage(int level, int number, ...);		/* the texts are in BC.EXE's messages (numbers below) */
#define WARNING		0
#define ERROR		1		/* stops the librarian */
#define DOS_ERROR	2		/* so, too */

/* ---- LIBMEM.C: the memory */
extern void startMemory(void);
extern void endMemory(void);		/* gives all of it back */
extern void far *getMemory(unsigned size, char kind);
#define AS_IT_IS	0
#define ZEROED		1
#define THE_MOST	2		/* SIZE is not looked at: a block of nearly 64 KB, which growMemory() need not move */
extern void far *growMemory(void far *block, unsigned size);
extern void freeMemory(void far *block);

/* the messages, in the words of TLIB */
#define LM_PATH_TOO_LONG	0
#define LM_NO_MEMORY		1
#define LM_ADD_AND_EXTRACT	2	/* '+*' and '*+' are not allowed */
#define LM_UNEXPECTED_CHAR	3
#define LM_NOT_OPENED		4
#define LM_NO_OUTPUT		6	/* could not open the new library */
#define LM_NOT_RENAMED		7
#define LM_COULD_NOT_WRITE	8
#define LM_DEVICE_FULL		9
#define LM_BAD_RECORD_TYPE	0x0A
#define LM_RECORD_TOO_LONG	0x0B
#define LM_NO_HEADER		0x0C	/* expected theadr or lheadr */
#define LM_CLASH		0x0D	/* public in two modules */
#define LM_CANNOT_GROW		0x0F	/* LE/LIDATA record buffer */
#define LM_NO_BUFFER		0x10	/* the same buffer */
#define LM_NO_MODULE_DATA	0x11
#define LM_BAD_LIBRARY		0x12
#define LM_NO_LISTING		0x13
#define LM_NO_FILE		0x14
#define LM_STOPPED		0x15	/* the user pressed Ctrl-Break */
#define LM_TOO_LARGE		0x16	/* restart with /P */
#define LM_ALREADY_THERE	0x17
#define LM_NOT_THERE		0x18
#define LM_USE_E		0x19	/* use /e with TLINK */
#define LM_RESULTS_ARE_IN	0x1A	/* the temporary file, when the old library could not be renamed */
#define LM_NO_EXTENDED		0x1B	/* extended dictionary not created */
#define LM_NOT_CREATED		0x1C	/* the .OBJ file */
#define LM_BAD_BEGINNING	0x1D	/* added file does not begin correctly */
#define LM_LISTING_CUT		0x1E
#define LM_GROUP_TOO_LARGE	0x21
#define LM_NO_MEMORY_FOR_NAME	0x22
#define LM_BAD_GROUP		0x23	/* bogus GCD type byte in GRPDEF */

/* ---- OMF.C */
extern void resetLibrary(void);
extern void process(void);

/* ---- SYMTAB.C */
extern void resetTable(void);
extern unsigned hash(farText s);
extern struct table far *newtable(char casesens);
extern byte lookup(int create, struct table far *t, farText name, unsigned h, farText far *result);
extern int tcount(struct table far *t);
extern farText walk(struct table far *t, farText data);

/* ---- BUFFERS.C: files with a buffer. A file is a number from 1 up, -1 is an error */
#define BUFFER_SIZE	0x2000
#define NO_FILE		(-1)
extern void startBuffers(void);
extern int openBuffered(farText name, int mode);	/* MODE: 0 to read, 2 and 3 to write a new one */
extern void closeBuffered(int file);
extern void closeAllBuffered(void);
extern unsigned readBuffered(int file, farText to, unsigned count);
extern unsigned writeBuffered(int file, farText from, unsigned count);
extern long tellBuffered(int file);
extern long seekBuffered(int file, long at, int from);

/* ---- elsewhere */
extern unsigned STRING_LENGTH(farText text);
extern farText STRING_COPY(farText to, farText from);
extern farText STRING_APPEND(farText to, farText from);
extern int STRING_COMPARE(farText a, farText b);
extern int STRING_COMPARE_NOCASE(farText a, farText b);
extern int COMPARELETTERS(farText a, farText b, int n);
extern farText STRING_APPEND_N(farText to, farText from, unsigned most);
extern farText FINDCHARACTER(farText text, int c);
extern int RTL_TOUPPER(int c);
extern void RTL_STRNCPY(farText to, farText from, unsigned count);
extern farText RTL_STRRCHR(farText text, char c);
extern void upperCaseFar(farText text);
extern void RTL_MEMSET(void far *to, int value, unsigned count);
extern void RTL_MEMMOVE(void far *to, void far *from, unsigned count);
extern void far * cdecl RTL_MEMCPY(void far *to, void far *from, unsigned count);
extern farText RTL_LTOA(long value, farText to, int base);
extern void RTL_QSORT(void far *first, unsigned count, unsigned width, int (far *compare)());
extern int cdecl formatInto(farText to, farText format, ...);
extern long RTL_LSEEK(int handle, long position, int from);
extern int RTL_CLOSE(int handle);
extern int IDE_SECOND_FILE_HANDLE(int handle);
extern int RTL_ERRNO;
extern int SET_JUMP(void far *frame);
extern void LONG_JUMP(void far *frame, int value);
extern int DELETE_FILE(farText name);
extern int RTL_RENAME(farText from, farText to);		/* not 0: it failed */
extern int renameFile(farText to, farText from);		/* so, too */
extern int FNSPLIT(farText path, farText drive, farText dir, farText name, farText extension);
#define NO_HANDLE	0xFFFF
extern unsigned allocHandle(unsigned size);
extern void freeHandle(unsigned handle);
extern void far *handleAddress(unsigned handle);
extern void far *fixHandle(unsigned handle);	/* the address stays until unfixHandle() */
extern void unfixHandle(unsigned handle);
extern void far putMessage(farText arguments, unsigned number, farText function, unsigned line, unsigned column);
extern int IDE_OPEN(unsigned far *segment, unsigned offset, int mode);
extern int IDE_READ(int handle, unsigned far *segment, unsigned offset, unsigned count);
extern int IDE_WRITE(int handle, unsigned far *segment, unsigned offset, unsigned count);
extern byte UNMANGLE(farText from, farText to, unsigned size, farText qualifier, farText base, int arguments);
extern void showToolProgress(farText name);	/* in the window that COMPRUN.C shows; new in 3.0, name inferred */
extern int far stopSeen;			/* Ctrl-Break was pressed; CTRLBRK.C */
extern int reportedCount, ERROR_TOTAL;		/* of this run, for the same window; MESSAGE.H */

#endif
