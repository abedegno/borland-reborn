/* target: ovr192 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
/* in 3.0: 177 at 0000 */
/* cc in 3.0: BC30 */
/* opts in 3.0: -K -d */
/* opts101: -mm -p -Y -O -Z -d -y -DIDE -TjNOSMART */
/* The assembler lines send the file through TASM. In 1.01 the compiler seems to have assembled them itself: far calls are as it makes them,
   and only the encoding of `mov dl, al' in searchScope() differs */
/* SYMBOLS.C: the debugger: the symbol table of the program: its records, names, lines and files, and the search for a name */
/* shared with bcc/src: the capitals and small letters matter for the place in _BSS, not for the public name */
#define DEBUG_PROGRAM_STATE	Debug_program_state
#define DEBUG_PLACE	debug_plaCe
#include "NAMES30.H"
#include "RTL.H"
#include "DATA.H"
#include "IDE.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "HELPFILE.H"
#include "LOADPROG.H"
#include "EVALUATE.H"
#include "DEBUGTAB.H"
#include "COMPILER.H"
#include "INSPITEM.H"

extern void RTL_STRLWR(char far *text);

/* ---- what the debugger knows of the program and of the place where it stands: DEBUGTAB.H. In the order in which they lie in _BSS.
   FRAMES.C, CALLS.C and LOADSYM.C use them, too */
unsigned frameBp;
unsigned frameCs;
segmentRecord _seg *segmentsTable;
unsigned frameIp;
char showFlags;
unsigned far *callerSi;
unsigned far *callerDi;
char far *memberName;
unsigned frameSp;
debugPlace inspectedPlace;
unsigned callerBp;
unsigned callerCs;
int DEBUG_PROGRAM_STATE;
int foundNumber;
unsigned callerIp;
unsigned char DEBUG_LANGUAGE;
unsigned foundScope;
#ifdef BC30
variableRange _seg *variableRanges;
char spareBuffer[20];
#else
char _seg *overloadsOfProgram;
#endif
#ifdef REAL_MODE_PROGRAM
int inServer;			/* in BCX.OVY it lies here, a word that BC.EXE does not have */
#endif
unsigned callerSp;
scope _seg *scopesMemory;
correlation _seg *debugCorrelationTable;
unsigned functionNumber;
moduleRecord _seg *allModules;
unsigned char symbolsLoaded;
sourceFile _seg *programFilesTable;
symbol currentFunction;
char _seg *classList;
debugPlace DEBUG_PLACE;
unsigned far *frameSi;
unsigned far *frameDi;
lineRecord _seg *lineList;
char _seg *nameTable;
typeRecord _seg *typeTable;
moduleRecord far *moduleOfLine;
segmentRecord far *segmentOfLine;
unsigned nameLength;
unsigned nearbyLine;
unsigned _seg *nameOffsets;
int outOfScope;
char _seg *memberTable;
char _seg *parentTable;
symbol _seg *symbolTable;
registers savedRegisters;

/* The stack while LOADPROG.ASM starts and ends the program: a quarter of the compiler's text buffer, which has nameText and valueText
   further down */
char near *debuggerStack = TOKEN_TEXT_BUFFER + 0x800;

/* The types of plain expressions, for when no program is loaded: readEntry() takes the numbers 1 to 23 from here. An integer type has
   its smallest and largest value in the next record; its last field is the number of that record, counted from 0 */
typedef struct { long low, high; } valueRange;
static struct {
	typeRecord none;
	typeRecord signedChar;		valueRange signedCharRange;
	typeRecord signedInt;		valueRange signedIntRange;
	typeRecord signedLong;		valueRange signedLongRange;
	typeRecord unsignedChar;	valueRange unsignedCharRange;
	typeRecord unsignedInt;		valueRange unsignedIntRange;
	typeRecord unsignedLong;	valueRange unsignedLongRange;
	typeRecord real4, real8, real10, real6;
	typeRecord boolean;
	typeRecord character;		valueRange characterRange;
	typeRecord signedQuad, unsignedQuad, tenBytes;
} builtInTypes = {
	{ TID_VOID, 0, 0, 0, 0, 0 },
	{ TID_SCHAR, 0, 1, 0, 0, 2 },		{ -128L, 127L },
	{ TID_SINT, 0, 2, 0, 0, 4 },		{ -32768L, 32767L },
	{ TID_SLONG, 0, 4, 0, 0, 6 },		{ 0x80000000L, 0x7FFFFFFFL },
	{ TID_UCHAR, 0, 1, 0, 0, 8 },		{ 0L, 255L },
	{ TID_UINT, 0, 2, 0, 0, 10 },		{ 0L, 65535L },
	{ TID_ULONG, 0, 4, 0, 0, 12 },		{ 0L, 0xFFFFFFFFL },
	{ TID_FLOAT, 0, 4, 0, 0, 0 },
	{ TID_DOUBLE, 0, 8, 0, 0, 0 },
	{ TID_EXTENDED, 0, 10, 0, 0, 0 },
	{ TID_REAL48, 0, 6, 0, 0, 0 },
	{ TID_BOOL, 0, 1, 0, 0, 0 },
	{ TID_PCHAR, 0, 1, 0, 0, 19 },		{ 0L, 255L },
	{ TID_SQUAD, 0, 8, 0, 0, 0 },
	{ TID_UQUAD, 0, 8, 0, 0, 0 },
	{ TID_TBYTE, 0, 10, 0, 0, 0 }
};
int symbolFile = -1;		/* handle of the program's file, from which LOADSYM.C, readEntry() and loadName() read the tables; or -1 */

