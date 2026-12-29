/* LINKER.H: the linker that is part of the IDE */
#ifndef LINKER_H
#define LINKER_H

/* what the linker is told: LINKOPTS.C. OPTIONS.H has the options of the menu */
extern int LINK_PARAMETERS;		/* DS:066E: the version */
extern char link32Bit;			/* DS:0677: TLINK's /3 */
extern char linkPlatform;		/* DS:067A */
#define LINK_FOR_DOS		1
#define LINK_FOR_WINDOWS	2
extern char linkFileKind;		/* DS:067B */
#define LINK_EXE		2
#define LINK_DLL		3
extern char linkOldDebugFormat;		/* DS:067F: TLINK's /Z2 */
extern long linkImageLimit;		/* DS:0680: the largest program, 0: any size */
extern int far *linkText;		/* DS:0684: leads to the handle of the texts; the next ones are offsets of lists there */
extern int linkObjects;			/* DS:0688 */
extern int linkOutput;			/* DS:068A: the name of the program */
extern int linkMap;			/* DS:068C */
extern int linkLibraries;		/* DS:068E */
extern int linkDefinition;		/* DS:0690 */
extern int linkLibraryPaths;		/* DS:0692 */
extern unsigned codePackSize, segmentAlign;	/* DS:0694 0696 */

extern int debugInfo;			/* DS:06AC */
extern char linkForDebug;		/* DS:0676 */
extern char linkLines;			/* DS:0671 */
extern int linkState;			/* DS:8BF4 */

extern int startLinker(void);		/* 157A */

/* ---- CALLLINK.C */
extern void linkedProgram(char far *to);
extern int callLinker(void);
/* ---- data and messages of the linker itself */
extern unsigned far linkerMessages[];		/* 15B0:08CD: offsets of its messages, by number */
extern int lastLinkerError(void);		/* 157A:B5F2 */

#endif
