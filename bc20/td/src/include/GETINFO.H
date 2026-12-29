/* GETINFO.H: "Get info", "About" and "Change dir" (GETINFO.C), and the memory in use (MEMINFO.C) */
#ifndef GETINFO_H
#define GETINFO_H

#include "VECTORS.H"

/* ---- GETINFO.C */
int far getInfo(void);			/* the command of the File menu */
void far showAbout(void);		/* also when the debugger starts, unless a box shows */
int far askForDir(void);		/* "Change dir" */

/* ---- memory in use (MEMINFO.C), for "Get info". The figures are in KB */
typedef struct {
	int dos, debugger, symbols, program, available;
	int emsDos, emsDebugger, emsProgram, emsAvailable;
	char hardware;			/* breakpoints are done by the machine */
	char hasEms;
	char vectorChanged[VECTORS];	/* interrupts that lead to the program */
	int dosVersion;
} memoryInfo;
#ifdef TD286
void far getMemoryInfo(memoryInfo *to);		/* ../td286/src/REALPART.C: the part in real mode knows */
#else
void far pascal getMemoryInfo(memoryInfo *to);
#endif
extern int overlayPages;		/* of expanded memory, for the debugger's overlays: option -ye */
extern char productText[];
extern char versionText[];
extern char companyText[];

#endif
