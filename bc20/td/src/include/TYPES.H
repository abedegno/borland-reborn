/* TYPES.H: the types in the symbol table, and bit fields (BITFIELD.C). DEBUGTAB.H of ../tdconvrt has some of them, TDINFO.C of ../tdump
   has names for all */
#ifndef TYPES_H
#define TYPES_H

#include "TD.H"

/* ---- type.id */
#define TID_VOID	0
#define TID_PSTR	3		/* a string of Pascal: its length comes first */
#define TID_SCHAR	4
#define TID_SINT	5
#define TID_SLONG	6
#define TID_SQUAD	7
#define TID_UCHAR	8
#define TID_UINT	9
#define TID_ULONG	0x0A
#define TID_UQUAD	0x0B
#define TID_PCHAR	0x0C
#define TID_FLOAT	0x0D
#define TID_REAL48	0x0E
#define TID_DOUBLE	0x0F
#define TID_EXTENDED	0x10
#define TID_BCD		0x14		/* the last number */
#define TID_NEAR	0x15		/* pointers */
#define TID_FAR		0x16
#define TID_SEG		0x17
#define TID_NEAR386	0x18		/* used here for a dword */
#define TID_FAR386	0x19		/* used here for a pword */
#define TID_ARRAY	0x1A
#define TID_PARRAY	0x1C		/* of Pascal: more[0] is the type of the index */
#define TID_STRUCT	0x1E
#define TID_UNION	0x1F
#define TID_BIG_STRUCT	0x20
#define TID_BIG_UNION	0x21
#define TID_ENUM	0x22
#define TID_SET		0x25
#define TID_FUNCTION	0x23
#define TID_LABEL	0x24
#define TID_TEXT_FILE	0x26
#define TID_FILE	0x27
#define TID_BOOL	0x28
#define TID_PWORD	0x2A
#define TID_TYPEDEF	0x29		/* inferred: the record only leads on to another */
#define TID_TBYTE	0x2B
#define TID_PROTOTYPE	0x2C		/* a function whose parameters are known, too */
#define TID_SPECIAL	0x2D		/* a function of a class */
#define TID_CLASS	0x2E
#define TID_TO_MEMBER	0x33		/* a pointer to a member */
#define TID_MEMBER_POINTER	0x38	/* the same from Borland C++ 3.0 on; info is MP_ */
#define TID_NEAR_REF	0x34		/* references */
#define TID_FAR_REF	0x35
#define TID_WORD_BOOL	0x36
#define TID_LONG_BOOL	0x37
#define UNKNOWN_TYPE	-1		/* a type's number that means none */
#define TID_GLOBAL_HANDLE	0x3E	/* casts to gh2fp and lh2fp: from a handle of Windows to a pointer */
#define TID_LOCAL_HANDLE	0x3F
#define MP_SINGLE	1		/* info of TID_MEMBER_POINTER: it can point into classes with one parent at most, */
#define MP_MULTIPLE	2		/* with several, */
#define MP_VIRTUAL	3		/* or with virtual ones */
#define TID_NONE	0x40		/* typeKind(): no type */

/* ---- the first types of every symbol table have fixed numbers */
#define TYPE_VOID	1
#define TYPE_CHAR	2
#define TYPE_INT	4		/* inferred */
#define TYPE_LONG	6
#define TYPE_UCHAR	8
#define TYPE_UINT	0x0A
#define TYPE_ULONG	0x0C
#define TYPE_FLOAT	0x0E
#define TYPE_DOUBLE	0x0F
#define TYPE_LONG_DOUBLE 0x10
#define TYPE_REAL	0x11
#define TYPE_BOOLEAN	0x12
#define TYPE_PCHAR	0x13
#define TYPE_COMP	0x15
#define TYPE_QUAD	0x16
#define TYPE_TBYTE	0x17

/* a record of the type table, with the numbers of others in it. What the words of `more' are depends on the type; the
   macros below have names for them */
typedef struct {
	unsigned char id;		/* TID_ */
	int name;
	int size;
	unsigned char info;
	int to;				/* the type it points to, returns, has as elements ... */
	int more[2];
	int members;			/* of an enumeration: the first one's number */
	char rest[2];
} typeRecord;				/* 16 bytes: a type takes two records of the table */

/* a type with the smallest and the largest value */
typedef struct {
	unsigned char id;
	int name;
	int size;
	unsigned char info;
	int to;
	long low, high;
} rangeType;
#define RANGE(t)	((rangeType far *)(t))
#define LOW(t)		(*(unsigned far *)&(t)->more[0])	/* the same of an enumeration */
#define HIGH(t)		(*(unsigned far *)&(t)->more[1])
#define INDEX_TYPE(t)	((t)->more[0])
#define CLASS_OF(t)	((t)->more[0])	/* of a member function */
#define HUGE_POINTER	1		/* info of a far pointer */
#define TO_CHARACTERS	2		/* info of a pointer, one bit: Pascal's PChar */

/* info of a function */
#define CONVENTION	0x3F
#define NESTED		0x40
#define NEAR_C		0
#define NEAR_PASCAL	1
#define FAR_C		4
#define FAR_PASCAL	5
#define INTERRUPT	7

/* classAndRecord(): how a value of the type is handled */
#define TC_INTEGER	0
#define TC_REAL		1		/* also a quad */
#define TC_ARRAY	2
#define TC_POINTER	3		/* also a reference */
#define TC_STRUCT	4
#define TC_FUNCTION	5
#define TC_SET		6
#define TC_CHOICE	7		/* a character, a truth value or an enumeration */
#define TC_OTHER	8
#define TC_NONE		9		/* no type */

typedef struct {
	unsigned char bits;
	int name;
	int value;			/* or the type */
} member;
#define LAST_MEMBER	0x80

void far pascal bitFieldMask(int width, int shift, unsigned *mask);
typeRecord far * far plainType(typeRecord far *type);
void far pascal enumerationName(char *to, int value, typeRecord far *type);

typedef struct {
	typeRecord type;
} typeBuffer;

/* ---- bit fields (BITFIELD.C) */
#ifdef PROFILER
int far pascal knownTypeSize(int type);	/* 0 without a type (FINDNAME.C) */
#endif
#if !defined(BC30) || defined(PROFILER)	/* match: the stubs of 3.0 have it later, see CLASSES.H */
member far * far pascal memberAt(int number);
#endif
int far pascal readBitField(int width, int shift, address *where, int type);
int far pascal extractBitFieldValue(unsigned mask, unsigned word, int type);
void far pascal writeBitField(unsigned mask, unsigned value, address *where);

#endif
