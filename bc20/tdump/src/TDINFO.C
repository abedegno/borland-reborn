/* opts: -ml -O -Z -N -d -v */
/* opts30: -ml -O -Z -d -v -Y */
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
#ifdef BC30
#define BY_VERSION_310		0x310
#define FIRST_OPTIMIZED		40		/* a register's number from here on is an index + 39 */
#endif
#define VIRTUAL			0x8000		/* in struct SYMBOL's segment, and for a parent */
#define BY_NUMBER		0x4000		/* in an import's segment */
#define NESTED			0x40		/* in a function's convention */
#define NO_FUNCTION		0xFFFF		/* in a scope */
#define CHUNK			0xFFF0L		/* the most to read at once */

#define LONG(type)		((struct LONG_TYPE huge *)(type))
#define LARGE(type)		((struct LARGE_STRUCT_TYPE huge *)(type))
#define ENUMERATION(type)	((struct ENUM_TYPE huge *)(type))
#define MEMBER_FUNCTION(type)	((struct MEMBER_FUNCTION_TYPE huge *)(type))

#ifdef BC30
typedef unsigned COUNTER;
typedef unsigned long BYTES;
/* how a number of a record is shown: in hexadecimal */
#define NUMBER		"%X"
#define NUMBER_2	"%2X"
#define NUMBER_3	"%3X"
#define NUMBER_4	"%4X"
#define NUMBER_04	"%04X"
#define NUMBER_LEFT	"%-4X"
#define NUMBER_OF_TYPE	"%4X"
#define NUMBER_OF_CLASS	"%3X"
#else
typedef int COUNTER;
typedef long BYTES;
#define NUMBER		"%u"
#define NUMBER_2	"%2d"
#define NUMBER_3	"%3d"
#define NUMBER_4	"%5d"
#define NUMBER_04	"%04d"
#define NUMBER_LEFT	"%-5d"
#define NUMBER_OF_TYPE	"%3d"
#define NUMBER_OF_CLASS	"%d"
#endif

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
	NEAR_REFERENCE, FAR_REFERENCE, UNKNOWN_38 = 0x38, LAST_TYPE = 63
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
#ifndef BC30
char shownName[128];			/* nameOf()'s result */
#endif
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
long correlatedListInFile;
long classScopeInFile;
long coverageOffsetInFile;
long compiledModulesTable;
long codeScopesListInFile;
struct CORRELATION huge *correlationsByModule;
struct SCOPE_CLASS huge *classScopesTable;
unsigned huge *allCoverageOffset;
struct MODULE huge *linkedModules;
struct SCOPE huge *tableOfScopes;
#ifdef BC30
long browserSymbolListInFile;
long variableRangeTableOffset;
long moduleOptionsTableAt;
struct BROWSER huge *definedLines;
struct OPTIMIZED_SYMBOL huge *symbolRangesDefinitions;
long huge *compilerOptions;		/* how each module was optimized */
#endif

void loadNames(FILE *f, int windows);
int loadTable(void far *table, unsigned size, unsigned count);
void outVirtualName(struct SYMBOL huge *symbol, int kind);
void dumpRaw(void);
void outFormattedDebugInfo(void);
void outType(struct TYPE huge *type);
int spansTwoRecords(int id);
void headSection(char *name, int count, long at);
char *nameOf(int index);
int showSymType(struct SYMBOL huge *symbol);
void outAddress(struct SYMBOL huge *symbol);

