/* CODEVIEW.H: the symbols that Microsoft's compilers and LINK write for CodeView (NB00 and NB02)

   A program ends with a signature and the size of its symbols, so that they can be found from the end.
   They start with the signature and the place of a directory. All offsets in them count from their
   start. A name has its length in front, in a byte. */

struct CV_HEADER {
	char signature[4];		/* NB00 */
	long directory;			/* the number of entries, and then the entries */
};

enum { CV_MODULE_INFO = 1, CV_PUBLICS, CV_TYPES, CV_SYMBOLS, CV_LINES, CV_PACKED_TYPES = 8, CV_SEGMENT_LINES };

struct CV_ENTRY {
	char kind;			/* CV_MODULE_INFO... */
	char unused;
	int module;
	long offset;
	unsigned length;
};

struct CV_MODULE {
	unsigned segment;
	unsigned offset;
	unsigned length;
	int overlay;
	int library;
	unsigned segments;
	unsigned char nameLength;
	char name[1];
};

struct CV_PUBLIC {
	unsigned offset;
	unsigned segment;
	int type;
	unsigned char nameLength;
	char name[1];
};

/* Then comes, for CV_SEGMENT_LINES, the segment; and the number of lines, and the lines, each with its
   number and its offset. */
struct CV_SOURCE {
	unsigned char nameLength;
	char name[1];
};

/* what every type starts with */
struct CV_TYPE {
	char linkage;			/* 1 */
	unsigned length;		/* of the rest */
	unsigned char leaf;		/* LF_... */
};

#define FIRST_CV_TYPE	0x200		/* the lower numbers are the types that are built in */
/* bits of a type that is built in: a pointer to it */
#define CV_POINTER	0x60
#define CV_NEAR_POINTER	0x20
#define CV_FAR_POINTER	0x40
#define CV_HUGE_POINTER	0x60

#define LF_BITFIELD	0x5C
#define LF_TYPEDEF	0x5D
#define LF_PROCEDURE	0x72
#define LF_FUNCTION	0x75
#define LF_ARRAY	0x78
#define LF_STRUCTURE	0x79
#define LF_POINTER	0x7A
#define LF_ENUM		0x7B
#define LF_LIST		0x7F
#define LF_NOTHING	0x80
#define LF_NIL		0x81
#define LF_NAME		0x82
#define LF_INDEX	0x83		/* the number of a type */
#define LF_WORD		0x85		/* numbers: below 80h, one is its own byte */
#define LF_LONG		0x86
#define LF_CHAR		0x88
#define LF_SHORT	0x89
#define LF_SKIP		0x90
#define LF_BASED	0x91

/* how a function is called, and what a pointer is */
#define CV_NEAR_C	0x63
#define CV_FAR_C	0x64
#define CV_FAR_PASCAL	0x73
#define CV_NEAR_PASCAL	0x74
#define CV_NEAR_FAST	0x95
#define CV_FAR_FAST	0x96
#define CV_HUGE		0x5E
#define CV_FAR		0x73
#define CV_NEAR		0x74

/* what every symbol starts with */
struct CV_SYMBOL {
	unsigned char length;		/* of the rest */
	unsigned char kind;		/* S_... */
};

enum { S_BLOCK, S_PROCEDURE, S_END, S_AUTO = 4, S_DATA, S_LABEL = 0xB, S_REGISTER = 0xD, S_SKIP = 0x10, S_SEGMENT };

extern struct CV_HEADER cvHeader;

/* where entry I of the directory is */
#define ENTRY(i)	(symbolsAt + cvHeader.directory + (i) * sizeof(struct CV_ENTRY) + 2)
