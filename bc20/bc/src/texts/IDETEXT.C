/* target: seg015 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 76 at 0A1C */
/* IDETEXT.C: the texts that more than one file of the IDE uses, or that must be in memory when no overlay can be read. A file
   without code */
#include "IDETEXT.H"

#ifdef BC30
#include "HELPFILE.H"

char *helpFileNames[HELP_FILES] = { turboCHelpFile, objectWindowsHelpFile, turboVisionHelpFile };

#endif
/* the buttons of dialogs */
char cancelText[] = " Cancel ";
char helpText[] = "  Help  ";
char okText[] = "   O~K   ";
#ifndef TC101
char yesText[] = "  ~Yes   ";
char noText[] = "   ~No   ";
#endif
char dashText[] = "-";

/* the project window */
char projectHeading[] = " File name     Location                              Lines    Code    Data";
char projectTitleStart[9 + 15] = "Project: ";
#ifndef BC30
char notKnown[] = " n/a";
#endif

/* the keys that answer a question, as capitals */
char escapeKey[1] = { 27 };		/* match: only one byte, and yet used as a text: the 0 of emptyText ends it. The two must stay together */
char emptyText[] = "";
char yesNoKeys[] = "YN\x1b";
char retryKeys[] = "RA\x1b";
char blankText[] = " ";

#ifdef BC30
char turboCHelpFile[] = "TCHELP.TCH";			/* helpFileNames[] has these */
char objectWindowsHelpFile[] = "OWLHELP.TCH";
char turboVisionHelpFile[] = "TVCHELP.TCH";
#else
char helpFileName[] = "TCHELP.TCH";
#endif
char backupExtension[] = ".BAK";
#ifndef BC30
char comspecName[] = "COMSPEC";
#endif
char mapExtension[] = ".MAP";
char objectExtension[] = ".OBJ";
char cppExtension[] = ".CPP";
#ifdef TC101
char exeExtension[] = ".EXE";
#else
#ifndef BC30
char assemblerExtension[] = ".ASM";
#endif
char exeExtension[] = ".EXE";
char libraryExtension[] = ".LIB";
char dllExtension[] = ".DLL";
char definitionExtension[] = ".DEF";
char resourceExtension[] = ".RC";
char compiledResourceExtension[] = ".RES";
#ifdef BC30
char assemblerExtension[] = ".ASM";
#endif
#endif
char helpFileMark[] = "TURBO C HELP FILE.";
#ifdef BC30

