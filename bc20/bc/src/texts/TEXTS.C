/* target: ovr180 */
/* opts: -mm -p -Y -O -Z -d -y -zRTEXTS_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* in 3.0: 98 at 0000 */
/* opts in 3.0: -mm -zRTEXTS_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* TEXTS.C: questions, errors and titles of windows, for the whole IDE; and the names of the transfer macros.
   With const a text stands behind the tables, among the texts that they point to, and -d merges it with those: that is how the names "LIB"
   and "" of the first table are the ends of texts above it. */
#include "TEXTS.H"
#include "TRANSFER.H"

const char pressEsc[] = ".  Press \xFF\x03""ESC\xFF\x04.";	/* the \xFF\x03 and \xFF\x04 change the colour, as in STATLINE.C */
const char continueAsk[] = ".  Continue? ";
const char noFileName[] = "No file name.";
const char invalidDirectory[] = "Invalid drive or directory";
const char fileCreationError[] = "File creation error";
#ifdef TC101
const char fileWriteError[] = "File write error";
#else
const char fileWriteError[] = "File write error or disk full";
#endif
const char fileCloseError[] = "File close error";
const char fileReadOnly[] = "File is read only";
const char invalidBreakpoint[] = "Invalid breakpoint: line";
const char inModule[] = "\nin module: ";
const char insertBreakpointAsk[] = "\nInsert in breakpoint list anyway?";
const char clearBreakpointsAsk[] = "Invalid breakpoint(s) encountered.\nClear all invalid breakpoints?";
const char tooManyBreakpoints[] = "Too many breakpoints";
const char blankLine[] = "                                                                                ";	/* 80 blanks */
const char cannotFindFile[] = "Can't find file ";
const char cannotAccess[] = "Can't access ";
const char programTerminated[] = " Program terminated";
const char lineTooComplex[] = "\nLine too complex for step or trace.";
const char userBreak[] = " User break";
const char andTerminated[] = ", program terminated";
const char inText[] = " in ";
const char noDebugInfoAtStart[] = "No debug info at program start.\nRun anyway?";
const char noDebugInfoAsk[] = "No debug info.\nRun anyway?";
const char noCodeForLine[] = "No code generated for this line";
const char fileNotInProgram[] = "Program does not contain file ";
const char dosExecError[] = "DOS error on execute.";
#ifdef TC101
#ifndef TC101
const char programTooBig[] = "Debugging program does not leave\nenough memory. Use program reset\nor restart with larger program heap.";
#endif
#else
const char programTooBig[] = "Debugging program does not leave\nenough memory. Use program reset\nor restart with larger program heap.";
#endif
const char notAnExe[] = "Not an EXE: ";
const char badDebugInfo[] = "Bad debug info in ";
const char cannotLoad[] = "Can't load ";
#ifdef TC101
#ifndef TC101
const char cannotRunWindows[] = "Can't run a Windows EXE file";
#endif
#else
const char cannotRunWindows[] = "Can't run a Windows EXE file";
#endif
const char pathNotFound[] = "Path not found";
const char sourceModifiedAsk[] = "\nSource modified, rebuild?";
const char symbolNotFound[] = "Symbol not found";
#ifdef BC30
const char nothingToCompile[] = "The highlighted selection cannot be compiled";
#endif
const char watchTitle[] = " Watch ";
const char messageTitle[] = " Message ";
const char outputTitle[] = " Output ";
const char helpTitle[] = " Help ";
const char cpuTitle[] = " CPU ";
const char inspectTitle[] = " Inspect ";
const char projectWindowName[] = " Project ";
const char compilingTitle[] = " Compiling ";
const char unexpectedEnd[] = "Unexpected end of file on ";
const char invalidConfigFile[] = "Invalid configuration file: ";
const char cannotCreate[] = "Can't create ";
const char cannotWriteTo[] = "Can't write to ";
#ifdef TC101
#ifndef TC101
const char minorVersion[] = "Minor version differences in\n";
const char useAnywayAsk[] = "\nUse anyway?";
#endif
#else
const char minorVersion[] = "Minor version differences in\n";
const char useAnywayAsk[] = "\nUse anyway?";
#endif
const char invalidHelpFile[] = "Invalid help file ";
const char wrongHelpVersion[] = "Incorrect version of help file ";
const char evaluateTitle[] = " Evaluate ";
const char newValueTitle[] = " New value ";
const char resultTitle[] = " Result ";
const char cannotModify[] = "Can't be modified";
const char notInRange[] = "Value is not within the legal range.\nLegal range is:\n        %6u - %-6u";	/* the numbers for printf */
const char overwriteAsk[] = "Overwrite existing file:\n";
#ifdef TC101
#ifndef TC101
const char changedOverwriteAsk[] = "Date/time of disk file has changed.\nOverwrite existing file:\n";
#endif
#else
const char changedOverwriteAsk[] = "Date/time of disk file has changed.\nOverwrite existing file:\n";
#endif
const char configSaveError[] = "Error saving configuration";
const char notSavedAsk[] = "\nnot saved.  Save?";
#ifdef BC30
const char notesNotSavedAsk[] = "Project notes not saved.\nSave project?";
#endif
#ifdef TC101
const char changedReloadAsk[] = "\nis updated on disk. Reload?";
#else
const char changedReloadAsk[] = "\ndate/time of disk file has changed.\nReload from disk?";
#endif
#ifdef TC101
const char compilerTitle[] = "Turbo C++ Integrated Compiler";
#else
const char compilerTitle[] = "Borland C++ Integrated Compiler";
#endif
const char illegalFileName[] = "Illegal file name: ";
const char fileReadError[] = "Read error";
const char loadingTitle[] = " Loading ";
const char savingTitle[] = " Saving ";
const char cannotOpen[] = "Unable to open ";
const char searchNotFound[] = " Search string not found";
const char replaceAsk[] = "Replace this occurrence?";
const char noRoomForWatch[] = "Not enough room to add watch";
const char addWatchTitle[] = " Add Watch ";
const char editWatchTitle[] = " Edit Watch ";
const char emulatorLibrary[] = "EMU.LIB";		/* libraries for the linker; %c is the letter of the memory model */
const char graphicsLibrary[] = "GRAPHICS.LIB";
const char fp87Library[] = "FP87.LIB";
#ifdef TC101
/* 1.01 has the letter of the memory model in place of the x */
const char mathLibrary[] = "MATHx.LIB";
const char cLibrary[] = "Cx.LIB";
const char startupObject[] = "C0x.OBJ";
#else
const char mathLibrary[] = "MATH%c.LIB";
#ifdef BC30
const char windowsMathLibrary[] = "MATHW%c.LIB";
#endif
const char cLibrary[] = "C%c.LIB";
#ifdef BC30
const char runTimeDll[] = "CRTLDLL.LIB";		/* the import library of the run-time library as a DLL */
#endif
const char startupObject[] = "C0%c.OBJ";
#endif		/* start-up modules: usual, F (inferred: all segments in _TEXT), Windows, DLL */
#ifdef TC101
#ifndef TC101
const char fullStartupObject[] = "C0F%c.OBJ";
const char windowsStartupObject[] = "C0W%c.OBJ";
const char dllStartupObject[] = "C0D%c.OBJ";
const char windowsLibrary[] = "CWIN%c.LIB";
const char importLibrary[] = "IMPORT.LIB";
#endif
#else
const char fullStartupObject[] = "C0F%c.OBJ";
const char windowsStartupObject[] = "C0W%c.OBJ";
const char dllStartupObject[] = "C0D%c.OBJ";
#ifdef BC30
const char windowsLibrary[] = "CW%c.LIB";
#else
const char windowsLibrary[] = "CWIN%c.LIB";
#endif
const char importLibrary[] = "IMPORT.LIB";
#endif
const char overlayLibrary[] = "OVERLAY.LIB";
#ifdef BC30
const char classLibrary[] = "TCLASS%c.LIB";		/* the container classes */
const char classDll[] = "TCLASDLL.LIB";
const char turboVisionLibrary[] = "TV.LIB";
const char objectWindowsLibrary[] = "OWLW%c.LIB";
const char objectWindowsDll[] = "OWL.LIB";
#endif
const char transferOutputTitle[] = " Transfer Output";
const char projectNotesTitle[] = " Project Notes";
const char clipboardTitle[] = " Clipboard";

