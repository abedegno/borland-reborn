/* tprof: ovr098 */
/* opts: -mm -O -d -Y -Z */
/* MODLINES.C: an area for every line of a module */
#include "AREAS.H"
#include "ROUTINES.H"
#include "TIMES.H"

/* the offset where the next scope begins that is a function's. *NUMBER is the scope before it, and then its own: 0 if there
   is none before the scope END. In a program with units a scope without a function and without a parent does, too, and any
   will do that is not behind *OFFSET, unless that is 0xFFFF */
static unsigned near pascal nextFunctionScope(register unsigned *offset, register unsigned *number, unsigned end)
{
	scope far *s;

	for (s = scopeRecordAt(++*number); *number < end; ) {
		if ((s->function || !s->parent && !symbolTable->units) && (s->offset >= *offset || *offset == 0xFFFF))
			return s->offset;
		++*number;
		if (tablesInFile)
			s = scopeRecordAt(*number);
		else
			s++;
	}
	return *number = 0;
}

/* adds an area for every line of MODULE, or removes them. A line where a function begins becomes AREAS_ROUTINE. 0: there
   was no room.
   bug (read, not run): createAreas() wants the file before the line, and gets them the other way round (routineLines() has
   it right). So the areas have a wrong place in the order of names */
int far pascal everyLineOfModule(int module, int add)
{
	int ok;
	unsigned number, end;
	unsigned next;
	address at;
	correlation c;
	segmentRecord far *segment;
	lineRecord far *line;
	unsigned before;
	unsigned char page;
	int kind, lineNumber;
	moduleRecord m;
	register int j, i;

	ok = 1;
	m = *moduleRecordAt(module);
	for (j = 0; j < m.correlationCount; j++) {
		c = *correlationRecord(m.correlations + j);
		segment = codeSegmentNumber(c.segment);
		before = 0xFFFF;
		at.segment = segment->segment;
		at.offset = 0xFFFF;
		number = segment->scopes - 1;
		end = segment->scopes + segment->scopeCount;
		next = nextFunctionScope(&at.offset, &number, end);
		line = lineRecordAt(c.lines);
		if (!tablesInFile)
			page = holdPageOrMark();
		for (i = 0; i < (int)c.lineCount; i++) {
			kind = NAME_LINE;
			lineNumber = line->number;
			at.offset = line->offset;
			if (at.offset != before) {
				if (number) {
					if (next == at.offset && (!symbolTable->units || compareFarAddresses(&at, &startAddress)))
						kind = NAME_GLOBAL;
					while (number && next <= at.offset)
						next = nextFunctionScope(&at.offset, &number, end);
				}
				if (add)
					ok = createAreas(kind == NAME_LINE ? AREAS_LINE : AREAS_ROUTINE, &at, lineNumber, c.file);
				else
					discardTheAreas(kind == NAME_LINE ? AREAS_LINE : AREAS_ROUTINE, &at);
				if (add && !ok)
					break;
			}
			before = at.offset;
			if (tablesInFile)
				line = lineRecordAt(c.lines + i + 1);
			else {
				switchToPage(page);
				line++;
			}
		}
	}
	sortAreas();
	return !add || ok;
}
