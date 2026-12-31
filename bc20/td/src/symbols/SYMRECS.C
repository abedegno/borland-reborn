/* target: ovr139 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr146 */
/* SYMRECS.C: the records of the symbol table by their numbers, the names of modules, files and symbols, and the
   current module and language. In the profiler this is one module with ADDRLOOK.C, which includes it */
#if !defined(SYMRECS_END) && !defined(SYMRECS_CHOICE)	/* ADDRLOOK.C in Turbo Debugger for Windows takes loadSymbolsFor() alone, NAMELIST.C in
						   TD286.EXE of 3.0 the functions behind it */
#include "SYMBOLS.H"
#ifndef PROFILER			/* match: loadSymbolsFor() has no prototype of loadNewTable() there */
#include "COMMANDS.H"
#endif
#include "FILES.H"
#include "PROGRAM.H"
#include "SYMLOAD.H"
#include "UNMANGLE.H"
#include "CLASSES.H"
#include "WINPROG.H"
#include "CONFIG.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef BC30
#include "NAMEHASH.H"
#include "EXPR.H"
#endif

moduleRecord far * far pascal moduleRecordAt(int number)
{
	return recordAt(number, T_MODULES);
}

lineRecord far * far pascal lineRecordAt(int number)
{
	return recordAt(number, T_LINES);
}

sourceFile far * far pascal getFileAt(int number)
{
	return recordAt(number, T_FILES);
}

#if !defined(PROFILER) || defined(TDW)
segmentRecord far * far pascal codeSegmentNumber(int number)
{
	return recordAt(number, T_SEGMENTS);
}
#endif

correlation far * far pascal correlationRecord(int number)
{
	return recordAt(number, T_CORRELATIONS);
}

char far * far pascal nameBytes(int number)
{
	return recordAt(number, T_NAMES);
}

/* file NUMBER of MODULE, from 1 on: its number among all files, or 0 */
int far moduleFile(int number, int module)
{
	moduleRecord far *m;

	m = moduleRecordAt(module);
	if (m && m->files)
		return m->files + number - 1;
	return 0;
}

/* the name of file NUMBER of MODULE, or "" */
char * far fileNameFor(int number, int module)
{
	int file;

	file = moduleFile(number, module);
	if (file)
		nameText(getFileAt(file)->name, spelledName);
	else
		spelledName[0] = 0;
	return spelledName;
}

char * far pascal moduleNameAt(int number)
{
	nameText(moduleRecordAt(number)->name, spelledName);
	return spelledName;
}

/* the name of the module that sourceModule(NUMBER) finds, or 0 */
char * far moduleNameNumber(int number)
{
	if ((number = sourceModule(number)) != 0)
		return moduleNameAt(number);
	return 0;
}

/* the number of the module that comes at PLACE, from 1 on, when they are sorted by name */
int far pascal sortedNameNumber(int place)
{
	return *(symbolTable->modulesByName + place - 1);
}

/* the module that comes as number NUMBER, by name, among those that have source files; or 0 */
int far pascal sourceModule(int number)
{
	int place, found;

	for (place = 1, found = 0; place <= headerOfSymbols.modules; place++) {
		if (moduleRecordAt(sortedNameNumber(place))->fileCount)
			found++;
		if (found == number)
			return sortedNameNumber(place);
	}
	return 0;
}

/* how many modules have source files */
int far sourceModules(void)
{
	moduleRecord far *m;
	int i, found;

	m = moduleRecordAt(1);
	for (i = found = 0; i < headerOfSymbols.modules; i++, m++)
		if (m->fileCount)
			found++;
	return found;
}

int far filesCount(int module)
{
	return moduleRecordAt(module)->fileCount;
}

symbol far * far pascal symbolEntryAt(int number)
{
	return recordAt(number, T_SYMBOLS);
}

typeRecord far * far pascal rawTypeAt(int number)
{
	return recordAt(number, T_TYPES);
}

/* put the address of S into TO; the result is its type */
int far pascal symbolPlace(symbol far *s, address *to)
{
#ifdef KNOWS_WINDOWS
	char name[NAME_SIZE];

	if (isImports(s)) {
		nameText(s->offset, name);
		importAddress(name, s->segment & IMPORT_SYMBOL, to);
	} else
#endif
	{
		to->segment = segmentHoldingTheSymbol(s);
		to->offset = s->offset;
	}
	return s->type;
}

/* the same for symbol NUMBER */
int far pascal addressOfNumbered(int number, address *to)
{
	return symbolPlace(symbolEntryAt(number), to);
}