/* the macros that can stand in the command line of a transfer program, after a $ */
#ifdef TC101
/* 1.01: the names only, in the order of the M_ numbers */
char transferMacros[][MACRO_ROOM] = {
	"EDNAME", "EXENAME", "PRJNAME", "ERRNAME", "NOSWAP", "LINE", "COL", "ERRLINE",
	"ERRCOL", "TASM", "SAVE", "CONFIG", "DRIVE(", "DIR(", "NAME(", "EXT(", "PROMPT", "MEM(",
	"CAP", "MSG(", "EDIT", "ALL", "CUR", "PROMPT"
};
#else
macroName transferMacros[] = {
	{ "EDNAME", M_EDNAME },
	{ "EXENAME", M_EXENAME },
	{ "PRJNAME", M_PRJNAME },
	{ "ERRNAME", M_ERRNAME },
	{ "OUTNAME", M_OUTNAME },
	{ "NOSWAP", M_NOSWAP },
	{ "LINE", M_LINE },
	{ "COL", M_COL },
	{ "ERRLINE", M_ERRLINE },
	{ "ERRCOL", M_ERRCOL },
	{ "TASM", M_TASM },
	{ "SAVE", M_SAVE },
	{ "CONFIG", M_CONFIG },
	{ "DRIVE(", M_DRIVE },
	{ "DIR(", M_DIR },
	{ "NAME(", M_NAME },
	{ "EXT(", M_EXT },
	{ "PROMPT", M_PROMPT },
	{ "MEM(", M_MEM },
	{ "CAP", M_CAP },
	{ "RC", M_RC },
#ifdef BC30
	{ "TLIB", M_TLIB },
#endif
	{ "INC", M_INC },
	{ "LIB", M_LIB },
	{ "DEF", M_DEF },
	{ "DEP(", M_DEP },
	{ "WRITEMSG(", M_WRITEMSG },
	{ "IMPLIB", M_IMPLIB },
	{ "MSG(", M_MSG },
	{ "EDIT", M_EDIT },
	{ "ALL", M_ALL },
	{ "CUR", M_CUR },
	{ "", -1 }
};
#endif

