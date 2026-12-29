/* E3.H: package E3: classes and the members of structures (ovr114, ovr115, ovr146). TD.H, A2.H, E1.H and E8.H come first */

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
	unsigned char unknown14;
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
#define CI_STRUCT	1		/* in info: declared as a struct, and not as a class or object */
#define CI_FAR_TABLE	2		/* the virtual table is far */
#define TABLE_OFFSET(c)	(((c)->info >> 2) << 1)	/* where the class's part of the table begins */
#define VIRTUAL_PARENT	0x8000		/* in the number of a parent */
#define CLASS_NUMBER	0x7FFF

typedef struct {
	unsigned classes;
	unsigned count;
} scopeClass;

typedef struct {
	unsigned overloads;
	int overloadCount;
	unsigned classes;
	unsigned classCount;
} moduleClass;

typedef struct {
	int file;
	int line;
	int lineOffset;
	int name;
} overload;

/* ---- how lookAmong() and findClassMember() look for a name */
extern int searchMode;			/* 94C6h */
#define SEARCH_EXACT	0
#define SEARCH_PREFIX	1		/* all whose names begin with it are added to matches */
#define SEARCH_NUMBER	2		/* not a name, but the number of the member */
#define SEARCH_IN_CLASS	3		/* only in namedClass */

/* ---- members of structures (MEMBERS.C, ovr146) */
extern int foundMember;			/* 9978h: number of the last member found, or 0 */
int far virtualUnequal(int name);
void far pascal skipOverMember(member far *m, unsigned *bit, unsigned *offset, int *slot);
int far pascal membersOfType(typeRecord far *type);
int far pascal memberValues(int number, char *text, char *to, address *at, int start, int isUnion);
int far pascal putNthNameFrom(int number, char *to, int n, int which);
int far pascal putNameOfType(typeRecord far *type, char *to, int n);
int far pascal countAllWantedInList(int number, int which);
void far pascal virtualSlotOf(int *slot, int bits, int type);
int far pascal locateNthInStructure(int number, int *n, unsigned *offset, int *slot, unsigned *bit, int *width, int which);
int far pascal lookAmong(int number, char *name, unsigned *at, int *slot, unsigned *mask, char *bits, char kind);
int far pascal matchMemberByNameInStructure(int type, char *name, unsigned *offset, unsigned *mask, char *bits);

/* ---- which members a function takes, for isAccepted() */
#define ANY_MEMBER	0
#define WANT_DATA	1
#define WANT_FUNCTIONS	2

/* ---- a member in the lists that listClass() makes */
typedef struct {
	int number;
	int class;
	unsigned bit;
	address at;
} classMember;

/* ---- a virtual parent that was visited already */
typedef struct {
	int class;
	address at;
	unsigned base;			/* baseOffset then */
	list *classes;			/* it and its own parents, in C++ */
} virtualParent;

/* ---- classes (CLASSES.C, ovr114) */
extern char memoryLeft;			/* 94B8h: 0 when a list had to stay incomplete */
extern unsigned baseOffset;		/* 94BAh: where the part of the object for the parent begins that is looked at */
extern list *virtualsSeen;		/* 94BCh: the names of the virtual functions that have a slot already */
extern int listedClass;			/* 94BEh */
extern list *parentsSeen;		/* 94C0h: the virtual parents that were visited */
extern list *foundIn;			/* 94C2h: the classes that have the name */
extern int thisOffset;			/* 94C4h: what a thunk adds to `this` before it jumps to the function */
extern unsigned programData;		/* 94CAh: segment of the program's data */
extern int namedClass;			/* 94CCh: for SEARCH_IN_CLASS */
extern list *virtualParents;		/* 94D0h: a virtualParent for each of parentsSeen */
extern char showInherited;		/* 3824h: the members of parents belong to a class, too */

