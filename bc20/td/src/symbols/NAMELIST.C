/* target: ovr143 */
/* tprof: ovr091 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr150 */
/* NAMELIST.C: all names of the symbol table that begin with what was typed. Ctrl-N in an input line shows them for the user to choose
   from. The table has its names in the order of the alphabet, too, so the first one is found by halving */
#include "SYMBOLS.H"
#include "SYMLOAD.H"
#ifdef BC30
#include "CLASSES.H"
#include "VALUETXT.H"
#include "TEXTS.H"
#include "ASK.H"
#endif

#define KEPT_FREE	0x800			/* bytes that the list leaves for the rest */

/* for findSorted(): the order of PREFIX and the beginning of name *NUMBER */
int far pascal comparePrefix(char *prefix, unsigned far *number)
{
	int result;
	int page;
	char far *text;

	page = holdPageOrMark();
	text = nameBytes(*number);
	result = farMemcmp(prefix, text, strlen(prefix));
	switchToPage(page);
	return result;
}

/* the place, in the order of the alphabet, of the first name with PREFIX, or 0 */
static int near pascal firstName(char *prefix)
{
	unsigned far *names, far *found;

	found = findSorted(prefix, (char far *)(names = recordAt(1, T_SORTED_NAMES)), headerOfSymbols.names, sizeof(int), (comparison)comparePrefix);
	if (found) {
		for (;;) {
			if (comparePrefix(prefix, found) == 0) {
				if (found == names)
					break;
				found--;
			} else {
				found++;
				break;
			}
		}
		return found - names + 1;
	}
	return 0;
}

/* add the numbers of the names with PREFIX to L, each text once; a 0 at the end when the memory was not enough.
   bug (read, not run): it goes on behind the last name of the table when that one has the prefix */
static void far addNames(list *l, char *prefix)
{
	int number;

#ifndef TD286
	number = firstName(prefix);
	if (number) {
#else
	if ((number = firstName(prefix)) != 0) {
#endif
		unsigned far *p;
		int first;
		int added;

		p = recordAt(number, T_SORTED_NAMES);
		first = 1;
		added = 0;
		while (comparePrefix(prefix, p) == 0) {
			int page;

			page = holdPageOrMark();
			farStrcpy(spelledName, nameBytes(*p));
			switchToPage(page);
			if (first || strcmp(scratch, spelledName)) {
				added++;
				addItem(l, (void *)*p);
				first = 0;
				if (added % 100 == 0 && !enoughMemory(KEPT_FREE)) {
					addItem(l, 0);
					break;
				}
			}
			strcpy(scratch, spelledName);
			p++;
		}
	}
}

/* the numbers of the names that begin with WITH, or with _ and WITH, which come first unless WITH is a capital */
list * far namesBeginning(char *with)
{
	list *l;

	l = newList(0);
	if (!sortingNames()) {
		list *underscored;
		char name[NAME_SIZE];

		underscored = newList(0);
		addNames(l, with);
		name[0] = '_';
		strcpy(name + 1, with);
		addNames(underscored, name);
		insertList(l, underscored, *with >= 'A' && *with <= 'Z' ? listCount(l) : 0);
	}
	return l;
}

/* how many symbols the last search has found, for the list to choose from */
int far matchCount(void)
{
	return listCount(matchingNames);
}
#ifdef BC30

/* the same as symbolicAddress(); behind the address of a place in a function of a template comes the name of its class, which says for which
   types the template was used */
char far pascal symbolicAddressWithClass(address *at, char *to, char what)
{
#ifndef TD286
	int number;
	typeRecord far *type;

	what = symbolicAddress(at, to, what);
	if (what != NAME_GLOBAL && what != NAME_IN_MODULE) {
		number = scopeOfAddress(at);
		if (number) {
#else
	typeRecord far *type;
	int number;

	what = symbolicAddress(at, to, what);
	if (what != NAME_GLOBAL && what != NAME_IN_MODULE) {
		if ((number = scopeOfAddress(at)) != 0) {
#endif
			int function;

			if ((function = scopeRecordAt(number)->function) != 0) {
				type = typeNumbered(symbolEntryAt(function)->type);
				if (type->id == TID_SPECIAL) {
					classNameTo(typeNumbered(CLASS_OF(type))->to, spelledName);
					if (strchr(spelledName, '<')) {
						strcat(to, blankText);
						strncat(to, spelledName, NAME_SIZE - 1);
					}
				}
			}
		}
	}
	return what;
}

/* for pickFromList(): line N of the list ALL */
static char * far codeText(int n, list *all)
{
	lineCode *c;

	c = listItem(all, n);
	symbolicAddressWithClass(&c->at, scratch, NAME_ANY);
	return scratch;
}

static int far codeCount(list *all)
{
	return listCount(all);
}

int far chooseAddress(list *all, address *to)
{
	int n;

	n = listCount(all);
	if (n > 1)
		n = pickFromList(&listTitles[PICK_ADDRESS], (lineText)codeText, (lineCounter)codeCount, 0, all, 0);
	if (n) {
		lineCode *c;

		c = listItem(all, n);
		*to = c->at;
		return 1;
	}
	return 0;
}

int far compilerOptionsOf(int module)
{
	return headerOfSymbols.version > VERSION_3_00 ? *(int far *)recordAt(module, T_COMPILER_OPTIONS) : 0;
}
#endif
