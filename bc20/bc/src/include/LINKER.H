/* LINKER.H: the linker that is part of the IDE */
#ifndef LINKER_H
#define LINKER_H

/* what the linker is told: LINKOPTS.C. OPTIONS.H has the options of the menu */
extern int LINK_PARAMETERS;		/* the version */
extern char link32Bit;			/* TLINK's /3 */
extern char linkPlatform;
#define LINK_FOR_DOS		1
#define LINK_FOR_WINDOWS	2
extern char linkFileKind;
#define LINK_EXE		2
#define LINK_DLL		3
extern char linkOldDebugFormat;		/* TLINK's /Z2 */
extern long linkImageLimit;		/* the largest program, 0: any size */
extern int far *linkText;		/* leads to the handle of the texts; the next ones are offsets of lists there */
extern int linkObjects;
extern int linkOutput;			/* the name of the program */
extern int linkMap;
extern int linkLibraries;
extern int linkDefinition;
extern int linkLibraryPaths;
extern unsigned codePackSize, segmentAlign;

extern int debugInfo;
extern char linkForDebug;
extern char linkLines;
extern int linkState;

extern int startLinker(void);

/* ---- CALLLINK.C */
extern void linkedProgram(char far *to);
extern int callLinker(void);
/* ---- data and messages of the linker itself */
extern unsigned far linkerMessages[];		/* offsets of its messages, by number */
extern int lastLinkerError(void);

#endif
