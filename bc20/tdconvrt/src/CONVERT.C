/* opts: -mm -O -d -y */
/*
 * Reads the CodeView symbols a second time and writes Turbo Debugger's.
 *
 * READER.C has counted everything, so each table has its place from the start, and the records are written
 * where they belong. The offsets of tables are in places, those of records in at, out and the like.
 */
#include <io.h>
#include <mem.h>
#include <stdio.h>
#include "TDCONVRT.H"
#include "CODEVIEW.H"

#define VERSION		0x209
#define SIMPLE_TYPES	24		/* records in simpleTypes */
#define KINDS		9		/* of types that CodeView has built in, and pointers to */
#define POINTER_TYPES	(3 * KINDS)
#define FIRST_TYPE	(SIMPLE_TYPES + POINTER_TYPES)
#define LABEL_TYPE	24
#define UINT_TYPE	10
#define WINDOWS_HEADER	0x10		/* bytes before the symbols of a program for Windows */
#define COPY_SIZE	0x1000
#define NO_SEGMENT	0xFFFF		/* symbols that are not static, and tags and types: the last in a list */

/* the types that need no record in CodeView. Some take two records. */
struct {
	struct TYPE nothing;
	struct LONG_TYPE schar, sint, slong, uchar, uint, ulong;
	struct TYPE single, real, extended, real48, boolean;
	struct LONG_TYPE pchar;
	struct TYPE squad, uquad, complex, label;
} simpleTypes = {
	{ TID_VOID },
	{ { TID_SCHAR, 0, 1 }, -128, 127 },
	{ { TID_SINT, 0, 2 }, -32768L, 32767 },
	{ { TID_SLONG, 0, 4 }, 0x80000000L, 0x7FFFFFFFL },
	{ { TID_UCHAR, 0, 1 }, 0, 255 },
	{ { TID_UINT, 0, 2 }, 0, 65535L },
	{ { TID_ULONG, 0, 4 }, 0, 0xFFFFFFFFL },
	{ TID_FLOAT, 0, 4 },
	{ TID_DOUBLE, 0, 8 },
	{ TID_EXTENDED, 0, 10 },
	{ TID_REAL48, 0, 6 },
	{ TID_BOOL, 0, 1 },
	{ { TID_PCHAR, 0, 1 }, 0, 255 },
	{ TID_SQUAD, 0, 8 },
	{ TID_UQUAD, 0, 8 },
	{ TID_COMPLEX, 0, 10 },
	{ TID_LABEL, 0, 0, 1 }
};

/* CodeView's numbers, and Turbo Debugger's for the first nine */
int cvTypes[POINTER_TYPES] = {
	0xA0, 0xA1, 0xA2, 0xA4, 0xA5, 0xA6, 0xA8, 0xA9, 0xAA,
	0xC0, 0xC1, 0xC2, 0xC4, 0xC5, 0xC6, 0xC8, 0xC9, 0xCA,
	0xE0, 0xE1, 0xE2, 0xE4, 0xE5, 0xE6, 0xE8, 0xE9, 0xEA
};
int tdTypes[KINDS] = { 2, 4, 6, 8, 10, 12, 14, 15, 16 };

/* CodeView has AL first, Turbo Debugger AX */
#define LAST_REGISTER	33
int registers[LAST_REGISTER + 1] = {
	8, 9, 10, 11, 12, 13, 14, 15,
	0, 1, 2, 3, 4, 5, 6, 7,
	24, 25, 26, 27, 28, 29, 30, 31,
	16, 17, 18, 19, 20, 21,
	0, 0, 'B', 'S'
};
char writeError[] = "Error writing to file: %s";

/* match: the compiler puts these in the order of a sum over their names */
int sortFrom;			/* the symbol that sort() calls 0 */
struct PLACES places;
int ownSymbols;			/* of the module that is converted, from 0 */
unsigned scopesDone;
struct LIST *moduleList;			/* how many symbols this module has in each segment */
struct {
	unsigned magic;
	unsigned lastPage;
	unsigned pages;
} exeStart;
struct DEBUG_HEADER header;
unsigned lastType;
unsigned membersDone;

/* The two next are for sort(). The symbols are put in the order of their addresses, static ones first. */

/* for sort(): by class, then by address */
static int far pascal compareSymbols(int a, int b)
{
	struct SYMBOL first;
	struct SYMBOL second;
	register int difference;
	register int order;

	cachedRead(outFile, RECORD(places.symbols, sortFrom + a, first), &first, sizeof first);
	cachedRead(outFile, RECORD(places.symbols, sortFrom + b, second), &second, sizeof second);
	if ((difference = (first.flags & CLASS) - (second.flags & CLASS)) == 0) {
		if (bySegment) {
			if ((order = first.segment - second.segment) == 0) {
				if ((unsigned)first.offset > (unsigned)second.offset)
					order = 1;
				else if ((unsigned)first.offset < (unsigned)second.offset)
					order = -1;
			}
			return order < 0 ? -1 : order > 0 ? 1 : 0;
		} else {
			long distance;

			distance = (((long)first.segment << 4) + (unsigned)first.offset)
				- (((long)second.segment << 4) + (unsigned)second.offset);
			return distance < 0 ? -1 : distance > 0 ? 1 : 0;
		}
	}
	return difference;
}

/* for sort() */
static void far pascal swapSymbols(register int a, register int b)
{
	struct SYMBOL first;
	struct SYMBOL second;

	cachedRead(outFile, RECORD(places.symbols, sortFrom + a, first), &first, sizeof first);
	cachedRead(outFile, RECORD(places.symbols, sortFrom + b, second), &second, sizeof second);
	cachedWrite(outFile, RECORD(places.symbols, sortFrom + a, first), &second, sizeof second);
	cachedWrite(outFile, RECORD(places.symbols, sortFrom + b, first), &first, sizeof first);
}

