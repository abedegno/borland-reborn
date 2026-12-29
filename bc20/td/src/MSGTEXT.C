/* data: seg305-seg349 */
/* tprof data: seg203-seg245 */
/* opts: -mm -O -d -Y -Z */
/* MSGTEXT.C: the other messages, and the titles of the boxes of file windows, lists and the configuration. As in ERRTEXT.C, each
   text is a far variable with a segment of its own; code names it by its number in messages[] or listTitles[]. */
#include "MESSAGES.H"
#include "TEXTS.H"

/* ERRTEXT.C's tables use these too */
#ifdef TD286
char enterConditionText[] = "Enter expression for conditional breakpoint";	/* for ERRTEXT.C; in the others STRINGS.C has it */
#endif
char far pickSymbolName[] = "Pick a symbol name";
char far noPreviousSearch[] = "No previous search expression";
char far searchNotFound[] = "Search expression not found";
char far noProgramLoaded[] = "No program loaded";
char far enterSearchBytes[] = "Enter search bytes";

/* messages */
char far invalidNumberEntered[] = "Invalid number entered";
char far noHelpHere[] = "No help for this context";
char far helpFileNotFound[] = "Help file %s not found";
char far errorSwappingIn[] = "Error swapping in user program, program reloaded";
char far noEditProgram[] = "Edit program not specified";
char far cannotSwapToDisk[] = "Can't swap user program to disk";
char far cannotRunCommandProcessor[] = "Can't execute DOS command processor";
char far invalidSymbolTable[] = "Program has invalid symbol table";
char far noMemoryForSymbolTable[] = "Not enough memory to load symbol table";
char far programNotFound[] = "Program not found";
char far wrongLinkerVersion[] = "Program linked with wrong linker version";
char far noSymbolTable[] = "Program has no symbol table";
char far noMemoryForProgram[] = "Not enough memory to load program";
char far noMemoryForOperation[] = "Not enough memory for selected operation";
char far tooManyFilesMatch[] = "Too many files match wildcard mask";
char far pathOrFileNotFound[] = "Path or file not found";
char far overwriteFile[] = "Overwrite %s?";
char far videoModeSwitched[] = "Video mode switched while flipping pages";
char far noSpaceForMacros[] = "Run out of space for keystroke macros";
char far pressKeyToAssign[] = "Press key to assign macro to";
char far alreadyRecording[] = "Already recording, do you want to abort?";
char far overwriteMacro[] = "Overwrite existing macro on selected key";
char far pressKeyToDelete[] = "Press key to delete macro from";
char far errorSavingConfiguration[] = "Error saving configuration";
char far sendProgramOverLink[] = "Program out of date on remote, send over link?";
char far reloadEndedProgram[] = "Program already terminated, Reload?";
char far badConfigurationName[] = "Bad configuration file name";
char far symbolTableNotFound[] = "Symbol table file not found";
char far valueMustBeBetween[] = "Value must be between %d and %d";

/* titles */
char far enterFileOffset[] = "Enter new file offset";
char far enterLineNumber[] = "Enter new line number";
char far enterSearchString[] = "Enter search string";
char far enterNewBytes[] = "Enter new bytes";
char far pickWindowTitle[] = "Pick a window";
char far enterConfigurationName[] = "Enter name of configuration file";
char far pickMethodName[] = "Pick a method name";

#ifndef PROFILER
/* two more messages, for Windows programs */
char far notAWindowsProgram[] = "You are not debugging a Windows program";
char far sysreqInterrupt[] = "Ctrl-Alt-Sysreq interrupt, system crash possible, continue?";
#endif

message far messages[] = {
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
#ifndef PROFILER
	, /* 33 */ { notAWindowsProgram, 52 }
	, /* 34 */ { sysreqInterrupt, 53 }
#endif
};

message far listTitles[] = {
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
