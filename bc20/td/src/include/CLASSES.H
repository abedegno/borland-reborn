/* CLASSES.H: classes and the members of structures (CLASSES.C; VIRTBASE.C; VALUES.C) */
#ifndef CLASSES_H
#define CLASSES_H

#include "TDWNAMES.H"
#include "SYMBOLS.H"
#include "WINDOWS.H"

#ifdef TD286
/* match: the names on the right are those that the linker sees. Turbo C 2.01 puts the variables of CLASSES.C in the order of a
   hash of their names (SYMTAB.H); staticsOfProgram (PROGRAM.H) and mayShowList (VALUETXT.H) belong to them */
#define memoryRemains		hasMemory
#define knownVirtuals		virtualsFound
#define classListed		listingClass
#define namedClass		classToLookIn
#define virtualList		virtualBases
#define searchKind		searchKindUsed
#define selfOffset		offsetForThis
#define basesSeen		basesSeenSoFar
#endif

/* ---- types with more in them than typeRecord has. DEBUGTAB.H of ../tdump has them with bit fields */
typedef struct {
	unsigned char id;
	int name;
	long size;
	int members;
} longStruct;

typedef struct {
	unsigned char id;
	int name;
	int size;
	unsigned char info;		/* NEAR_C ... */
	int returns;
	int class;			/* the type of the class */
	int slot;			/* of a virtual function: where its address is in the virtual table */
	int symbol;			/* the function's own, or 0 */
	unsigned char unknown14;	/* nothing here reads these two */
	unsigned unknown15:4;
	unsigned kind:4;		/* MF_ */
} functionType;
#define MF_MEMBER	1
#define MF_DYNAMIC	8		/* of Turbo Pascal: found by its number, not by its place */

/* ---- member.bits. Without IS_FLAGGED it is the width of a bit field, or 0 */
#define IS_FLAGGED	0x40		/* alone: not a member; name is the offset where the next one begins */
#define MB_DESTRUCTOR	0x41
#define MB_CONSTRUCTOR	0x42
#define MB_VIRTUAL	0x44
#define MB_FUNCTION	0x48
#define MB_STATIC_FUNCTION 0x50
#define MB_STATIC	0x60		/* static data; value is the number of the symbol */
#define MB_TYPE		0x70		/* 3.0's: a type that was declared in the class; value is its number */
#define has(bits, flag)	(((bits) & (flag)) == (flag))
#define WIDTH_MASK	0x3F

/* ---- classes */
typedef struct {
	unsigned parents;		/* the first one's place in the table of parents */
	int parentCount;
	int members;
	int name;
	unsigned virtualPointer;	/* where an object has the address of its virtual table, or NO_POINTER */
	unsigned char info;
} classRecord;
#define NO_POINTER	0xFFFF
#define CI_STRUCT	1			/* in info: declared as a struct, and not as a class or object */
#define CI_FAR_TABLE	2			/* the virtual table is far */
#define CI_FAR_BASES	4			/* 3.0's; these two are (inferred): the pointers to virtual parents are far, */
#define CI_NEAR_BASES	8			/* and near all the same */
#define TABLE_OFFSET_31(c)	(((c)->info >> 4) << 1)	/* from version 3.10 of the symbol table on */
#define TABLE_OFFSET(c)	(((c)->info >> 2) << 1)	/* where the class's part of the table begins */
#define VIRTUAL_PARENT	0x8000			/* in the number of a parent */
#define CLASS_NUMBER	0x7FFF

typedef struct {			/* the classes of a scope */
	unsigned classes;		/* the number of the first one */
	unsigned count;
} scopeClasses;

typedef struct {			/* the classes and the overloaded functions of a module */
	unsigned overloads;		/* the number of the first one */
	int overloadCount;
	unsigned classes;		/* the number of the first one */
	unsigned classCount;
} moduleClasses;

typedef struct {			/* a place in the source where an overloaded function is used */
	int file;
	int line;
	int lineOffset;
	int name;			/* of the function that is meant */
} overload;

/* ---- how lookAmong() and findClassMember() look for a name */
extern int searchKind;
#define SEARCH_EXACT	0
#define SEARCH_PREFIX	1		/* all whose names begin with it are added to matches */
#define SEARCH_NUMBER	2		/* not a name, but the number of the member */
#define SEARCH_IN_CLASS	3		/* only in namedClass */

