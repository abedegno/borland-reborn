/* opts: -mm -O -d */
/*
 * Reads the CodeView symbols a first time. That finds the names and how many records of each kind the
 * converted file has. The modules, the segments and the files are put in the temporary file already.
 */
#include <io.h>
#include <mem.h>
#include <stdio.h>
#include <string.h>
#include "TDCONVRT.H"
#include "CODEVIEW.H"

#define NEW_EXE		0x40		/* where the relocation table is, at the least, in a program for Windows */

struct EXE_HEADER {
	unsigned magic;
	int unused[11];
	int relocations;
	int unused2[19];
};

char readError[] = "Error reading from file: %s";
char badFormat[] = "Symbol table has invalid format";
char version1[] = "DNRB";
char version3[] = "NB00";
char linkVersion[] = "NB02";
char isNB02 = 0;
char isNewExe = 0;

/* match: the compiler puts these in the order of a sum over their names. The program
   has 4 and 20 bytes in these places that nothing uses. How many variables they were, and of what types,
   cannot be seen. */
char unusedOne[4];
char unusedTwo[20];
struct CV_HEADER cvHeader;
long symbolsAt;				/* in the input */
unsigned entryCount;			/* in the directory */

/* where type NUMBER is. BASE is the module's first type. */
long typeAddress(long base, register int number)
{
	struct CV_TYPE type;

	number -= FIRST_CV_TYPE;
	while (number--) {
		cachedRead(inFile, base, &type, sizeof type);
		base += type.length + 3;
	}
	return base;
}

/* The two next are for sort(). The segments are put in the order of their addresses. */

/* for sort(): by address, with a and b the numbers of two segments */
static int far pascal compareSegments(register int a, register int b)
{
	long difference;
	struct SEGMENT first;
	struct SEGMENT second;

	cachedRead(tmpFile, RECORD(places.segments, a, struct SEGMENT), &first, sizeof first);
	cachedRead(tmpFile, RECORD(places.segments, b, struct SEGMENT), &second, sizeof second);
	difference = (long)first.codeSegment - second.codeSegment;
	if (difference == 0)
		difference = (long)first.codeOffset - second.codeOffset;
	if (difference < 0)
		return -1;
	if (difference == 0)
		return 0;
	return 1;
}

/* for sort() */
static void far pascal swapSegments(register int a, register int b)
{
	struct SEGMENT first;
	struct SEGMENT second;

	cachedRead(tmpFile, RECORD(places.segments, a, struct SEGMENT), &first, sizeof first);
	cachedRead(tmpFile, RECORD(places.segments, b, struct SEGMENT), &second, sizeof second);
	cachedWrite(tmpFile, RECORD(places.segments, a, struct SEGMENT), &second, sizeof second);
	cachedWrite(tmpFile, RECORD(places.segments, b, struct SEGMENT), &first, sizeof first);
}

/* writes the modules, segments and correlations, and counts the lines */
static void near readModules(void)
{
	register int i;
	register int number;
	int file;
	struct CORRELATION correlation;
	int lastSegment;
	int lastOffset;
	long at;
	struct CV_ENTRY entry;
	int lineCount;
	int current;
	struct CV_SOURCE source;
	struct SEGMENT segment;
	struct MODULE module;
	struct CV_MODULE info;

	file = 1;
	lastSegment = -1;
	lastOffset = -1;
	number = 0;
	at = places.correlations;
	cachedRead(inFile, ENTRY(0), &entry, sizeof entry);
	/* bug: i is counted up here too, after the loop inside has read the next module's first entry. So
	   the second entry of each module but the first is not seen. It is most often the module's
	   publics, which are not of use here; if it is the lines, the module has none, and
	   convertLines() writes them over other tables. */
	for (i = 0; i < entryCount; i++) {
		current = entry.module;
		setmem(&module, sizeof module, 0);
		setmem(&segment, sizeof segment, 0);
		while (entry.module == current && i < entryCount) {
			if (entry.kind == CV_MODULE_INFO) {
				number++;
				cachedRead(inFile, symbolsAt + entry.offset, &info, sizeof info);
				segment.module = number;
				segment.codeSegment = info.segment;
				if (segment.codeSegment == lastSegment && info.length == 0)
					info.offset = lastOffset + 1;
				segment.codeOffset = info.offset;
				segment.codeLength = info.length;
				cachedWrite(tmpFile, RECORD(places.segments, number - 1, segment), &segment,
					sizeof segment);
				lastSegment = segment.codeSegment;
				lastOffset = segment.codeOffset;
			} else if (entry.kind == CV_LINES || entry.kind == CV_SEGMENT_LINES) {
				cachedRead(inFile, symbolsAt + entry.offset, &source, sizeof source);
				setmem(&correlation, sizeof correlation, 0);
				module.files = file;
				module.fileCount = 1;
				module.correlations = file;
				module.correlationCount = 1;
				segment.correlations = file;
				segment.correlationCount = 1;
				correlation.file = file;
				if (entry.kind == CV_SEGMENT_LINES)
					entry.offset += 2;
				cachedRead(inFile, symbolsAt + entry.offset + source.nameLength + 1, &lineCount,
					sizeof lineCount);
				correlation.lineCount = lineCount;
				correlation.lines = header.lines + 1;
				header.lines += correlation.lineCount;
				cachedWrite(tmpFile, at, &correlation, sizeof correlation);
				at += sizeof correlation;
				file++;
			}
			cachedRead(inFile, ENTRY(++i), &entry, sizeof entry);
		}
		cachedWrite(tmpFile, RECORD(places.modules, number - 1, module), &module, sizeof module);
		cachedWrite(tmpFile, RECORD(places.segments, number - 1, segment), &segment, sizeof segment);
	}
	sort(0, header.segments, compareSegments, swapSegments);
	for (i = 0; i < (int)header.segments; i++) {
		cachedRead(tmpFile, RECORD(places.segments, i, segment), &segment, sizeof segment);
		if (segment.correlations && segment.correlationCount) {
			at = RECORD(places.correlations, segment.correlations - 1, correlation);
			cachedRead(tmpFile, at, &correlation, sizeof correlation);
			correlation.segment = i + 1;
			cachedWrite(tmpFile, at, &correlation, sizeof correlation);
		}
	}
}