/* type NUMBER: of the symbol table, or one that the debugger has made */
typeRecord far * far pascal typeNumbered(int number)
{
	if (number >= FIRST_OWN_TYPE)
		return (typeRecord far *)parserTypes + number - FIRST_OWN_TYPE;
	return rawTypeAt(number);
}

#if defined(BC30) || defined(KNOWS_WINDOWS)
/* is S in another module of a Windows program? */
int far isImports(symbol far *s)
{
#if defined(TDW) || defined(TD286)
	return (s->segment & IMPORTED) && classOf(s) != SC_CONSTANT;
#else
	return isWindows() && (s->segment & IMPORTED) && classOf(s) != SC_CONSTANT;
#endif
}
#endif

/* put the name of S into TO, that of a member function with its class before it. With INFULL a name of C++ gets its
   parameters, too */
#ifdef PROFILER
static
#endif
void far pascal putFullSymbolName(symbol far *s, char *to, int inFull)
{
	int page;
	typeRecord far *type;
	int used;

	page = holdPageOrMark();
	used = 0;
	if (!(headerOfSymbols.flags & DF_CPP)) {
		if (isMemberFunction(type = typeNumbered(s->type))) {
			nameText(typeNumbered(CLASS_OF(type))->name, to);
			strcat(to, language == LANGUAGE_PASCAL ? dotText : colonsText);
			to += used = strlen(to);
		}
	}
	switchToPage(page);
	nameText(s->name, to);
	if (*to == '@' && (debugExtra.classes || (headerOfSymbols.flags & DF_CPP))) {
		char name[NAME_SIZE];

		strcpy(name, to);
		if (inFull)
			readableName(name, to, NAME_SIZE - used - 1, 0, 0, 1);
		else
			readableName(name, to, NAME_SIZE - used - 1, 0, 0, 0);
	}
}

/* the full name of symbol NUMBER */
char * far fullNameOfNumber(int number)
{
	putFullSymbolName(symbolEntryAt(number), spelledName, 1);
	return spelledName;
}

/* the address of the symbol that comes as number NUMBER by address in MODULE; the result is its type */
int far pascal addressInModule(int number, address *to, int module)
{
	return symbolPlace(symbolByAddress(number, module), to);
}

/* the name of the same symbol */
char * far nameInModule(int number, int module)
{
	putFullSymbolName(symbolByAddress(number, module), spelledName, 1);
	return spelledName;
}

/* a visitor of directoriesToSearch: 0, and the whole path in NAME, when the file is in DIRECTORY */
int far searchPlace(char *directory, char *name)
{
	char path[80];

	strcpy(path, directory);
	pathAndName(path, name);
	if (fileFound(path)) {
		strcpy(name, path);
		return 0;
	}
	return 1;
}

/* where the source file of PLACE is now: under the name that the compiler noted, in the directories for source
   files, in the current directory, or beside the program. 1 when it is there; the name is in TO */
int far pascal findSourceFile(char *to, sourcePlace *place)
{
	char *p;
	char path[128];

	strcpy(to, fileNameFor(place->file + 1, place->module));
	if (*to) {
		if (fileFound(to))
			return 1;
		if (directoriesToSearch && listCount(directoriesToSearch)) {
			strcpy(path, to);
			strcpy(to, nameIn(to));
			if (!forEach(directoriesToSearch, (visitor)searchPlace, to))
				return 1;
			strcpy(to, path);
		}
		strcpy(to, nameIn(to));
		if (fileFound(to))
			return 1;
		strcpy(path, programPath());
		if ((p = strrchr(path, '\\')) != 0) {
			strcpy(p + 1, to);
			if (fileFound(path)) {
				strcpy(to, path);
				return 1;
			}
		}
	}
	return 0;
}

/* for findSorted(): the order of NAME and the name of module *NUMBER */
int far pascal compareNamesEntry(char *name, unsigned far *number)
{
	nameText(moduleRecordAt(*number)->name, spelledName);
	return strcmp(name, spelledName);
}

#ifdef BC30
#define IF_NAME_EXISTS(name)	if (nameNumbered(name))		/* the hash tells it faster than the search */
#else
#define IF_NAME_EXISTS(name)
#endif