/* reads the names, which end with a 0 each, and makes startOfNames */
void loadNames(FILE *f, int windows)
{
	long position;
	char huge *p;
	BYTES left;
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
#ifdef BC30
		to += (unsigned)(left >= CHUNK ? CHUNK : left);	/* match: the original adds 16 bits here */
#else
		to += left >= CHUNK ? CHUNK : left;
#endif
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
void outDebugInfo(FILE *f, int windows)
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
#ifdef BC30
			if (debugInfo.version >= BY_VERSION_310) {
				outWord("Number of Browser Entries", headerRest.browserEntries);
				outWord("Number of Optimized Symbol Entries",
					headerRest.optimizedSymbols);
				outWord("Debug Flags", headerRest.debugFlags);
			}
#endif
			fseek(f, position + debugInfo.extensionSize, SEEK_SET);
		}
	}
	symbolTableAt = ftell(f);
	compiledModulesTable = symbolTableAt + (long)debugInfo.symbols * sizeof(struct SYMBOL);
	fileRecordsAt = compiledModulesTable + (long)debugInfo.modules * sizeof(struct MODULE);
	lineNumbersAt = fileRecordsAt + (long)debugInfo.files * sizeof(struct SOURCE_FILE);
	codeScopesListInFile = lineNumbersAt + (long)debugInfo.lines * sizeof(struct LINE);
	codeSegmentOffset = codeScopesListInFile + (long)debugInfo.scopes * sizeof(struct SCOPE);
	correlatedListInFile = codeSegmentOffset + (long)debugInfo.segments * sizeof(struct SEGMENT);
	typePlace = correlatedListInFile + (long)debugInfo.correlations * sizeof(struct CORRELATION);
	memberTableAt = typePlace + (long)debugInfo.types * sizeof(struct TYPE);
	if (debugInfo.version >= BY_VERSION_209) {
		classOffset = memberTableAt + (long)debugInfo.members * sizeof(struct MEMBER);
		parentTableAt = classOffset + (long)headerRest.classes * sizeof(struct CLASS);
		positionOfOverloads = parentTableAt + (long)headerRest.parents * sizeof(unsigned);
		classScopeInFile = positionOfOverloads + (long)headerRest.overloads * sizeof(struct OVERLOAD);
		moduleClassFrom = classScopeInFile
			+ (long)headerRest.scopeClasses * sizeof(struct SCOPE_CLASS);
		segmentCoveragePosition = moduleClassFrom
			+ (long)headerRest.moduleClasses * sizeof(struct MODULE_CLASS);
	}
	if (debugInfo.version >= BY_VERSION_300)
		coverageOffsetInFile = segmentCoveragePosition + (long)debugInfo.segments * sizeof(unsigned);
#ifdef BC30
	if (debugInfo.version >= BY_VERSION_310) {
		browserSymbolListInFile = coverageOffsetInFile + (long)headerRest.coverageOffsets * sizeof(unsigned);
		variableRangeTableOffset = browserSymbolListInFile + (long)headerRest.browserEntries * sizeof(struct BROWSER);
		moduleOptionsTableAt = variableRangeTableOffset
			+ (long)headerRest.optimizedSymbols * sizeof(struct OPTIMIZED_SYMBOL);
	}
#endif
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
			fseek(f, codeScopesListInFile, SEEK_SET);
		}
		haveScopes = loadTable(&tableOfScopes, sizeof *tableOfScopes, debugInfo.scopes);
		haveSegments = loadTable(&codeSegmentsRecords, sizeof *codeSegmentsRecords, debugInfo.segments);
		haveCorrelations = loadTable(&correlationsByModule, sizeof *correlationsByModule,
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
		outFormattedDebugInfo();
	}
}