/* ---- members of structures (VALUES.C) */
#ifdef TD286
#define foundMember	memberNumber	/* match: for the order of the variables, see SYMTAB.H */
#endif
extern int foundMember;			/* the number of the last member found, or 0 */
/* match: the names on the right are those that the linker sees. It puts the functions of an overlay in the order of a hash of
   their names, and no better name fits into it */
#define countMembersFrom	countAllWantedInList
#define nthMember		locateNthInStructure
#define findMemberByName	matchMemberByNameInStructure
int far pascal putNameOfMember(typeRecord far *type, char *to, int n);
int far pascal putNthMemberName(int number, char *to, int n, int which);
int far pascal countMembersFrom(int number, int which);
int far pascal nthMember(int number, int *n, unsigned *offset, int *slot, unsigned *bit, int *width, int which);
int far pascal memberValues(int number, char *text, char *to, address *at, int start, int isUnion);
#if defined(BC30) && !defined(PROFILER)
member far * far pascal memberAt(int number);
#endif
int far pascal lookAmong(int number, char *name, unsigned *at, int *slot, unsigned *mask, char *bits, char kind);
void far pascal skipOverMember(member far *m, unsigned *bit, unsigned *offset, int *slot);
void far pascal virtualSlotOf(int *slot, int bits, int type);
int far pascal findMemberByName(int type, char *name, unsigned *offset, unsigned *mask, char *bits);
#ifdef BC30
int far virtualUnequal(int name);	/* for forEach() */
#endif
int far pascal membersOfType(typeRecord far *type);

/* ---- which members a function takes, for isAccepted() */
#define ANY_MEMBER	0
#define WANT_DATA	1
#define WANT_FUNCTIONS	2

/* ---- a member in the lists that listClass() makes */
typedef struct {
	int number;
	int class;			/* the one that has it: CLASS or a parent */
	unsigned bit;			/* where a bit field begins in its word */
	address at;
} classMember;

/* ---- a virtual parent that was visited already */
typedef struct {
	int class;
	address at;
	unsigned base;			/* offsetOfBase then */
	list *classes;			/* it and its own parents, in C++ */
} virtualParent;

/* ---- classes (CLASSES.C) */
#ifdef BC30
extern char anyVirtuals;		/* the walk came to a virtual parent */
#endif
#if !defined(BC30) || defined(TD286)	/* match: CLASSES.C has static variables in front of them; VIRTBASE.C declares those that it takes */
extern unsigned offsetOfBase;	/* where the part of the object for the parent begins that is looked at */
extern list *knownVirtuals;	/* the names of the virtual functions that have a slot already */
extern list *basesSeen;		/* the virtual parents that were visited */
extern list *virtualList;	/* a virtualParent for each of basesSeen */
#endif
extern int selfOffset;		/* what a thunk adds to `this` before it jumps to the function */
extern int namedClass;		/* for SEARCH_IN_CLASS */
extern char showInherited;	/* the members of parents belong to a class, too */

