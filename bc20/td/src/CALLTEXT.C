/* target: ovr145 */
/* opts: -mm -O -d -Y -Z */
/* CALLTEXT.C: the arguments of functions, the list of the functions that are active, and what a function gives back */
#include "EXPR.H"
#include "DISASM.H"
#include "OVERLAYS.H"
#include "STACKWIN.H"
#include "TOOLS.H"
#include "TEXTS.H"

/* ---- what eachArgument() calls. They give back 0 to end it */

/* without N count the arguments in the int at TO; else put name and type of the Nth in TO */
int far putTypeName(symbol far *s, register void *to, int n, register char *counter, int context)
{
	char name[LONGEST_TEXT];

	if (!n)
		++*(int *)to;
	else if ((*counter)++ == n) {
		nameText(s->name, name);
		typeText(s->type, to, name, 80);
		return 0;
	}
	return 1;
}

/* add the value of an argument to TO, when it is on the stack at BP. CURRENT: of the function where the program stands */
int far putArgument(symbol far *s, register char *to, unsigned bp, register char *first, int current)
{
	address at;
	address place;
	char text[LONGEST_TEXT];

	if (current && s->segment) {
		place.segment = programStack;
		place.offset = programBp + s->segment;
		readBlock(&at, &place, sizeof(address));
	} else {
		at.segment = programStack;
		at.offset = s->offset + bp;
	}
	if (!*first)
		strcat(to, commaText);
	else
		*first = 0;
	if (classOf(s) == SC_PASCAL_VAR)
		followFarPointer(&at);
	showShortLine(s->type, text, &at, AT_MEMORY);
	strncat(to, text, LONGEST_TEXT - 2 - strlen(to));
	return strlen(to) < LONGEST_TEXT - 2;
}

static int near pascal isArgument(symbol far *s)
{
	register char class;

	class = classOf(s);
	return (class == SC_AUTO || class == SC_PASCAL_VAR || class == SC_REGISTER) && s->flags & SC_PARAMETER;
}

/* call VISIT for each argument among the COUNT symbols from S on. In C the last one comes first in the table: WRITTENIN
   is the language of the module */
static void near pascal eachArgument(symbol far *s, int count, argumentVisitor visit, void *to, int n, int context, char writtenIn)
{
	char i;
	char counter = 1;
	register int number;
	register int arguments;

	if (tablesOnDisk)
		number = numberOfRecord(s, T_SYMBOLS);
	if (writtenIn != LANGUAGE_C && language != LANGUAGE_CPP) {
		for (i = 0; i < count; i++) {
			if (isArgument(s))
				if (!visit(s, to, n, &counter, context))
					return;
			s = nextSymbol(s, number);
		}
	} else {
		arguments = 0;
		for (i = 0; i < count; i++) {
			if (isArgument(s))
				arguments++;
			else if (arguments)
				break;
			s = nextSymbol(s, number);
		}
		if (tablesOnDisk)
			number = numberOfRecord(s, T_SYMBOLS);
		while (arguments--) {
			s = tablesOnDisk ? symbolEntryAt(--number) : s - 1;
			if (!visit(s, to, n, &counter, context))
				break;
		}
	}
}

/* fill L with the active functions, the latest first: as text with their arguments, and an activation for each.
   The program is at AT with BP */
