/* opts: -ml -O -Z -N -d -v */
/*
 * The symbol table that TLINK writes with /v.
 */
#include <alloc.h>
#include <io.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "TDUMP.H"
#include "DEBUGTAB.H"

#define BY_VERSION_209		0x209
#define BY_VERSION_300		0x300
#define VIRTUAL			0x8000		/* in struct SYMBOL's segment, and for a parent */
#define BY_NUMBER		0x4000		/* in an import's segment */
#define NESTED			0x40		/* in a function's convention */
#define NO_FUNCTION		0xFFFF		/* in a scope */
#define CHUNK			0xFFF0L		/* the most to read at once */

#define LONG(type)		((struct LONG_TYPE huge *)(type))
#define LARGE(type)		((struct LARGE_STRUCT_TYPE huge *)(type))
#define ENUMERATION(type)	((struct ENUM_TYPE huge *)(type))
#define MEMBER_FUNCTION(type)	((struct MEMBER_FUNCTION_TYPE huge *)(type))

char *typeNames[] = {
	"void", "BASIC literal string", "BASIC dynamic string", "PASCAL string",
	"signed char", "signed int", "signed long", "signed quad",
	"unsigned char", "unsigned int", "unsigned long", "unsigned quad",
	"PASCAL character", "float", "PASCAL 6-byte real", "double",
	"long double", "4-byte BCD", "8-byte BCD", "10-byte BCD",
	"cobol BCD", "near pointer ", "far pointer ", "segment pointer ",
	"near386", "far386", "c array", "very large array",
	"PASCAL array", "BASIC array descriptor", "struct", "union",
	"very large struct", "very large union", "enum", "function ",
	"label", "set", "PASCAL text file", "PASCAL binary file",
	"PASCAL boolean", "PASCAL enum", "raw pword", "raw tbyte",
	"prototype", "special function", "class", "-- Unknown type 2F --",
	"handle pointer", "-- Unknown type 31 --", "-- Unknown type 32 --", "member pointer",
	"near reference pointer ", "far reference pointer ", "Word Boolean", "Long Boolean",
	"-- Unknown type 38 --", "-- Unknown type 39 --", "-- Unknown type 3A --",
	"-- Unknown type 3B --", "-- Unknown type 3C --", "-- Unknown type 3D --",
	"Global Handle", "Local Handle"
};
enum {						/* the same types; those that the program must know */
	PASCAL_STRING = 3, SIGNED_CHAR, SIGNED_INT, SIGNED_LONG, SIGNED_QUAD,
	UNSIGNED_CHAR, UNSIGNED_INT, UNSIGNED_LONG, UNSIGNED_QUAD, PASCAL_CHAR,
	COBOL_BCD = 20, NEAR_POINTER, FAR_POINTER, SEGMENT_POINTER, NEAR386, FAR386,
	C_ARRAY, LARGE_ARRAY, PASCAL_ARRAY,
	STRUCT = 30, UNION, LARGE_STRUCT, LARGE_UNION, ENUM, FUNCTION, PASCAL_ENUM = 41,
	PROTOTYPE = 44, SPECIAL_FUNCTION, HANDLE_POINTER = 48, MEMBER_POINTER = 51,
	NEAR_REFERENCE, FAR_REFERENCE, LAST_TYPE = 63
};
char *classes[] = {		/* by STATIC... */
	"static ", "absolute ", "auto ", "Pascal var ", "register ", "Pascal const ", "typedef ",
	"tag "
};
char *segmentRegisters[] = { "-", "_ES", "_CS", "_SS", "_DS", "_FS", "_GS" };
char *conventions[] = {
	"near C", "near PASCAL", "-- unused lang 2 --", "interrupt",
	"far C", "far PASCAL", "-- unused lang 6 --", "interrupt"
};
char *registers[] = {
	"AX", "CX", "DX", "BX", "SP", "BP", "SI", "DI",
	"AL", "CL", "DL", "BL", "AH", "CH", "DH", "BH",
	"ES", "CS", "SS", "DS", "FS", "GS",
	"EAX", "ECX", "EDX", "EBX", "ESP", "EBP", "ESI", "EDI",
	"ST(0)", "ST(1)", "ST(2)", "ST(3)", "ST(4)", "ST(5)", "ST(6)", "ST(7)"
};

/* whether a table is in memory */
char haveSymbols = 0;
char haveModules = 0;
char haveLines = 0;
char haveFiles = 0;
char haveScopes = 0;
char haveSegments = 0;
char haveCorrelations = 0;
char haveTypes = 0;
char haveMembers = 0;
char haveClasses = 0;
char haveParents = 0;
char haveOverloads = 0;
char haveScopeClasses = 0;
char haveModuleClasses = 0;

char *languages[] = { "Unknown", "C", "Pascal", "Basic", "Assembler", "C++" };
char *memoryModels[] = {
	"Tiny", "Small", "Medium", "Compact", "Large", "Huge",
	"80386 Small", "80386 Medium", "80386 Compact", "80386 Large"
};
char noMemory[] = "Not enough memory to load debug information";

/* Where each table is in the file, and its copy in memory. The compiler places these variables by a sum
   over the name, and the names were chosen to give the order that the original has. */