/* match: as above */
#define countMembers	countMembersType
#define typeOfMember	typeOfMemberOf
#define classRecordAt	getClassAt
classRecord far * far pascal classRecordAt(int number);
unsigned far * far pascal getParentClassFromTable(unsigned number);
moduleClasses far * far pascal moduleClassExtent(unsigned number);
scopeClasses far * far pascal scopeClassesAtNumber(unsigned number);
void far pascal textOfObject(address *at, int type, char *to);
void far pascal putNameText(int type, char *to, int n, int which);
int far pascal countMembers(int type, int which);
int far pascal countAllWithParents(int class, int which);
int far pascal getNthMember(address *at, int type, int n, char *to, char *where, unsigned *mask, int which);
int far pascal valueOfMember(address *at, int class, int n, char *to, char *where, unsigned *mask, int which);
int far pascal isMethod(int type);
int far pascal isMemberFunction(typeRecord far *type);		/* in CLASSES.C */
int far pascal countFunctions(int type);
char * far pascal formatLineInPane(window *w, address *to, list *l, int n, int type, int which);
int far pascal searchForClassNamedInScope(int scope, char *name);
int far pascal findClassInModuleWithName(int module, char *name);	/* in CLASSES.C */
void far pascal findAddressInVirtualTable(int class, address *at, unsigned slot, int type);
void far pascal startClassPrefix(int class, char *to);
int far pascal vtableSlotSize(int type);
int far pascal staticInClass(int class, char *name, unsigned *offset);
int far pascal findClassMember(int class, char *name, unsigned *offset, unsigned *mask, char *bits);
#ifdef BC30
void far pascal storedClassName(int class, char *to);
#else
#define storedClassName(class, to)	classNameTo(class, to)
#endif
int far pascal isParentType(int parent, int type);
int far pascal parentWithin(int parent, int class);
#ifdef BC30				/* PARENTSSIZE: of the parents before, when offsetOfBase has it already */
#define visitedAlready	visitedAlreadyVirtualParent
#ifdef TD286					/* otherwise VIRTBASE.C declares it. match: the order of the stubs */
int far pascal visitedAlready(address *at, unsigned *offset, int class, unsigned parentsSize);
#endif
#else
#ifndef PROFILER
int far pascal visitedAlreadyVirtualParent(address *at, unsigned *offset, int class);
#endif
#define visitedAlready(at, offset, class, parentsSize)	visitedAlreadyVirtualParent(at, offset, class)
#endif
int far pascal classByType(int type);
#ifdef BC30
void far memberNameWithClass(int class, int number, char *to, int withArguments);	/* CLASS: the one to put before it, or 0 */
#define PLAIN_MEMBER_NAME(number, to)	memberNameWithClass(0, number, to, 0)
#else
#define PLAIN_MEMBER_NAME(number, to)	readableNameOfMemberInto(number, to)
#endif
int far typeAndBitsOf(int number, int *bits);
void far pascal listClass(int class, list *functions, list *data, address *at);
void far readableNameOfMemberInto(int number, char *to);
void far pascal listObjectMembersInProgram(int type, list *functions, list *data, address *at);
int far pascal typePointerClass(int type);
int far pascal trueSize(int type, address *at);
void far pascal placeStaticMember(member far *m, address *to);
int far pascal isAccepted(int which, int bits);
int far pascal isStructKeyword(int class);
int far overloadNameHere(sourcePlace *p, int offset);
char * far pascal buildName(char *name, int class);
int far differsPrefixes(char *prefix, char *name);
int far parentNamed(int type, char *name);
int far pascal typeOfMember(member far *m);
int far pascal passThunk(address *at, int *added);
int far hasFarVirtualTable(int class);
int far keywordsKind(char *to, int bits, int type);
#ifdef BC30
void far plainNameInPlace(char *name, int withArguments);
int far classInClass(int class, char *name);
#else
void far plainNameInPlace(char *name);
#endif
void far pascal classNameTo(int class, char *to);

/* ---- virtual parents (VIRTBASE.C) */
int far pointedOffset(int parent, int type, address *at);
int far offsetOfParent(int parent, int type, address *at);
int far pascal moduleOfClass(unsigned class);
#ifdef BC30
int far pascal visitInParent(address *at, unsigned *offset, int class, unsigned parentsSize);
#else
int far pascal visitInParent(address *at, unsigned *offset, int class);
#endif
#ifndef TDW					/* there CLASSES.C has the function itself */
int far noteParentOffset(virtualParent *p);
#endif
void far pascal writePointerValue(address *at, typeRecord far *t, char *to);
#ifdef BC30
void far pascal readVirtualThunk(address *place, int *slot, int *table);
void far pascal writeMemberPointer(address *at, typeRecord far *t, char *to);
#endif
#ifndef BC30
extern char widthFormat[], widthBehind[];			/* "%d", " : %d". The texts from here to openObject are in CLASSES.C */
extern char farPointerFormat[], pointerFormat[], offsetFormat[];	/* of pointers to members */
extern char dynamicText[], constructorText[], destructorText[];	/* Pascal's words in front of a method */
#endif
extern char *openObject[], *closeObject[];			/* { and }; in Pascal ( and ) */
list * far pascal allParents(int class);
#ifndef BC30
overload far * far pascal overloadRecordNumber(int number);
#endif
#ifdef PROFILER
#define addressOfMember	tryQualifiedName			/* ADDRTEXT.C has another one, for "::name" */
#endif
int far pascal addressOfMember(int member, address *to, int *flags);	/* in MEMBNODE.C */

#endif