/* how many members an enumeration has. Adds their names. */
static int near pascal countValues(long base, register unsigned number)
{
	register int n;
	struct CV_TYPE type;
	long start;
	unsigned char c;
	long at;

	if (number >= FIRST_CV_TYPE) {
		cachedRead(inFile, start = typeAddress(base, number), &type, sizeof type);
		if (type.linkage == 1 && type.leaf == LF_LIST) {
			n = 0;
			at = start + sizeof type;
			for (;;) {
				cachedRead(inFile, at, &c, 1);
				if (c == LF_NAME) {
					n++;
					at++;
					cachedRead(inFile, at, &c, 1);
					addName(readName(c, at + 1));
					at += c + 1;
					cachedRead(inFile, at, &c, 1);
					switch (c) {
					case LF_CHAR:
						at += 2;
						break;
					case LF_SHORT:
						at += 3;
						break;
					default:
						at += 1;
					}
				} else
					return n;
			}
		}
	}
	fatal(untranslatable);
	return 0;
}

/* adds what a module's types become to symbols, types and members: a typedef is a symbol, the others are
   types. Names go to addName() */
static void near pascal countTypeRecords(long at, unsigned length, register int *symbols, register int *types,
	int *members, struct LIST *list)
{
	long base;
	long field;
	struct CV_TYPE type;
	unsigned char c;
	unsigned done;
	int number;

	base = at;
	done = 0;
	while (done < length) {
		cachedRead(inFile, at, &type, sizeof type);
		field = at + sizeof type;
		if (type.linkage == 1) {
			switch (type.leaf) {
			case LF_BITFIELD:
			case LF_PROCEDURE:
			case LF_LIST:
			case LF_NOTHING:
				break;
			case LF_TYPEDEF:
				cachedRead(inFile, field, &c, 1);
				if (c == LF_INDEX)
					field += 4;
				cachedRead(inFile, field, &c, 1);
				addName(readName(c, field + 1));
				countRecord(list, LAST_SEGMENT);
				(*symbols)++;
				break;
			case LF_FUNCTION:
				(*types)++;
				break;
			case LF_ARRAY:
				(*types)++;
				break;
			case LF_STRUCTURE:
				(*types)++;
				readNumber(&field);
				*members += (int)readNumber(&field) * 2;
				field += 4;
				cachedRead(inFile, field, &number, 2);
				countValues(base, number);
				field += 3;
				cachedRead(inFile, field, &c, 1);
				if (c != 0) {
					(*symbols)++;
					countRecord(list, LAST_SEGMENT);
					addName(readName(c, field + 1));
				}
				break;
			case LF_POINTER:
				(*types)++;
				break;
			case LF_ENUM:
				*types += 2;
				field += 3;
				cachedRead(inFile, field, &c, 1);
				addName(readName(c, field + 1));
				countRecord(list, LAST_SEGMENT);
				(*symbols)++;
				field += c + 2;
				cachedRead(inFile, field, &number, 2);
				*members += countValues(base, number);
				break;
			case LF_SKIP:
				fatal("TD does not support 'SKIP' records from incremental compilation\n");
				break;
			case LF_BASED:
				fatal("TD does not support based types\n");
				break;
			default:
				fatal(untranslatable);
			}
		} else
			fatal(untranslatable);
		done += type.length + 3;
		at += type.length + 3;
	}
}