char shownName[128];			/* nameOf()'s result */
long classOffset;
struct CLASS huge *classesArray;
char huge **startOfNames;
long moduleClassFrom;
long segmentCoveragePosition;
long fileRecordsAt;
long lineNumbersAt;
long memberTableAt;
long nameRecordsAt;
long parentTableAt;
long symbolTableAt;
long codeSegmentOffset;
long typePlace;
struct DEBUG_HEADER debugInfo;
struct MODULE_CLASS huge *moduleClassesArray;
unsigned huge *coverageMapRecords;
struct SOURCE_FILE huge *fileTable;
struct LINE huge *lineTable;
struct MEMBER huge *memberArray;
unsigned huge *parentArray;
struct SYMBOL huge *symbolArray;
struct SEGMENT huge *codeSegmentsRecords;
struct TYPE huge *typesList;
long positionOfOverloads;
struct OVERLOAD huge *allOverloadings;
struct DEBUG_EXTENSION headerRest;
char huge *bytesOfNames;
long correlationPosition;
long classesByScopeTableAt;
long coverageOffsetStart;
long modulesAt;
long blockScopesBase;
struct CORRELATION huge *fileLinesRecs;
struct SCOPE_CLASS huge *classScopesTable;
unsigned huge *allCoverageOffset;
struct MODULE huge *linkedModules;
struct SCOPE huge *tableOfScopes;

void loadNames(FILE *f, int windows);
int loadTable(void far *table, unsigned size, unsigned count);
void outVirtual(struct SYMBOL huge *symbol, int kind);
void dumpRaw(void);
void dumpFormatted(void);
void outType(struct TYPE huge *type);
int isTwoRecords(int id);
void heading(char *name, int count, long at);
char *nameOf(int index);
int outSymbolType(struct SYMBOL huge *symbol);
void outAddress(struct SYMBOL huge *symbol);

/* reads the names, which end with a 0 each, and makes startOfNames */
void loadNames(FILE *f, int windows)
{
	long position;
	char huge *p;
	long left;
	char huge *to;
	unsigned i;

	i = 0;
	position = ftell(f);
	startOfNames = calloc(debugInfo.names + 1, sizeof *startOfNames);
	checkMemory(startOfNames, "Name Table");
	if (debugInfo.version >= BY_VERSION_300 && debugInfo.extensionSize > 16)
		fseek(f, position + headerRest.names, SEEK_SET);
	else if (windows)
		fseek(f, -(debugInfo.nameBytes + 8), SEEK_END);
	else
		fseek(f, -debugInfo.nameBytes, SEEK_END);
	nameRecordsAt = ftell(f);
	bytesOfNames = farmalloc(debugInfo.nameBytes);
	checkMemory(bytesOfNames, "Names Table Storage");
	to = bytesOfNames;
	left = debugInfo.nameBytes;
	while (left) {
		fread(to, 1, left >= CHUNK ? CHUNK : left, f);
		to += left >= CHUNK ? CHUNK : left;
		left -= left >= CHUNK ? CHUNK : left;
	}
	startOfNames[0] = to = p = bytesOfNames;
	for (i = 1; i < debugInfo.names; i++) {
		while (*p)
			p++;
		p++;
		startOfNames[i] = p;
	}
	fseek(f, position, SEEK_SET);
}

/* prints the header, which is at the file's place now, and then the tables. windows: 8 bytes of LINK's come
   after the names */
