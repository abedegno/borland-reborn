/* tprof data: seg143-seg202 */
/* tprof bc30 data: seg196-seg258 */
/* tprofw bc30 data: seg074_0000 */
/* tprofw bc30 behind: OVERLAYS */
/* tprofw bc30 opts: -mm -2 -WS -O -d -Z -v -Fc -zEMESSAGES */
/* opts: -mm -O -d -Y -Z */
/* PROFERR.C: the profiler's error messages, and the titles of the boxes that ask for something. As in
   ../../../td/src/texts/ERRTEXT.C, each text is a far variable with a segment of its own, and code names it by its number in
   errors[] or headings[]. The numbers have names in the files that use them. Of some no use was found */

#include "CONFIG.H"
#include "MESSAGES.H"
#include "TEXTS.H"

/* MSGTEXT.C has it, because its table uses it as well */
extern char far noProgramLoaded[];

#ifdef TDW
int unusedInMessages;		/* match: two bytes at the end of the data segment, behind the library's variables, that nothing uses. A communal variable
				   lies there (-Fc). That it belongs to this file is a guess */

#endif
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
#ifdef BC30
char far enterTableName[] = "Enter symbol table name";
char far clearStatistics[] = "Clear all existing statistics?";
#else
char far clearStatistics[] = "Clear all existing statistics";
#endif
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
#ifndef BC30
char far notWhileProfiling[] = "Not available when in profiling modes";
#endif
char far notInCoverageMode[] = "Not available when in coverage mode";
#ifdef BC30
char far tooManyMessages[] = "Maximum number of windows messages has been reached";
char far badMessageNumber[] = "Invalid window message number";
#endif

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
/* nothing was found that uses the room behind the text. match: the compiler of 3.0 gives a far array a segment of its own only when its
   definition leaves the size to the text; so the size has to come from a declaration */
extern char far enterSourceDirectories[83];
char far enterSourceDirectories[] = "Enter source directory list";
char far enterPageWidth[] = "Enter new page width";
char far enterPageHeight[] = "Enter new page height";
char far enterPrintFile[] = "Enter file name to write to";
char far pickCallerTitle[] = "Pick a caller";
char far enterFileToView[] = "Enter name of file to view";
#ifdef BC30
char far tooManyForWindows[] = "Too many areas for a Windows program";
#endif