/* The line where a function begins. Of a function of a class, as class::name, the name is made that the compiler gives it, up to
   the parameters; NAME is then cut at the :: and stays so.
   bug (read, not run): a name class::member of 63 letters makes 64 letters and a 0, one byte more than text has */
sourceLine startLineOf(char far *name)
{
	symbol *s;
	sourceLine line;
	char far *member;
	void far *start;
	unsigned length;
	char text[64];

	member = RTL_STRCHR(name, ':');
	if (member && member[1] == ':' && STRING_LENGTH(name) < 64) {
		text[0] = '@';
		*member = 0;
		STRING_COPY(text + 1, name);
		STRING_APPEND(text, "@");
		member += 2;
		if (*member == '~') {
			if (!STRING_COMPARE(name, member + 1))
				member = "$bdtr";
		} else if (!STRING_COMPARE(name, member))
			member = "$bctr";
		STRING_APPEND(text, member);
		STRING_APPEND(text, "$");
		name = text;
	}
	s = findSymbol(name, 0, 1, 0, 0);
	line.file = 0;
	line.line = 0;
	if (!s)
		return line;
	line = lookUpLine(FAR_POINTER(s->segment, s->offset), &start, &length);
	return line;
}

/* does the program have lines in this segment? */
int hasLines(unsigned segment)
{
	segmentRecord near *p;
	unsigned i;

	for (p = 0, i = 0; i < tableHeader.segments; i++, p++)
		if (FIELD(segmentsTable, p, segment) == segment && FIELD(segmentsTable, p, correlationCount))
			return 1;
	return 0;
}

/* The last of COUNT symbols from FIRST at or before an address, if it is not before LOW. Its number, or 0, and a copy of it in *TO.
   The global symbols, and those of one module, are in the order of their addresses */
unsigned nearestAt(unsigned first, unsigned count, unsigned segment, unsigned offset, unsigned low, symbol far *to)
{
	symbol far *p;

	if (count < tableHeader.symbols || count == tableHeader.globals) {
		unsigned middle, there, from, last, at;

		if (!count)
			return 0;
		if (overlaid)
			segment = mapOverlay(segment);
		from = first;
		last = from + count - 1;
		while (from <= last) {
			middle = (from + last) >> 1;
			p = readEntry(T_SYMBOLS, middle, 0);
			if ((p->flags.class & 7) > SC_ABSOLUTE)
				goto below;
			there = p->segment;
			if (there == segment) {
				at = p->offset;
				if (at < offset) {
			below:
					from = middle + 1;
					continue;
				} else if (at > offset) {
			above:
					last = middle - 1;
					continue;
				}
				low = at;
				*to = *p;
				return middle;
			} else if (there < segment)
				goto below;
			else
				goto above;
		}
		if (last < first)
			return 0;
		p = readEntry(T_SYMBOLS, last, 0);
		if ((p->flags.class & 7) > SC_ABSOLUTE || p->segment != segment)
			return 0;
		at = p->offset;
		if (at < offset && at >= low) {
			low = at;
			*to = *p;
			return last;
		}
		return 0;
	}
	{
		unsigned i, best, number;

		if (overlaid)
			segment = mapOverlay(segment);
		best = 0;
		number = first;
		for (i = 0; i < count; i++, number++) {
			p = readEntry(T_SYMBOLS, number, 0);
			if (p->segment == segment) {
				if (p->offset > offset)
					continue;
				if (p->offset == offset) {
					*to = *p;
					return number;
				}
				if (p->offset >= low) {
					low = p->offset;
					*to = *p;
					best = number;
				}
			}
		}
		return best;
	}
}

/* the smallest block of a function that OFFSET is in, or 0 */
unsigned blockWithOffset(segmentRecord far *where, unsigned offset, scope _ss *to)
{
	int count;
	unsigned number;
	scope far *p;
	unsigned best;
	scope s;

	best = 0;
	count = where->scopeCount;
	for (number = where->scopes; count > 0; number++, count--) {
		p = readEntry(T_SCOPES, number, 0);
		if (p->offset <= offset && p->length + p->offset > offset) {
			s = *p;
			best = number;
		} else if (p->offset > offset)
			break;
	}
	if (best && to)
		*to = s;
	return best;
}

/* the line itself, when FILE has it, or the last one with code before it */
unsigned near nearestLineOf(unsigned file, unsigned line)
{
	sourceLine at;
	void far *address;

	at.file = file;
	at.line = line;
	if (addressOfStart(at, &address))
		return line;
	else
		return nearbyLine;
}

/* The number of a source file, or 0. When several have the name (a header with code), the one with this line or the nearest before it */
int lookUpFile(char far *name, unsigned line)
{
	unsigned best, matches, nearest;
	sourceFile near *p;
	unsigned other;
	unsigned i;

	for (i = best = matches = 0; i < tableHeader.files; i++) {
		p = (sourceFile near *)0 + i;
		if (FIELD(programFilesTable, p, name)) {
			STRING_COPY(TOKEN_TEXT_BUFFER, TEXT_AT(fileNames, FIELD(programFilesTable, p, name)));
			if (sameFile(TOKEN_TEXT_BUFFER, name)) {
				if (matches++) {
					if (matches == 2) {
						nearest = nearestLineOf(best, line);
						if (nearest == line)
							return best;
					}
					other = nearestLineOf(i + 1, line);
					if (other == line)
						return i + 1;
					if (other <= line && other >= nearest) {
						nearest = other;
						best = i + 1;
					}
				} else
					best = i + 1;
			}
		}
	}
	return best;
}

int filesCount(void)
{
	return tableHeader.files;
}