void dumpDebugInfo(FILE *f, int windows)
{
	long position;

	out("Borland TLINK Symbol Table Present:\n\n");
	fread(&debugInfo, 1, sizeof debugInfo, f);
	out("Symbolic Information Version:      %d.%02X\n", debugInfo.version >> 8 & 0xFF,
		debugInfo.version & 0xFF);
	out("Debugger Hook Address:             %Fp\n", debugInfo.hook);
	out("Case Sensitive Link:               %s\n", yesNo(debugInfo.flags & 1));
	out("Pascal Overlays Present:           %s\n\n", yesNo(debugInfo.flags & 2));
	outLong("Image Size", debugInfo.imageSize);
	outLong("Name Pool Size (in bytes)", debugInfo.nameBytes);
	outWord("Number of Names", debugInfo.names);
	outWord("Number of Type Entries", debugInfo.types);
	outWord("Number of Member Entries", debugInfo.members);
	outWord("Number of Symbols", debugInfo.symbols);
	outWord("Number of Global Symbols", debugInfo.globals);
	outWord("Number of Source Modules", debugInfo.modules);
	outWord("Number of Local Symbols", debugInfo.locals);
	outWord("Number of Scopes", debugInfo.scopes);
	outWord("Number of Line Number Entries", debugInfo.lines);
	outWord("Number of Include Files", debugInfo.files);
	outWord("Number of Segments", debugInfo.segments);
	outWord("Number of Correlation Entries", debugInfo.correlations);
	if (debugInfo.version >= BY_VERSION_209) {
		outWord("Basic RTL String Segment Offset", debugInfo.stringSegment);
		outWord("Data Count", debugInfo.dataCount);
		if (debugInfo.extensionSize > 0) {
			position = ftell(f);
			fread(&headerRest, 1, sizeof headerRest, f);
			outWord("Number of Class Entries", headerRest.classes);
			outWord("Mumber of Global Classes", headerRest.globalClasses);
			outWord("Number of Parent Entries", headerRest.parents);
			outWord("Number of Overload Entries", headerRest.overloads);
			outWord("Number of Scope Class Entries", headerRest.scopeClasses);
			outWord("Number of Module Class Entries", headerRest.moduleClasses);
			if (debugInfo.version >= BY_VERSION_300)
				outWord("Number of Coverage Analysis Offsets",
					headerRest.coverageOffsets);
			fseek(f, position + debugInfo.extensionSize, SEEK_SET);
		}
	}
	symbolTableAt = ftell(f);
	modulesAt = symbolTableAt + (long)debugInfo.symbols * sizeof(struct SYMBOL);
	fileRecordsAt = modulesAt + (long)debugInfo.modules * sizeof(struct MODULE);
	lineNumbersAt = fileRecordsAt + (long)debugInfo.files * sizeof(struct SOURCE_FILE);
	blockScopesBase = lineNumbersAt + (long)debugInfo.lines * sizeof(struct LINE);
	codeSegmentOffset = blockScopesBase + (long)debugInfo.scopes * sizeof(struct SCOPE);
	correlationPosition = codeSegmentOffset + (long)debugInfo.segments * sizeof(struct SEGMENT);
	typePlace = correlationPosition + (long)debugInfo.correlations * sizeof(struct CORRELATION);
	memberTableAt = typePlace + (long)debugInfo.types * sizeof(struct TYPE);
	if (debugInfo.version >= BY_VERSION_209) {
		classOffset = memberTableAt + (long)debugInfo.members * sizeof(struct MEMBER);
		parentTableAt = classOffset + (long)headerRest.classes * sizeof(struct CLASS);
		positionOfOverloads = parentTableAt + (long)headerRest.parents * sizeof(unsigned);
		classesByScopeTableAt = positionOfOverloads + (long)headerRest.overloads * sizeof(struct OVERLOAD);
		moduleClassFrom = classesByScopeTableAt
			+ (long)headerRest.scopeClasses * sizeof(struct SCOPE_CLASS);
		segmentCoveragePosition = moduleClassFrom
			+ (long)headerRest.moduleClasses * sizeof(struct MODULE_CLASS);
	}
	if (debugInfo.version >= BY_VERSION_300)
		coverageOffsetStart = segmentCoveragePosition + (long)debugInfo.segments * sizeof(unsigned);
	loadNames(f, windows);
	if (verbose)
		dumpRaw();
	else {
		haveSymbols = loadTable(&symbolArray, sizeof *symbolArray, debugInfo.symbols);
		haveModules = loadTable(&linkedModules, sizeof *linkedModules, debugInfo.modules);
		haveFiles = loadTable(&fileTable, sizeof *fileTable, debugInfo.files);
		if (showLines)
			haveLines = loadTable(&lineTable, sizeof *lineTable, debugInfo.lines);
		else {
			haveLines = 1;
			fseek(f, blockScopesBase, SEEK_SET);
		}
		haveScopes = loadTable(&tableOfScopes, sizeof *tableOfScopes, debugInfo.scopes);
		haveSegments = loadTable(&codeSegmentsRecords, sizeof *codeSegmentsRecords, debugInfo.segments);
		haveCorrelations = loadTable(&fileLinesRecs, sizeof *fileLinesRecs,
			debugInfo.correlations);
		haveTypes = loadTable(&typesList, sizeof *typesList, debugInfo.types);
		haveMembers = loadTable(&memberArray, sizeof *memberArray, debugInfo.members);
		haveClasses = loadTable(&classesArray, sizeof *classesArray, headerRest.classes);
		haveParents = loadTable(&parentArray, sizeof *parentArray, headerRest.parents);
		haveOverloads = loadTable(&allOverloadings, sizeof *allOverloadings, headerRest.overloads);
		haveScopeClasses = loadTable(&classScopesTable, sizeof *classScopesTable,
			headerRest.scopeClasses);
		haveModuleClasses = loadTable(&moduleClassesArray, sizeof *moduleClassesArray,
			headerRest.moduleClasses);
		if (!haveSymbols || !haveModules || !haveLines || !haveFiles || !haveScopes
				|| !haveSegments || !haveCorrelations || !haveTypes || !haveMembers
				|| !haveClasses || !haveParents || !haveOverloads
				|| !haveScopeClasses || !haveModuleClasses)
			fatal(noMemory);
		dumpFormatted();
	}
}

/* allocates and reads a table; returns 0 if that fails */
int loadTable(void far *table, unsigned size, unsigned count)
{
	unsigned long bytes;
	int n;

	if (count == 0)
		return 1;
	bytes = (unsigned long)count * size;
	*(void far * far *)table = farmalloc(bytes);
	if (*(void far * far *)table == NULL)
		return 0;
	n = fread(*(void far * far *)table, size, count, inFile);
	return n == count;
}

/* prints a symbol of another program: DLL.NAME or DLL.NUMBER */
void outVirtual(struct SYMBOL huge *symbol, int kind)
{
	char module[64];
	char entry[64];
	char text[128];

	strcpy(module, nameOf(symbol->offset));
	if (symbol->segment & BY_NUMBER)
		itoa(symbol->segment & ~(VIRTUAL | BY_NUMBER), entry, 10);
	else
		strcpy(entry, nameOf(symbol->name));
	sprintf(text, "%s.%s", module, entry);
	if (kind == 1)
		out("%-34s", text);
	else
		out("%-36s Dll type: ", text);
}

