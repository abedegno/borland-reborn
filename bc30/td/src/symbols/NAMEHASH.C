/* td286 bc30: seg035 */
/* tprof bc30: ovr121 */
/* tdw bc30: seg009_14FE */
/* tprofw bc30: seg023_0584 */
/* td bc30: ovr145 */
/* NAMEHASH.C: finds a name, and the symbols that have it, by a hash of the text.

   A bucket (nameBucket) has the first name and the first symbol with its hash; the others follow in two chains, nameChains by the
   number of the name and symbolChains by the place of the symbol. A mangled name of C++ counts only as far as its $, so that all
   functions of one name are in the same chain */
#include <dos.h>
#include "SYMBOLS.H"
#include "NAMEHASH.H"

#define MOST_BUCKETS	0x4000			/* 64K of them */
#define PIECE		0x4000			/* so many bytes are cleared at once */
#if defined(TDW) || defined(TD286)
#define IN_BLOCKS				/* the tables are in several blocks of memory (TABPAGES.C) */
#endif
#ifdef TD286
#define FOR_FILE
#else
#define FOR_FILE	static
#endif
#ifdef IN_BLOCKS
#define NEXT_PIECE(p)	(p += PIECE)
#else
#define NEXT_PIECE(p)	(p += PIECE, p = followingPage(p))	/* the table may be in expanded memory */
#endif

#define LAST_OFFSET	0xFF00U			/* behind it the next symbol may be in another segment */

static unsigned beforeFirst;				/* a symbol's number less this is its place in symbolChains */

/* the next power of 2 above NAMES */
unsigned far chooseBuckets(unsigned names)
{
	if (names < MOST_BUCKETS) {
		unsigned left, buckets;

		left = names;
		buckets = 1;
		left <<= 1;
		for (buckets = 1; left > 1; ) {
			left >>= 1;
			buckets <<= 1;
		}
		symbolTable->buckets = buckets;
	} else
		symbolTable->buckets = names;	/* clearNameHash() refuses it */
	return symbolTable->buckets;
}

int far clearNameHash(void)
{
	unsigned units;
	char far *p;
	unsigned left;
	unsigned symbols;

	if (symbolTable->buckets <= MOST_BUCKETS) {
		units = symbolTable->units;
		left = symbolTable->buckets;
		for (p = recordAt(1, T_NAME_BUCKETS); left > PIECE / sizeof(nameBucket); left -= PIECE / sizeof(nameBucket), NEXT_PIECE(p))
			farMemset(p, 0, PIECE);
		farMemset(p, 0, left * sizeof(nameBucket));
		p = recordAt(1, T_NAME_CHAINS);
		for (left = headerOfSymbols.names; left > PIECE / sizeof(int); left -= PIECE / sizeof(int), NEXT_PIECE(p))
			farMemset(p, 0, PIECE);
		farMemset(p, 0, left * sizeof(int));
		if ((symbols = headerOfSymbols.globals) == 0 && units) {
			unsigned i;

			for (i = 0; i < units; i++)
				symbols += scopeRecordAt(i + 1)->symbolCount;
		}
		if (symbols) {
			if ((symbolTable->symbolChains = newFarBlock((unsigned long)symbols * sizeof(symbolLink))) == 0)
				return 0;
			farMemset(symbolTable->symbolChains, 0, symbols * sizeof(symbolLink));
		}
		return 1;
	}
	return 0;
}

/* the bucket of NAME, from 1 on */
FOR_FILE unsigned far hashOfName(char *name)
{
	int sum = 0;
	unsigned left;

	for (left = strlen(name); left > 1; left -= 2)
		sum += *(int far *)(name + left - 2);
	if (left == 1)
		sum += *name;
	return (sum & symbolTable->buckets - 1) + 1;
}

void far pascal cutParameters(char *name)
{
	char *p;

	if (headerOfSymbols.flags & DF_CPP && *name == '@') {
		if ((p = strchr(name, '$')) != 0)
			*p = 0;
	}
}