/* quicksort: N records from FIRST on */
void pascal sort(register int first, unsigned n, int far pascal (*compare)(int, int), void far pascal (*swap)(int, int))
{
	register unsigned i;
	unsigned last;
	unsigned left;

	while (1) {
		if (n < 2) {
			if (n == 2) {		/* never: meant for n < 3 */
				if (compare(first, last = first + 1) > 0)
					swap(first, last);
			}
			return;
		}
		/* the middle one of the first, the last and the middle record becomes the first */
		last = n - 1 + first;
		i = n / 2 + first;
		if (compare(i, last) > 0)
			swap(i, last);
		if (compare(i, first) > 0)
			swap(i, first);
		else if (compare(first, last) > 0)
			swap(first, last);
		if (n == 3) {
			swap(first, i);
			return;
		}
		i = first + 1;
		do {
			while (compare(i, first) < 0) {
				if (i >= last)
					goto split;
				i++;
			}
			while (i < last) {
				if (compare(first, last) <= 0)
					last--;
				else {
					swap(i, last);
					i++;
					last--;
					break;
				}
			}
		} while (i < last);
split:
		if (compare(i, first) < 0)
			swap(i, first);
		left = i - first;
		if (n -= left)
			sort(i, n, compare, swap);
		n = left;
	}
}

/* what is the same in every converted file */
void initHeader(void)
{
	header.magic = DEBUG_MAGIC;
	header.version = VERSION;
	header.caseSensitive = 1;
}

/* finds the place of each table in the output, and moves there what READER.C has put in the temporary file */
void placeTables(void)
{
	register unsigned i;
	struct SOURCE_FILE file;
	struct CORRELATION correlation;
	long at;
	struct PLACES old;
	struct MODULE module;
	struct SEGMENT segment;

	old = places;
	lseek(inFile, 0L, SEEK_SET);
	places.symbols = sizeof header;
	if (fromDbg || (read(inFile, &exeStart, sizeof exeStart) != -1 && exeStart.magic == DOS_MAGIC)) {
		if (!separate) {
			at = places.symbols;
			if (isNewExe)
				at += symbolsAt + WINDOWS_HEADER;
			else
				at = exeStart.lastPage + ((long)(exeStart.pages - (exeStart.lastPage ? 1 : 0)) << 9) + at;
			at += 15;
			at &= ~15L;
			places.symbols = at;
		}
	} else
		fatal(badSymbols);
	header.types = header.types + FIRST_TYPE;
	header.names = numberNames();
	places.modules = places.symbols + (long)header.symbols * sizeof(struct SYMBOL);
	places.files = places.modules + header.modules * sizeof(struct MODULE);
	places.lines = places.files + header.files * sizeof(struct SOURCE_FILE);
	places.scopes = places.lines + (long)header.lines * sizeof(struct LINE);
	places.segments = places.scopes + (long)header.scopes * sizeof(struct SCOPE);
	places.correlations = places.segments + header.segments * sizeof(struct SEGMENT);
	places.types = places.correlations + header.correlations * sizeof(struct CORRELATION);
	places.members = places.types + (long)header.types * sizeof(struct TYPE);
	places.end = places.members + (long)header.members * sizeof(struct MEMBER);
	places.names = places.end;
	for (i = 0; i < header.modules; i++) {
		cachedRead(tmpFile, RECORD(old.modules, i, module), &module, sizeof module);
		cachedWrite(outFile, RECORD(places.modules, i, module), &module, sizeof module);
	}
	for (i = 0; i < header.files; i++) {
		cachedRead(tmpFile, RECORD(old.files, i, file), &file, sizeof file);
		cachedWrite(outFile, RECORD(places.files, i, file), &file, sizeof file);
	}
	for (i = 0; i < header.segments; i++) {
		cachedRead(tmpFile, RECORD(old.segments, i, segment), &segment, sizeof segment);
		cachedWrite(outFile, RECORD(places.segments, i, segment), &segment, sizeof segment);
	}
	for (i = 0; i < header.correlations; i++) {
		cachedRead(tmpFile, RECORD(old.correlations, i, correlation), &correlation, sizeof correlation);
		cachedWrite(outFile, RECORD(places.correlations, i, correlation), &correlation, sizeof correlation);
	}
	close(tmpFile);
	tmpFile = 0;
	unlink(tempName);
}

/* finds the place of each table in the temporary file */
void placeTemp(void)
{
	places.modules = 0;
	places.files = (long)header.modules * sizeof(struct MODULE);
	places.segments = places.files + (long)header.files * sizeof(struct SOURCE_FILE);
	places.correlations = places.segments + (long)header.segments * sizeof(struct SEGMENT);
}

/* writes the simple types, and near, far and huge pointers to them */
void writeSimpleTypes(void)
{
	register int i;
	struct LONG_TYPE type;

	for (i = 0; i < SIMPLE_TYPES; i++)
		cachedWrite(outFile, RECORD(places.types, i, struct TYPE), (struct TYPE *)&simpleTypes + i,
			sizeof(struct TYPE));
	setmem(&type, sizeof type, 0);
	for (i = 0; i < POINTER_TYPES; i++) {
		type.type.info = 0;
		if (i < KINDS) {
			type.type.id = TID_NEAR;
			type.type.size = 2;
		} else {
			type.type.size = 4;
			type.type.id = TID_FAR;
			if (i >= 2 * KINDS)
				type.type.info = 1;
		}
		type.type.to = tdTypes[i % KINDS];
		cachedWrite(outFile, RECORD(places.types, i + SIMPLE_TYPES, struct TYPE), &type, sizeof(struct TYPE));
	}
	lastType = FIRST_TYPE;
}

/* the number of the name at AT in the input, or 0 when it is empty */
unsigned nameAt(long at)
{
	register unsigned number;
	unsigned char length;
	char far *name;

	number = 0;
	cachedRead(inFile, at, &length, 1);
	if (length) {
		name = readName(length, at + 1);
		number = nameNumber(name);
		farRelease(name);
	}
	return number;
}