/* -v: the tables one after another */
void dumpRaw(void)
{
	struct SYMBOL huge *symbol;
	struct MODULE huge *module;
	struct LINE huge *line;
	struct SOURCE_FILE huge *file;
	struct SCOPE huge *scope;
	struct SEGMENT huge *segment;
	struct LINE huge *line2;
	struct CORRELATION huge *correlation;
	struct TYPE huge *type;
	struct OVERLOAD huge *overload;
	struct MEMBER huge *member;
	struct CLASS huge *class;
	unsigned huge *parent;
	struct SCOPE_CLASS huge *scopeClass;
	struct MODULE_CLASS huge *moduleClass;
	unsigned huge *map;
	unsigned huge *offset;
	int i;

	heading("Symbol", debugInfo.symbols, symbolTableAt);
	out("Global Symbols\n\n");
	fseek(inFile, symbolTableAt, SEEK_SET);
	if (!loadTable(&symbolArray, sizeof *symbolArray, debugInfo.symbols))
		fatal(noMemory);
	symbol = symbolArray;
	for (i = 0; i < (int)debugInfo.symbols; i++, symbol++) {
		if (i == debugInfo.globals)
			out("\nLocal Symbols\n\n");
		if (symbol->segment & VIRTUAL && symbol->class != CONSTANT) {
			out("  ");
			outVirtual(symbol, 1);
		} else
			out("\2%04X:%04X [%03X] %-18s", symbol->segment, symbol->offset, symbol->name,
				nameOf(symbol->name));
		out(" Type: %3d", symbol->type);
		out(" Class: %u", symbol->class);
		out(" BP: %d", symbol->hasReturn);
		out(" RET Offset: %d\n", symbol->returnWords);
	}
	farfree(symbolArray);

	heading("Module", debugInfo.modules, modulesAt);
	fseek(inFile, modulesAt, SEEK_SET);
	if (!loadTable(&linkedModules, sizeof *linkedModules, debugInfo.modules))
		fatal(noMemory);
	module = linkedModules;
	for (i = 0; i < (int)debugInfo.modules; i++, module++) {
		out("\2Module #%3d : [%03x]  %s\n", i + 1, module->name, nameOf(module->name));
		out("\4Language:           %s\n", languages[module->language]);
		out("\4Underbars:          %-4s", yesNo(module->underbars));
		out("\4Memory Model:       %s\n", memoryModels[module->model]);
		out("\4Symbols Index:      %04X", module->symbols);
		out("\4Symbols Count:      %04X\n", module->symbolCount);
		out("\4Sources Index:      %04X", module->files);
		out("\4Sources Count:      %04X\n", module->fileCount);
		out("\4Correlation Index:  %04X", module->correlations);
		out("\4Correlation Count:  %04X\n\n", module->correlationCount);
	}
	farfree(linkedModules);

	heading("Source File", debugInfo.files, fileRecordsAt);
	fseek(inFile, fileRecordsAt, SEEK_SET);
	if (!loadTable(&fileTable, sizeof *fileTable, debugInfo.files))
		fatal(noMemory);
	file = fileTable;
	for (i = 0; i < (int)debugInfo.files; i++, file++) {
		out("\2File #%3d: [%03x] %-15s ", i + 1, file->name, nameOf(file->name));
		out("\2Time Stamp: %s\n", timeText(&file->time));
	}
	farfree(fileTable);

	if (!showLines) {				/* bug: turned round: only with -el */
		heading("Line Number", debugInfo.lines, lineNumbersAt);
		fseek(inFile, lineNumbersAt, SEEK_SET);
		if (!loadTable(&lineTable, sizeof *lineTable, debugInfo.lines))
			fatal(noMemory);
		line = lineTable;
		for (i = 0; i < (int)debugInfo.lines; i++, line++)
			out("\2#%4d: Number:  %5d    Offset: %04X\n", i + 1, line->number, line->offset);
		farfree(lineTable);
	}

	heading("Scopes", debugInfo.scopes, blockScopesBase);
	fseek(inFile, blockScopesBase, SEEK_SET);
	if (!loadTable(&tableOfScopes, sizeof *tableOfScopes, debugInfo.scopes))
		fatal(noMemory);
	scope = tableOfScopes;
	for (i = 0; i < (int)debugInfo.scopes; i++, scope++) {
		out("\2Scope # %3d:\n", i + 1);
		out("\4Autos Index:        %04X", scope->symbols);
		out("\4Autos Count:        %04X\n", scope->symbolCount);
		out("\4Parent Scope:       %04X", scope->parent);
		out("\4Function Symbol:    %04X\n", scope->function);
		out("\4Scope Offset:       %04X", scope->offset);
		out("\4Scope Length:       %04X\n\n", scope->length);
	}
	farfree(tableOfScopes);

	heading("Line numbers", debugInfo.lines, lineNumbersAt);
	fseek(inFile, lineNumbersAt, SEEK_SET);
	if (!loadTable(&lineTable, sizeof *lineTable, debugInfo.lines))
		fatal(noMemory);
	line2 = lineTable;
	for (i = 0; i <= (int)debugInfo.lines; i++, line2++) {	/* bug: one too many */
		if (i % 3 == 0)
			out("\n");
		out("\2Line %2d : Offset %04X", line2->number, line2->offset);
	}
	out("\n");
	farfree(lineTable);

	heading("Segments", debugInfo.segments, codeSegmentOffset);
	fseek(inFile, codeSegmentOffset, SEEK_SET);
	if (!loadTable(&codeSegmentsRecords, sizeof *codeSegmentsRecords, debugInfo.segments))
		fatal(noMemory);
	segment = codeSegmentsRecords;
	for (i = 0; i < (int)debugInfo.segments; i++, segment++) {
		out("\2Segment # %3d:\n", i + 1);
		out("\4Module Index:       %04X", segment->module);
		out("\4Code Length:        %04X\n", segment->codeLength);
		out("\4Code Segment:       %04X", segment->codeSegment);
		out("\4Code Offset:        %04X\n", segment->codeOffset);
		out("\4Scope Index:        %04X", segment->scopes);
		out("\4Scope Count:        %04X\n", segment->scopeCount);
		out("\4Correlation Index:  %04X", segment->correlations);
		out("\4Correlation Count:  %04X\n\n", segment->correlationCount);
	}
	farfree(codeSegmentsRecords);

	heading("Correlation", debugInfo.correlations, correlationPosition);
	fseek(inFile, correlationPosition, SEEK_SET);
	if (!loadTable(&fileLinesRecs, sizeof *fileLinesRecs, debugInfo.correlations))
		fatal(noMemory);
	correlation = fileLinesRecs;
	for (i = 0; i < (int)debugInfo.correlations; i++, correlation++) {
		out("\2Correlation # %3d:\n", i + 1);
		out("\4Segment Index: %04X", correlation->segment);
		out("\4File Index:    %04X\n", correlation->file);
		out("\4Line Index:    %04X", correlation->lines);
		out("\4Line Count:    %04X\n\n", correlation->lineCount);
	}
	farfree(fileLinesRecs);

	heading("Types", debugInfo.types, typePlace);
	fseek(inFile, typePlace, SEEK_SET);
	if (!loadTable(&typesList, sizeof *typesList, debugInfo.types))
		fatal(noMemory);
	type = typesList;
	for (i = 0; i < (int)debugInfo.types; i++, type++) {
		out("\2Type Number: %3d  ", i + 1);
		outType(type);
		outChar('\n');
		out("\4Type Name:     %04X\t\t   ", type->name);
		out("Type ID:       %04X\n", type->id);
		out("\4Type Size:     %04X\t\t   ", type->size);
		out("Type Record:   %02X %04X\n\n", type->u.info, type->to);
		if (isTwoRecords(type->id)) {
			type++;
			i++;
			out("\4Type Name:     %04X\t\t   ", type->name);
			out("Type ID:       %04X\n", type->id);
			out("\4Type Size:     %04X\t\t   ", type->size);
			out("Type Record:   %02X %04X\n\n", type->u.info,
				type->to);
		}
	}
	farfree(typesList);

	heading("Members", debugInfo.members, memberTableAt);
	fseek(inFile, memberTableAt, SEEK_SET);
	if (!loadTable(&memberArray, sizeof *memberArray, debugInfo.members))
		fatal(noMemory);
	member = memberArray;
	for (i = 0; i < (int)debugInfo.members; i++, member++) {
		if (*(char huge *)member == 0x40)	/* bug: 0C0h is one too: the last */
			/* bug: the cast is of member->isOffset, which gives an address and not
			   the record */
			out("\2Member #%3d: New Offset: %04lX\n", i + 1,
				*(struct NEW_OFFSET *)member->isOffset);
		else {
			out("\2Member #%3d: Info byte: %02X\n", i + 1, *(unsigned char huge *)member);
			out("\2[%03x] %-20s\tMember Type:    %u\n", member->name, nameOf(member->name),
				member->type);
		}
		if (member->last)
			outChar('\n');
	}
	farfree(memberArray);

	if (debugInfo.version >= BY_VERSION_209) {
		if (!loadTable(&classesArray, sizeof *classesArray, headerRest.classes))
			fatal(noMemory);
		heading("Class", headerRest.classes, classOffset);
		class = classesArray;
		for (i = 0; i < headerRest.classes; i++, class++) {
			out("\2Class #%2d [%04d] %s\n", i + 1, class->name, nameOf(class->name));
			out("\6Member index: [%04d]\n", class->members);
			if (class->parentCount)
				out("\6Parent index: [%04d]\tcount: %d\n", class->parents,
					class->parentCount);
			out("\6Virtual Pointer: [%04X]\tInfo    [%04X]\n\n", class->virtualPointer,
				class->info);
		}
		farfree(classesArray);		/* bug: the parents need it */

		if (!loadTable(&parentArray, sizeof *parentArray, headerRest.parents))
			fatal(noMemory);
		heading("Parent", headerRest.parents, parentTableAt);
		parent = parentArray;
		for (i = 0; i < headerRest.parents; i++, parent++)
			out("\2Parent #%2d [%04d] %s %s\n", i + 1, *parent & ~VIRTUAL,
				nameOf(classesArray[(int)(*parent & ~VIRTUAL) - 1].name),
				*parent & VIRTUAL ? "(Virtual)" : "");
		outChar('\n');
		farfree(parentArray);

		if (!loadTable(&allOverloadings, sizeof *allOverloadings, headerRest.overloads))
			fatal(noMemory);
		heading("Overload", headerRest.overloads, positionOfOverloads);
		overload = allOverloadings;
		for (i = 0; i < headerRest.overloads; i++, overload++) {
			out("\3#%-5d Overload entry:  File index: [%5d]  Source line [%5d]\n", i + 1,
				overload->file, overload->line);
			out("\t\t\tName index: [%5d]  Line offset [%5d]\n", overload->name,
				overload->lineOffset);
		}
		farfree(allOverloadings);

		if (!loadTable(&classScopesTable, sizeof *classScopesTable, headerRest.scopeClasses))
			fatal(noMemory);
		heading("Scope Class", headerRest.scopeClasses, classesByScopeTableAt);
		scopeClass = classScopesTable;
		for (i = 0; i < headerRest.scopeClasses; i++, scopeClass++)
			out("\3#%-5d Class index: %d\tcount:%d\n", i + 1, scopeClass->classes,
				scopeClass->count);
		farfree(classScopesTable);

		if (!loadTable(&moduleClassesArray, sizeof *moduleClassesArray, headerRest.moduleClasses))
			fatal(noMemory);
		heading("Module Class", headerRest.moduleClasses, classesByScopeTableAt);	/* bug:
								   moduleClassFrom is meant */
		moduleClass = moduleClassesArray;
		for (i = 0; i < headerRest.moduleClasses; i++, moduleClass++) {
			out("\2 #%-5d Class index: %d\tcount:%d\n", i + 1, moduleClass->classes,
				moduleClass->count);
			out("\6 Overload index: %d\tcount:%d\n", moduleClass->overloads,
				moduleClass->overloadCount);
		}
		farfree(moduleClassesArray);

		if (headerRest.coverageOffsets > 0) {
			if (!loadTable(&coverageMapRecords, sizeof *coverageMapRecords, debugInfo.segments))
				fatal(noMemory);
			heading("Coverage Map", debugInfo.segments, segmentCoveragePosition);
			map = coverageMapRecords;
			for (i = 0; i < (int)debugInfo.segments; i++, map++)
				out("\2 Segment #%3d: %-5d\n", i + 1, *map);
			farfree(coverageMapRecords);

			if (!loadTable(&allCoverageOffset, sizeof *allCoverageOffset, headerRest.coverageOffsets))
				fatal(noMemory);
			heading("Coverage Offsets", headerRest.coverageOffsets, coverageOffsetStart);
			offset = allCoverageOffset;
			for (i = 0; i < headerRest.coverageOffsets; i++, offset++)
				out("\2%4u: %04X\n", i + 1, *offset);
			farfree(allCoverageOffset);
			outChar('\n');
		}
	}

	heading("Names", debugInfo.names, nameRecordsAt);
	for (i = 0; i < debugInfo.names; i++)
		out("\2[%03x] %-25s\n", i + 1, nameOf(i + 1));
}

