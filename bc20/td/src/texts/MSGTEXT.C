/* data: seg305-seg349 */
/* tprof data: seg203-seg245 */
/* tdw data: seg044_0EE0 */
/* tdw bc30 data: seg093_0E90 */
/* tdw bc30 behind: STRINGS */
/* tprofw bc30 data: seg074_0880 */
/* tprofw bc30 behind: PROFERR */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -zEMESSAGES */
/* opts: -mm -O -d -Y -Z */
/* MSGTEXT.C: the other messages, and the titles of the boxes of file windows, lists and the configuration. As in ERRTEXT.C, each
   text is a far variable with a segment of its own; code names it by its number in messages[] or listTitles[]. */
#include "MESSAGES.H"
#include "TEXTS.H"

/* ERRTEXT.C's tables use these too */
#ifdef TD286
char enterConditionText[] = "Enter expression for conditional breakpoint";	/* for ERRTEXT.C; in the others STRINGS.C has it */
#endif
char TEXT_FAR pickSymbolName[] = "Pick a symbol name";
char TEXT_FAR noPreviousSearch[] = "No previous search expression";
char TEXT_FAR searchNotFound[] = "Search expression not found";
char TEXT_FAR noProgramLoaded[] = "No program loaded";
char TEXT_FAR enterSearchBytes[] = "Enter search bytes";

/* messages */
char TEXT_FAR invalidNumberEntered[] = "Invalid number entered";
char TEXT_FAR noHelpHere[] = "No help for this context";
char TEXT_FAR helpFileNotFound[] = "Help file %s not found";
char TEXT_FAR errorSwappingIn[] = "Error swapping in user program, program reloaded";
char TEXT_FAR noEditProgram[] = "Edit program not specified";
char TEXT_FAR cannotSwapToDisk[] = "Can't swap user program to disk";
char TEXT_FAR cannotRunCommandProcessor[] = "Can't execute DOS command processor";
char TEXT_FAR invalidSymbolTable[] = "Program has invalid symbol table";
char TEXT_FAR noMemoryForSymbolTable[] = "Not enough memory to load symbol table";
char TEXT_FAR programNotFound[] = "Program not found";
char TEXT_FAR wrongLinkerVersion[] = "Program linked with wrong linker version";
char TEXT_FAR noSymbolTable[] = "Program has no symbol table";
char TEXT_FAR noMemoryForProgram[] = "Not enough memory to load program";
char TEXT_FAR noMemoryForOperation[] = "Not enough memory for selected operation";
char TEXT_FAR tooManyFilesMatch[] = "Too many files match wildcard mask";
char TEXT_FAR pathOrFileNotFound[] = "Path or file not found";
char TEXT_FAR overwriteFile[] = "Overwrite %s?";
char TEXT_FAR videoModeSwitched[] = "Video mode switched while flipping pages";
char TEXT_FAR noSpaceForMacros[] = "Run out of space for keystroke macros";
char TEXT_FAR pressKeyToAssign[] = "Press key to assign macro to";
char TEXT_FAR alreadyRecording[] = "Already recording, do you want to abort?";
char TEXT_FAR overwriteMacro[] = "Overwrite existing macro on selected key";
#ifndef BC30
char TEXT_FAR pressKeyToDelete[] = "Press key to delete macro from";
#endif
char TEXT_FAR errorSavingConfiguration[] = "Error saving configuration";
char TEXT_FAR sendProgramOverLink[] = "Program out of date on remote, send over link?";
char TEXT_FAR reloadEndedProgram[] = "Program already terminated, Reload?";
#ifdef BC30
char TEXT_FAR badConfigurationName[] = "Bad or missing configuration file";
#else
char TEXT_FAR badConfigurationName[] = "Bad configuration file name";
#endif
char TEXT_FAR symbolTableNotFound[] = "Symbol table file not found";
#ifdef BC30
char TEXT_FAR valueMustBeBetween[] = "Value must be between %d and %u";
char TEXT_FAR pickMacroToDelete[] = "Pick macro to delete";
#else
char TEXT_FAR valueMustBeBetween[] = "Value must be between %d and %d";
#endif

