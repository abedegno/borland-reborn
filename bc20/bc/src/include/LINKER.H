/* LINKER.H: the linker that is part of the IDE */
#ifndef LINKER_H
#define LINKER_H

extern int far *linkText;		/* DS:0684 */
extern int linkTextAt;			/* DS:068A */
extern char firstLibrary[];		/* DS:0B42 */
extern int debugInfo;			/* DS:06AC */
extern char linkForDebug;		/* DS:0676 */
extern char linkLines;			/* DS:0671 */
extern int linkState;			/* DS:8BF4 */

extern int runLinker(void);		/* 157A */

/* ---- CALLLINK.C */
extern void linkerName(char far *to);
extern int callLinker(void);

#endif