/* the same for the name of a module, which loses its extension */
unsigned moduleNameAt(long at)
{
	register unsigned number;
	unsigned char length;
	char far *name;
	char far *p;

	number = 0;
	cachedRead(inFile, at, &length, 1);
	if (length) {
		name = readName(length, at + 1);
		p = name + farStrlen(name) - 1;
		while (p > name) {
			if (*p == '.') {
				*p = 0;
				break;
			}
			if (*p == '\\')
				break;
			p--;
		}
		number = nameNumber(name);
		farRelease(name);
	}
	return number;
}

/* where the next symbol of LIST in SEGMENT is written. The list's first symbol has the number FIRST. */
static long near pascal nextSymbol(register int first, struct LIST *list, unsigned segment)
{
	register struct COUNT *count;
	int n;

	n = list->n;
	count = list->counts;
	while (n--) {
		if (count->segment >= segment)
			break;
		if (n) {
			first += count->n;
			count++;
		}
	}
	first += count->used++;
	return places.symbols + (unsigned long)(unsigned)first * sizeof(struct SYMBOL);
}

/* the number for CodeView's type TYPE. MAP has the module's numbers, after how many there are. */
unsigned typeNumber(int far *map, register unsigned type)
{
	int i;

	if (type >= FIRST_CV_TYPE) {
		type = type - FIRST_CV_TYPE;
		if (*map < type)
			return 0;
		return (map + 1)[type];
	} else {
		type &= ~0x10;
		for (i = 0; i < KINDS; i++)
			if ((cvTypes[i] & ~CV_POINTER) == (type & ~CV_POINTER)) {
				if ((type & CV_POINTER) == CV_HUGE_POINTER)
					return i + SIMPLE_TYPES + 2 * KINDS + 1;
				if (type & CV_NEAR_POINTER)
					return i + SIMPLE_TYPES + 1;
				if (type & CV_FAR_POINTER)
					return i + SIMPLE_TYPES + KINDS + 1;
				return tdTypes[i];
			}
	}
	return 0;
}

/* the public symbols of a module, which are global. map is as in typeNumber() */
void convertPublics(long at, register unsigned length, int far *map)
{
	register unsigned done;
	struct CV_PUBLIC public;
	struct SYMBOL symbol;
	long out;

	done = 0;
	while (done < length) {
		cachedRead(inFile, at, &public, sizeof public);
		out = nextSymbol(0, lists, public.segment);
		setmem(&symbol, sizeof symbol, 0);
		symbol.name = nameAt(at + sizeof public - 2);
		symbol.type = typeNumber(map, public.type);
		symbol.segment = public.segment;
		symbol.offset = public.offset;
		symbol.flags = 0;
		cachedWrite(outFile, out, &symbol, sizeof symbol);
		done += public.nameLength + sizeof public - 1;
		at += public.nameLength + sizeof public - 1;
	}
}

/* how many symbols come before the module's next one that has no segment */
int symbolsUsed(void)
{
	register struct COUNT *count;
	register int used;
	unsigned n;

	count = moduleList->counts;
	n = moduleList->n;
	used = 0;
	while (n-- > 1) {
		used += count->n;
		count++;
	}
	used += count->used;
	return used;
}

/* writes the scopes of a module, and its procedures and static variables */
void convertStatics(long at, unsigned length, struct SEGMENT far *segment, int far *map)
{
	register int depth;
	register int count;		/* symbols in this scope */
	struct SYMBOL symbol;
	struct CV_SYMBOL record;
	unsigned done;
	int first;
	long out;
	long scopeAt;
	unsigned value;
	long field;
	struct SCOPE scope;

	depth = 0;
	done = 0;
	count = 0;
	first = 1;
	scopeAt = RECORD(places.scopes, segment->scopes - 1, scope);
	while (done < length) {
		field = at + sizeof record;
		cachedRead(inFile, at, &record, sizeof record);
		switch (record.kind) {
		case S_BLOCK:
		case S_PROCEDURE:
			if (!first) {
				if (count)
					scope.symbolCount = count;
				cachedWrite(outFile, scopeAt, &scope, sizeof scope);
				scopeAt += sizeof scope;
			} else
				first = 0;
			setmem(&scope, sizeof scope, 0);
			cachedRead(inFile, field, &value, 2);
			field += 2;
			scope.offset = value;
			if (record.kind == S_PROCEDURE) {
				out = nextSymbol(ownSymbols, moduleList, segment->codeSegment);
				setmem(&symbol, sizeof symbol, 0);
				symbol.segment = segment->codeSegment;
				symbol.offset = scope.offset;
				cachedRead(inFile, field, &value, 2);
				field += 2;
				symbol.flags = 0;
				symbol.type = typeNumber(map, value);
				symbol.name = nameAt(field + 9);
				cachedWrite(outFile, out, &symbol, sizeof symbol);
			}
			cachedRead(inFile, field, &value, 2);
			scope.length = value;
			depth++;
			count = 0;
			break;
		case S_DATA:
			if (!depth) {
				int offset;

				cachedRead(inFile, field, &offset, 2);
				field += 2;
				cachedRead(inFile, field, &value, 2);
				field += 2;
				out = nextSymbol(ownSymbols, moduleList, value);
				setmem(&symbol, sizeof symbol, 0);
				symbol.offset = offset;
				symbol.segment = value;
				cachedRead(inFile, field, &value, 2);
				field += 2;
				symbol.type = typeNumber(map, value);
				symbol.name = nameAt(field);
				cachedWrite(outFile, out, &symbol, sizeof symbol);
			} else
				count++;
			break;
		case S_AUTO:
			count++;
			break;
		case S_LABEL:
			if (!depth) {
				out = nextSymbol(ownSymbols, moduleList, segment->codeSegment);
				setmem(&symbol, sizeof symbol, 0);
				symbol.segment = segment->codeSegment;
				cachedRead(inFile, field, &value, 2);
				field += 2;
				symbol.offset = value;
				symbol.type = LABEL_TYPE;
				symbol.flags = 0;
				symbol.name = nameAt(field + 1);
				cachedWrite(outFile, out, &symbol, sizeof symbol);
			} else
				count++;
			break;
		case S_REGISTER:
			count++;
			break;
		case S_END:
			depth--;
		}
		done += record.length + 1;
		at += record.length + 1;
	}
	if (!first) {
		if (count)
			scope.symbolCount = count;
		cachedWrite(outFile, scopeAt, &scope, sizeof scope);
	}
}