/* the symbols, then what each module and each class has */
void dumpFormatted(void)
{
	struct SYMBOL huge *symbol;
	struct MODULE huge *module;
	struct LINE huge *line;
	struct SOURCE_FILE huge *file;
	struct SCOPE huge *scope;
	struct MEMBER huge *member;
	struct SEGMENT huge *segment;
	struct CORRELATION huge *correlation;
	struct TYPE huge *type;
	struct NEW_OFFSET huge *newOffset;
	struct CLASS huge *class;
	int i;
	int last;
	int moduleNumber;
	int fileNumber;
	int symbolNumber;
	int scopeNumber;
	int localNumber;
	int lineNumber;
	int j;
	int id;

	heading("Global", debugInfo.globals, symbolTableAt);
	symbol = symbolArray;
	for (i = 0; i < (int)debugInfo.globals; i++, symbol++) {
		char *name;

		out("\2");
		if (symbol->segment & VIRTUAL && symbol->class != CONSTANT)
			outVirtual(symbol, 0);
		else {
			outAddress(symbol);
			name = nameOf(symbol->name);
			if (strlen(name) <= 20)
				out(" [%03x] %-20s Type: ", symbol->name, name);
			else
				out(" [%03x] %s\n\t\t  Type: ", symbol->name, name);
		}
		if (symbol->type)
			outType(&typesList[symbol->type - 1]);
		else
			out("Unknown");
		outChar('\n');
	}
	outChar('\n');

	heading("Module", debugInfo.modules, modulesAt);
	module = linkedModules;
	for (moduleNumber = 0; moduleNumber < (int)debugInfo.modules; moduleNumber++, module++) {
		out("\2Module: [%03x] %s\n", module->name, nameOf(module->name));
		out("\4Language:  %-10s    Underbars: %s    Memory Model: %s\n\n",
			languages[module->language], yesNo(module->underbars),
			memoryModels[module->model]);
		if (module->fileCount) {
			out("\4Source Files:\n");
			file = &fileTable[module->files - 1];
			for (fileNumber = 0; fileNumber < module->fileCount; fileNumber++, file++)
				out("\4[%03x] %-20s   Time Stamp: %s\n", file->name, nameOf(file->name),
					timeText(&file->time));
		}
		if (module->symbolCount) {
			symbol = &symbolArray[module->symbols - 1];
			outChar('\n');
			out("\4Module Type Definitions:\n");
			for (symbolNumber = 0; symbolNumber < module->symbolCount; symbolNumber++, symbol++) {
				out("\6[%03x] %-20s ", symbol->name, nameOf(symbol->name));
				id = outSymbolType(symbol);
				if (id == STRUCT || id == UNION || id == ENUM || id == PASCAL_ENUM
						|| id == LARGE_STRUCT || id == LARGE_UNION) {
					type = &typesList[symbol->type - 1];
					if (id == LARGE_STRUCT || id == LARGE_UNION)
						member = &memberArray[LARGE(type)->members - 1];
					else if (id == ENUM || id == PASCAL_ENUM)
						member = &memberArray[ENUMERATION(type)->members - 1];
					else
						member = &memberArray[type->to - 1];
					for (last = 0; !last; member++) {
						if (member->isOffset) {
							newOffset = (struct NEW_OFFSET huge *)member;
							out("\10  New record offset: %ld",
								newOffset->offset);
						} else {
							type = &typesList[member->type - 1];
							out("\10  [%03x] %-20s ", member->name,
								nameOf(member->name));
							if (id == ENUM || id == PASCAL_ENUM)
								out("  Value = %d", member->type);
							else
								outType(type);
							if (member->bits)
								out(": %d Bits", member->bits);
						}
						outChar('\n');
						last = member->last;
					}
				}
			}
			outChar('\n');
		}
		if (module->correlationCount) {
			correlation = &fileLinesRecs[module->correlations - 1];
			out("\4Correlation Records:\n");
			for (j = 0; j < module->correlationCount; j++, correlation++) {
				file = &fileTable[correlation->file - 1];
				out("\6File Name: %s\n", nameOf(file->name));
				segment = &codeSegmentsRecords[correlation->segment - 1];
				out("\6Code Base:    %04X:%04X\t   Code Length: %04X bytes\n",
					segment->codeSegment, segment->codeOffset, segment->codeLength);
				scope = &tableOfScopes[segment->scopes - 1];
				for (scopeNumber = 0; scopeNumber < segment->scopeCount; scopeNumber++, scope++) {
					outChar('\n');
					out("\6Parent Scope:  %u\t", scope->parent);
					if (scope->function)
						if (scope->function == NO_FUNCTION)
							out("Parent Function: None");
						else
							out("Parent Function:  %s",
								nameOf(symbolArray[scope->function - 1].name));
					outChar('\n');
					out("\10Scope Offset:  %04X\t", scope->offset);
					out("\3Scope Length:  %04X Bytes\n", scope->length);
					if (scope->symbols) {
						symbol = &symbolArray[scope->symbols - 1];
						for (localNumber = 0; localNumber < scope->symbolCount; localNumber++, symbol++) {
							out("\10");
							outAddress(symbol);
							out("\2%-20s ", nameOf(symbol->name));
							outSymbolType(symbol);
						}
					}
				}
				if (correlation->lineCount && showLines) {
					line = &lineTable[correlation->lines - 1];
					outChar('\n');
					out("\6Line Numbers:");
					for (lineNumber = 0; lineNumber < correlation->lineCount; lineNumber++, line++)
						if (lineNumber % 5 == 0) {
							outChar('\n');
							out("\6%4d:%04Xh", line->number, line->offset);
						} else
							out("\3%4d:%04Xh", line->number, line->offset);
					outChar('\n');
				}
				outChar('\n');
			}
		}
	}

	if (haveClasses && headerRest.classes > 0) {
		struct MEMBER huge *member;
		int parent;

		heading("Class", headerRest.classes, classOffset);
		class = classesArray;
		for (j = 0; j < headerRest.classes; j++, class++) {
			out("\2Class [%03X] %s", class->name, nameOf(class->name));
			if (class->parentCount) {
				out(":\tchild of ");
				for (parent = 0; parent < class->parentCount; parent++)
					out(parent < (unsigned)class->parentCount - 1 ? "%s, " : "%s",
						nameOf(classesArray[parentArray[class->parents + parent - 1] - 1
							& ~VIRTUAL].name));
			}
			outChar('\n');
			member = &memberArray[class->members - 1];
			for (last = 0; !last; member++) {
				int isMember;
				unsigned char info;

				isMember = 1;
				info = *(unsigned char huge *)member;
				out("\4");
				if (info != M_SPECIAL) {
					if (info & M_STATIC)
						out("Static ");
					else if (info & M_STATIC_FUNCTION)
						out("Static method/function ");
					if ((info & M_KIND) == M_CONVERSION)
						out("Conversion ");
					else if (info & M_DESTRUCTOR)
						out("Destructor ");
					else if (info & M_CONSTRUCTOR)
						out("Constructor ");
					if (info & M_FUNCTION)
						out("method/function ");
				}
				if (info == M_SPECIAL) {	/* bug: 0C0h, the last one, is taken for a member */
					isMember = 0;
					out("New Offset %02lX\n", ((struct NEW_OFFSET huge *)member)->offset);
				}
				if (isMember) {
					out("%-15s\t", nameOf(member->name));
					outType(&typesList[member->type - 1]);
					outChar('\n');
				}
				last = member->last;
			}
			outChar('\n');
		}
	}
}