void far pascal addNameToHash(int number, char *name)
{
	int page;
	int far *bucket;

	page = holdPageOrMark();
	cutParameters(name);
	bucket = recordAt(hashOfName(name), T_NAME_BUCKETS);
	if (*bucket) {
		int far *next;

		for (next = recordAt(*bucket, T_NAME_CHAINS); *next; next = recordAt(*next, T_NAME_CHAINS))
			;
		*next = number;
	} else
		*bucket = number;
	switchToPage(page);
}

/* adds symbol NUMBER, which has the name NAME */
FOR_FILE void far addSymbolToHash(int name, unsigned number)
{
	int page;
	nameBucket far *bucket;

	page = holdPageOrMark();
	farStrcpy(spelledName, nameBytes(name));
	cutParameters(spelledName);
	if (*spelledName) {
		bucket = recordAt(hashOfName(spelledName), T_NAME_BUCKETS);
		if (bucket->link) {
			symbolLink far *last;

			for (last = symbolTable->symbolChains + bucket->link - 1; last->next; last = symbolTable->symbolChains + last->next - 1)
				;
			last->next = number - beforeFirst;
		} else
			bucket->link = number - beforeFirst;
		(symbolTable->symbolChains - beforeFirst + number - 1)->number = number;
	}
	switchToPage(page);
}

void far addAllSymbols(void)
{
	unsigned units;
	symbol far *s;
#ifdef IN_BLOCKS
	symbol far *last;		/* of its block of memory: the next one is in another */
#endif
	unsigned i;

	s = symbolEntryAt(1);
#ifdef IN_BLOCKS
	last = lastInBlock(s, T_SYMBOLS);
#endif
	beforeFirst = 0;
	for (i = 1; i <= headerOfSymbols.globals; i++) {
		addSymbolToHash(s->name, i);
#ifdef IN_BLOCKS
		if (s == last) {
			s = symbolEntryAt(i + 1);
			last = lastInBlock(s, T_SYMBOLS);
		} else
#else
		if (tablesInFile || (unsigned)s > LAST_OFFSET)
			s = symbolEntryAt(i + 1);
		else
#endif
			s++;
	}
	if ((units = symbolTable->units) != 0) {
		unsigned added = 0;

		for (i = 0; i < units; i++) {
			unsigned number, end;
			scope far *unit;

			unit = scopeRecordAt(i + 1);
			number = unit->symbols;
			beforeFirst = number - added - 1;
#ifdef TD286
			end = unit->symbolCount + number;
#else
			end = number + unit->symbolCount;
#endif
			added += unit->symbolCount;
			s = symbolEntryAt(number);
			for (; number < end; number++) {
				if (classOf(s) < SC_TYPEDEF)
					addSymbolToHash(s->name, number);
#ifndef IN_BLOCKS
				if (tablesInFile || (unsigned)s > LAST_OFFSET)
					s = symbolEntryAt(i + 1);	/* should be number + 1, as i counts the units (read, not run) */
				else
#endif
					s++;
			}
		}
	}
}

int far nameNumbered(char *name)
{
	int number = 0;

	if (name && symbolTable->buckets) {
		char text[NAME_SIZE];
		int page;

		page = holdPageOrMark();
		for (number = *(int far *)recordAt(hashOfName(name), T_NAME_BUCKETS); number;
				number = *(int far *)recordAt(number, T_NAME_CHAINS)) {
			farStrcpy(text, nameBytes(number));
			cutParameters(text);
			if (!strcmp(name, text))
				break;
		}
		switchToPage(page);
	}
	return number;
}

int far symbolsNamed(char *name, list *numbers)
{
	symbolLink far *p;
	unsigned at;
	int number;

	if (symbolTable->buckets)
		for (at = ((nameBucket far *)recordAt(hashOfName(name), T_NAME_BUCKETS))->link; at; at = p->next) {
			p = symbolTable->symbolChains + at - 1;
			number = p->number;
			nameText(symbolEntryAt(number)->name, spelledName);
			cutParameters(spelledName);
			if (!strcmp(name, spelledName))
				addItem(numbers, (void *)number);
		}
	return listCount(numbers);
}