/* gives a source file another name; with an empty one it has none */
void setFileName(unsigned number, char far *name)
{
	sourceFile near *q;
	int change, grow;
	unsigned length, oldLength, rest, place, i, old;
	sourceFile near *p;

	if (number > tableHeader.files || number == 0)
		return;
	p = NEAR_RECORD(sourceFile, number);
	if (*name)
		length = STRING_LENGTH(name) + 1;
	else
		length = 0;
	if (FIELD(programFilesTable, p, name)) {
		old = FIELD(programFilesTable, p, name);
		oldLength = STRING_LENGTH(TEXT_AT(fileNames, old)) + 1;
		if (length == oldLength) {
			STRING_COPY(TEXT_AT(fileNames, old), name);
			return;
		}
		place = FIELD(programFilesTable, p, name);
		change = grow = length - oldLength;
		rest = fileNamesUsed - (old + oldLength);
		grow++;
		grow &= ~1;
		if (grow > 0) {
			if (RESIZE_POOL_BLOCK((unsigned far *)&fileNames, fileNamesUsed + grow)) {
				FIELD(programFilesTable, p, name) = 0;
				return;
			}
			fileNamesUsed += grow;
		}
		RTL_MEMMOVE(TEXT_AT(fileNames, old + length), TEXT_AT(fileNames, old + oldLength), rest);
		RTL_MEMMOVE(TEXT_AT(fileNames, old), name, length);
		if (grow < 0) {
			fileNamesUsed += grow;
			RESIZE_POOL_BLOCK((unsigned far *)&fileNames, fileNamesUsed);
		}
		for (q = 0, i = 0; i < tableHeader.files; i++, q++)
			if (FIELD(programFilesTable, q, name) > place)
				ADD_TO(FIELD(programFilesTable, q, name), change);
	} else if (length) {
		RESIZE_POOL_BLOCK((unsigned far *)&fileNames, fileNamesUsed + length);
		place = fileNamesUsed;
		fileNamesUsed += length;
		FIELD(programFilesTable, p, name) = place;
		RTL_MEMMOVE(TEXT_AT(fileNames, place), name, length);
	}
	if (!length)
		FIELD(programFilesTable, p, name) = 0;
	return;				/* match: the jump of this return is in the code */
}

/* the name of a source file, or 0 */
char far * getFileName(unsigned number)
{
	sourceFile near *p;

	if (number > tableHeader.files || !number)
		return 0;
	p = NEAR_RECORD(sourceFile, number);
	if (!FIELD(programFilesTable, p, name))
		return 0;
	STRING_COPY(TOKEN_TEXT_BUFFER, TEXT_AT(fileNames, FIELD(programFilesTable, p, name)));
	return TOKEN_TEXT_BUFFER;
}

/* a record of a table. With TO it is copied there, too */
void far * readEntry(tableNumber table, unsigned number, void _ss *to)
{
	tableKind near *k;
	char far *p;
	unsigned size;
	int wasRead;
	pageHead near *page;

	wasRead = 0;
	k = &tableKinds[table];
	size = k->size;
	if (table == T_TYPES) {
#ifdef TC101
		size /= 2;
#else
		size >>= 1;
#endif
		if (!symbolsLoaded) {
			p = (char far *)((typeRecord near *)&builtInTypes + (number - 1));
			goto copy;
		}
	}
	if (tablesInFile) {
		page = k->first;
		do {
			if (FIELD(pagePool.segment, page, number) == number) {
				FIELD(pagePool.segment, FIELD(pagePool.segment, page, next), previous) = FIELD(pagePool.segment, page, previous);
				FIELD(pagePool.segment, FIELD(pagePool.segment, page, previous), next) = FIELD(pagePool.segment, page, next);
				if (k->first == page)
					k->first = FIELD(pagePool.segment, page, next);
				FIELD(pagePool.segment, page, previous) = FIELD(pagePool.segment, k->first, previous);
				FIELD(pagePool.segment, page, next) = k->first;
				FIELD(pagePool.segment, FIELD(pagePool.segment, k->first, previous), next) = page;
				FIELD(pagePool.segment, k->first, previous) = page;
				p = pagePool.segment + FIELD(pagePool.segment, page, data);
				goto copy;
			}
			page = FIELD(pagePool.segment, page, previous);
		} while (k->first != page);
		page = k->first;
		k->first = FIELD(pagePool.segment, page, next);
		FIELD(pagePool.segment, page, number) = number;
		IDE_LSEEK(symbolFile, k->position + (unsigned long)(number - 1) * size, 0);
		IDE_READ(symbolFile, (unsigned far *)&pagePool, (unsigned)FIELD(pagePool.segment, page, data), k->size);
		wasRead++;
		p = pagePool.segment + FIELD(pagePool.segment, page, data);
	} else
		p = (char _seg *)*k->records + (number - 1) * size;
copy:
	if (wasRead && table == T_SYMBOLS) {
		symbol far *s;

		s = (symbol far *)p;
		if (s->flags.class == SC_STATIC)
			ADD_TO(s->segment, loadSegment);
	}
#ifdef REAL_MODE_PROGRAM
	/* a type may have two records, but behind the last one the segment ends, and with it what may be read */
	if (to) {
		if (table == T_TYPES && number < tableHeader.types)
			size <<= 1;
		RTL_MEMMOVE(to, p, size);
	}
#else
	if (to)
		RTL_MEMMOVE(to, p, k->size);
#endif
	return p;
}

/* the same, for the other files */
void far * readRecord(tableNumber table, unsigned number, void _ss *to)
{
	return readEntry(table, number, to);
}

/* The address of a line. When the line has no code, the result is 0, *TO is that of the last line before it that has some, and
   nearbyLine is its number */
