/* INSPITEM.H: what an Inspector window shows: a value of the debugged program, and its parts line by line. A window has
   a block of memory for each value */
#ifndef INSPITEM_H
#define INSPITEM_H
#include "DEBUGTAB.H"
#include "CATCH.H"
#include "COMPILER.H"
#include "HEAPPOOL.H"
#include "EVALTREE.H"

/* the program's type as a whole: in the table it takes one record or two (typeRecord of DEBUGTAB.H) */
typedef struct {
	unsigned char id;		/* TID_ */
	unsigned name;
	unsigned size;
	unsigned char info;		/* pointers: the segment register; huge; functions: how they are called */
	unsigned to;			/* struct, union: the first member; class: its classRecord */
	unsigned more[4];		/* [0]: the class of a pointer to a member, a named segment's name; [2]: the first name of an enum */
} wholeType;
#define BIG_MEMBERS(t)	(*(unsigned *)((char *)&(t) + 7))	/* TID_BIG_STRUCT, TID_BIG_UNION: size is a long there */

typedef struct {
	unsigned char flags;		/* the width of a bit field, or one of these */
	unsigned name;
	unsigned type;			/* of an enum: the value; of MEMBER_STATIC the symbol, or 0 */
} memberEntry;
#define MEMBER_PLACE	0x40		/* no member: the next one lies at .name */
#define MEMBER_FUNCTION	0x48		/* these bits both: a function of the class */
#define MEMBER_VIRTUAL	4		/* with them: it is virtual */
#define MEMBER_STATIC_FUNCTION	0x50
#define MEMBER_STATIC	0x60		/* its place and type are those of a symbol */
#define MEMBER_TAG	0x70		/* 3.0: a struct, class or enum that is declared in the class */
#define MEMBER_TYPEDEF	0x71
#define MEMBER_LAST	0x80
#define MEMBER_KIND(m)	((m).flags & (unsigned char)~MEMBER_LAST)
#define IS_FUNCTION(kind)	(((kind) & MEMBER_FUNCTION) == MEMBER_FUNCTION || (kind) == MEMBER_STATIC_FUNCTION)
#define IS_BIT_FIELD(kind)	((kind) && (kind) < MEMBER_PLACE)

/* what kind of value a type is: typeKinds[TID_] */
#define KIND_NUMBER	0
#define KIND_FLOAT	1
#define KIND_ARRAY	2
#define KIND_POINTER	3
#define KIND_STRUCT	4
#define KIND_FUNCTION	5
#define KIND_LEADS_ON	6		/* TID_BOOL, TID_TYPEDEF */
#define KIND_UNKNOWN	7
#define KIND_TO_MEMBER	8

typedef struct { unsigned offset, bit; } memberPlace;
typedef struct { unsigned char shift, width; } bitPlace;		/* width 0: no bit field */
typedef struct { sourceLine line; int column; } textPlace;		/* line.file 0: where the program stands */


/* A member of a class or of its base classes, in a list in the item's block */
typedef struct classMember {
	struct classMember near *next;
	unsigned name;
	unsigned number;		/* in T_MEMBERS */
	unsigned class;			/* in T_CLASSES */
	unsigned flags;			/* CM_ */
	union {
		void far *function;	/* where it is, or 0: inline */
		unsigned symbolNumber;	/* CM_STATIC */
		struct { unsigned offset; unsigned char kind, bit; } data;
	} at;
} classMember;
#define CM_FUNCTION	1
#define CM_HIDDEN	2		/* only tested: nothing sets it */
#define CM_INHERITED	4
#define CM_STATIC	8

/* Each name in the expression that has been looked up, so that the same ones are found again after the program has run */
typedef struct {
	unsigned symbolNumber;
	unsigned scopeNumber;
	enum { FOUND_STATIC, FOUND_IN_FRAME, FOUND_NOWHERE } kind;	/* FOUND_NOWHERE: the symbol has no value here: outOfScope */
} foundName;