/* titles */
char TEXT_FAR enterFileOffset[] = "Enter new file offset";
char TEXT_FAR enterLineNumber[] = "Enter new line number";
char TEXT_FAR enterSearchString[] = "Enter search string";
char TEXT_FAR enterNewBytes[] = "Enter new bytes";
char TEXT_FAR pickWindowTitle[] = "Pick a window";
char TEXT_FAR enterConfigurationName[] = "Enter name of configuration file";
char TEXT_FAR pickMethodName[] = "Pick a method name";
#ifdef BC30
char TEXT_FAR pickClipboardItem[] = "Pick an item from the clipboard";
char TEXT_FAR pickAddress[] = "Pick an address";
char TEXT_FAR notAWindowsProgram[] = "You are not debugging a Windows program";
#endif

#if (!defined(PROFILER) || defined(BC30)) && !defined(TD286)
/* two more messages, for Windows programs; Turbo Debugger for Windows lacks the first */
#ifdef BC30
char TEXT_FAR dllNotLoaded[] = "DLL not loaded";
#elif !defined(TDW)
char TEXT_FAR notAWindowsProgram[] = "You are not debugging a Windows program";
#endif
char TEXT_FAR sysreqInterrupt[] = "Ctrl-Alt-Sysreq interrupt, system crash possible, continue?";
#ifdef BC30
char TEXT_FAR dllAlreadyInList[] = "DLL already in list";
#endif
#endif

