/* GETINFO.H: "Get info", "About" and "Change dir" (GETINFO.C, ovr163), and the memory in use (MEMINFO.C, ovr160) */
#ifndef GETINFO_H
#define GETINFO_H

#include "VECTORS.H"

/* ---- GETINFO.C (ovr163) */
int far getInfo(void);			/* 049C: the command of the File menu */
void far showAbout(void);		/* 0517: also when the debugger starts, unless a box shows */
int far askForDir(void);		/* 05EE: "Change dir" */

/* ---- memory in use (MEMINFO.C, ovr160), for "Get info". The figures are in KB */
typedef struct {
	int dos, debugger, symbols, program, available;
	int emsDos, emsDebugger, emsProgram, emsAvailable;
	char hardware;			/* breakpoints are done by the machine */
	char hasEms;
	char vectorChanged[VECTORS];	/* interrupts that lead to the program */
	int dosVersion;
} memoryInfo;
void far pascal getMemoryInfo(memoryInfo *to);
extern int overlayPages;		/* 4608h: of expanded memory, for the debugger's overlays: option -ye */
extern char productText[];
extern char versionText[];
extern char companyText[];

#endif