/* writes the symbols inside the scopes */
void convertLocals(long at, unsigned length, unsigned segment, int far *map)
{
	register int depth;
	register int count;		/* parameters in this scope */
	struct SYMBOL symbol;
	struct CV_SYMBOL record;
	unsigned done;
	int first;
	int isC;
	long out;
	long scopeAt;
	long parameter;
	unsigned char number;
	int value;
	long field;
	long last;
	struct SYMBOL one;
	struct SYMBOL other;
	struct SCOPE scope;
	struct LONG_TYPE type;

	done = 0;
	depth = 0;
	first = 1;
	count = 0;
	isC = 0;
	scopeAt = RECORD(places.scopes, scopesDone, scope);
	parameter = 0;
	while (done < length) {
		field = at + sizeof record;
		cachedRead(inFile, at, &record, sizeof record);
		switch (record.kind) {
		case S_PROCEDURE:
			/* a C function's parameters are turned round */
			if (count > 1 && isC) {
				last = parameter + (count - 1) * sizeof symbol;
				while (last > parameter) {
					cachedRead(outFile, parameter, &one, sizeof one);
					cachedRead(outFile, last, &other, sizeof other);
					cachedWrite(outFile, parameter, &other, sizeof other);
					cachedWrite(outFile, last, &one, sizeof one);
					parameter += sizeof symbol;
					last -= sizeof symbol;
				}
			}
			cachedRead(inFile, field + 2, &value, 2);
			/* bug: a record has 8 bytes, not 16, and the first has the number 1. So this reads some
			   other type, or what follows the types. */
			cachedRead(outFile, RECORD(places.types, typeNumber(map, value), type), &type, sizeof type);
			isC = type.type.info == NEAR_C || type.type.info == FAR_C;
			count = 0;
		case S_BLOCK:
			if (!first) {
				cachedWrite(outFile, scopeAt, &scope, sizeof scope);
				scopeAt += sizeof scope;
			} else
				first = 0;
			cachedRead(outFile, scopeAt, &scope, sizeof scope);
			scopesDone++;
			scope.symbols = ownSymbols + symbolsUsed() + 1;
			depth++;
			break;
		case S_DATA:
			if (depth) {
				out = nextSymbol(ownSymbols, moduleList, NO_SEGMENT);
				setmem(&symbol, sizeof symbol, 0);
				cachedRead(inFile, field, &value, 2);
				field += 2;
				symbol.offset = value;
				cachedRead(inFile, field, &value, 2);
				field += 2;
				symbol.segment = value;
				cachedRead(inFile, field, &value, 2);
				field += 2;
				symbol.type = typeNumber(map, value);
				symbol.name = nameAt(field);
				cachedWrite(outFile, out, &symbol, sizeof symbol);
			}
			break;
		case S_AUTO:
			out = nextSymbol(ownSymbols, moduleList, NO_SEGMENT);
			setmem(&symbol, sizeof symbol, 0);
			cachedRead(inFile, field, &value, 2);
			field += 2;
			symbol.flags = CLASS_AUTO;
			if ((symbol.offset = value) > 0) {
				symbol.flags |= IS_PARAMETER;
				if (count == 0)
					parameter = out;
				count++;
				/* it goes to the scope outside this one */
				if (!isNB02) {
					scope.symbolCount--;
					scope.symbols++;
					cachedWrite(outFile, scopeAt, &scope, sizeof scope);
					scopeAt -= sizeof scope;
					cachedRead(outFile, scopeAt, &scope, sizeof scope);
					scope.symbolCount++;
					cachedWrite(outFile, scopeAt, &scope, sizeof scope);
					scopeAt += sizeof scope;
					cachedRead(outFile, scopeAt, &scope, sizeof scope);
				}
			}
			cachedRead(inFile, field, &value, 2);
			field += 2;
			symbol.type = typeNumber(map, value);
			symbol.name = nameAt(field);
			cachedWrite(outFile, out, &symbol, sizeof symbol);
			break;
		case S_LABEL:
			if (depth) {
				out = nextSymbol(ownSymbols, moduleList, NO_SEGMENT);
				setmem(&symbol, sizeof symbol, 0);
				symbol.segment = segment;
				cachedRead(inFile, field, &value, 2);
				field += 2;
				symbol.offset = field;	/* bug: meant to be value. This is a place in the input. */
				symbol.type = LABEL_TYPE;
				symbol.flags = 0;
				symbol.name = nameAt(field + 1);
				cachedWrite(outFile, out, &symbol, sizeof symbol);
			}
			break;
		case S_REGISTER:
			setmem(&symbol, sizeof symbol, 0);
			cachedRead(inFile, field, &value, 2);
			field += 2;
			if (value) {
				symbol.type = typeNumber(map, value);
				cachedRead(inFile, field, &number, 1);
				field += 1;
				if (number <= LAST_REGISTER)
					symbol.offset = registers[number];
				else
					fatal("Symbol is register variable not supported by TD\n");
				if ((symbol.name = nameAt(field)) != 0) {
					symbol.flags = CLASS_REGISTER;
					out = nextSymbol(ownSymbols, moduleList, NO_SEGMENT);
					cachedWrite(outFile, out, &symbol, sizeof symbol);
				}
			}
			break;
		case S_END:
			depth--;
		}
		done += record.length + 1;
		at += record.length + 1;
	}
	if (!first)
		cachedWrite(outFile, scopeAt, &scope, sizeof scope);
}