#define END	((char *)i)
int far pascal activeCalls(pairs *l, address *at, unsigned bp)
{
	int before;			/* the function has not made its frame yet */
	address place;
	address stack;
	int number;
	char text[LONGEST_TEXT];
	scope block;
	register unsigned next;		/* the caller's BP */
	register int i;			/* match: also the end of the text, as END. Two variables do not both get DI */

	place = *at;
	stack.segment = programStack;
	dropHistory();
	next = bp;
	if ((before = beforeFrame(&place, &bp)) == 0)
		if (bp != 0xFFFF) {
			stack.offset = bp;
			next = readWord(&stack);
			if (programOverlaid && !symbolTable->units || isWindows())
				next &= ~1;
		} else
			next = 0;
	while (l->count < MOST_CALLS && enoughMemory(0x800)) {
		if ((number = scopeOfAddress(&place)) != 0) {
			symbol function;
			address entry;
			int kind;
			activation call;

			block = *scopeRecordAt(number);
			entry.segment = place.segment;
			entry.offset = block.offset;
			if ((kind = nameAddress(&entry, text, NAME_ANY)) == 0)
				return 0;
			i = (int)(text + strlen(text));
			/* bug: without a symbol FUNCTION keeps what was on the stack, or the function before; its flags are used below */
			if (foundSymbol)
				function = *foundSymbol;
			call.scope = number;
			call.at = place;
			if (before || at->offset != entry.offset)
				call.bp = bp;
			else {
				call.bp = 0;
				before = 1;
			}
			if (kind != NAME_LINE) {
				char writtenIn;
				int current;

				writtenIn = moduleRecordOf(&entry)->language;
				current = !memcmp(&entry, &programAt, sizeof(address));
				strcat(text, openText);
				eachArgument(symbolEntryAt(block.symbols), block.symbolCount, (argumentVisitor)putArgument, text, bp,
					current, writtenIn);
				i = (int)(text + strlen(text) - 1);
				if (*END != '(' || language != LANGUAGE_PASCAL)
					strcpy(END + 1, closeText);
				else
					*END = 0;
			} else
				nameText(moduleRecordOf(&entry)->name, text);
			if (!addPair(l, copyText(text), cloneBlock(&call, sizeof(activation))))
				return 0;
			if (kind == NAME_LINE)
				return 0;
			if (function.flags & 8) {
				char isFar = 0;

				if (next < bp)
					return 0;
				stack.offset = bp + (function.flags >> 4 << 1);
				if ((typeNumbered(function.type)->info & CONVENTION) >= FAR_C) {
					stack.offset += 2;
					place.segment = readWord(&stack);
					isFar = 1;
					stack.offset -= 2;
				}
				place.offset = readWord(&stack);
				if (programOverlaid && isFar) {
					codeToStubSegment(&place);
					if (!place.offset)
						stubCodeOffset(&place);
				}
				stack.offset = bp = next;
				next = readWord(&stack);
				if (programOverlaid && !symbolTable->units || isWindows())
					next &= ~1;
			} else {		/* it has no frame: look for the return address */
				address caller;

				for (i = 0; i < 8; i++)
					if (findCaller(&caller, bp + i * 2, &entry)) {
						caller.offset += disassemble(&caller, 0, 0);
						break;
					}
				if (i == 8)
					return 0;
				if (beforeFrame(&entry, &bp)) {
					if (next < bp)
						return 0;
					stack.offset = bp = next;
					next = readWord(&stack);
				}
				place = caller;
			}
		} else {
			activation call;

			if (!isWindows())
				return 0;
			if (next < bp)
				return 0;
			if (!bp)
				return 0;
			symbolicAddress(&place, text, NAME_ANY);
			call.scope = 0;
			call.at = place;
			call.bp = bp;
			stack.offset = bp + 2;
			place.offset = readWord(&stack);
			stack.offset -= 2;
			if (readWord(&stack) & 1) {		/* the mark of a far function in Windows */
				stack.offset += 4;
				place.segment = readWord(&stack);
			}
			if (!addPair(l, copyText(text), cloneBlock(&call, sizeof(activation))))
				break;
			stack.offset = bp = next;
			next = readWord(&stack);
			next &= ~1;
		}
	}
	return 0;
}

/* the function at AT: how many arguments it has, or with N name and type of the Nth in TO */
int far pascal functionArguments(address *at, char *to, register int n)
{
	char writtenIn;
	scope far *s;
	int total;
	int count;
	symbol far *first;
	int number;

	if ((number = scopeOfAddress(at)) != 0) {
		writtenIn = moduleRecordOf(at)->language;
		s = scopeRecordAt(number);
		total = 0;
		count = s->symbolCount;
		first = symbolEntryAt(s->symbols);
		eachArgument(first, count, putTypeName, n ? to : (char *)&total, n, 0, writtenIn);
		if (!n)
			return total;
	}
	return 0;
}

