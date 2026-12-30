/* DEBUGTAB.H: the symbol table that TLINK 2 and 3 write with /v

   The header is followed by one table for each count in it, in the order of TDINFO.C's positions,
   and then by the names. Indexes count from 1; 0 means none. */

struct DEBUG_HEADER {
	unsigned magic;
	unsigned version;		/* BCD: 0x0209 is 2.09 */
	long nameBytes;
	int names;
	unsigned types;
	unsigned members;
	unsigned symbols;
	unsigned globals;
	unsigned modules;
	unsigned locals;
	unsigned scopes;
	unsigned lines;
	unsigned files;
	unsigned segments;
	unsigned correlations;
	long imageSize;
	void far *hook;
	unsigned char flags;		/* 1: case sensitive; 2: Pascal overlays */
	unsigned stringSegment;		/* from here on since version 2.09 */
	int dataCount;
	unsigned char unused;
	unsigned extensionSize;		/* of struct DEBUG_EXTENSION, or 0 */
};

struct DEBUG_EXTENSION {
	unsigned classes;
	unsigned parents;
	unsigned globalClasses;
	unsigned overloads;
	unsigned scopeClasses;
	unsigned moduleClasses;
	unsigned coverageOffsets;	/* from here on since version 3.00 */
	long names;			/* where the names are, from the end of this structure */
#ifdef BC30
	unsigned browserEntries;	/* from here on since version 3.10 */
	unsigned optimizedSymbols;
	unsigned debugFlags;
	char unused[8];
#else
	char unused[14];
#endif
};

#ifdef BC30
struct BROWSER {			/* where a symbol is defined */
	unsigned symbol;
	unsigned file;
	unsigned line;
};

struct OPTIMIZED_SYMBOL {		/* where a variable is in one part of its function */
	unsigned next;			/* the same variable's next part */
	unsigned offset;		/* as in struct SYMBOL */
	unsigned char class;
	unsigned start;
	unsigned end;
};
#endif

struct SYMBOL {
	unsigned name;
	unsigned type;
	unsigned offset;		/* or the register, or the constant */
	unsigned segment;
	unsigned class:3;		/* STATIC... */
	unsigned hasReturn:1;
	unsigned returnWords:3;		/* where the return address is, for a function */
	unsigned unused:1;
};

/* the class of a symbol */
enum { STATIC, ABSOLUTE, AUTO, PASCAL_VAR, REGISTER, CONSTANT, TYPEDEF, TAG };

struct MODULE {
	unsigned name;
	unsigned char language;
	unsigned model:3;
	unsigned underbars:1;
	unsigned unused:4;
	unsigned symbols;
	int symbolCount;
	unsigned files;
	int fileCount;
	unsigned correlations;
	int correlationCount;
};

struct SOURCE_FILE {
	unsigned name;
	struct ftime time;
};

struct LINE {
	unsigned number;
	unsigned offset;
};

struct SCOPE {
	unsigned symbols;
	int symbolCount;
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
	int scopeCount;
	unsigned correlations;
	int correlationCount;
};

struct CORRELATION {			/* the lines that one file has in one segment */
	unsigned segment;
	unsigned file;
	unsigned lines;
	int lineCount;
};

/* some types take two records: the long fields are in the second one */
struct TYPE {
	unsigned char id;
	unsigned name;
	unsigned size;
	union {
		unsigned char info;
		struct {
			unsigned convention:7;
			unsigned varargs:1;
		} function;
	} u;
	unsigned to;			/* the type it points to, returns or has as elements */
};

struct LONG_TYPE {
	struct TYPE type;
	long low;
	long high;
};

struct LARGE_STRUCT_TYPE {
	char common[7];
	unsigned members;
};

struct ENUM_TYPE {
	struct TYPE type;
	char unused[4];
	unsigned members;
};

struct MEMBER_FUNCTION_TYPE {
	struct TYPE type;
	char unused[7];
	unsigned unused2:4;
	unsigned kind:4;
};

struct MEMBER {
	unsigned bits:6;
	unsigned isOffset:1;		/* this is a struct NEW_OFFSET */
	unsigned last:1;
	unsigned name;
	unsigned type;			/* or the value, of an enum's member */
};

/* the first byte of a member. Of a member that is not M_SPECIAL, M_BITS is the width of a bit field. */
#define M_LAST			0x80
#define M_SPECIAL		0x40	/* alone: a struct NEW_OFFSET; else with one of the next three */
#define M_STATIC		0x20
#define M_STATIC_FUNCTION	0x10
#define M_FUNCTION		8	/* and M_VIRTUAL, and one of M_KIND */
#define M_VIRTUAL		4
#define M_KIND			3
#define M_DESTRUCTOR		1
#define M_CONSTRUCTOR		2
#define M_CONVERSION		3
#define M_BITS			0x3F
#ifdef BC30
#define M_STATIC_MEMBER		(M_SPECIAL | M_STATIC)	/* its type is the number of a symbol */
#endif

struct NEW_OFFSET {
	unsigned unused:6;
	unsigned isOffset:1;
	unsigned last:1;
	long offset;
};

struct CLASS {
	unsigned parents;
	int parentCount;
	unsigned members;
	unsigned name;
	unsigned virtualPointer;
	unsigned char info;
};

struct OVERLOAD {
	unsigned file;
	unsigned line;
	unsigned lineOffset;
	unsigned name;
};

struct SCOPE_CLASS {
	unsigned classes;
	unsigned count;
};

struct MODULE_CLASS {
	unsigned overloads;
	int overloadCount;
	unsigned classes;
	unsigned count;
};