/* finds, for each scope of a segment, the scope that it is in */
void findParents(struct SEGMENT far *segment)
{
	register int n;
	register int found;
	long start;
	long before;
	long at;
	unsigned end;
	struct SCOPE outer;
	struct SCOPE scope;

	start = RECORD(places.scopes, segment->scopes - 1, scope);
	n = segment->scopeCount;
	at = start;
	while (n--) {
		found = 0;
		cachedRead(outFile, at, &scope, sizeof scope);
		end = scope.offset + scope.length;
		outer = scope;
		before = at;
		do {
			cachedRead(outFile, before, &outer, sizeof outer);
			if (outer.offset < scope.offset && outer.offset + outer.length >= end) {
				found = 1;
				break;
			}
		} while ((before -= sizeof scope) >= start);
		if (found)
			scope.parent = segment->scopes + (before - start) / sizeof scope;
		else
			scope.parent = 0;
		cachedWrite(outFile, at, &scope, sizeof scope);
		at += sizeof scope;
	}
}

/* a module's symbols: first those that belong to all of it, then those in its scopes */
void convertSymbols(long at, unsigned length, unsigned codeSegment, register struct MODULE *module,
	register struct SEGMENT *segment, int far *map)
{
	convertStatics(at, length, segment, map);
	module->symbolCount = symbolsUsed();
	convertLocals(at, length, codeSegment, map);
	findParents(segment);
}

/* the number that starts at *AT, which goes on to what follows it */
unsigned long readNumber(register long *at)
{
	unsigned long number;
	unsigned char leaf;
	unsigned word;
	long longWord;

	cachedRead(inFile, *at, &leaf, 1);
	switch (leaf) {
	case LF_WORD:
		cachedRead(inFile, *at + 1, &word, 2);
		number = word;
		*at += 3;
		break;
	case LF_LONG:
		cachedRead(inFile, *at + 1, &longWord, 4);
		number = longWord;
		*at += 5;
		break;
	default:
		number = leaf;
		*at += 1;
	}
	return number;
}

/* adds the tag of a struct or union; returns the number of its name */
unsigned addTag(long name, register unsigned type)
{
	struct SYMBOL symbol;
	long out;

	out = nextSymbol(ownSymbols, moduleList, NO_SEGMENT);
	setmem(&symbol, sizeof symbol, 0);
	symbol.name = nameAt(name);
	symbol.type = type;
	symbol.flags = CLASS_TAG;
	cachedWrite(outFile, out, &symbol, sizeof symbol);
	return symbol.name;
}

/* a typedef is a symbol here. name is where its name is in the input */
void addTypedef(long name, register unsigned type)
{
	struct SYMBOL symbol;
	long out;

	out = nextSymbol(ownSymbols, moduleList, NO_SEGMENT);
	setmem(&symbol, sizeof symbol, 0);
	symbol.name = nameAt(name);
	symbol.type = type;
	symbol.flags = CLASS_TYPEDEF;
	cachedWrite(outFile, out, &symbol, sizeof symbol);
}

/* Writes the members of a struct or union. TYPES and NAMES are CodeView's types with the lists of their types,
   and of their names and offsets. Returns whether it is a union: CodeView does not say. */
static int near pascal convertMembers(unsigned types, unsigned names, long base, int far *map)
{
	register int count;
	register unsigned namesDone;
	int isUnion;
	int size;
	int bits;			/* used in a word of bit fields, or 0 */
	int offset;
	int lastOffset;
	long out;
	long typesAt;
	long namesAt;
	unsigned typesLength;
	unsigned typesDone;
	unsigned namesLength;
	unsigned char c;
	unsigned type;
	struct MEMBER member;
	char width;

	isUnion = 0;
	count = 0;
	bits = 0;
	lastOffset = 0;
	out = RECORD(places.members, membersDone, member);
	typesAt = typeAddress(base, types);
	namesAt = typeAddress(base, names);
	typesDone = 1;
	namesDone = 1;
	cachedRead(inFile, typesAt + 1, &typesLength, 2);
	cachedRead(inFile, namesAt + 1, &namesLength, 2);
	typesAt += sizeof(struct CV_TYPE);
	namesAt += sizeof(struct CV_TYPE);
	while (typesDone < typesLength && namesDone < namesLength) {
		width = 0;
		cachedRead(outFile, out, &member, sizeof member);
		member.name = nameAt(namesAt + 1);
		cachedRead(inFile, namesAt + 1, &c, 1);
		size = c + 2;
		namesAt += size;
		namesDone += size;
		cachedRead(inFile, namesAt, &c, 1);
		if (c == LF_SHORT) {
			namesDone += 2;
			namesAt += 1;
			cachedRead(inFile, namesAt, &offset, 2);
			namesAt += 1;
		} else if (c == LF_CHAR) {
			namesAt += 1;
			namesDone++;
			cachedRead(inFile, namesAt, &c, 1);
			offset = c;
		} else
			offset = c;
		namesAt += 1;
		namesDone++;
		if (offset > lastOffset && bits != 0) {
			/* the rest of the word before */
			if (16 - bits) {
				unsigned name;

				name = member.name;
				member.bits = 16 - (char)bits;
				member.name = 0;
				member.type = UINT_TYPE;
				count++;
				cachedWrite(outFile, out, &member, sizeof member);
				out += sizeof member;
				cachedRead(outFile, out, &member, sizeof member);
				member.name = name;
			}
			lastOffset = offset;
			bits = 0;
		} else if (bits == 0) {
			struct NEW_OFFSET start;

			start.bits = IS_OFFSET;
			start.offset = offset;	/* bug: offsetHigh has no value */
			count++;
			cachedWrite(outFile, out, &start, sizeof start);
			out += sizeof member;
		}
		cachedRead(inFile, typesAt + 1, &type, 2);
		if ((member.type = typeNumber(map, type)) == 0 && type >= FIRST_CV_TYPE) {
			long field;
			struct CV_TYPE record;

			field = typeAddress(base, type);
			cachedRead(inFile, field, &record, sizeof record);
			if (record.leaf != LF_BITFIELD)
				fatal(untranslatable);
			else {
				cachedRead(inFile, field + 4, &c, 1);
				member.bits = c;
			}
			lastOffset = offset;
			cachedRead(inFile, field + 6, &c, 1);
			bits = member.bits + (width = c);
			member.type = UINT_TYPE;
		}
		/* a second member that starts at 0 */
		if (count > 1 && !isUnion && offset == 0 && (bits == 0 || width == 0))
			isUnion = 1;
		typesAt += 3;
		typesDone += 3;
		count++;
		cachedWrite(outFile, out, &member, sizeof member);
		out += sizeof member;
	}
	if (count) {
		out -= sizeof member;
		cachedRead(outFile, out, &member, sizeof member);
		member.bits |= LAST_MEMBER;
		cachedWrite(outFile, out, &member, sizeof member);
	}
	membersDone += count;
	return isUnion;
}