#ifdef BC30
message TEXT_FAR messages[] = {
	/*  0 */ { noPreviousSearch, 5 },
	/*  1 */ { searchNotFound, 6 },
	/*  2 */ { invalidNumberEntered, 10 },
	/*  3 */ { noHelpHere, 0 },
	/*  4 */ { helpFileNotFound, 0 },
	/*  5 */ { errorSwappingIn, 11 },
	/*  6 */ { noEditProgram, 14 },
	/*  7 */ { cannotSwapToDisk, 12 },
	/*  8 */ { cannotRunCommandProcessor, 13 },
	/*  9 */ { invalidSymbolTable, 40 },
	/* 10 */ { noMemoryForSymbolTable, 41 },
	/* 11 */ { programNotFound, 42 },
	/* 12 */ { wrongLinkerVersion, 43 },
	/* 13 */ { noSymbolTable, 39 },
	/* 14 */ { noMemoryForProgram, 41 },
	/* 15 */ { cannotLoadText, 44 },
	/* 16 */ { noMemoryForOperation, 0 },
	/* 17 */ { tooManyFilesMatch, 18 },
	/* 18 */ { pathOrFileNotFound, 15 },
	/* 19 */ { overwriteFile, 16 },
	/* 20 */ { videoModeSwitched, 24 },
	/* 21 */ { noSpaceForMacros, 25 },
	/* 22 */ { pressKeyToAssign, 0 },
	/* 23 */ { alreadyRecording, 26 },
	/* 24 */ { overwriteMacro, 27 },
	/* 25 */ { errorSavingConfiguration, 28 },
	/* 26 */ { sendProgramOverLink, 29 },
	/* 27 */ { reloadEndedProgram, 30 },
	/* 28 */ { noProgramLoaded, 31 },
	/* 29 */ { badConfigurationName, 32 },
	/* 30 */ { symbolTableNotFound, 587 },
	/* 31 */ { valueMustBeBetween, 0 }
#ifndef TDW				/* there the others have numbers that are lower by one */
	, /* 32 */ { notAWindowsProgram, 56 }
#endif
#ifndef TD286
	, /* 33 */ { dllNotLoaded, 655 }
	, /* 34 */ { sysreqInterrupt, 52 }
	, /* 35 */ { dllAlreadyInList, 647 }
#endif
};
#else
message TEXT_FAR messages[] = {
	/*  0 */ { noPreviousSearch, 5 },
	/*  1 */ { searchNotFound, 6 },
	/*  2 */ { invalidNumberEntered, 10 },
	/*  3 */ { noHelpHere, 0 },
	/*  4 */ { helpFileNotFound, 0 },
	/*  5 */ { errorSwappingIn, 11 },
	/*  6 */ { noEditProgram, 14 },
	/*  7 */ { cannotSwapToDisk, 12 },
	/*  8 */ { cannotRunCommandProcessor, 13 },
	/*  9 */ { invalidSymbolTable, 40 },
	/* 10 */ { noMemoryForSymbolTable, 41 },
	/* 11 */ { programNotFound, 42 },
	/* 12 */ { wrongLinkerVersion, 43 },
	/* 13 */ { noSymbolTable, 39 },
	/* 14 */ { noMemoryForProgram, 41 },
	/* 15 */ { cannotLoadText, 44 },
	/* 16 */ { noMemoryForOperation, 0 },
	/* 17 */ { tooManyFilesMatch, 18 },
	/* 18 */ { pathOrFileNotFound, 15 },
	/* 19 */ { overwriteFile, 16 },
	/* 20 */ { videoModeSwitched, 24 },
	/* 21 */ { noSpaceForMacros, 25 },
	/* 22 */ { pressKeyToAssign, 0 },
	/* 23 */ { alreadyRecording, 26 },
	/* 24 */ { overwriteMacro, 27 },
	/* 25 */ { pressKeyToDelete, 0 },
	/* 26 */ { errorSavingConfiguration, 28 },
	/* 27 */ { sendProgramOverLink, 29 },
	/* 28 */ { reloadEndedProgram, 30 },
	/* 29 */ { noProgramLoaded, 31 },
	/* 30 */ { badConfigurationName, 32 },
	/* 31 */ { symbolTableNotFound, 573 },
	/* 32 */ { valueMustBeBetween, 0 }
#if defined(TDW)			/* its help has the number that the missing message has in the others */
	, /* 33 */ { sysreqInterrupt, 52 }
#elif !defined(PROFILER) && !defined(TD286)
	, /* 33 */ { notAWindowsProgram, 52 }
	, /* 34 */ { sysreqInterrupt, 53 }
#endif
};
#endif

#ifdef BC30
message TEXT_FAR listTitles[] = {
	/*  0 */ { enterFileOffset, 3 },
	/*  1 */ { enterLineNumber, 4 },
	/*  2 */ { enterSearchBytes, 7 },
	/*  3 */ { enterSearchString, 8 },
	/*  4 */ { enterNewBytes, 9 },
	/*  5 */ { pickWindowTitle, 397 },
	/*  6 */ { enterConfigurationName, 51 },
	/*  7 */ { pickSymbolName, 595 },
	/*  8 */ { pickMethodName, 576 },
#ifdef PROFILER				/* without a clipboard */
	/*  9 */ { pickMacroToDelete, 55 }
#else
	/*  9 */ { pickClipboardItem, 674 },
	/* 10 */ { pickAddress, 664 },
	/* 11 */ { pickMacroToDelete, 55 }
#endif
};
#else
message TEXT_FAR listTitles[] = {
	/*  0 */ { enterFileOffset, 3 },
	/*  1 */ { enterLineNumber, 4 },
	/*  2 */ { enterSearchBytes, 7 },
	/*  3 */ { enterSearchString, 8 },
	/*  4 */ { enterNewBytes, 9 },
	/*  5 */ { pickWindowTitle, 386 },
	/*  6 */ { enterConfigurationName, 51 },
	/*  7 */ { pickSymbolName, 581 },
	/*  8 */ { pickMethodName, 566 }
};
#endif