/* prints a type, and the types that it points to or returns */
void outType(struct TYPE huge *type)
{
	struct TYPE huge *element;
	int id;

	id = type->id;
	if (id > LAST_TYPE) {
		out("Bad Type ID");
		return;
	}
	out(typeNames[id]);
	if (type->name)
		out(" '%s' ", nameOf(type->name));
	switch (id) {
	case PASCAL_STRING:
		out("max %d ", type->u.info);
		break;
	case SIGNED_CHAR:
		if (LONG(type)->low == -128 && LONG(type)->high == 127)
			break;
		out("Range <%ld,%lu>  Parent %d", LONG(type)->low, LONG(type)->high, type->to);
		break;
	case SIGNED_INT:
		if (LONG(type)->low == -32768L && LONG(type)->high == 32767)
			break;
		out("Range <%ld,%lu>  Parent %d", LONG(type)->low, LONG(type)->high, type->to);
		break;
	case SIGNED_LONG:
		if (LONG(type)->low == 0x80000000L && LONG(type)->high == 0x7FFFFFFFL)
			break;
		out("Range <%ld,%lu>  Parent %d", LONG(type)->low, LONG(type)->high, type->to);
		break;
	case UNSIGNED_CHAR:
		if (LONG(type)->low == 0 && LONG(type)->high == 0xFF)
			break;
		out("Range <%ld,%lu>  Parent %d", LONG(type)->low, LONG(type)->high, type->to);
		break;
	case UNSIGNED_INT:
		if (LONG(type)->low == 0 && LONG(type)->high == 0xFFFFL)
			break;
		out("Range <%ld,%lu>  Parent %d", LONG(type)->low, LONG(type)->high, type->to);
		break;
	case UNSIGNED_LONG:
		if (LONG(type)->low == 0 && LONG(type)->high == 0xFFFFFFFFL)
			break;
		out("Range <%ld,%lu>  Parent %d", LONG(type)->low, LONG(type)->high, type->to);
		break;
	case PASCAL_CHAR:
		if (LONG(type)->low == 0 && LONG(type)->high == 0xFF)
			break;
		out("Range <%ld,%lu>  Parent %d", LONG(type)->low, LONG(type)->high, type->to);
		break;
	case COBOL_BCD:
		out("%d.%d", type->size * 2 - 1, type->u.info);
		break;
	case NEAR_POINTER:
	case NEAR386:
	case NEAR_REFERENCE:
		out("%s ", segmentRegisters[type->u.info]);
		outType(&typesList[type->to - 1]);
		break;
	case FAR_POINTER:
	case FAR386:
	case FAR_REFERENCE:
		if (&typesList[type->to - 1] == type) {
			out(" Recursive type definition!");
			break;
		}
		if (type->u.info)
			out("huge ");
		outType(&typesList[type->to - 1]);
		break;
	case SEGMENT_POINTER:
		outChar(' ');
		outType(&typesList[type->to - 1]);
		break;
	case C_ARRAY:
		element = &typesList[type->to] - 1;
		if (element->size)
			out("[%u] ", type->size / element->size);
		else
			out("[??] ");
		outType(&typesList[type->to - 1]);
		break;
	case FUNCTION:
		if (type->u.function.convention & NESTED)
			out("nested ");
		out("%s ", conventions[type->u.function.convention & ~NESTED]);
		if (type->u.function.varargs)
			out("varargs ");
		out("returns ");
		if (type->to == 0)
			out("Unknown");
		else
			outType(&typesList[type->to - 1]);
		break;
	case SPECIAL_FUNCTION:
		out(" %s ", conventions[type->u.info]);
		/* bug: a field of 4 bits never has these */
		if (MEMBER_FUNCTION(type)->kind & 0x10)
			out("member ");
		if (MEMBER_FUNCTION(type)->kind & 0x20)
			out("friend ");
		if (MEMBER_FUNCTION(type)->kind & 0x40)
			out("duplicate ");
		out("returns ");
		outType(&typesList[type->to - 1]);
		break;
	case MEMBER_POINTER:
		out(" to ");
		outType(&typesList[type->to - 1]);
		break;
	}
}