/* AT is the first instruction of a function that makes itself a frame; *BP will be what BP becomes */
int far pascal beforeFrame(address *at, register unsigned *bp)
{
	address place;
	unsigned code;

	place = *at;
	if (adjustSegment(&place.segment)) {
		if (programOverlaid && readByte(&place) == 0x45)		/* inc bp */
			place.offset++;
		if ((code = (unsigned char)readByte(&place)) == 0x55) {		/* push bp */
			place.offset++;
			if ((code = readWord(&place)) == 0xEC8B || code == 0xE589) {	/* mov bp, sp */
				*bp = programSp - 2;
				return 1;
			}
		} else if (code == 0xC8) {					/* enter */
			*bp = programSp - 2;
			return 1;
		}
	}
	return 0;
}

unsigned far pascal frameNow(register address *at)
{
	unsigned bp;

	bp = programBp;
	beforeFrame(at, &bp);
	return bp;
}

/* what a function that is about to return gives back, as a value of TYPE in TO; 0 if it is not in registers */
int far pascal functionResultValue(register void *to, int type)
{
	int segment;
	typeRecord far *t;
	int page;
	int class;
	int known = 1;
	extended top;
	register int size;

	if (!type)
		return 0;
	page = holdPageOrMark();
	class = lookRecordType(type, &t);
	size = t->size;
	if (class == TC_INTEGER && !unsignedTypeHere(type)) {
		if (size == 1)
			*(long *)to = *(char *)&programAx;
		else
			*(long *)to = programAx;
	} else {
		if (size == 1)
			*(long *)to = *(unsigned char *)&programAx;
		else
			*(long *)to = *(unsigned *)&programAx;
	}
	if (class != TC_REAL) {
		if (size == 4)
			((unsigned *)to)[1] = programDx;
		else if (class == TC_POINTER && (segment = pointerForSegment(t)) != -1)
			((unsigned *)to)[1] = segment;
		else if (!size || size > 4)
			known = 0;
	} else if (size == 6) {
		((unsigned *)to)[1] = programBx;
		((unsigned *)to)[2] = programDx;
	} else {
		top = programTop;
		storeFrom(&top, to, t->id);
	}
	switchToPage(page);
	return known;
}

/* for eachArgument(): the type of argument N in the int at TO */
int far getArgumentType(symbol far *s, register int *to, register int n, register char *counter, int context)
{
	*to = 0;
	if ((*counter)++ == n) {
		byReference = classOf(s) == SC_PASCAL_VAR;
		*to = s->type;
		return 0;
	}
	return 1;
}

/* the type of argument N of the function at AT; 0 if it has fewer, UNKNOWN_TYPE without symbols */
int far pascal argumentType(address *at, int n)
{
	int type = UNKNOWN_TYPE;
	scope far *s;
	symbol far *first;
	register int number, count;

	number = scopeOfAddress(at);
	byReference = 0;
	if (number) {
		s = scopeRecordAt(number);
		count = s->symbolCount;
		first = symbolEntryAt(s->symbols);
		eachArgument(first, count, (argumentVisitor)getArgumentType, &type, n, 0, LANGUAGE_C);
		return type;
	}
	return type;
}

/* how a value of TYPE can be passed for PARAMETER: 0 not, 1 as it is, 2 by its address */
int far pascal typeMatchesType(int type, int parameter)
{
	typeRecord far *given;
	typeRecord far *wanted;
	register int size, wantedSize;

	if (parameter) {
		if (lookRecordType(type, &given) == lookRecordType(parameter, &wanted)) {
			size = given->size;
			wantedSize = wanted->size;
			if (size != wantedSize && (size != 2 || wantedSize != 1) && (size != 1 || wantedSize != 2))
				return 0;
		} else {
			if (wanted->id == TID_NEAR_REF || wanted->id == TID_FAR_REF)
				return typeMatchesType(type, wanted->to) ? 2 : 0;
			if ((wanted->id == TID_NEAR || wanted->id == TID_FAR) && isSubroutine(given->id))
				return typeMatchesType(type, wanted->to);
			return 0;
		}
		if (wanted->id == TID_PSTR)
			byReference = 1;
		return byReference + 1;
	}
	return 0;
}