/* completes the types from OUT on, now that all have their numbers */
void finishTypes(long at, unsigned length, long out, int far *map)
{
	register unsigned done;
	register int size;		/* of a type, in records */
	long field;
	long base;
	struct CV_TYPE record;
	unsigned number;
	unsigned char c;
	struct LONG_TYPE type;

	base = at;
	done = 0;
	size = 0;
	cachedRead(outFile, out, &type, sizeof type);
	while (done < length) {
		cachedRead(inFile, at, &record, sizeof record);
		field = at + 3;
		switch (record.leaf) {
		case LF_TYPEDEF: {
			unsigned to;

			field += 1;
			cachedRead(inFile, field, &c, 1);
			if (c == LF_INDEX) {
				field += 1;
				cachedRead(inFile, field, &number, 2);
				to = typeNumber(map, number);
				field += 1;
			} else
				to = 1;
			addTypedef(field + 2, to);
			break;
		}
		case LF_FUNCTION:
			field += 2;
			cachedRead(inFile, field, &c, 1);
			if (c == LF_INDEX) {
				type.type.to = typeNumber(map, type.type.to);
				field += 2;
			}
			size = 1;
			break;
		case LF_ARRAY:
			field += 1;
			type.type.size = readNumber(&field) >> 3;
			type.type.to = typeNumber(map, type.type.to);
			size = 1;
			break;
		case LF_STRUCTURE: {
			unsigned names;

			type.type.to = membersDone + 1;
			field += 1;
			type.type.size = readNumber(&field) >> 3;
			readNumber(&field);
			cachedRead(inFile, field + 1, &number, 2);
			cachedRead(inFile, field + 4, &names, 2);
			if (convertMembers(number, names, base, map))
				type.type.id = TID_UNION;
			else
				type.type.id = TID_STRUCT;
			cachedRead(inFile, field + 7, &c, 1);
			if (c != 0)
				type.type.name = addTag(field + 7, (int)((out - places.types) / sizeof(struct TYPE)) + 1);
			size = 1;
			break;
		}
		case LF_POINTER:
			field += 2;
			cachedRead(inFile, field, &c, 1);
			if (c == LF_INDEX)
				type.type.to = typeNumber(map, type.type.to);
			size = 1;
			break;
		case LF_ENUM:
			field += 1;
			type.type.size = readNumber(&field) >> 3;
			size = 2;
			break;
		}
		done += record.length + 3;
		at += record.length + 3;
		if (size) {
			cachedWrite(outFile, out, &type, sizeof type);
			out += size * sizeof(struct TYPE);
			cachedRead(outFile, out, &type, sizeof type);
			size = 0;
		}
	}
}

/* gives the types of a module their numbers, in MAP */
void numberTypes(long at, unsigned length, int far *map)
{
	register unsigned done;
	struct CV_TYPE record;

	done = 0;
	while (done < length) {
		cachedRead(inFile, at, &record, sizeof record);
		switch (record.leaf) {
		case LF_BITFIELD:
		case LF_TYPEDEF:
		case LF_PROCEDURE:
		case LF_LIST:
		case LF_NOTHING:
			map++;
			break;
		case LF_FUNCTION:
		case LF_ARRAY:
		case LF_STRUCTURE:
		case LF_POINTER:
		case LF_ENUM:
			*map = lastType + 1;
			lastType++;
			map++;
			if (record.leaf == LF_ENUM)
				lastType++;
			break;
		}
		done += record.length + 3;
		at += record.length + 3;
	}
}

/* the type at *AT, which goes on to what follows it */
static unsigned near pascal typeAt(register long *at)
{
	register unsigned type;
	unsigned number;
	unsigned char leaf;

	type = 1;
	cachedRead(inFile, *at, &leaf, 1);
	switch (leaf) {
	case LF_NIL:
		*at += 1;
		break;
	case LF_INDEX:
		*at += 1;
		cachedRead(inFile, *at, &number, 2);
		type = number;
		*at += 2;
		break;
	default:
		fatal(untranslatable);
		*at += 1;
	}
	return type;
}