/* as below */
char helpWordLetters[3] = { '.', '.', '#' };
char wordLetters[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_";

char startupLetters[] = "SSMCLH";
char startupName[] = "C0";
char notKnown[] = " n/a";
char comspecName[] = "COMSPEC";
#endif

char notEnoughMemory[] = "Not enough memory";
#ifdef TC101
char howToReturn[] = "\nType EXIT to return to Turbo C++. . .";
#else
char howToReturn[] = "\nType EXIT to return to Borland C++. . .";
#endif

/* critical errors */
char insertDisk[] = "Insert diskette in drive %c";
char writeProtected[] = "Disk is write-protected in drive @";
char unknownUnit[] = "Unknown unit on drive @";
char notReady[] = "Disk is not ready in drive @";
char diskError[] = "Critical disk error on drive @";
char dataError[] = "Data integrity error on drive @";
char seekError[] = "Seek error on drive @";
char unknownMedia[] = "Unknown media type in drive @";
char sectorNotFound[] = "Sector not found on drive @";
char noPaper[] = "Printer out of paper";
char writeFault[] = "Write fault on drive @";
char readFault[] = "Read fault on drive @";
char hardwareFailure[] = "Hardware failure on drive @";
char badFat[] = "Bad memory image of FAT detected";
char deviceError[] = "Error accessing $ device";

/* the end of a program that cannot go on */
#ifdef TC101
char internalError[] = "Internal Error - Please report to Borland";
#else
char internalError[] = "Sorry, unrecoverable internal error";
#endif
char exitError[] = "exit error = ";
char windowError[] = ", winerror = ";

#ifndef BC30
/* the letters of a word: in the editor, and for the help, which also has words as #include.  match: the help's text begins 3 bytes before the
   editor's and ends with it, so the two must stay together */
char helpWordLetters[3] = { '.', '.', '#' };
char wordLetters[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_";
#endif

/* the window of a compile or a link */
char kilobytes[] = "K          ";
char fromEditor[] = "EDITOR \x1a ";
char breakHint[] = "           Ctrl-Break to quit            ";
char mainFileTitle[] = "Main file:";
char compiledFileTitle[] = "Compiling:";
char compileColumns[] = "Total    File";
char linesFrame[] = "Lines compiled: 0        0";
char roomTitle[] = "Available memory: ";
char warningsFrame[] = "Warnings: 0        0";
char errorsFrame[] = "Errors: 0        0";
char pressAnyKey[] = "    Press any key   ";

/* File|Get info */
char directoryInfo[] = "Current directory : ";
char fileInfo[] = "Current file      : ";
char emsInfo[] = "Expanded memory (EMS) in use : ";
char extendedInfo[] = "Extended memory in use       : ";
char linesInfo[] = "Lines compiled: ";
char errorsInfo[] = "Total errors  : ";
char warningsInfo[] = "Total warnings: ";

/* how far a compile or a link is, and how it ended */
char firstPass[] = "PASS 1";
char secondPass[] = "PASS 2";
char checkingFiles[] = "Checking dependencies . . .";
char thinking[] = "Thinking . . .";
char endedWell[] = "  Success         :";
char endedWithWarnings[] = "  Warnings        :";
char endedWithErrors[] = "  Errors          :";
char endedByFatal[] = "  Fatal Error     :";
char endedBeforeLink[] = "  Break on Link   :";
char endedByBreak[] = "  Ctrl-Break      :";
char linkingTitle[] = " Linking ";
#ifndef TC101
#ifdef BC30
char buildingTitle[] = " Building ";
#endif
char bindingTitle[] = " Binding ";
char implibTitle[] = " Implibing ";
#endif
char exeFileTitle[] = "EXE file :";
#ifdef BC30
char libraryFileTitle[] = "Library  :";
#endif
char linkingFile[] = "Linking  :";
#ifdef BC30
char addingFile[] = "Adding   :";
#endif
char linkColumns[] = "Total    Link";
char makingTitle[] = " Making ";
char isUpToDate[] = "is up to date.";

/* File|Get info: the user's program */
char noProgramInfo[] = "No program loaded.";
char runningInfo[] = "Program running.";
char terminatedInfo[] = "Program terminated.";
char exitCodeInfo[] = "Program exit code:   ";

#ifndef BC30
/* the start-up code and the libraries of a program */
char startupLetters[] = "SSMCLH";
#ifdef TC101
char libraryExtension[] = ".LIB";
#endif
char startupName[] = "C0";
#endif

/* the scroll bars and the corner of a window */
char arrowUp[] = "\x1e";
char arrowDown[] = "\x1f";
char barSlider[] = "\xfe";
char arrowLeft[] = "\x11";
char arrowRight[] = "\x10";
char corner[] = "\xc4\xd9";

/* the file dialog */
char drivesText[] = "Drives";
char anyFileName[] = "????????.???";
char directoryText[] = "Directory";

/* troubles of the editor with its memory and files */
char lineTooLong[] = "Line too long, was truncated.";
char tooManyLines[] = "Too many lines, truncating file.";
char outOfSwap[] = "Out of swap memory, may truncate file.";
char swapFull[] = "Swap device full, will try to recover.";
#ifndef TC101
char readError[] = "File read error.";
char fileTooLarge[] = "File too large, operation not completed.";
#endif