/* a text, and the number of its topic in the help file */
message far errors[] = {
	/*  0 */ { tooManyAreas, BY_VERSION(196, 203) },
	/*  1 */ { notARoutine, BY_VERSION(139, 146) },
	/*  2 */ { cannotOpenText, BY_VERSION(193, 200) },
	/*  3 */ { errorWritingAreas, BY_VERSION(226, 233) },
	/*  4 */ { cannotOpenText, BY_VERSION(194, 201) },
	/*  5 */ { invalidAreasFile, BY_VERSION(225, 232) },
	/*  6 */ { errorReadingAreas, BY_VERSION(228, 235) },
	/*  7 */ { noCallersText, BY_VERSION(130, 134) },
	/*  8 */ { noStatisticsText, BY_VERSION(131, 135) },
	/*  9 */ { tooManyInterrupts, BY_VERSION(296, 304) },
	/* 10 */ { badInterruptNumber, BY_VERSION(297, 305) },
	/* 11 */ { noSourceForModule, BY_VERSION(108, 111) },
	/* 12 */ { noCallersOfFunction, BY_VERSION(216, 223) },
	/* 13 */ { noStatisticsText, BY_VERSION(217, 224) },
	/* 14 */ { noProgramLoaded, BY_VERSION(107, 110) },
	/* 15 */ { noModulesWithStatistics, BY_VERSION(109, 112) },
	/* 16 */ { noModulesWithLines, BY_VERSION(369, 376) },
	/* 17 */ { noOverlaysInProgram, BY_VERSION(263, 270) },
	/* 18 */ { symbolIsData, BY_VERSION(185, 192) },
	/* 19 */ { symbolNotFound, BY_VERSION(122, 126) },
	/* 20 */ { noCallersText, BY_VERSION(204, 211) },
	/* 21 */ { cannotOpenText, BY_VERSION(201, 208) },
	/* 22 */ { errorWritingStatistics, BY_VERSION(227, 234) },
	/* 23 */ { cannotOpenText, BY_VERSION(202, 209) },
	/* 24 */ { invalidStatisticsFile, BY_VERSION(203, 210) },
	/* 25 */ { errorReadingStatistics, BY_VERSION(229, 236) },
	/* 26 */ { pathNotFound, BY_VERSION(244, 251) },
	/* 27 */ { clearStatistics, BY_VERSION(215, 222) },
	/* 28 */ { reloadForArguments, BY_VERSION(298, 306) },
	/* 29 */ { reloadForAreas, BY_VERSION(299, 307) },
	/* 30 */ { syntaxErrorInSymbol, BY_VERSION(179, 186) },
	/* 31 */ { symbolNotFound, BY_VERSION(180, 187) },
	/* 32 */ { ambiguousSymbolName, BY_VERSION(181, 188) },
	/* 33 */ { badModuleName, BY_VERSION(182, 189) },
	/* 34 */ { badLineNumber, BY_VERSION(183, 190) },
	/* 35 */ { notACodeAddress, BY_VERSION(362, 369) },
	/* 36 */ { endOfString, BY_VERSION(184, 191) },
	/* 37 */ { cannotOpenPrinter, BY_VERSION(146, 153) },
	/* 38 */ { cannotOpenText, BY_VERSION(148, 155) },
	/* 39 */ { noFileName, BY_VERSION(150, 157) },
	/* 40 */ { anyText, BY_VERSION(234, 241) },
	/* 41 */ { overlayNotLoaded, BY_VERSION(330, 336) },
	/* 42 */ { errorOpeningFile, BY_VERSION(377, 384) },
	/* 43 */ { noCoverage, BY_VERSION(387, 394) },
	/* 44 */ { reloadForMode, BY_VERSION(388, 395) },
#ifdef BC30
	/* 45 */ { notInCoverageMode, 396 },
	/* 46 */ { badMessageNumber, 401 },
	/* 47 */ { tooManyMessages, 424 },
	/* 48 */ { tooManyForWindows, 437 }
#else
	/* 45 */ { notWhileProfiling, 389 },
	/* 46 */ { notInCoverageMode, 390 }
#endif
};

message far headings[] = {
	/*  0 */ { enterRoutineName, BY_VERSION(138, 145) },
	/*  1 */ { enterAreasToSave, BY_VERSION(221, 228) },
	/*  2 */ { enterAreasToRestore, BY_VERSION(222, 229) },
	/*  3 */ { enterInterruptNumber, BY_VERSION(295, 303) },
	/*  4 */ { pickInterruptTitle, BY_VERSION(328, 334) },
	/*  5 */ { pickModuleTitle, BY_VERSION(235, 242) },
	/*  6 */ { pickSourceTitle, BY_VERSION(237, 244) },
	/*  7 */ { enterCodeLabel, BY_VERSION(239, 246) },
	/*  8 */ { enterArguments, BY_VERSION(245, 252) },
	/*  9 */ { enterProgramName, BY_VERSION(110, 113) },
	/* 10 */ { enterFileToSave, BY_VERSION(223, 230) },
	/* 11 */ { enterFileToRestore, BY_VERSION(224, 231) },
	/* 12 */ { enterNewDirectory, BY_VERSION(243, 250) },
#ifdef BC30				/* the numbers of all that follow are one more there */
	/* 13 */ { enterTableName, 397 },
#endif
	/* 13 */ { enterRunCount, BY_VERSION(142, 149) },
	/* 14 */ { enterSymbolWidth, BY_VERSION(143, 150) },
	/* 15 */ { enterAreaCount, BY_VERSION(195, 202) },
	/* 16 */ { enterSourceDirectories, BY_VERSION(232, 239) },
	/* 17 */ { enterPageWidth, BY_VERSION(144, 151) },
	/* 18 */ { enterPageHeight, BY_VERSION(145, 152) },
	/* 19 */ { enterPrintFile, BY_VERSION(147, 154) },
	/* 20 */ { pickCallerTitle, BY_VERSION(327, 333) },
	/* 21 */ { enterCodeLabel, BY_VERSION(331, 337) },
	/* 22 */ { enterFileToView, 17 }
};