/* allocates and reads a table; returns 0 if that fails */
int loadTable(void far *table, unsigned size, unsigned count)
{
#ifdef BC30
	int n;
	unsigned long bytes;
#else
	unsigned long bytes;
	int n;
#endif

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
void outVirtualName(struct SYMBOL huge *symbol, int kind)
{
	char module[64];
	char entry[64];
	char text[128];

	strcpy(module, nameOf(symbol->offset));
	if (symbol->segment & BY_NUMBER)
		itoa(symbol->segment & ~(VIRTUAL | BY_NUMBER), entry, 10);
	else
		strcpy(entry, nameOf(symbol->name));
#ifdef BC30
	sprintf(text, "%-8s.%-3s  ", module, entry);
	if (kind == 1)
		out("%s", text);
	else
		out("%s Type: ", text);
#else
	sprintf(text, "%s.%s", module, entry);
	if (kind == 1)
		out("%-34s", text);
	else
		out("%-36s Dll type: ", text);
#endif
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
#ifdef BC30
	struct BROWSER huge *browser;
	struct OPTIMIZED_SYMBOL huge *optimized;
	long huge *options;
	char mark;
#endif
	COUNTER i;

	headSection("Symbol", debugInfo.symbols, symbolTableAt);
	out("Global Symbols\n\n");
	fseek(inFile, symbolTableAt, SEEK_SET);
	if (!loadTable(&symbolArray, sizeof *symbolArray, debugInfo.symbols))
		fatal(noMemory);
	symbol = symbolArray;
#ifdef BC30
	out("\2Index Address\n\n");
	for (i = 1; i <= debugInfo.symbols; i++, symbol++) {
		if (i == debugInfo.globals + 1)
			out("\nLocal Symbols\n\n");
		if (symbol->segment & VIRTUAL && symbol->class != CONSTANT) {
			out("  %04X: ", i);
			outVirtualName(symbol, 1);
		} else
			out("\2%04X: %04X:%04X", i, symbol->segment, symbol->offset);
		out(" Type: %04X", symbol->type);
		out(" Class: %X", symbol->class);
		out(" BP: %d", symbol->hasReturn);
		out(" Offs: %2d", symbol->returnWords);
		if (debugInfo.version >= BY_VERSION_310) {
			if (symbol->class == REGISTER && symbol->offset >= FIRST_OPTIMIZED)
				mark = '*';
			else
				mark = ' ';
		} else
			mark = ' ';
		out(" [%03X] %c%s", symbol->name, mark, nameOf(symbol->name));
		outChar('\n');
	}
#else
	for (i = 0; i < (int)debugInfo.symbols; i++, symbol++) {
		if (i == debugInfo.globals)
			out("\nLocal Symbols\n\n");
		if (symbol->segment & VIRTUAL && symbol->class != CONSTANT) {
			out("  ");
			outVirtualName(symbol, 1);
		} else
			out("\2%04X:%04X [%03X] %-18s", symbol->segment, symbol->offset, symbol->name,
				nameOf(symbol->name));
		out(" Type: %3d", symbol->type);
		out(" Class: %u", symbol->class);
		out(" BP: %d", symbol->hasReturn);
		out(" RET Offset: %d\n", symbol->returnWords);
	}
	farfree(symbolArray);
#endif

	headSection("Module", debugInfo.modules, compiledModulesTable);
	fseek(inFile, compiledModulesTable, SEEK_SET);
	if (!loadTable(&linkedModules, sizeof *linkedModules, debugInfo.modules))
		fatal(noMemory);
	module = linkedModules;
	for (i = 0; i < (int)debugInfo.modules; i++, module++) {
		out("\2Module #" NUMBER_3 " : [%03x]  %s\n", i + 1, module->name, nameOf(module->name));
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
#ifdef BC30
	if (debugInfo.version < BY_VERSION_310)		/* else the last table needs the names */
#endif
		farfree(linkedModules);

	headSection("Source File", debugInfo.files, fileRecordsAt);
	fseek(inFile, fileRecordsAt, SEEK_SET);
	if (!loadTable(&fileTable, sizeof *fileTable, debugInfo.files))
		fatal(noMemory);
	file = fileTable;
	for (i = 0; i < (int)debugInfo.files; i++, file++) {
		out("\2File #" NUMBER_3 ": [%03x] %-15s ", i + 1, file->name, nameOf(file->name));
		out("\2Time Stamp: %s\n", timeText(&file->time));
	}
	farfree(fileTable);

	if (!showLines) {				/* bug: turned round: only with -el */
		headSection("Line Number", debugInfo.lines, lineNumbersAt);
		fseek(inFile, lineNumbersAt, SEEK_SET);
		if (!loadTable(&lineTable, sizeof *lineTable, debugInfo.lines))
			fatal(noMemory);
		line = lineTable;
		for (i = 0; i < (int)debugInfo.lines; i++, line++)
			out("\2#%4d: Number:  %5d    Offset: %04X\n", i + 1, line->number, line->offset);
		farfree(lineTable);
	}

	headSection("Scopes", debugInfo.scopes, codeScopesListInFile);
	fseek(inFile, codeScopesListInFile, SEEK_SET);
	if (!loadTable(&tableOfScopes, sizeof *tableOfScopes, debugInfo.scopes))
		fatal(noMemory);
	scope = tableOfScopes;
	for (i = 0; i < (int)debugInfo.scopes; i++, scope++) {
		out("\2Scope # " NUMBER_3 ":\n", i + 1);
		out("\4Autos Index:        %04X", scope->symbols);
		out("\4Autos Count:        %04X\n", scope->symbolCount);
		out("\4Parent Scope:       %04X", scope->parent);
		out("\4Function Symbol:    %04X\n", scope->function);
		out("\4Scope Offset:       %04X", scope->offset);
		out("\4Scope Length:       %04X\n\n", scope->length);
	}
	farfree(tableOfScopes);

	headSection("Line numbers", debugInfo.lines, lineNumbersAt);
	fseek(inFile, lineNumbersAt, SEEK_SET);
	if (!loadTable(&lineTable, sizeof *lineTable, debugInfo.lines))
		fatal(noMemory);
	line2 = lineTable;
#ifdef BC30
	for (i = 0; i < debugInfo.lines; i++, line2++) {
		if (i && i % 5 == 0)
			out("\n");
		out("\2%4d:%04Xh", line2->number, line2->offset);
	}
#else
	for (i = 0; i <= (int)debugInfo.lines; i++, line2++) {	/* bug: one too many */
		if (i % 3 == 0)
			out("\n");
		out("\2Line %2d : Offset %04X", line2->number, line2->offset);
	}
#endif
	out("\n");
	farfree(lineTable);

	headSection("Segments", debugInfo.segments, codeSegmentOffset);
	fseek(inFile, codeSegmentOffset, SEEK_SET);
	if (!loadTable(&codeSegmentsRecords, sizeof *codeSegmentsRecords, debugInfo.segments))
		fatal(noMemory);
	segment = codeSegmentsRecords;
	for (i = 0; i < (int)debugInfo.segments; i++, segment++) {
		out("\2Segment # " NUMBER_3 ":\n", i + 1);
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

	headSection("Correlation", debugInfo.correlations, correlatedListInFile);
	fseek(inFile, correlatedListInFile, SEEK_SET);
	if (!loadTable(&correlationsByModule, sizeof *correlationsByModule, debugInfo.correlations))
		fatal(noMemory);
	correlation = correlationsByModule;
	for (i = 0; i < (int)debugInfo.correlations; i++, correlation++) {
		out("\2Correlation # " NUMBER_3 ":\n", i + 1);
		out("\4Segment Index: %04X", correlation->segment);
		out("\4File Index:    %04X\n", correlation->file);
		out("\4Line Index:    %04X", correlation->lines);
		out("\4Line Count:    %04X\n\n", correlation->lineCount);
	}
	farfree(correlationsByModule);

	headSection("Types", debugInfo.types, typePlace);
	fseek(inFile, typePlace, SEEK_SET);
	if (!loadTable(&typesList, sizeof *typesList, debugInfo.types))
		fatal(noMemory);
	type = typesList;
	for (i = 0; i < (int)debugInfo.types; i++, type++) {
		out("\2Type Number: " NUMBER_OF_TYPE "  ", i + 1);
		outType(type);
		outChar('\n');
		out("\4Type Name:     %04X\t\t   ", type->name);
		out("Type ID:       %04X\n", type->id);
		out("\4Type Size:     %04X\t\t   ", type->size);
		out("Type Record:   %02X %04X\n\n", type->u.info, type->to);
		if (spansTwoRecords(type->id)) {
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

	headSection("Members", debugInfo.members, memberTableAt);
	fseek(inFile, memberTableAt, SEEK_SET);
	if (!loadTable(&memberArray, sizeof *memberArray, debugInfo.members))
		fatal(noMemory);
	member = memberArray;
	for (i = 0; i < (int)debugInfo.members; i++, member++) {
#ifdef BC30
		if (*(char huge *)member == M_SPECIAL)
			out("\2Member #%3X: New Offset: %04lX\n", i + 1,
				((struct NEW_OFFSET huge *)member)->offset);
		else {
			out("\2Member #%3X: Info byte: %02X\n", i + 1, *(unsigned char huge *)member);
			if (*(unsigned char huge *)member != (M_SPECIAL | M_LAST))
				out("\2[%03x] %-20s\tMember Type:    %04X", member->name,
					nameOf(member->name), member->type);
			outChar('\n');
		}
#else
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
#endif
		if (member->last)
			outChar('\n');
	}
	farfree(memberArray);

	if (debugInfo.version >= BY_VERSION_209) {
		if (!loadTable(&classesArray, sizeof *classesArray, headerRest.classes))
			fatal(noMemory);
		headSection("Class", headerRest.classes, classOffset);
		class = classesArray;
		for (i = 0; i < headerRest.classes; i++, class++) {
			out("\2Class #" NUMBER_2 " [" NUMBER_04 "] %s\n", i + 1, class->name, nameOf(class->name));
			out("\6Member index: [" NUMBER_04 "]\n", class->members);
			if (class->parentCount)
				out("\6Parent index: [" NUMBER_04 "]\tcount: %d\n", class->parents,
					class->parentCount);
			out("\6Virtual Pointer: [%04X]\tInfo    [%04X]\n\n", class->virtualPointer,
				class->info);
		}
#ifndef BC30
		farfree(classesArray);		/* bug: the parents need it */
#endif

		if (!loadTable(&parentArray, sizeof *parentArray, headerRest.parents))
			fatal(noMemory);
		headSection("Parent", headerRest.parents, parentTableAt);
		parent = parentArray;
		for (i = 0; i < headerRest.parents; i++, parent++)
			out("\2Parent #" NUMBER_2 " [" NUMBER_04 "] %s %s\n", i + 1, *parent & ~VIRTUAL,
				nameOf(classesArray[(int)(*parent & ~VIRTUAL) - 1].name),
				*parent & VIRTUAL ? "(Virtual)" : "");
		outChar('\n');
#ifdef BC30
		farfree(classesArray);
#endif
		farfree(parentArray);

		if (!loadTable(&allOverloadings, sizeof *allOverloadings, headerRest.overloads))
			fatal(noMemory);
		headSection("Overload", headerRest.overloads, positionOfOverloads);
		overload = allOverloadings;
		for (i = 0; i < headerRest.overloads; i++, overload++) {
			out("\3#" NUMBER_LEFT " Overload entry:  File index: [" NUMBER_4 "]  Source line [%5d]\n", i + 1,
				overload->file, overload->line);
			out("\t\t\tName index: [" NUMBER_4 "]  Line offset [%5d]\n", overload->name,
				overload->lineOffset);
		}
		farfree(allOverloadings);

		if (!loadTable(&classScopesTable, sizeof *classScopesTable, headerRest.scopeClasses))
			fatal(noMemory);
		headSection("Scope Class", headerRest.scopeClasses, classScopeInFile);
		scopeClass = classScopesTable;
		for (i = 0; i < headerRest.scopeClasses; i++, scopeClass++)
			out("\3#" NUMBER_LEFT " Class index: " NUMBER_OF_CLASS "\tcount:%d\n", i + 1, scopeClass->classes,
				scopeClass->count);
		farfree(classScopesTable);

		if (!loadTable(&moduleClassesArray, sizeof *moduleClassesArray, headerRest.moduleClasses))
			fatal(noMemory);
#ifdef BC30
		headSection("Module Class", headerRest.moduleClasses, moduleClassFrom);
#else
		headSection("Module Class", headerRest.moduleClasses, classScopeInFile);	/* bug:
								   moduleClassFrom is meant */
#endif
		moduleClass = moduleClassesArray;
		for (i = 0; i < headerRest.moduleClasses; i++, moduleClass++) {
			out("\2 #" NUMBER_LEFT " Class index: " NUMBER_OF_CLASS "\tcount:%d\n", i + 1, moduleClass->classes,
				moduleClass->count);
#ifdef BC30
			out("\6Overload index: %3X\tcount:%d\n", moduleClass->overloads,
#else
			out("\6 Overload index: %d\tcount:%d\n", moduleClass->overloads,
#endif
				moduleClass->overloadCount);
		}
		farfree(moduleClassesArray);

#ifdef BC30
		fseek(inFile, segmentCoveragePosition, SEEK_SET);
#endif
		if (headerRest.coverageOffsets > 0) {
			if (!loadTable(&coverageMapRecords, sizeof *coverageMapRecords, debugInfo.segments))
				fatal(noMemory);
			headSection("Coverage Map", debugInfo.segments, segmentCoveragePosition);
			map = coverageMapRecords;
			for (i = 0; i < (int)debugInfo.segments; i++, map++)
				out("\2 Segment #" NUMBER_3 ": " NUMBER_LEFT "\n", i + 1, *map);
			farfree(coverageMapRecords);
#ifdef BC30
			fseek(inFile, coverageOffsetInFile, SEEK_SET);
#endif

			if (!loadTable(&allCoverageOffset, sizeof *allCoverageOffset, headerRest.coverageOffsets))
				fatal(noMemory);
			headSection("Coverage Offsets", headerRest.coverageOffsets, coverageOffsetInFile);
			offset = allCoverageOffset;
			for (i = 0; i < headerRest.coverageOffsets; i++, offset++)
#ifdef BC30
				out("\2%4X: %04X\n", i + 1, *offset);
#else
				out("\2%4u: %04X\n", i + 1, *offset);
#endif
			farfree(allCoverageOffset);
			outChar('\n');
		}
	}

#ifdef BC30
	if (debugInfo.version >= BY_VERSION_310) {
		fseek(inFile, browserSymbolListInFile, SEEK_SET);
		if (!loadTable(&definedLines, sizeof *definedLines, headerRest.browserEntries))
			fatal(noMemory);
		headSection("Browser definitions", headerRest.browserEntries, browserSymbolListInFile);
		browser = definedLines;
		for (i = 0; i < headerRest.browserEntries; i++, browser++)
			out("\2Symbol: %4X: File: %3X Line #: %4u\n", browser->symbol, browser->file,
				browser->line);
		outChar('\n');

		fseek(inFile, variableRangeTableOffset, SEEK_SET);
		if (!loadTable(&symbolRangesDefinitions, sizeof *symbolRangesDefinitions, headerRest.optimizedSymbols))
			fatal(noMemory);
		headSection("Optimized symbols", headerRest.optimizedSymbols, variableRangeTableOffset);
		optimized = symbolRangesDefinitions;
		for (i = 1; i <= headerRest.optimizedSymbols; i++, optimized++) {
			out("%4u Next: %4X  Offset: %04X  class: %2X  range: %04X - %04X", i,
				optimized->next, optimized->offset, optimized->class,
				optimized->start, optimized->end);
			if ((optimized->class & 7) == REGISTER)
				out(" (%s)", registers[optimized->offset]);
			outChar('\n');
		}
		outChar('\n');

		fseek(inFile, moduleOptionsTableAt, SEEK_SET);
		if (!loadTable(&compilerOptions, sizeof *compilerOptions, debugInfo.modules))
			fatal(noMemory);
		headSection("Module Optimization Flags", debugInfo.modules, moduleOptionsTableAt);
		options = compilerOptions;
		for (i = 0; i < debugInfo.modules; i++, options++) {
			out("\2Module [%03x] %s\n", linkedModules[i].name, nameOf(linkedModules[i].name));
			if (*options == 0) {
				out("\4No optimizations\n");
				continue;
			}
			if (*options & 1)
				out("\4Global common subexpression elimination\n");
			if (*options & 2)
				out("\4Local common subexpression elimination\n");
			if (*options & 4)
				out("\4Induction variables\n");
			if (*options & 0x10)
				out("\4Load optimization\n");
			if (*options & 0x40)
				out("\4Loop optimization\n");
			if (*options & 0x80)
				out("\4Intrinsics\n");
			if (*options & 0x100)
				out("\4Dead store elimination\n");
			if (*options & 0x200)
				out("\4Copy propagation\n");
			if (*options & 0x400)
				out("\4Jump optimization\n");
			if (*options & 0x800)
				out("\4Optimize for speed\n");
			if (*options & 0x1000)
				out("\4No aliasing\n");
			outChar('\n');
		}
		outChar('\n');
	}
	if (debugInfo.version >= BY_VERSION_310)
		farfree(linkedModules);
#endif

	headSection("Names", debugInfo.names, nameRecordsAt);
	for (i = 0; i < debugInfo.names; i++)
		out("\2[%03x] %-25s\n", i + 1, nameOf(i + 1));
}

/* the symbols, then what each module and each class has */
void outFormattedDebugInfo(void)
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
	COUNTER i;
	int last;
	COUNTER moduleNumber;
	COUNTER fileNumber;
	COUNTER symbolNumber;
	COUNTER scopeNumber;
	COUNTER localNumber;
	COUNTER lineNumber;
	COUNTER j;
	int id;

	headSection("Global", debugInfo.globals, symbolTableAt);
	symbol = symbolArray;
	for (i = 0; i < (int)debugInfo.globals; i++, symbol++) {
		char *name;

		out("\2");
		if (symbol->segment & VIRTUAL && symbol->class != CONSTANT)
			outVirtualName(symbol, 0);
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

	headSection("Module", debugInfo.modules, compiledModulesTable);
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
				id = showSymType(symbol);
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
#ifdef BC30
						if (*(char huge *)member == M_SPECIAL) {
#else
						if (member->isOffset) {
#endif
							newOffset = (struct NEW_OFFSET huge *)member;
							out("\10  New record offset: %ld",
								newOffset->offset);
#ifdef BC30
						} else if (*(unsigned char huge *)member
								!= (M_SPECIAL | M_LAST)) {
#else
						} else {
#endif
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
			correlation = &correlationsByModule[module->correlations - 1];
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
					out("\6Parent Scope:  " NUMBER "\t", scope->parent);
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
							showSymType(symbol);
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
		COUNTER parent;

		headSection("Class", headerRest.classes, classOffset);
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
#ifdef BC30
				if (info == (M_SPECIAL | M_LAST))
					isMember = 0;
				else if (info == M_SPECIAL) {
					isMember = 0;
					out("New Offset %02lX\n", ((struct NEW_OFFSET huge *)member)->offset);
				} else if (info == M_LAST && member->type == 0 && member->name == 0) {
					isMember = 0;
					out("Unused - stripped by linker\n");
				} else {
#else
				if (info != M_SPECIAL) {
#endif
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
#ifndef BC30
				if (info == M_SPECIAL) {	/* bug: 0C0h, the last one, is taken for a member */
					isMember = 0;
					out("New Offset %02lX\n", ((struct NEW_OFFSET huge *)member)->offset);
				}
#endif
				if (isMember) {
					out("%-15s\t", nameOf(member->name));
#ifdef BC30
					if (info == M_STATIC_MEMBER)
						showSymType(&symbolArray[member->type - 1]);
					else
#endif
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
#ifdef BC30
	case UNKNOWN_38:
#endif
		out(" to ");
		outType(&typesList[type->to - 1]);
		break;
	}
}

/* whether a type takes two records */
int spansTwoRecords(int id)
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
void headSection(char *name, int count, long at)
{
	char title[40];

	sprintf(title, "%s Table", name);
	out("\n%-30s %5d. Entries (%04X)  File Base: 0%lXh\n\n", title, count, count, at);
}

/* a name as the user knows it. The next call may write over it */
char *nameOf(int index)
{
#ifdef BC30
	static char shownName[128];
#endif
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
   bug: without a type the result is not set (3.0 returns 0). */
int showSymType(struct SYMBOL huge *symbol)
{
	struct TYPE huge *type;
	int id;

	type = &typesList[symbol->type - 1];
#ifdef BC30
	id = 0;
#endif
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
#ifdef BC30
		if (symbol->offset >= FIRST_OPTIMIZED)
			out("Opt. Idx: %X\t", symbol->offset - (FIRST_OPTIMIZED - 1));
		else
#endif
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
