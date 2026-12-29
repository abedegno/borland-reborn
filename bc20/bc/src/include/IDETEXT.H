/* IDETEXT.H: the texts that more than one file uses, all in the data segment (IDETEXT.C) */
#ifndef IDETEXT_H
#define IDETEXT_H

/* the buttons of dialogs */
extern char cancelText[];		/* DS:0C12: " Cancel " */
extern char helpText[];			/* DS:0C1B: "  Help  " */
extern char okText[];			/* DS:0C24: "   O~K   " */
extern char yesText[];			/* DS:0C2E */
extern char noText[];			/* DS:0C38 */
extern char dashText[];			/* DS:0C42: nobody uses it */

/* the project window */
extern char projectHeading[];		/* DS:0C44: the names of the columns */
extern char projectTitleStart[9 + 15];	/* DS:0C8F: "Project: ", with room for the name */
extern char notKnown[];		/* DS:0CA7: " n/a": lines and sizes of a file that is not compiled */

/* the keys that answer a question, as capitals */
extern char escapeKey[1];		/* DS:0CAC */
extern char emptyText[];		/* DS:0CAD */
extern char yesNoKeys[];		/* DS:0CAE */
extern char retryKeys[];		/* DS:0CB2 */
extern char blankText[];		/* DS:0CB6: one space */

extern char helpFileName[];		/* DS:0CB8: "TCHELP.TCH" */
extern char comspecName[];		/* DS:0CC8: "COMSPEC", the variable with the name of COMMAND.COM */

/* endings of file names */
extern char backupExtension[];		/* DS:0CC3 */
extern char mapExtension[];		/* DS:0CD0 */
extern char objectExtension[];		/* DS:0CD5 */
extern char cppExtension[];		/* DS:0CDA */
extern char assemblerExtension[];	/* DS:0CDF */
extern char exeExtension[];		/* DS:0CE4 */
extern char libraryExtension[];		/* DS:0CE9 */
extern char dllExtension[];		/* DS:0CEE */
extern char definitionExtension[];	/* DS:0CF3 */
extern char resourceExtension[];	/* DS:0CF8: ".RC", the source */
extern char compiledResourceExtension[];	/* DS:0CFC: ".RES", what the resource compiler makes of it */

extern char helpFileMark[];		/* DS:0D01: the first bytes of the help file */
extern char notEnoughMemory[];		/* DS:0D14 */

extern char howToReturn[];		/* DS:0D26: "Type EXIT to return" */
/* critical errors.  @ stands for the letter of the drive, $ for the name of a device */
extern char insertDisk[];		/* DS:0D4F: with %c, for formatInto */
extern char writeProtected[];		/* DS:0D6B */
extern char unknownUnit[];		/* DS:0D8E */
extern char notReady[];			/* DS:0DA6 */
extern char diskError[];		/* DS:0DC3 */
extern char dataError[];		/* DS:0DE2 */
extern char seekError[];		/* DS:0E02 */
extern char unknownMedia[];		/* DS:0E18 */
extern char sectorNotFound[];		/* DS:0E36 */
extern char noPaper[];			/* DS:0E52 */
extern char writeFault[];		/* DS:0E67 */
extern char readFault[];		/* DS:0E7E */
extern char hardwareFailure[];		/* DS:0E94 */
extern char badFat[];			/* DS:0EB0 */
extern char deviceError[];		/* DS:0ED1 */

/* the end of a program that cannot go on */
extern char internalError[], exitError[], windowError[];	/* DS:0EEA 0F0E 0F1C */

/* the letters of a word; for the help also . and # */
extern char helpWordLetters[];		/* DS:0F2A */
extern char wordLetters[];		/* DS:0F2D */

/* in the window of a compile or a link */
extern char kilobytes[];		/* DS:0F53: "K          " */
extern char fromEditor[];		/* DS:0F5F: "EDITOR", an arrow */
extern char breakHint[];		/* DS:0F69 */
extern char mainFileTitle[];		/* DS:0F93 */
extern char compiledFileTitle[];	/* DS:0F9E */
extern char compileColumns[];		/* DS:0FA9: "Total    File" */
extern char linesFrame[];		/* DS:0FB7: with a 0 in both columns, as the next two */
extern char roomTitle[];		/* DS:0FD2 */
extern char warningsFrame[];		/* DS:0FE5 */
extern char errorsFrame[];		/* DS:0FFA */
extern char pressAnyKey[];		/* DS:100D */
extern char firstPass[];		/* DS:10BF: "PASS 1" */
extern char secondPass[];		/* DS:10C6: "PASS 2" */
extern char checkingFiles[];		/* DS:10CD */
extern char thinking[];			/* DS:10E9 */
extern char endedWell[];		/* DS:10F8 */
extern char endedWithWarnings[];	/* DS:110C */
extern char endedWithErrors[];		/* DS:1120 */
extern char endedByFatal[];		/* DS:1134 */
extern char endedBeforeLink[];		/* DS:1148 */
extern char endedByBreak[];		/* DS:115C */
extern char linkingTitle[];		/* DS:1170 */
extern char bindingTitle[];		/* DS:117A */
extern char implibTitle[];		/* DS:1184 */
extern char exeFileTitle[];		/* DS:1190 */
extern char linkingFile[];		/* DS:119B */
extern char linkColumns[];		/* DS:11A6: "Total    Link" */
extern char makingTitle[];		/* DS:11B4 */
extern char isUpToDate[];		/* DS:11BD */

/* in the dialog File|Get info */
extern char directoryInfo[];		/* DS:1022 */
extern char fileInfo[];			/* DS:1037 */
extern char emsInfo[];			/* DS:104C */
extern char extendedInfo[];		/* DS:106C */
extern char linesInfo[];		/* DS:108C */
extern char errorsInfo[];		/* DS:109D */
extern char warningsInfo[];		/* DS:10AE */
extern char noProgramInfo[];		/* DS:11CC */
extern char runningInfo[];		/* DS:11DF */
extern char terminatedInfo[];		/* DS:11F0 */
extern char exitCodeInfo[];		/* DS:1204 */

/* the start-up code and the libraries of a program */
extern char startupLetters[];		/* DS:121A: "SSMCLH": the letter of each memory model */
extern char startupName[];		/* DS:1221: "C0" */

/* the scroll bars and the corner of a window */
extern char arrowUp[], arrowDown[], barSlider[], arrowLeft[], arrowRight[], corner[];	/* DS:1224 1226 1228 122A 122C 122E */

/* in the file dialog */
extern char drivesText[];		/* DS:1231 */
extern char anyFileName[];		/* DS:1238: ????????.??? */
extern char directoryText[];		/* DS:1245 */

/* troubles of the editor with its memory and files */
extern char lineTooLong[], tooManyLines[], outOfSwap[], swapFull[], readError[], fileTooLarge[];	/* DS:124F 126D 128E 12B5 12DC 12ED */

#endif