/* the types of all modules */
static void near countTypes(void)
{
	register int i;
	register int number;
	struct CV_ENTRY entry;
	int symbols;
	int types;
	int members;

	number = 0;
	for (i = 0; i < entryCount; i++) {
		cachedRead(inFile, ENTRY(i), &entry, sizeof entry);
		if (entry.kind == CV_MODULE_INFO)
			number++;
		else if (entry.kind == CV_TYPES) {
			symbols = 0;
			types = 0;
			members = 0;
			message("\rCounting type records for module: %d", entry.module);
			countTypeRecords(symbolsAt + entry.offset, entry.length, &symbols, &types, &members,
				&lists[number]);
			header.symbols = header.symbols + symbols;
			header.types = header.types + types;
			header.members = header.members + members;
		} else if (entry.kind == CV_PACKED_TYPES)
			fatal("Can't translate a packed symbol table");
	}
	message("\n");
}

/* counts a module's symbols in LIST; returns the number of scopes */
static int near pascal countSymbols(long at, unsigned length, register struct LIST *list, unsigned segment)
{
	register int scopes;
	struct CV_SYMBOL symbol;
	unsigned done;
	int first;
	char depth;
	long field;
	unsigned char c;
	unsigned dataSegment;
	int unused;

	done = 0;
	scopes = 0;
	first = 1;
	depth = 0;
	while (done < length) {
		field = at + sizeof symbol;
		cachedRead(inFile, at, &symbol, sizeof symbol);
		switch (symbol.kind) {
		case S_PROCEDURE:
			field += 13;
			countRecord(list, segment);
			cachedRead(inFile, field, &c, 1);
			addName(readName(c, field + 1));
		case S_BLOCK:
			scopes++;
			depth++;
			break;
		case S_DATA:
			if (!depth) {
				cachedRead(inFile, field + 2, &dataSegment, 2);
				countRecord(list, dataSegment);
			} else
				countRecord(list, LAST_SEGMENT);
			field += 6;
			cachedRead(inFile, field, &c, 1);
			addName(readName(c, field + 1));
			break;
		case S_AUTO:
			field += 4;
			cachedRead(inFile, field, &c, 1);
			addName(readName(c, field + 1));
			countRecord(list, LAST_SEGMENT);
			break;
		case S_REGISTER:
			field += 3;
			cachedRead(inFile, field, &c, 1);
			addName(readName(c, field + 1));
			countRecord(list, LAST_SEGMENT);
			break;
		case S_END:
			depth--;
			break;
		case S_LABEL:
			if (!depth)
				countRecord(list, segment);
			else
				countRecord(list, LAST_SEGMENT);
			field += 3;
			cachedRead(inFile, field, &c, 1);
			addName(readName(c, field + 1));
			break;
		case S_SEGMENT:
			cachedRead(inFile, field, &dataSegment, 2);
			cachedRead(inFile, field + 2, &unused, 2);
			if (!first)
				fatal("TDCONVRT does not support the alloc_text pragma\n");
			first = 0;
			break;
		case S_SKIP:
			break;
		default:
			fatal(untranslatable);
		}
		done += symbol.length + 1;
		at += symbol.length + 1;
	}
	return scopes;
}

/* the symbols and scopes of all modules. Their scopes go into their segments in the temporary file */
static void near countScopes(void)
{
	register int i;
	register int number;
	int scopes;
	struct CV_ENTRY entry;
	struct LIST *list;
	int segmentNumber;
	struct CORRELATION correlation;
	long at;
	struct MODULE module;
	struct SEGMENT segment;

	number = 0;
	for (i = 0; i < entryCount; i++) {
		cachedRead(inFile, ENTRY(i), &entry, sizeof entry);
		if (entry.kind == CV_MODULE_INFO)
			number++;
		else if (entry.kind == CV_SYMBOLS) {
			segmentNumber = 0;
			cachedRead(tmpFile, RECORD(places.modules, number - 1, module), &module, sizeof module);
			list = &lists[number];
			/* a module without line numbers loses its symbols here */
			if (module.correlations) {
				cachedRead(tmpFile, RECORD(places.correlations, module.correlations - 1, correlation),
					&correlation, sizeof correlation);
				if ((segmentNumber = correlation.segment) != 0) {
					at = RECORD(places.segments, segmentNumber - 1, segment);
					cachedRead(tmpFile, at, &segment, sizeof segment);
					if ((scopes = countSymbols(symbolsAt + entry.offset, entry.length, list,
							segment.codeSegment)) != 0) {
						segment.scopes = header.scopes + 1;
						header.scopes += segment.scopeCount = scopes;
						cachedWrite(tmpFile, at, &segment, sizeof segment);
						at += sizeof segment;
					}
				}
			}
			header.symbols = header.symbols + totalOf(list);
		}
	}
}