#ifndef TC101
/* what can stand after $SAVE */
macroName saveMacros[] = {
	{ "PROMPT", M_PROMPT },
	{ "ALL", M_ALL },
	{ "CUR", M_CUR },
	{ "", -1 }
};

/* what can stand after $CAP */
macroName captureMacros[] = {
	{ "MSG(", M_MSG },
	{ "EDIT", M_EDIT },
	{ "", -1 }
};
#endif

char monthNames[12][4] = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" };

const char editTitle[] = "1 Edit ";
const char userScreenTitle[] = "User screen               Alt-F5";
const char closedTitle[] = "  Closed ";
const char amText[] = "am";
const char lastBranch[] = "\xC0\xC4\xC4";		/* tree of the include files (inferred) */
const char lastBranchShort[] = "\xC0\xC4";
const char noFiles[] = "No files";
const char tooManyEditors[] = "Cannot open more editors";
const char tooManyToTile[] = "Cannot tile more than 36 editors";
const char mouseTestLine[] = " Fast      Test       Slow ";
const char noRoomForHistory[] = "Not enough memory to add to history";
const char commandLineTooLong[] = "Command line is too long";
const char sideKick[] = "SideKick";
#ifdef TC101
#ifndef TC101
const char translatorMissing[] = "Translator not installed: ";
#endif
#else
const char translatorMissing[] = "Translator not installed: ";
#endif
const char executableMissing[] = "Cannot find executable: ";
const char filterMissing[] = "Cannot find filter: ";
const char cannotOpenTemporary[] = "Cannot open temporary file: ";
const char redefineHotKey[] = "Hot key needs to be redefined.";
#ifndef TC101
const char notInstalledAsk[] = "\nnot installed.  Install?";
const char onlyOneDefinitionFile[] = "Only one DEF, RC, RES file allowed";
const char notBothRcAndRes[] = "Can't add both RC and RES files";
const char projectFull[] = "Can't add any more files to project";
const char noIncludeInformation[] = "No include file information available";
const char noIncludeFiles[] = "No include files";
const char implibNeedsDef[] = "IMPLIB:  add a DEF file to project";
const char currentSettings[] = "Current Settings";
const char linkerOutput[] = "Linker output";
const char prologEpilog[] = "Prolog/Epilog";
const char modelText[] = "Model";
const char assumeSsEqualsDs[] = "Assume SS equals DS";
const char graphicsLibraryLabel[] = "Graphics lib";
const char optionYes[] = "Yes";
const char optionNo[] = "No ";
#endif