/* the number of the module NAME, or 0. NAME itself is changed to the case of the symbol table */
int far pascal moduleNamed(char *name)
{
#ifdef BC30
	unsigned far *found = 0;
#else
	unsigned far *found;
#endif

	if (nameCase == CASE_SMALL)
		lowerCase(name);
	else if (nameCase == CASE_CAPITALS)
		toCapitals(name);
	IF_NAME_EXISTS(name)
		found = findSorted(name, (char far *)symbolTable->modulesByName, headerOfSymbols.modules, sizeof(int), (comparison)compareNamesEntry);
	if (!found && !nameCase) {
		toCapitals(name);
		IF_NAME_EXISTS(name)
			found = findSorted(name, (char far *)symbolTable->modulesByName, headerOfSymbols.modules, sizeof(int), (comparison)compareNamesEntry);
	}
	return found ? *found : 0;
}

/* which file of MODULE is called NAME: its number from 1, or 0 */
int far pascal whichFile(char *name, int module)
{
	int i, left;

	left = moduleRecordAt(module)->fileCount;
	i = 0;
	while (left--)
		if (stricmp(name, fileNameFor(++i, module)) == 0)
			return i;
	return 0;
}

int far pascal languageOf(int module)
{
	return moduleRecordAt(module)->language;
}

/* take the language that was chosen, or that of the current module; without a module assembler */
void far followLanguage(void)
{
	int page;

#ifndef PROFILER
	if (chosenLanguage == 0) {
#endif
		if (chosenModule) {
			page = holdPageOrMark();
			if ((currentLanguage = language = languageOf(chosenModule)) == 0)
				language = LANGUAGE_C;
			switchToPage(page);
		} else
			language = LANGUAGE_ASM;
#ifndef PROFILER
	} else
		language = chosenLanguage;
	writeLanguage();
#endif
}

/* make module NUMBER the current one, with its language */
void far pascal switchToModule(int number)
{
	if (chosenModule != number && (chosenModule = number) != 0)
		followLanguage();
}

/* the same, but the language stays */
void far pascal assumeModuleNumber(int number)
{
	chosenModule = number;
}

#endif /* SYMRECS_END */

#if defined(KNOWS_WINDOWS) && (!defined(PROFILER) || defined(SYMRECS_END))
#if defined SYMRECS_END || !defined TDW
#ifdef BC30
/* SEGMENT belongs to a module of a Windows program: take the symbols of that module, when they are kept */
void far useTableFor(unsigned segment)
{
	int number;

	if (isWindows()) {
		number = moduleOfSegment(segment);
		if (number > 0)
			useTable(dllName(number));
	}
}
#endif

/* SEGMENT belongs to a module of a Windows program whose symbols are not the current ones: load them. 1 when it did.
   A module without a file for them is not tried again */
int far loadSymbolsFor(unsigned segment)
{
	int number;
	char *name;

	if (isWindows()) {
		number = moduleOfSegment(segment);
		if (number > 0 && moduleHasSymbols(number) && !moduleRejected(number) && moduleHandle(number) != symbolsModuleHandle) {
			name = dllName(number);
			if (hasSymbolFile(name)) {
				loadNewTable(name, 0);
				return 1;
			}
			rejectModule(number);
		}
	}
	return 0;
}
#endif
#endif

/* where the rest stands: at the end in Turbo Debugger for Windows, too */
#ifdef TDW
#if defined(SYMRECS_END) && !defined(PROFILER)
#define CHOICE_HERE
#endif
#else
#ifndef SYMRECS_END
#if !defined(TD286) && !defined(PROFILER) || defined(SYMRECS_CHOICE)
#define CHOICE_HERE
#endif
#endif
#endif
#if defined(BC30) && defined(CHOICE_HERE)
/* ---- a line can have code in several places, as in a template: the user picks one of them */
#include "VALUETXT.H"
#include "ASK.H"
#ifdef TD286
#define FOR_LIST	static
#else
#define FOR_LIST
#endif

/* the same as symbolicAddress(); behind the address of a place in a function of a template comes the name of its class, which says for which
   types the template was used */
char far pascal symbolicAddressWithClass(address *at, char *to, char what)
{
	int number;

	what = symbolicAddress(at, to, what);
	if (what != NAME_GLOBAL && what != NAME_IN_MODULE) {
		if ((number = scopeOfAddress(at)) != 0) {
			int function;
			typeRecord far *type;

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
FOR_LIST char * far codeText(int n, list *all)
{
	lineCode *c;

	c = listItem(all, n);
	symbolicAddressWithClass(&c->at, scratch, NAME_ANY);
	return scratch;
}

FOR_LIST int far codeCount(list *all)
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