/* The record at the start of an item's block; the texts and lists lie behind it. The near pointers are offsets in the block */
typedef struct {
	unsigned kind;			/* ITEM_ */
	unsigned flags;			/* IF_ */
	unsigned lines;			/* how many parts it has: elements, members, local names */
	unsigned functions;		/* and functions of its class */
	char near *title;
	char near *typeText;
	char near *addressText;
	char near *valueText;
	char near *expression;		/* as the user has written it, or as put together from line to line */
	unsigned firstLine;		/* IF_RANGE */
	sourceLine line;		/* ITEM_FUNCTION: where it begins */
	unsigned usedWithoutValue;	/* only set */
	unsigned used;			/* bytes of the block; the texts of the lines come behind */
	unsigned size;
	classMember near *members;
	char withFunctions, withInherited;	/* showFunctions and showInherited when it was made */
	unsigned allFunctions, allMembers;	/* of the list; only set */
	unsigned noText;			/* the offset of emptyText */
	unsigned type;
	unsigned typeId;		/* TID_ */
	void far *at;
	unsigned registerNumber;	/* 1 and more: the place in `registers', plus 1 */
	unsigned scopeNumber;		/* ITEM_FUNCTION */
	debugPlace place;		/* where the names of the expression are looked up */
	foundName near *names;
	unsigned nameCount;
	bitPlace bits;
	long timeOfProgram;		/* of the program that it belongs to */
	char emptyText[1];
} inspectedItem;
/* the first members of it, for who only needs these; the texts as offsets */
typedef struct {
	unsigned kind, flags, lines, functions;
	unsigned title, typeText, addressText, valueText, expression;
	int firstLine;
	sourceLine line;
} itemHead;
#define ITEM_PARTS	0
#define ITEM_VALUE	1		/* no parts */
#define ITEM_FUNCTION	2
#define IF_CONSTANT	1		/* it has no address */
#define IF_POINTER	2		/* or an array */
#define IF_LOST		4		/* its names do not exist here */
#define IF_CHANGEABLE	8
#define IF_RANGE	0x10		/* only some lines, from firstLine on */
#define IF_OLD		0x20		/* it belongs to another program */

/* the answers of the functions that fill a block */
#define ITEM_GOOD	0
#define ITEM_WRONG	1		/* there is a message in TOKEN_TEXT_BUFFER */
#define ITEM_NO_ROOM	2

/* names that give the place in _BSS: see DEBUGTAB.H */
#define itemBlock		debugItemBlockCurrent
#define namesAreSaved		namesAreSavedVar
#define objectAt		objectAtKnown
/* in the order of 3.0's _BSS, from its end */
extern char namesAreSaved, namesAreRepeated;	/* for the search of names: call noteFound(), foundBefore() */
extern unsigned shownSize;		/* how many bytes showParts() has shown */
extern unsigned far *itemBlock;		/* the word with the segment of the item's block */
extern unsigned itemUsed, itemRoom;	/* of the block */
extern unsigned errnoIsIn;
extern unsigned codeOfMain;
extern unsigned EVALUATION_JUMP_BUFFER[];	/* for running out of memory */
#define ITEM(field)	(((inspectedItem _seg *)*itemBlock + item)->field)	/* ITEM is a near pointer that is 0 */
#define IN_ITEM(offset)	MK_FP(*itemBlock, offset)
/* the two words of a far pointer */
#define SEGMENT_OF(p)	(((unsigned *)&(p))[1])
#define OFFSET_OF(p)	(*(unsigned *)&(p))
#define TEXT_LINE	80		/* the most characters of a name, a type and a title */

extern char showInherited, showFunctions, showDecimal, showHex;	/* setFormat() */
extern char typeKinds[];
extern void far *objectAt;		/* the object of which the functions of CLASSES.C work out something */
extern unsigned USE_STATE;

/* ---- INSPITEM.C */
#ifdef BC30
#define declaration	declarationOf		/* DECLARATION is a variable of the compiler there */
#endif
extern int isOld(unsigned far *block);
extern int setPartValue(unsigned far *block, unsigned line, char far *text);
extern unsigned segmentRegister(char kind);
extern void doneItem(unsigned far *block);
extern unsigned sizeOfTypeNumber(unsigned type);
extern int describeInspected(char far *expression, char far *title, void far *at, unsigned registerNumber, bitPlace bits, unsigned type,
	int isPlace, int hasAddress, int again);