/* counts the modules and the files, and adds their names */
static void near countModules(void)
{
	register int i;
	register int files;
	int modules;
	struct CV_ENTRY entry;

	modules = 0;
	files = 0;
	for (i = 0; i < entryCount; i++) {
		cachedRead(inFile, ENTRY(i), &entry, sizeof entry);
		if (entry.kind == CV_MODULE_INFO) {
			char far *p;
			char far *name;
			long at;
			struct CV_MODULE info;

			cachedRead(inFile, at = symbolsAt + entry.offset, &info, sizeof info);
			name = readName(info.nameLength, at + 13);
			p = name + farStrlen(name) - 1;
			while (p > name) {		/* without the extension */
				if (*p == '.') {
					*p = 0;
					break;
				}
				if (*p == '\\')
					break;
				p--;
			}
			addName(name);
			newList();
			modules++;
		} else if (entry.kind == CV_LINES || entry.kind == CV_SEGMENT_LINES) {
			struct CV_SOURCE source;
			long at;

			cachedRead(inFile, at = symbolsAt + entry.offset, &source, sizeof source);
			addName(readName(source.nameLength, at + 1));
			files++;
		}
	}
	header.segments = header.modules = modules;
	header.correlations = header.files = files;
}

/* the public symbols of a module */
static void near countPublics(long at, unsigned length, struct LIST *list)
{
	register unsigned done;
	register unsigned size;
	struct CV_PUBLIC public;

	done = 0;
	while (done < length) {
		cachedRead(inFile, at, &public, sizeof public);
		addName(readName(public.nameLength, at + sizeof public - 1));
		countRecord(list, public.segment);
		done += size = public.nameLength + sizeof public - 1;
		at += size;
	}
}

/* the publics are the first list */
void countGlobals(void)
{
	register int i;
	register struct LIST *list;
	struct CV_ENTRY entry;

	list = newList();
	for (i = 0; i < entryCount; i++) {
		cachedRead(inFile, ENTRY(i), &entry, sizeof entry);
		if (entry.kind == CV_PUBLICS)
			countPublics(symbolsAt + entry.offset, entry.length, list);
	}
	header.symbols = header.globals = totalOf(list);
}

/* counts everything, and then has it converted */
static void near countAll(void)
{
	initHeader();
	message("Counting symbols\n");
	countGlobals();
	countModules();
	placeTemp();
	message("Counting line number records\n");
	readModules();
	message("Counting scope records\n");
	countScopes();
	countTypes();
	placeTables();
	convert();
}

/* TAIL is the end of the file */
void readDirectory(register struct CV_HEADER *tail)
{
	long size;
	long length;

	size = lseek(inFile, 0L, SEEK_END);
	length = tail->directory;
	symbolsAt = size - length;
	if (symbolsAt > 0) {
		initNames(length);
		initCache();
		cachedRead(inFile, symbolsAt, &cvHeader, sizeof cvHeader);
		if (cvHeader.directory == -1)
			fatal(badFormat);
		cachedRead(inFile, symbolsAt + cvHeader.directory, &entryCount, sizeof entryCount);
		countAll();
	} else
		fatal(badFormat);
}

/* finds the symbols and converts them */
void openSymbols(void)
{
	struct CV_HEADER tail;
	struct EXE_HEADER exe;

	if (lseek(inFile, 0L, SEEK_SET) == -1)
		fatal(readError, fileName(inFile));
	if (fromDbg || (read(inFile, &exe, sizeof exe) != -1 && exe.magic == DOS_MAGIC && exe.relocations == NEW_EXE))
		isNewExe++;
	if (lseek(inFile, -8L, SEEK_END) == -1)
		fatal(readError, fileName(inFile));
	if (read(inFile, &tail, sizeof tail) != sizeof tail)
		fatal(readError, fileName(inFile));
	if (strncmp(tail.signature, version1, 4) == 0)
		fatal("Can't convert CodeView version 1 symbol tables");
	else if (strncmp(tail.signature, version3, 4) == 0)
		readDirectory(&tail);
	else if (strncmp(tail.signature, linkVersion, 4) == 0) {
		isNB02++;
		readDirectory(&tail);
	} else
		fatal(badFormat);
}