scopeClass far * far pascal scopeClassesAtNumber(unsigned number);
moduleClass far * far pascal moduleRecordNumber(unsigned number);
classRecord far * far pascal getClassAt(int number);
unsigned far * far pascal getParentClassFromTable(unsigned number);
int far pascal realSizeHere(int type, address *at);
int far pascal classByType(int type);
list * far pascal allParents(int class);
void far pascal textOfObject(address *at, int type, char *to);
void far pascal putNameText(int type, char *to, int n, int which);
int far pascal countAllWithParents(int class, int which);
int far pascal countMembersType(int type, int which);
void far pascal placeStaticMember(member far *m, address *to);
int far pascal valueOfMember(address *at, int class, int n, char *to, char *where, unsigned *mask, int which);
int far pascal getNthMember(address *at, int type, int n, char *to, char *where, unsigned *mask, int which);
void far pascal findAddressInVirtualTable(int class, address *at, unsigned slot, int type);
int far pascal passThunk(address *at, int *added);
int far pascal functionBytes(int type);
void far pascal startClassPrefix(int class, char *to);
int far pascal typeOfMemberOf(member far *m);
char * far pascal formatLineInPane(window *w, address *to, list *l, int n, int type, int which);
int far pascal countFunctions(int type);
int far pascal typePointerClass(int type);
void far pascal classNameTo(int class, char *to);
int far pascal searchForClassNamedInScope(int scope, char *name);
int far lacksParent(int class, list *l);
int far pascal visitedAlreadyVirtualParent(address *at, unsigned *offset, int class);
char * far pascal buildName(char *name, int class);
char * far choiceName(int n);
int far pascal findClassMember(int class, char *name, unsigned *offset, unsigned *mask, char *bits);
int far pascal staticInClass(int class, char *name, unsigned *offset);
void far plainNameInPlace(char *name);
void far readableNameOfMemberInto(int number, char *to);
int far typeAndBitsOf(int number, int *bits);
int far pascal isAccepted(int which, int bits);
void far pascal listClass(int class, list *functions, list *data, address *at);
void far pascal listObjectMembersInProgram(int type, list *functions, list *data, address *at);
int far pascal isMethod(int type);
int far pascal parentWithin(int parent, int class);
int far pascal isParentType(int parent, int type);
overload far * far pascal overloadRecordNumber(int number);
int far overloadNameHere(sourcePlace *p, int offset);
int far pascal isStructKeyword(int class);
int far differsPrefixes(char *prefix, char *name);
int far parentNamed(int type, char *name);
int far hasFarVirtualTable(int class);
int far keywordsKind(char *to, int bits, int type);

/* ---- virtual parents (VIRTBASE.C, ovr115) */
int far pascal moduleOfClass(unsigned class);
int far pascal visitInParent(address *at, unsigned *offset, int class);
int far noteParentOffset(virtualParent *p);
void far pascal writePointerValue(address *at, typeRecord far *t, char *to);
int far offsetOfParent(int parent, int type, address *at);
int far pointedOffset(int parent, int type, address *at);

/* ---- texts of DGROUP that several files use */
extern char numberText[];		/* 5443h: "%d" */
extern char widthText[];		/* 5521h: " : %d", between texts that ovr148 and others use */
extern char widthFormat[], widthBehind[];	/* 3826h, 3829h: "%d", " : %d". From here on in CLASSES.C */
extern char farPointerFormat[], pointerFormat[], offsetFormat[];	/* 382Fh, 383Fh, 384Ch */
extern char dynamicText[], constructorText[], destructorText[];	/* 384Fh, 3858h, 3865h */
extern char commaText[];		/* 5B47h: "," */
extern char virtualText[];		/* 5871h: "VIRTUAL " */
extern char *openObject[], *closeObject[];	/* 533Dh, 5341h: { and }; in Pascal ( and ) */

/* ---- elsewhere */
char *strncpy(char *to, char *from, unsigned n);
int memcmp(void *a, void *b, unsigned n);
char *strchr(char *s, int c);
void far pascal behindStub(address *a, int flow);	/* from the stub of an overlaid function to its code */
void far putStepNode(int step);				/* E2.H, ovr078_024C */
extern heading far listTitles[];	/* seg349 */
#define PICK_MEMBER	8
