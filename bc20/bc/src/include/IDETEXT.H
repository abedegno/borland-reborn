/* IDETEXT.H: the texts that more than one file uses, all in the data segment (IDETEXT.C) */
#ifndef IDETEXT_H
#define IDETEXT_H

/* the buttons of dialogs */
extern char cancelText[];		/* " Cancel " */
extern char helpText[];			/* "  Help  " */
extern char okText[];			/* "   O~K   " */
extern char yesText[];
extern char noText[];
extern char dashText[];			/* nobody uses it */

/* the project window */
extern char projectHeading[];		/* the names of the columns */
extern char projectTitleStart[9 + 15];	/* "Project: ", with room for the name */
extern char notKnown[];		/* " n/a": lines and sizes of a file that is not compiled */

/* the keys that answer a question, as capitals */
extern char escapeKey[1];
extern char emptyText[];
extern char yesNoKeys[];
extern char retryKeys[];
extern char blankText[];		/* one space */

#ifdef BC30
extern char turboCHelpFile[], objectWindowsHelpFile[], turboVisionHelpFile[];	/* "TCHELP.TCH", "OWLHELP.TCH", "TVCHELP.TCH" */
#else
extern char helpFileName[];		/* "TCHELP.TCH" */
#endif
extern char comspecName[];		/* "COMSPEC", the variable with the name of COMMAND.COM */

/* endings of file names */
extern char backupExtension[];
extern char mapExtension[];
extern char objectExtension[];
extern char cppExtension[];
extern char assemblerExtension[];
extern char exeExtension[];
extern char libraryExtension[];
extern char dllExtension[];
extern char definitionExtension[];
extern char resourceExtension[];	/* ".RC", the source */
extern char compiledResourceExtension[];	/* ".RES", what the resource compiler makes of it */

extern char helpFileMark[];		/* the first bytes of the help file */
extern char notEnoughMemory[];

extern char howToReturn[];		/* "Type EXIT to return" */
/* critical errors.  @ stands for the letter of the drive, $ for the name of a device */
extern char insertDisk[];		/* with %c, for formatInto */
extern char writeProtected[];
extern char unknownUnit[];
extern char notReady[];
extern char diskError[];
extern char dataError[];
extern char seekError[];
extern char unknownMedia[];
extern char sectorNotFound[];
extern char noPaper[];
extern char writeFault[];
extern char readFault[];
extern char hardwareFailure[];
extern char badFat[];
extern char deviceError[];

/* the end of a program that cannot go on */
extern char internalError[], exitError[], windowError[];

/* the letters of a word; for the help also . and # */
extern char helpWordLetters[];
extern char wordLetters[];

/* in the window of a compile or a link */
extern char kilobytes[];		/* "K          " */
extern char fromEditor[];		/* "EDITOR", an arrow */
extern char breakHint[];
extern char mainFileTitle[];
extern char compiledFileTitle[];
extern char compileColumns[];		/* "Total    File" */
extern char linesFrame[];		/* with a 0 in both columns, as the next two */
extern char roomTitle[];
extern char warningsFrame[];
extern char errorsFrame[];
extern char pressAnyKey[];
extern char firstPass[];		/* "PASS 1" */
extern char secondPass[];		/* "PASS 2" */
extern char checkingFiles[];
extern char thinking[];
extern char endedWell[];
extern char endedWithWarnings[];
extern char endedWithErrors[];
extern char endedByFatal[];
extern char endedBeforeLink[];
extern char endedByBreak[];
extern char linkingTitle[];
#ifdef BC30
extern char buildingTitle[];		/* for a library, and the next two */
extern char libraryFileTitle[];
extern char addingFile[];
#endif
extern char bindingTitle[];
extern char implibTitle[];
extern char exeFileTitle[];
extern char linkingFile[];
extern char linkColumns[];		/* "Total    Link" */
extern char makingTitle[];
extern char isUpToDate[];

/* in the dialog File|Get info */
extern char directoryInfo[];
extern char fileInfo[];
extern char emsInfo[];
extern char extendedInfo[];
extern char linesInfo[];
extern char errorsInfo[];
extern char warningsInfo[];
extern char noProgramInfo[];
extern char runningInfo[];
extern char terminatedInfo[];
extern char exitCodeInfo[];

/* the start-up code and the libraries of a program */
extern char startupLetters[];		/* "SSMCLH": the letter of each memory model */
extern char startupName[];		/* "C0" */

/* the scroll bars and the corner of a window */
extern char arrowUp[], arrowDown[], barSlider[], arrowLeft[], arrowRight[], corner[];

/* in the file dialog */
extern char drivesText[];
extern char anyFileName[];		/* ????????.??? */
extern char directoryText[];

/* troubles of the editor with its memory and files */
extern char lineTooLong[], tooManyLines[], outOfSwap[], swapFull[], readError[], fileTooLarge[];

#endif
