/* tprof data: seg143-seg202 */
/* opts: -mm -O -d -Y -Z */
/* ERRTEXT.C: the profiler's error messages, and the titles of the boxes that ask for something. As in ../../td/src/ERRTEXT.C, each
   text is a far variable with a segment of its own, and code names it by its number in errors[] or headings[]. The numbers have
   names in the files that use them. Of some no use was found */
/* a text, and the number of its topic in the help file */
#include "MESSAGES.H"
#include "TEXTS.H"

/* near texts of TEXTS.C */
extern char cannotOpenText[], noCallersText[], noStatisticsText[];

/* MSGTEXT.C has it, because its table uses it as well */
extern char far noProgramLoaded[];

/* headings[] has this one twice */
char far enterCodeLabel[] = "Enter code label to position to";

/* errors */
char far tooManyAreas[] = "Maximum number of areas has been reached";
char far notARoutine[] = "Symbol not a routine name";
char far errorWritingAreas[] = "Error writing areas file";
char far invalidAreasFile[] = "Invalid areas file";
char far errorReadingAreas[] = "Error reading areas file";
char far tooManyInterrupts[] = "Maximum number of interrupts being monitored";
char far badInterruptNumber[] = "Bad interrupt number entered";
char far noSourceForModule[] = "No source file for module %s";
char far noCallersOfFunction[] = "No caller information for this function";
char far noModulesWithStatistics[] = "No modules with statistics";
char far noModulesWithLines[] = "No modules with line number information";
char far noOverlaysInProgram[] = "Program does not have overlays";
char far symbolIsData[] = "Symbol %s is a data symbol";
char far symbolNotFound[] = "Symbol not found";
char far errorWritingStatistics[] = "Error writing statistics file";
char far invalidStatisticsFile[] = "Invalid statistics file";
char far errorReadingStatistics[] = "Error reading statistics file";
char far pathNotFound[] = "Path not found";
char far clearStatistics[] = "Clear all existing statistics";
char far reloadForArguments[] = "Reload program so arguments take effect?";
char far reloadForAreas[] = "Reload program so new area count takes effect?";
char far syntaxErrorInSymbol[] = "Syntax error in symbol %s";
char far ambiguousSymbolName[] = "Ambiguous symbol name";
char far badModuleName[] = "Bad module name %s";
char far badLineNumber[] = "Bad line number %s";
char far notACodeAddress[] = "Not a code address";
char far endOfString[] = "Premature end of string in %s";
char far cannotOpenPrinter[] = "Can't open printer";
char far noFileName[] = "No file name was given";
char far anyText[] = "%s";
char far overlayNotLoaded[] = "Overlay not loaded";
char far errorOpeningFile[] = "Error opening file %s";
char far noCoverage[] = "Coverage analysis not available";
char far reloadForMode[] = "Reload program and change profiling mode?";
char far notWhileProfiling[] = "Not available when in profiling modes";
char far notInCoverageMode[] = "Not available when in coverage mode";

/* titles */
char far enterRoutineName[] = "Enter routine name to add";
char far enterAreasToSave[] = "Enter file name to save areas to";
char far enterAreasToRestore[] = "Enter file name to restore areas from";
char far enterInterruptNumber[] = "Enter interrupt number";
char far pickInterruptTitle[] = "Pick interrupt";
char far pickModuleTitle[] = "Pick a module";
char far pickSourceTitle[] = "Pick a source file";
char far enterArguments[] = "Enter command line arguments";
char far enterProgramName[] = "Enter program name to load";
char far enterFileToSave[] = "Enter file name to save to";
char far enterFileToRestore[] = "Enter file name to restore from";
char far enterNewDirectory[] = "Enter new directory";
char far enterRunCount[] = "Enter program run count";
char far enterSymbolWidth[] = "Enter maximum symbol width to display";
char far enterAreaCount[] = "Enter maximum number of areas";
char far enterSourceDirectories[83] = "Enter source directory list";	/* nothing was found that uses the room behind the text */
char far enterPageWidth[] = "Enter new page width";
char far enterPageHeight[] = "Enter new page height";
char far enterPrintFile[] = "Enter file name to write to";
char far pickCallerTitle[] = "Pick a caller";
char far enterFileToView[] = "Enter name of file to view";