/* writes a module's types from OUT on, with CodeView's numbers in them; returns how many it has */
int startTypes(long at, unsigned length, long out)
{
	register int count;
	register int size;
	struct CV_TYPE record;
	long field;
	unsigned done;
	unsigned char c;
	struct LONG_TYPE type;

	done = 0;
	count = 0;
	size = 0;
	cachedRead(outFile, out, &type, sizeof type);
	while (done < length) {
		cachedRead(inFile, at, &record, sizeof record);
		if (record.linkage == 1) {
			field = at + 3;
			switch (record.leaf) {
			case LF_FUNCTION:
				type.type.id = TID_FUNCTION;
				field += 2;
				type.type.to = typeAt(&field);
				cachedRead(inFile, field, &c, 1);
				switch (c) {
				case CV_NEAR_C:
					type.type.info = NEAR_C;
					break;
				case CV_FAR_C:
					type.type.info = FAR_C;
					break;
				case CV_FAR_PASCAL:
					type.type.info = FAR_PASCAL;
					break;
				case CV_NEAR_PASCAL:
					type.type.info = NEAR_PASCAL;
					break;
				case CV_NEAR_FAST:
				case CV_FAR_FAST:
					fatal("TD does not support fastcall calling convention\n");
				default:
					fatal(untranslatable);
				}
				size = 1;
				break;
			case LF_ARRAY:
				type.type.id = TID_ARRAY;
				field += 1;
				readNumber(&field);
				type.type.to = typeAt(&field);
				size = 1;
				break;
			case LF_STRUCTURE:
				size = 1;
				break;
			case LF_POINTER:
				field += 1;
				cachedRead(inFile, field, &c, 1);
				switch (c) {
				case CV_FAR:
					type.type.id = TID_FAR;
					type.type.size = 4;
					break;
				case CV_NEAR:
					type.type.id = TID_NEAR;
					type.type.size = 2;
					break;
				case CV_HUGE:
					type.type.id = TID_FAR;
					type.type.size = 4;
					type.type.info = 1;
					break;
				default:
					fatal(untranslatable);
				}
				field += 1;
				type.type.to = typeAt(&field);
				size = 1;
				break;
			case LF_ENUM:
				type.type.id = TID_ENUM;
				size = 2;
				break;
			case LF_BITFIELD:
			case LF_TYPEDEF:
			case LF_PROCEDURE:
			case LF_LIST:
			case LF_NOTHING:
			case LF_SKIP:
				break;
			default:
				fatal(untranslatable);
				break;
			}
		} else
			fatal(untranslatable);
		done += record.length + 3;
		at += record.length + 3;
		count++;
		if (size) {
			cachedWrite(outFile, out, &type, sizeof type);
			out += size * sizeof(struct TYPE);
			cachedRead(outFile, out, &type, sizeof type);
			size = 0;
		}
	}
	return count;
}

/* converts a module's types; returns the map from CodeView's numbers to the new ones */
int far *convertTypes(long at, register unsigned length)
{
	int n;
	long out;
	int far *map;

	out = RECORD(places.types, lastType, struct TYPE);
	n = startTypes(at, length, out);
	map = farAllocate((n + 1) * sizeof *map);
	*map = n;
	numberTypes(at, length, map + 1);
	finishTypes(at, length, out, map);
	return map;
}

/* where MODULE's entry of KIND is in the directory, from AT on, or 0 */
static long near pascal findEntry(long at, register int module, char kind)
{
	struct CV_ENTRY entry;

	for (;;) {
		cachedRead(inFile, at, &entry, sizeof entry);
		if (entry.module == module) {
			if (entry.kind == kind)
				return at;
			at += sizeof entry;
		} else
			return 0;
	}
}

/* the types and the symbols of each module. Types come first, because the symbols need their numbers */
static void near convertModules(void)
{
	register int i;
	register int number;
	long entryAt;
	long found;
	int far *map;
	struct CORRELATION correlation;
	int modules;
	struct CV_ENTRY entry;
	struct CV_ENTRY part;
	int hasSymbols;
	int segmentNumber;
	struct MODULE module;
	struct SEGMENT segment;

	i = 0;
	modules = 0;
	ownSymbols = header.globals;
	cachedRead(inFile, entryAt = ENTRY(i), &entry, sizeof entry);
	while (i < entryCount) {
		number = 0;
		hasSymbols = 0;
		segmentNumber = 0;
		map = 0;
		if (entry.module == 0)
			break;
		if (entry.kind == CV_MODULE_INFO) {
			number = entry.module;
			message("\rProcessing symbol and type records for module: %d", entry.module);
			moduleList = lists + modules + 1;
			cachedRead(outFile, RECORD(places.modules, modules, module), &module, sizeof module);
			if (module.correlations) {
				cachedRead(outFile, RECORD(places.correlations, module.correlations - 1, correlation),
					&correlation, sizeof correlation);
				if ((segmentNumber = correlation.segment) != 0)
					cachedRead(outFile, RECORD(places.segments, segmentNumber - 1, segment),
						&segment, sizeof segment);
			}
			modules++;
		}
		if ((found = findEntry(entryAt, number, CV_TYPES)) != 0) {
			cachedRead(inFile, found, &part, sizeof part);
			map = convertTypes(symbolsAt + part.offset, part.length);
		}
		if ((found = findEntry(entryAt, number, CV_SYMBOLS)) != 0 && number) {
			cachedRead(inFile, found, &part, sizeof part);
			hasSymbols = 1;
			convertSymbols(symbolsAt + part.offset, part.length, segment.codeSegment, &module, &segment, map);
		}
		if ((found = findEntry(entryAt, number, CV_PUBLICS)) != 0) {
			cachedRead(inFile, found, &part, sizeof part);
			convertPublics(symbolsAt + part.offset, part.length, map);
		}
		if (number) {
			if (module.symbolCount)
				module.symbols = ownSymbols + 1;
			if (hasSymbols)
				ownSymbols += totalOf(moduleList);
		}
		farRelease(map);
		number = entry.module;
		do {
			i++;
			cachedRead(inFile, entryAt = ENTRY(i), &entry, sizeof entry);
		} while (entry.module == number && i < entryCount);
		cachedWrite(outFile, RECORD(places.modules, modules - 1, module), &module, sizeof module);
		if (segmentNumber)
			cachedWrite(outFile, RECORD(places.segments, segmentNumber - 1, segment), &segment, sizeof segment);
	}
	message("\n");
}

