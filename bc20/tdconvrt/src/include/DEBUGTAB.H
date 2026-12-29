/* DEBUGTAB.H: the symbols that TLINK writes with /v, for Turbo Debugger: version 2.09

   The header is followed by a table for each count in it: symbols, modules, files, lines, scopes,
   segments, correlations, types and members. The names come last. A name is its number in the names.
   Records count from 1; 0 means none. */

#define DEBUG_MAGIC	0x52FB

struct DEBUG_HEADER {
	unsigned magic;			/* DEBUG_MAGIC */
	unsigned version;
	long nameBytes;
	unsigned names;
	unsigned types;
	unsigned members;
	unsigned symbols;
	unsigned globals;		/* the first symbols are these */
	unsigned modules;
	unsigned locals;
	unsigned scopes;
	unsigned lines;
	unsigned files;
	unsigned segments;
	unsigned correlations;
	long imageSize;
	void far *hook;
	unsigned char caseSensitive;
	char unused[7];
};

struct SYMBOL {
	unsigned name;
	unsigned type;
	int offset;			/* or the register, or the distance from BP */
	unsigned segment;
	unsigned char flags;		/* one of the next, and IS_PARAMETER */
};

#define CLASS		7		/* the mask for the class */
#define CLASS_STATIC	0
#define CLASS_AUTO	2
#define CLASS_REGISTER	4
#define CLASS_TYPEDEF	6
#define CLASS_TAG	7
#define IS_PARAMETER	8

struct MODULE {
	unsigned name;
	unsigned char language;		/* LANGUAGE_... */
	unsigned char model;
	unsigned symbols;
	unsigned symbolCount;
	unsigned files;
	unsigned fileCount;
	unsigned correlations;
	unsigned correlationCount;
};

#define LANGUAGE_C	1
#define LANGUAGE_ASM	4

struct SOURCE_FILE {
	unsigned name;
	long time;
};

struct LINE {
	unsigned number;
	unsigned offset;
};

struct SCOPE {
	unsigned symbols;
	unsigned symbolCount;
	unsigned parent;
	unsigned function;
	unsigned offset;
	unsigned length;
};

struct SEGMENT {
	unsigned module;
	unsigned codeSegment;
	unsigned codeOffset;
	unsigned codeLength;
	unsigned scopes;
	unsigned scopeCount;
	unsigned correlations;
	unsigned correlationCount;
};

struct CORRELATION {			/* the lines that one file has in one segment */
	unsigned segment;
	unsigned file;
	unsigned lines;
	unsigned lineCount;
};

struct TYPE {
	unsigned char id;		/* TID_... */
	unsigned name;
	unsigned size;
	unsigned char info;		/* the calling convention, or 1 for a huge pointer */
	unsigned to;			/* the type it points to, returns or has as elements; a struct's
					   first member */
};

/* some types have two records */
struct LONG_TYPE {
	struct TYPE type;
	long low;
	long high;
};

#define TID_VOID	0x00
#define TID_SCHAR	0x04
#define TID_SINT	0x05
#define TID_SLONG	0x06
#define TID_SQUAD	0x07
#define TID_UCHAR	0x08
#define TID_UINT	0x09
#define TID_ULONG	0x0A
#define TID_UQUAD	0x0B
#define TID_PCHAR	0x0C
#define TID_FLOAT	0x0D
#define TID_REAL48	0x0E
#define TID_DOUBLE	0x0F
#define TID_EXTENDED	0x10
#define TID_NEAR	0x15
#define TID_FAR		0x16
#define TID_ARRAY	0x1A
#define TID_STRUCT	0x1E
#define TID_UNION	0x1F
#define TID_ENUM	0x22
#define TID_FUNCTION	0x23
#define TID_LABEL	0x24
#define TID_BOOL	0x28
#define TID_COMPLEX	0x2B

/* TYPE.info of a function */
#define NEAR_C		0
#define NEAR_PASCAL	1
#define FAR_C		4
#define FAR_PASCAL	5

struct MEMBER {
	unsigned char bits;		/* the width of a bit field, IS_OFFSET and LAST_MEMBER */
	unsigned name;
	unsigned type;
};

#define IS_OFFSET	0x40		/* a struct NEW_OFFSET */
#define LAST_MEMBER	0x80

struct NEW_OFFSET {
	unsigned char bits;
	unsigned offset;
	unsigned offsetHigh;
};