/* whether a type takes two records */
int isTwoRecords(int id)
{
	switch (id) {
	case SIGNED_CHAR:
	case SIGNED_INT:
	case SIGNED_LONG:
	case SIGNED_QUAD:
	case UNSIGNED_CHAR:
	case UNSIGNED_INT:
	case UNSIGNED_LONG:
	case UNSIGNED_QUAD:
	case PASCAL_CHAR:
	case LARGE_ARRAY:
	case PASCAL_ARRAY:
	case LARGE_STRUCT:
	case LARGE_UNION:
	case ENUM:
	case PASCAL_ENUM:
	case PROTOTYPE:
	case SPECIAL_FUNCTION:
	case HANDLE_POINTER:
		return 1;
	}
	return 0;
}

/* the line above a table */
void heading(char *name, int count, long at)
{
	char title[40];

	sprintf(title, "%s Table", name);
	out("\n%-30s %5d. Entries (%04X)  File Base: 0%lXh\n\n", title, count, count, at);
}

/* a name as the user knows it. The next call may write over it */
char *nameOf(int index)
{
	int i;

	i = index - 1;
	if (index == 0)
		return "<No Name>";
	if (i < 0 || i > debugInfo.names) {		/* bug: one too many */
		sprintf(shownName, "<Bad Name Index: %04x>", index);
		return shownName;
	} else if (demangle) {
		unmangle(startOfNames[i], shownName, sizeof shownName, NULL, NULL, 1);
		return shownName;
	}
	return startOfNames[i];
}