message far errors[] = {
	/*  0 */ { tooManyAreas, 196 },
	/*  1 */ { notARoutine, 139 },
	/*  2 */ { cannotOpenText, 193 },
	/*  3 */ { errorWritingAreas, 226 },
	/*  4 */ { cannotOpenText, 194 },
	/*  5 */ { invalidAreasFile, 225 },
	/*  6 */ { errorReadingAreas, 228 },
	/*  7 */ { noCallersText, 130 },
	/*  8 */ { noStatisticsText, 131 },
	/*  9 */ { tooManyInterrupts, 296 },
	/* 10 */ { badInterruptNumber, 297 },
	/* 11 */ { noSourceForModule, 108 },
	/* 12 */ { noCallersOfFunction, 216 },
	/* 13 */ { noStatisticsText, 217 },
	/* 14 */ { noProgramLoaded, 107 },
	/* 15 */ { noModulesWithStatistics, 109 },
	/* 16 */ { noModulesWithLines, 369 },
	/* 17 */ { noOverlaysInProgram, 263 },
	/* 18 */ { symbolIsData, 185 },
	/* 19 */ { symbolNotFound, 122 },
	/* 20 */ { noCallersText, 204 },
	/* 21 */ { cannotOpenText, 201 },
	/* 22 */ { errorWritingStatistics, 227 },
	/* 23 */ { cannotOpenText, 202 },
	/* 24 */ { invalidStatisticsFile, 203 },
	/* 25 */ { errorReadingStatistics, 229 },
	/* 26 */ { pathNotFound, 244 },
	/* 27 */ { clearStatistics, 215 },
	/* 28 */ { reloadForArguments, 298 },
	/* 29 */ { reloadForAreas, 299 },
	/* 30 */ { syntaxErrorInSymbol, 179 },
	/* 31 */ { symbolNotFound, 180 },
	/* 32 */ { ambiguousSymbolName, 181 },
	/* 33 */ { badModuleName, 182 },
	/* 34 */ { badLineNumber, 183 },
	/* 35 */ { notACodeAddress, 362 },
	/* 36 */ { endOfString, 184 },
	/* 37 */ { cannotOpenPrinter, 146 },
	/* 38 */ { cannotOpenText, 148 },
	/* 39 */ { noFileName, 150 },
	/* 40 */ { anyText, 234 },
	/* 41 */ { overlayNotLoaded, 330 },
	/* 42 */ { errorOpeningFile, 377 },
	/* 43 */ { noCoverage, 387 },
	/* 44 */ { reloadForMode, 388 },
	/* 45 */ { notWhileProfiling, 389 },
	/* 46 */ { notInCoverageMode, 390 }
};

message far headings[] = {
	/*  0 */ { enterRoutineName, 138 },
	/*  1 */ { enterAreasToSave, 221 },
	/*  2 */ { enterAreasToRestore, 222 },
	/*  3 */ { enterInterruptNumber, 295 },
	/*  4 */ { pickInterruptTitle, 328 },
	/*  5 */ { pickModuleTitle, 235 },
	/*  6 */ { pickSourceTitle, 237 },
	/*  7 */ { enterCodeLabel, 239 },
	/*  8 */ { enterArguments, 245 },
	/*  9 */ { enterProgramName, 110 },
	/* 10 */ { enterFileToSave, 223 },
	/* 11 */ { enterFileToRestore, 224 },
	/* 12 */ { enterNewDirectory, 243 },
	/* 13 */ { enterRunCount, 142 },
	/* 14 */ { enterSymbolWidth, 143 },
	/* 15 */ { enterAreaCount, 195 },
	/* 16 */ { enterSourceDirectories, 232 },
	/* 17 */ { enterPageWidth, 144 },
	/* 18 */ { enterPageHeight, 145 },
	/* 19 */ { enterPrintFile, 147 },
	/* 20 */ { pickCallerTitle, 327 },
	/* 21 */ { enterCodeLabel, 331 },
	/* 22 */ { enterFileToView, 17 }
};
