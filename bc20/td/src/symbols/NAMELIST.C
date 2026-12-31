/* target: ovr143 */
/* tprof: ovr091 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr101 */
/* tdw bc30: seg010_2711 */
/* td bc30: ovr150 */
/* NAMELIST.C: all names of the symbol table that begin with what was typed. Ctrl-N in an input line shows them for the user to choose
   from. The table has its names in the order of the alphabet, too, so the first one is found by halving */
#include "SYMBOLS.H"
#include "SYMLOAD.H"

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
#if defined(BC30) && defined(TD286)
#define SYMRECS_CHOICE			/* there the places of a line follow here */
#include "SYMRECS.C"
#endif