/* prints a symbol's type; returns the type's id.
   bug: without a type the result is not set. */
int outSymbolType(struct SYMBOL huge *symbol)
{
	struct TYPE huge *type;
	int id;

	type = &typesList[symbol->type - 1];
	if (symbol->type) {
		if (symbol->class)
			out(classes[symbol->class]);
		id = type->id;
		outType(type);
		/* bug: meant to be id. This is the number of the type, so only type 35 gets it. */
		if (symbol->hasReturn && symbol->type == FUNCTION)
			out("\2RET Offset: [BP+%d]", symbol->returnWords * 2);
	} else
		out("Type: Unknown");
	outChar('\n');
	return id;
}

/* prints where a symbol is */
void outAddress(struct SYMBOL huge *symbol)
{
	int offset;
	int direct;

	direct = 1;
	switch (symbol->class) {
	case STATIC:
	case ABSOLUTE:
		out("%04X:%04X", symbol->segment, symbol->offset);
		break;
	case PASCAL_VAR:
		direct = 0;
		out("Var Ptr at ");
	case AUTO:
		offset = symbol->offset;
		out("[BP%c%d]%s", offset < 0 ? '-' : '+', abs(offset), direct ? "\t " : "");
		break;
	case REGISTER:
		out("%s\t ", registers[symbol->offset]);
		break;
	case TYPEDEF:
		out("\t\t ");
		break;
	case TAG:
		out("Type: %d\t ", symbol->offset);
		break;
	case CONSTANT:
		out("Constant: %d\t ", symbol->offset);
		break;
	default:
		out("Reserved Class: %d\t ", symbol->class);
	}
}