extern void noteFound(void);
extern symbol near *foundBefore(void);
extern int evaluateItemAgain(unsigned far *block);
extern void showParts(unsigned member, void far *at, int isUnion, int braces);
extern void far *whatItPointsTo(void far *at, wholeType far *type);
extern int getPart(unsigned far *block, unsigned line, char near * far *name, char near * far *typeText, char near * far *value, signed char far *how);
#define PART_CAN_CHANGE	1		/* how: it is a number or a pointer, to which the user can give another value */
#define PART_CAN_ENTER	2		/* an inspector for it alone is possible */
extern void setFormat(int inherited, int functions, int decimal, int hex);
extern void trim(unsigned far *block);
extern int farCalls(void);
extern int itemFromLine(unsigned far *old, unsigned far *block, int isFunction, unsigned line);
extern int inspect(char far *text, unsigned far *block, textPlace place, int unused);
extern int hasFarData(void);
extern void declaration(unsigned type, char _ss *to, char far *name, unsigned size);
extern int getTextRoom(void);
extern unsigned reserveRoom(unsigned size);

/* ---- CLASSES.C */
extern int targetOfThunk(char far *code, int far *adjust, void far * far *target);
#ifdef BC30
/* how much a pointer to a member says: the low bits of wholeType.info. Of the first only the rest of the code is known (inferred) */
typedef enum { MP_SMALLEST, MP_ONE_BASE, MP_MORE_BASES, MP_ANY_BASE } memberPointerKind;
extern void slotOfCode(char far *code, unsigned far *slot, unsigned far *table);
#endif
extern int memberOfClass(int class, char far *name, void far *object, void far * far *at, unsigned far *type, bitPlace far *bits);
extern void copyBases(unsigned class, TYPE type);
#ifdef BC30
extern char unmangleName(char far *name, char far *buffer, int size, char far *member, char far *class, int arguments);
#else
extern int unmangleName(char far *name, char far *buffer, int size, char far *member, char far *class, int arguments);
#endif
extern void objectAsText(unsigned class, void far *at);
extern void memberPointerAsText(void far *at, unsigned type);
extern int itemMethod(unsigned far *block, unsigned line, char near * far *name, char near * far *typeText, char near * far *value,
	signed char far *how);
extern memberPlace dataMemberAt(unsigned far *block, unsigned line, unsigned class, int isPlace, memberEntry _ss *to, unsigned _ss *base);
extern int farTables(unsigned class);
extern char getMethod(unsigned far *block, unsigned line, unsigned class, int isPlace, unsigned _ss *name, void far * _ss *at,
	unsigned _ss *type, unsigned _ss *inherited);
extern classMember near *listClass(unsigned class, void far *object, unsigned _ss *members, unsigned _ss *functions);
extern void countMembersShown(unsigned far *block, unsigned _ss *members, unsigned _ss *functions);

/* ---- EVALUATE.C */
/* TEXT is an expression, with a format behind a comma; the names are those of PLACE. RESULT: its value, or a message. *ISCHANGEABLE:
   modifyExpressionValue() can give it another value. Both return 0, or how far the text was read when an error was found, from 1 on */
extern int expressionAsText(char far *text, char far *result, int far *isChangeable, int sideEffects, textPlace place, int unused);
extern int modifyExpressionValue(char far *text, char far *result);
extern int conditionMet(char far *text, char far *message);	/* 0: no, 1: yes, or as those two, but from 2 on */
#ifdef BC30
extern int itemFromExpression(char far *text, void far * far *at, bitPlace far *bits, unsigned far *type, unsigned far *registerNumber,
	int far *isPlace, int far *hasAddress);
#else
extern int itemFromExpression(unsigned *segment, char *text, void far * far *at, bitPlace far *bits, unsigned far *type,
	unsigned far *registerNumber, int far *isPlace, int far *hasAddress);
#endif
extern void setEvaluationPlace(textPlace place);
extern int assignThePart(void far *at, bitPlace bits, unsigned type, char far *text, char far *message);
extern TYPE addBaseClass(TYPE type, unsigned class, unsigned offset, int isVirtual);

#endif