/* converts the lines at AT, and the name of their file; returns the language, by the file's name */
int convertLines(long at, long fileAt, long correlationAt, register int kind)
{
	register int language;
	long out;
	int count;
	struct SOURCE_FILE file;
	struct CORRELATION correlation;
	struct LINE line;
	char letter;
	struct CV_SOURCE source;
	struct LINE from;

	language = 0;
	cachedRead(inFile, at, &source, sizeof source);
	cachedRead(outFile, correlationAt, &correlation, sizeof correlation);
	cachedRead(outFile, fileAt, &file, sizeof file);
	out = places.lines + (long)(correlation.lines - 1) * sizeof line;
	file.name = nameAt(at);
	cachedRead(inFile, at += source.nameLength, &letter, 1);	/* the last of the name */
	at += 1;
	if (letter == 'c' || letter == 'C')
		language = LANGUAGE_C;
	else if (letter == 'm' || letter == 'M')
		language = LANGUAGE_ASM;
	if (kind == CV_SEGMENT_LINES) {
		cachedRead(inFile, at, &count, 2);
		at += 2;
	}
	cachedRead(inFile, at, &count, 2);
	at += 2;
	while (count--) {
		cachedRead(inFile, at, &from, sizeof from);
		cachedRead(outFile, out, &line, sizeof line);
		line.offset = from.offset;
		line.number = from.number;
		cachedWrite(outFile, out, &line, sizeof line);
		out += sizeof line;
		at += sizeof from;
	}
	cachedWrite(outFile, fileAt, &file, sizeof file);
	return language;
}

/* writes the names of the modules, and the files and their lines */
static void near convertFiles(void)
{
	register int modules;
	register int i;
	struct CV_ENTRY entry;
	long fileAt;
	long correlationAt;
	long moduleAt;
	struct MODULE module;
	struct CV_MODULE info;

	modules = 0;
	fileAt = places.files;
	correlationAt = places.correlations;
	moduleAt = places.modules;
	for (i = 0; i < entryCount; i++) {
		cachedRead(inFile, ENTRY(i), &entry, sizeof entry);
		if (entry.kind == CV_MODULE_INFO) {
			moduleAt = RECORD(places.modules, modules, module);
			modules++;
			cachedRead(inFile, symbolsAt + entry.offset, &info, sizeof info);
			cachedRead(outFile, moduleAt, &module, sizeof module);
			if (info.segments > 1 && module.correlationCount)
				fatal("TDCONVRT doesn't support more than one code segment per module\n");
			module.name = moduleNameAt(symbolsAt + entry.offset + 12);
			cachedWrite(outFile, moduleAt, &module, sizeof module);
		}
		if (entry.kind == CV_LINES || entry.kind == CV_SEGMENT_LINES) {
			cachedRead(outFile, moduleAt, &module, sizeof module);
			module.language = convertLines(symbolsAt + entry.offset, fileAt, correlationAt, entry.kind);
			cachedWrite(outFile, moduleAt, &module, sizeof module);
			fileAt += sizeof(struct SOURCE_FILE);
			correlationAt += sizeof(struct CORRELATION);
		}
	}
}

/* n bytes from one file to the other, from where they are */
void copyFile(int in, register int out, unsigned long n)
{
	register int result;
	char buffer[COPY_SIZE];

	result = 1;
	while (n > COPY_SIZE && result != -1) {
		if ((result = read(in, buffer, COPY_SIZE)) != -1)
			result = write(out, buffer, COPY_SIZE);
		n -= COPY_SIZE;
	}
	if ((result = read(in, buffer, n)) != -1)
		result = write(out, buffer, n);
	if (result == -1)
		fatal(writeError, fileName(out));
}

/* writes what is not in the cache: the program, the header and the names */
void writeOutput(void)
{
	register int result;
	long size;

	result = -1;
	flushFile(outFile);
	lseek(outFile, 0L, SEEK_SET);
	lseek(inFile, 0L, SEEK_SET);
	if (!separate) {
		copyFile(inFile, outFile, isNewExe ? symbolsAt : places.symbols - sizeof header);
		if (isNewExe)
			write(outFile, &header, WINDOWS_HEADER);
	}
	if ((result = write(outFile, &header, sizeof header)) != -1
			&& (result = lseek(outFile, places.names, SEEK_SET)) != -1)
		result = writeNames(outFile);
	if (isNewExe && !separate) {
		size = lseek(outFile, 0L, SEEK_CUR) + 8 - symbolsAt;
		write(outFile, "NB02", 4);
		write(outFile, &size, 4);
		lseek(outFile, symbolsAt, SEEK_SET);
		write(outFile, "NB02\377\377\377\377\377\377\377\377\377\377\377\377", WINDOWS_HEADER);
	}
	if (result == -1)
		fatal(writeError, fileName(outFile));
}

/* clears the members and scopes that were counted and not used */
void clearRest(void)
{
	long out;
	struct MEMBER member;
	struct SCOPE scope;

	if (membersDone < header.members) {
		out = RECORD(places.members, membersDone, member);
		while (membersDone < header.members) {
			cachedRead(outFile, out, &member, sizeof member);
			setmem(&member, sizeof member, 0);
			cachedWrite(outFile, out, &member, sizeof member);
			out += sizeof member;
			membersDone++;
		}
	}
	if (scopesDone < header.scopes) {
		out = RECORD(places.scopes, scopesDone, scope);
		while (scopesDone < header.scopes) {
			cachedRead(outFile, out, &scope, sizeof scope);
			setmem(&scope, sizeof scope, 0);
			cachedWrite(outFile, out, &scope, sizeof scope);
			out += sizeof scope;
			scopesDone++;
		}
	}
}

/* fills all tables. The global symbols are sorted last */
void convert(void)
{
	writeSimpleTypes();
	message("Filling TD line number records\n");
	convertFiles();
	convertModules();
	clearRest();
	message("Sorting TD symbol records\n");
	sortFrom = 0;
	sort(0, header.globals, compareSymbols, swapSymbols);
	message("Writing TD symbol table\n");
}
