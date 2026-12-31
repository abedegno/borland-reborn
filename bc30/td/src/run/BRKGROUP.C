/* td286 bc30: seg060 */
/* tdw bc30: seg019_109C */
/* td bc30: ovr126 */
/* BRKGROUP.C: sets breakpoints in groups: at all places of a line, and on all functions of a module or of a class */
#include "SYMBOLS.H"
#include "SYMTAB.H"
#include "VALUETXT.H"
#include "TYPES.H"
#include "CLASSES.H"
#include "MESSAGES.H"
#include "BRKGROUP.H"

#define CANNOT_BREAK_HERE 17			/* errors: "Can't set a breakpoint at this location" */
#define NO_CODE		0xFFFC			/* offsets from here on stand for no place in the code (inferred) */

/* ---- visitors for the places of a line */

int far breakAt(address *at, int group)
{
	if (at->offset < NO_CODE)
		setBreakpoint(at, group);
	return 1;
}

int far clearAt(address *at)
{
	if (at->offset < NO_CODE)
		clearBreakpoint(at);
	return 1;
}

/* ends the search at a breakpoint */
int far hasNoBreakpoint(address *at)
{
	if (at->offset < NO_CODE && breakpointAt(at))
		return 0;
	return 1;
}

void far toggleBreakpoints(list *places)
{
	if (listCount(places) == 1) {
		address *at = listItem(places, 1);

		if (at->offset >= NO_CODE) {
			showMessage(&errors[CANNOT_BREAK_HERE]);
			return;
		}
	}
	if (forEach(places, (visitor)hasNoBreakpoint, 0))
		forEach(places, (visitor)breakAt, (void *)freeGroup());
	else
		forEach(places, (visitor)clearAt, 0);
}

/* the next function behind the scope *N whose parent is one of the scopes from FIRST to before END: its offset, and its name.
   *N becomes its scope, or 0 when there is none */
static unsigned near pascal nextFunction(unsigned *n, unsigned first, unsigned end, int *name)
{
	scope far *s;

	for (s = scopeRecordAt(++*n); *n < end; ++*n, s = tablesInFile ? scopeRecordAt(*n) : s + 1)
		if (s->function && s->parent >= first && s->parent < end) {
			unsigned offset = s->offset;

			*name = symbolEntryAt(s->function)->name;
			return offset;
		}
	return *n = 0;
}

/* the global functions, those of the module alone, and in Turbo Pascal those that no symbol of the module stands for (inferred).
   bug (read, not run): with the tables in the file the first global symbol is looked at twice, and the last one never */
void far breakInModule(int module)
{
	address at;
	int count;
	int group;
	symbol far *s;
	int i;

	if (module == 0)
		return;
	group = freeGroup();
	s = symbolEntryAt(1);
	count = globalSymbolCount();
	count;				/* match: one more use, so that COUNT gets a register before MODULE does */
	for (i = 1; i <= count; s = tablesInFile ? symbolEntryAt(i) : s + 1, i++)
		if (functionPlace(s, &at) && moduleNumberOfCode(&at) == module) {
			int page = holdPageOrMark();

			setBreakpoint(&at, group);
			switchToPage(page);
		}
	if (symbolTable->units) {
		count = scopeSymbolCount(module);
		for (i = 1; i <= count; i++) {
			s = symbolOfScope(i, module);
			if (functionPlace(s, &at))
				setBreakpoint(&at, group);
		}
	}
	count = moduleSymbolCount(module);
	for (i = 1; i <= count; i++) {
		s = symbolOfModule(i, module);
		if (functionPlace(s, &at))
			setBreakpoint(&at, group);
	}
	if (symbolTable->units) {
		unsigned first, n, end;
		int name;			/* not used */
		segmentRecord far *code;

		code = codeSegmentNumber(module);
		at.segment = code->segment;
		if ((first = n = code->scopes) != 0) {
			end = code->scopes + code->scopeCount;
			n--;
			for (;;) {
				at.offset = nextFunction(&n, first, end, &name);
				if (n != 0)
					setBreakpoint(&at, group);
				else
					break;
			}
		}
	}
}

int far breakAtMember(classMember *m, int group)
{
	int bits;			/* not used */
	address at;

	if (typeAndBitsOf(m->number, &bits)) {
		placeStaticMember(memberAt(m->number), &at);
		setBreakpoint(&at, group);
	}
	return 1;
}

void far breakInClass(int class)
{
	list *data, *functions;
	int group;

	data = newList(0);
	functions = newList(0);
	group = freeGroup();
	listClass(class, functions, data, 0);
	forEach(functions, (visitor)breakAtMember, (void *)group);
	disposeListAndItems(data);
	disposeListAndItems(functions);
}