int addressOfStart(sourceLine line, void far * far *to)
{
	moduleRecord near *m;
	lineRecord far *p;
	lineRecord this, next;
	segmentRecord near *s;
	correlation near *c;
	unsigned i, count, n, number, best;

	best = 0;
	for (m = 0, i = 0; i < tableHeader.modules; i++, m++) {
		if (FIELD(allModules, m, files) <= line.file && FIELD(allModules, m, files) + FIELD(allModules, m, fileCount) > line.file) {
			moduleOfLine = allModules + m;
			c = NEAR_RECORD(correlation, FIELD(allModules, m, correlations));
			n = FIELD(allModules, m, correlationCount);
			c += n - 1;
			for (; n > 0; c--, n--) {
#if defined(TC101) || defined(BC30)
				if (FIELD(debugCorrelationTable, c, file) != line.file)
					continue;
				{
#else
				if (FIELD(debugCorrelationTable, c, file) == line.file) {
#endif
					number = FIELD(debugCorrelationTable, c, lines) - 1;
					count = FIELD(debugCorrelationTable, c, lineCount);
					p = readEntry(T_LINES, (number >> 4) + 1, 0);
					next = p[number & 15];
					segmentOfLine = segmentsTable + (s = NEAR_RECORD(segmentRecord, FIELD(debugCorrelationTable, c, segment)));
					for (; count > 0; number++, count--) {
						this = next;
						if (count > 1) {
							p = readEntry(T_LINES, ((number + 1) >> 4) + 1, 0);
							next = p[(number + 1) & 15];
						}
						if (this.number > line.line)
							continue;
						if (next.offset == this.offset && count > 1) {
							if (next.number < line.line)
								continue;
						} else if (this.number < line.line) {
							if (this.number > best) {
								*to = FAR_POINTER(FIELD(segmentsTable, s, segment), this.offset);
								best = this.number;
							}
							continue;
						}
						if (this.number < best)
							continue;
						best = this.number;
						*to = FAR_POINTER(FIELD(segmentsTable, s, segment), this.offset);
						if (this.number == line.line || !DEBUG_LANGUAGE)
							return 1;
					}
				}
			}
		}
	}
	nearbyLine = best;
	return 0;
}

#ifdef BC30
/* Gives TAKE the address of each piece of code that the line has, or the last line before it with code. TAKE returns 0 to go on. The result is
   the number of addresses that it took. As in addressOfStart(), but one line can be in several functions made from a template */
int addressesOfLine(sourceLine line, int (far *take)(void far *address))
{
	moduleRecord near *m;
	lineRecord far *p;
	lineRecord this, next;
	segmentRecord near *s;
	correlation near *c;
	unsigned i, n, best, taken;
	unsigned count, number;

	best = 0;
	taken = 0;
	for (m = 0, i = 0; i < tableHeader.modules; i++, m++) {
		if (FIELD(allModules, m, files) <= line.file && FIELD(allModules, m, files) + FIELD(allModules, m, fileCount) > line.file) {
			moduleOfLine = allModules + m;
			c = NEAR_RECORD(correlation, FIELD(allModules, m, correlations));
			n = FIELD(allModules, m, correlationCount);
			c += n - 1;
			for (; n > 0; c--, n--) {
				if (FIELD(debugCorrelationTable, c, file) != line.file)
					continue;
				{
					number = FIELD(debugCorrelationTable, c, lines) - 1;
					count = FIELD(debugCorrelationTable, c, lineCount);
					p = readEntry(T_LINES, (number >> 4) + 1, 0);
					next = p[number & 15];
					segmentOfLine = segmentsTable + (s = NEAR_RECORD(segmentRecord, FIELD(debugCorrelationTable, c, segment)));
					for (; count > 0; number++, count--) {
						this = next;
						if (count > 1) {
							p = readEntry(T_LINES, ((number + 1) >> 4) + 1, 0);
							next = p[(number + 1) & 15];
						}
						if (this.number > line.line)
							continue;
						if (next.offset == this.offset && count > 1) {
							if (next.number < line.line)
								continue;
						} else if (this.number < line.line) {
							if (this.number > best)
								best = this.number;
							continue;
						}
						if (this.number < best)
							continue;
						best = this.number;
						if (this.number == line.line) {
							if (take(FAR_POINTER(FIELD(segmentsTable, s, segment), this.offset)))
								return taken;
							taken++;
						}
					}
				}
			}
		}
	}
	return taken;
}
#endif

/* the source line of an address, with the address where its code begins and the length of that code */
sourceLine lookUpLine(void far *address, void far * far *start, unsigned far *length)
{
	lineRecord line;
	segmentRecord far *p;
	correlation near *c;
	unsigned number, parts, count, isLast, end, begin, best;
	pageHead near *first;
	unsigned page, at;
	lineRecord far *q;
	unsigned firstPage, lastPage, nearPage, size;
	pageHead near *h;
	static sourceLine matchingLine;

	matchingLine.file = matchingLine.line = best = 0;
	p = findSegment(FP_SEG(address), FP_OFF(address));
	if (!p)
		return matchingLine;
	c = NEAR_RECORD(correlation, p->correlations);
	if (!programFilesTable[FIELD(debugCorrelationTable, c, file) - 1].name)
		return matchingLine;
	isLast = 1;
	parts = p->correlationCount;
	c += parts - 1;
	for (;;) {
		line.number = -1;
		number = FIELD(debugCorrelationTable, c, lines) - 1;
		count = FIELD(debugCorrelationTable, c, lineCount);
		firstPage = (number >> 4) + 1;
		lastPage = ((number + count - 1) >> 4) + 1;
		nearPage = firstPage;
		if (tablesInFile) {
			/* begins with a page that is in memory, when there is one that is nearer */
			h = first = tableKinds[T_LINES].first;
			do {
				if (FIELD(pagePool.segment, h, number) > nearPage && FIELD(pagePool.segment, h, number) <= lastPage &&
				    ((lineRecord _seg *)pagePool.segment + (lineRecord near *)FIELD(pagePool.segment, h, data))->offset <= FP_OFF(address))
					nearPage = FIELD(pagePool.segment, h, number);
				h = FIELD(pagePool.segment, h, previous);
			} while (h != first);
			if (nearPage != firstPage) {
				count -= ((nearPage - 1) << 4) - number;
				number = (nearPage - 1) << 4;
			}
		}
		page = (number >> 4) + 1;
		at = number & 15;
		q = (lineRecord far *)readEntry(T_LINES, page, 0) + at;
		if (parts > 1 && nearPage == firstPage)
			begin = q->offset;
		else
			begin = -1;
		while (q->offset < FP_OFF(address)) {
			if (!--count)
				break;
			line = *q;
			q++;
			if (++at == 16 && count > 1) {
				at = 0;
				page++;
				q = readEntry(T_LINES, page, 0);
			}
		}
		if (q->offset <= FP_OFF(address))
			line = *q;
		else if (line.number == -1)
			goto next;
#if defined(TC101) || defined(BC30)
		if (line.offset < best)
			goto next;
		{
#else
		if (line.offset >= best) {
#endif
			best = line.offset;
			matchingLine.line = line.number;
			matchingLine.file = FIELD(debugCorrelationTable, c, file);
			*start = FAR_POINTER(p->segment, best);
			for (;;) {
				size = q->offset - line.offset;
				if (size)
					break;
				line = *q;
				if (count <= 1) {
					if (isLast)
						end = p->offset + p->length;
					size = end - line.offset;
					break;
				}
				q++;
				count--;
				if (++at == 16) {
					at = 0;
					page++;
					q = readEntry(T_LINES, page, 0);
				}
			}
			*length = size;
			if (q->offset == FP_OFF(address) || parts == 1)
				return matchingLine;
		}
	next:
		if (!--parts)
			break;
		if (begin == -1) {
			q = (lineRecord far *)readEntry(T_LINES, firstPage, 0) + ((FIELD(debugCorrelationTable, c, lines) - 1) & 15);
			end = q->offset;
		} else
			end = begin;
		isLast = 0;
		c--;
	}
	return matchingLine;
}

/* ---- the texts of names, when they are not all in memory: blocks in pagePool, used ones and free ones, each kind in a ring */
#define AFTER(b, n)	((nameBlock near *)((char near *)(b) + (n)))

static void near addFree(nameBlock near *b, unsigned size)
{
	FIELD(pagePool.segment, b, name) = -1;
	FIELD(pagePool.segment, b, size) = size;
	if (!firstFreeBlock) {
		firstFreeBlock = b;
		FIELD(pagePool.segment, b, next) = FIELD(pagePool.segment, b, previous) = b;
	} else {
		FIELD(pagePool.segment, b, next) = firstFreeBlock;
		FIELD(pagePool.segment, b, previous) = FIELD(pagePool.segment, firstFreeBlock, previous);
		FIELD(pagePool.segment, FIELD(pagePool.segment, b, previous), next) = b;
		FIELD(pagePool.segment, FIELD(pagePool.segment, b, next), previous) = b;
	}
}

static void near removeFree(nameBlock near *b)
{
	if (FIELD(pagePool.segment, b, next) == b)
		firstFreeBlock = 0;
	else {
		FIELD(pagePool.segment, FIELD(pagePool.segment, b, previous), next) = FIELD(pagePool.segment, b, next);
		FIELD(pagePool.segment, FIELD(pagePool.segment, b, next), previous) = FIELD(pagePool.segment, b, previous);
		if (b == firstFreeBlock)
			firstFreeBlock = FIELD(pagePool.segment, b, next);
	}
}

/* B, when SIZE bytes fit into it or into it and the free blocks behind it, which are joined to it; or 0 */
static nameBlock near * near hasRoom(nameBlock near *b, unsigned size)
{
	unsigned total;
	nameBlock near *following;

	total = FIELD(pagePool.segment, b, size);
	while (total < size) {
		following = AFTER(b, total);
		if ((unsigned)following < pagePool.used && FIELD(pagePool.segment, following, name) == -1) {
			FIELD(pagePool.segment, b, size) = total = total + FIELD(pagePool.segment, following, size);
			removeFree(following);
		} else
			return 0;
	}
	return b;
}

/* takes SIZE bytes from the end of a free block, for a name; it becomes the last of the used ones */
static nameBlock near * near takeBlock(nameBlock near *b, unsigned size)
{
	unsigned rest;
	nameBlock near *taken;

	rest = FIELD(pagePool.segment, b, size) - size;
	if (!rest) {
		removeFree(b);
		taken = b;
	} else {
		taken = AFTER(b, rest);
		FIELD(pagePool.segment, b, size) = rest;
	}
	FIELD(pagePool.segment, taken, previous) = FIELD(pagePool.segment, firstName, previous);
	FIELD(pagePool.segment, taken, next) = firstName;
	FIELD(pagePool.segment, taken, size) = size;
	FIELD(pagePool.segment, FIELD(pagePool.segment, firstName, previous), next) = taken;
	FIELD(pagePool.segment, firstName, previous) = taken;
	return taken;
}

/* a block for a text of LENGTH bytes; when there is no room, the names that were read first go */
static nameBlock near * near newBlock(unsigned length)
{
	nameBlock near *b;
	nameBlock near *found;

	length = BLOCK_SIZE(length);
	for (;;) {
		b = firstFreeBlock;
		if (b)
			do {
				found = hasRoom(b, length);
				if (found)
					return takeBlock(b, length);
				b = FIELD(pagePool.segment, b, next);
			} while (b != firstFreeBlock);
		b = firstName;
		firstName = FIELD(pagePool.segment, b, next);
		FIELD(pagePool.segment, FIELD(pagePool.segment, b, next), previous) = FIELD(pagePool.segment, b, previous);
		FIELD(pagePool.segment, FIELD(pagePool.segment, b, previous), next) = FIELD(pagePool.segment, b, next);
		addFree(b, FIELD(pagePool.segment, b, size));
		found = hasRoom(b, length);
		if (found)
			return takeBlock(found, length);
	}
}

#ifdef BC30
#define THIS_FIRST(n)	((n) & 0xFFFF)		/* match: the mask gives no code, but the compiler works out this side first then */
#else
#define THIS_FIRST(n)	(n)
#endif

/* the text of a name */
char far * loadName(unsigned number)
{
	unsigned length;
	nameBlock near *b;

	if (!tablesInFile)
		return nameTable + nameOffsets[number - 1];
	b = firstName;
	do {
		if (FIELD(pagePool.segment, b, name) == number)
			/* match: with the cast -O does not join this with the last return */
			return MK_FP(pagePool.segment, (unsigned long)(unsigned)(b + 1));
		b = FIELD(pagePool.segment, b, next);
	} while (b != firstName);
	length = NAME_POSITIONS[THIS_FIRST(number)] - NAME_POSITIONS[number - 1];
	b = newBlock(length);
	IDE_LSEEK(symbolFile, NAME_POSITIONS[number - 1], 0);
	IDE_READ(symbolFile, (unsigned far *)&pagePool, (unsigned)(b + 1), length);
	FIELD(pagePool.segment, b, name) = number;
	if ((tableHeader.flags & DF_CASE) == 0)
		RTL_STRLWR(pagePool.segment + (char near *)(b + 1));
	return pagePool.segment + (char near *)(b + 1);
}

/* the same, for the other files */
char far * nameOf(unsigned number)
{
	return loadName(number);
}

/* The place of a name in nameHash. Of a function of a class only the part before the parameters counts; nameLength becomes the
   length of what counts */
unsigned hashName(char far *name)
{
	unsigned key;
	char far *parameters;

	key = STRING_LENGTH(name);
	if (*name == '@') {
		parameters = RTL_STRCHR(name, '$');
		if (parameters)
			key = parameters - name;
	}
	nameLength = key;
	if (key > 1)
		key = (key << 6) + *(unsigned far *)name + (*(unsigned far *)(name + (key - 2)) << 3);
	else
		key = *name;
	return key & (HASH_KEYS - 1);
}

/* a name in the hash table, or 0. It comes to the front of its chain */
static hashedName near * near findName(char *name)
{
	unsigned key;
	hashedName near *e, near *last;

	key = hashName(name);
	e = nameHash[key];
	last = 0;
	while (e) {
#ifdef TC101
		if (!compareLetters(name, loadName(FIELD(hashedNames.segment, e, name)), nameLength)) {
#else
		if (!compareLetters(name, loadName(FIELD(hashedNames.segment, e, name)), nameLength + 1)) {
#endif
			if (last) {
				FIELD(hashedNames.segment, last, next) = FIELD(hashedNames.segment, e, next);
				FIELD(hashedNames.segment, e, next) = nameHash[key];
				nameHash[key] = e;
			}
			return e;
		}
		last = e;
		e = FIELD(hashedNames.segment, e, next);
	}
	return 0;
}

/* Looks for a name among COUNT symbols from FIRST: the result and foundNumber, and a copy in *TO. TAGS: 0 no names of structures, 1
   only these, 2 other names first, then these. A name @class@function$parameters is compared only up to the $; when it fits several
   functions, the result is 0 and foundNumber is 1. HASHED may have the name's place in the hash table */
symbol * searchScope(unsigned first, unsigned count, char *name, hashedName near *hashed, int tags, symbol _ss *to)
{
	symbol far *p;
	int mangled, matches;
	static symbol foundSymbol;

	mangled = *name == '@' && RTL_STRCHR(name, '$');
	matches = 0;
	if (!symbolsLoaded) {
		foundNumber = 0;
		return 0;
	}
	if (tablesInFile) {
		unsigned near *at, n;
		hashedName near *h;

		h = hashed;
		if (!h) {
			h = findName(name);
			if (!h) {
				foundNumber = 0;
				return 0;
			}
		}
		if (tags > 1) {
			symbol *s;

			s = searchScope(first, count, name, h, 0, to);
			if (s)
				return s;
			tags = 1;
		}
		at = FIELD(hashedNames.segment, h, symbols);
		n = FIELD(hashedNames.segment, h, count);
		do {
			unsigned number;

			number = *((unsigned _seg *)symbolNumbers.segment + at);
			if (number >= first && first + count > number) {
				foundNumber = number;
				p = readEntry(T_SYMBOLS, number, 0);
				if (tags) {
					if (p->flags.class == SC_TAG)
						goto found;
				} else if (p->flags.class != SC_TAG)
					goto found;
			}
			at++;
		} while (--n);
	} else {
		symbol near *best;
		char far *text;
		symbol near *s;

		if (tags > 1) {
			symbol *t;

			t = searchScope(first, count, name, 0, 0, to);
			if (t)
				return t;
			tags = 1;
		}
		for (s = NEAR_RECORD(symbol, first); count > 0; count--, s++, first++) {
			text = nameTable + nameOffsets[FIELD(symbolTable, s, name) - 1];
			asm	les	bx, text
			asm	mov	si, word ptr name
			_DL = 0;
			asm	cld
			do {
				asm	lodsb
				if (_AL != *(char _es *)_BX)
					goto next;
				if (_AL == '$' && mangled && _DL != '@')
					break;
#ifdef TC101
				asm	db	88h, 0C2h	/* match: mov dl, al, as the compiler's own assembler writes it; TASM writes 8Ah, 0D0h */
#else
				asm	mov	dl, al
#endif
				asm	inc	bx
			} while (_AL);
			if (tags) {
				if ((symbolTable + s)->flags.class != SC_TAG)
					goto next;
			} else if ((symbolTable + s)->flags.class == SC_TAG)
				goto next;
			if (!mangled) {
				foundNumber = first;
				p = symbolTable + s;
				goto found;
			}
			if (matches) {
				foundNumber = 1;
				return 0;
			}
			matches++;
			foundNumber = first;
			best = s;
		next:	;
		}
		if (matches) {
			p = symbolTable + best;
			goto found;
		}
	}
	foundNumber = 0;
	return 0;
found:
	RTL_MEMMOVE(&foundSymbol, p, sizeof(symbol));
	if (to)
		RTL_MEMMOVE(to, p, sizeof(symbol));
	return &foundSymbol;
}

/* the same, for the other files */
symbol * lookInRange(unsigned first, unsigned count, char near *name, hashedName near *hashed, int tags, symbol _ss *to)
{
	return searchScope(first, count, name, hashed, tags, to);
}

extern char thisText[];						/* LOADSYM.C, in 1.01 CALLS.C: "this" */

/* When the scope is in a function of a class: the symbol of its parameter `this', if the function is on the stack; if not, outOfScope is
   set. With a scope of its own, memberName must be a member of the class */
symbol * getInstance(unsigned scopeNumber)
{
	scope far *p;
	unsigned last;
	symbol far *s;
	typeRecord far *t;
	unsigned class;
	unsigned number, function;
	static symbol foundThis;

	outOfScope = 0;
	number = scopeNumber;
	if (!number) {
		number = outerScope;
		if (!number)
			return 0;
	}
	last = 0;
	while (number) {
		p = readEntry(T_SCOPES, number, 0);
		if (!p->parent)
			break;
		last = number;
		number = p->parent;
	}
	function = p->function;
	if (!function || !last)
		return 0;
	if (function == NO_FUNCTION) {
		symbol nearest;
		moduleRecord near *m;

		if (!placeFlags.hasModule)
			return 0;
		m = currentModule;
		function = nearestAt(FIELD(allModules, m, symbols), FIELD(allModules, m, symbolCount), frameCs, p->offset, 0, &nearest);
		if (!function)
			return 0;
	}
	s = readEntry(T_SYMBOLS, function, 0);
	t = readEntry(T_TYPES, s->type, 0);
	if (t->id != TID_SPECIAL)
		return 0;
	t = readEntry(T_TYPES, CLASS_OF(t), 0);
	class = t->to;
	p = readEntry(T_SCOPES, last, 0);
	s = searchScope(p->symbols, p->symbolCount, thisText, 0, 0, 0);
	if (!FP_OFF(s))
		return 0;
	if (scopeNumber) {
		long a;
		int b, c, saved;

		saved = foundNumber;
		if (memberOfClass(class, memberName, 0L, &a, &b, &c))
			return 0;
		foundNumber = saved;
	}
	firstFrame();
	while (nextFrame())
		if (functionNumber == function) {
			RTL_MEMMOVE(&foundThis, s, sizeof(symbol));
			return &foundThis;
		}
	outOfScope = 1;
	return 0;
}

/* Looks for a name as the program means it at the current place: with LOCALS in the scopes around it and among the members of the
   function's class, with OTHERS in the module and among the global symbols, as C, Pascal and C++ write them */
symbol * findSymbol(char far *name, int locals, int others, int tags, symbol _ss *to)
{
	symbol *s;
	hashedName near *hashed;
	scope far *p;
	unsigned last;

	foundScope = 0;
	outOfScope = 0;
	if (!symbolsLoaded) {
		foundNumber = 0;
		return 0;
	}
	STRING_COPY(TOKEN_TEXT_BUFFER, name);
	if ((tableHeader.flags & DF_CASE) == 0)
		RTL_STRLWR(TOKEN_TEXT_BUFFER);
	if (tablesInFile) {
		hashed = findName(TOKEN_TEXT_BUFFER);
		if (!hashed)
			goto global;
	}
	if (locals && currentScope) {
		unsigned number;

		number = currentScope;
		last = 0;
		if (placeFlags.inFrame && scopeFunction != functionNumber) {
			firstFrame();
			while (nextFrame())
				if (functionNumber == scopeFunction)
					break;
		}
		while (number) {
			p = readEntry(T_SCOPES, number, 0);
			s = searchScope(p->symbols, p->symbolCount, TOKEN_TEXT_BUFFER, hashed, tags, to);
			if (s || foundNumber) {
				foundScope = number;
				if (!s && foundNumber && !outOfScope)
					return s;
				if (placeFlags.inFrame)
					return s;
				if (s->flags.class == SC_STATIC || s->flags.class == SC_ABSOLUTE)
					return s;
				foundNumber = -1;
				outOfScope = 0;
				return 0;
			}
			p = readEntry(T_SCOPES, number, 0);
			if (!p->parent)
				break;
			last = number;
			number = p->parent;
		}
		if (p->function) {
			memberName = name;
			s = getInstance(last);
			if (s) {
				outOfScope = 1;
				return 0;
			}
			if (outOfScope) {
				foundNumber = -1;
				outOfScope = 0;
				return 0;
			}
		}
	}
	if (!others)
		return 0;
	if (placeFlags.hasModule) {
		moduleRecord near *m;

		m = currentModule;
		s = searchScope(FIELD(allModules, m, symbols), FIELD(allModules, m, symbolCount), TOKEN_TEXT_BUFFER, hashed, tags, to);
		if (s || foundNumber)
			return s;
		if (DEBUG_LANGUAGE) {
			nameText[0] = '@';
			STRING_COPY(nameText + 1, name);
			STRING_APPEND(nameText + 1, "$");
			if ((tableHeader.flags & DF_CASE) == 0)
				RTL_STRLWR(nameText + 1);
			s = searchScope(FIELD(allModules, m, symbols), FIELD(allModules, m, symbolCount), nameText, hashed, tags, to);
			if (s || foundNumber)
				return s;
		}
	}
global:
	nameText[0] = '_';
	STRING_COPY(nameText + 1, name);
	if ((tableHeader.flags & DF_CASE) == 0)
		RTL_STRLWR(nameText + 1);
	s = searchScope(1, tableHeader.globals, nameText, 0, tags, to);
	if (s || foundNumber)
		return s;
	if (tableHeader.flags & DF_CASE) {
		if (*name != '@')
			RTL_STRUPR(TOKEN_TEXT_BUFFER);
	} else
		RTL_STRLWR(TOKEN_TEXT_BUFFER);
	s = searchScope(1, tableHeader.globals, TOKEN_TEXT_BUFFER, 0, tags, to);
	if (s || foundNumber)
		return s;
	if (DEBUG_LANGUAGE) {
		nameText[0] = '@';
		STRING_COPY(nameText + 1, name);
		STRING_APPEND(nameText + 1, "$");
		if ((tableHeader.flags & DF_CASE) == 0)
			RTL_STRLWR(nameText + 1);
		s = searchScope(1, tableHeader.globals, nameText, 0, tags, to);
	}
	return s;
}

/* in a program with overlays: the segment that the symbol table has for a segment of an overlay in memory */
unsigned mapOverlay(unsigned segment)
{
	unsigned there;

	if (overlaid) {
#ifdef REAL_MODE_PROGRAM
		if (haveExtended) {		/* a function of the program: the loader calls it in real mode */
			if (inServer)
				return segment;
			_DX = FP_SEG(moduleOverlay);
			_CX = FP_OFF(moduleOverlay);
			_AX = segment;
			_BX = SERVE_CALL;
#ifdef BC30
			there = callServer(0, 0);
#else
			geninterrupt(0x41);
			there = _AX;
#endif
		} else
#endif
		{
			_AX = segment;
			there = moduleOverlay();
		}
		if (there)
			segment = there;
	}
	return segment;
}

/* ---- the memory of the program */
#ifdef REAL_MODE_PROGRAM
#define DOS_SELECTOR	0xE803			/* of the loader: a selector for CX:DX bytes at SI:BX, as in SELECTOR.ASM */
#define DOS_FREE	0x49

/* a selector for the 64K from a paragraph on */
#ifdef BC30
static unsigned near selectorFor(unsigned paragraph)
{
	return selectorOf(paragraph, 0x100);
}

static void near freeSelectorFor(unsigned selector)
{
}
#else
static unsigned near selectorFor(unsigned paragraph)
{
	unsigned long at;

	at = (unsigned long)paragraph << 4;
	_AX = DOS_SELECTOR;
	_CX = 1;
	_DX = 0;
	_SI = FP_SEG(at);
	_BX = FP_OFF(at);
	geninterrupt(0x21);
	return _AX;
}

static void near freeSelectorFor(unsigned selector)
{
	_AH = DOS_FREE;
	_ES = selector;
	geninterrupt(0x21);
}
#endif

void storeInProgram(void far *to, void far *from, unsigned n)
{
	unsigned selector;

	if (!haveExtended)
		copyProgram(to, from, n);
	else {
		selector = selectorFor(FP_SEG(to));
#ifdef BC30
		RTL_MEMMOVE(MK_FP(selector, FP_OFF(to)), from, n);
#else
		copyProgram(FAR_POINTER(selector, FP_OFF(to)), from, n);
#endif
		freeSelectorFor(selector);
	}
}

void readProgram(void far *to, void far *from, unsigned n)
{
	unsigned selector;

	if (!haveExtended)
		copyProgram(to, from, n);
	else {
		selector = selectorFor(FP_SEG(from));
#ifdef BC30
		copyProgram(to, MK_FP(selector, FP_OFF(from)), n);
#else
		copyProgram(to, FAR_POINTER(selector, FP_OFF(from)), n);
#endif
		freeSelectorFor(selector);
	}
}

#endif
char loadByte(char far *at)
{
	char value;

	readProgram(&value, at, 1);
	return value;
}

void storeByte(char far *at, char value)
{
	storeInProgram(at, &value, 1);
}

unsigned loadWord(void far *at)
{
	unsigned value;

	readProgram(&value, at, 2);
	return value;
}

void storeWord(void far *at, unsigned value)
{
	storeInProgram(at, &value, 2);
}

long loadLong(void far *at)
{
	long value;

	readProgram(&value, at, 4);
	return value;
}

void storeLong(void far *at, long value)
{
	storeInProgram(at, &value, 4);
}

/* the length of a text in the program */
int textSize(char far *text)
{
	int n;

	for (n = 0; PROGRAM_BYTE(text++); n++)
		;
	return n;
}
