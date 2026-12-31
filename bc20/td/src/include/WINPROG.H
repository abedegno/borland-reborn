/* WINPROG.H: a Windows program and its libraries: their modules (DLLS.C). They are numbered from 1; the last one that was
   loaded comes first */
#ifndef WINPROG_H
#define WINPROG_H

#include "TD.H"

int far moduleAdded(char *path, int handle, char hasSymbols);
void far moduleDropped(int handle);
void far programEnded(void);
int far emulatorUses(void);
void far * far lockedHandle(int handle, int isLocal);
void far setHasSymbols(int number, int on);
list * far segmentsOf(char *path);
int far stopsAtStart(int number);
void far setStopsAtStart(int number, int on);
int far handleOfPath(char *path);
int far segmentOfProgram(int number);
void far windowProcedure(int window, address *to);
extern char emulatorInUse;
void far importAddress(char *module, int number, address *to);
int far windowsModules(void);
int far moduleHasSymbols(int number);		/* bit 0 of its flags */
int far moduleRejected(int number);		/* bit 2: rejectModule() was called */
void far rejectModule(int number);
int far moduleHandle(int number);
char * far dllName(int number);
int far moduleOfSegment(unsigned segment);
#if defined(TDW) && defined(PROFILER)
int far isEnhanced(void);			/* Windows runs in 386 enhanced mode */
#endif
extern int symbolsModuleHandle;			/* the module that the symbol table belongs to */
typedef void (far *segmentVisitor)(int segment, int number, int context);
void far forEachSegment(segmentVisitor visit, int context);	/* segments of the Windows program */
#if defined(BC30) && !defined(TD286)
/* the symbol tables that are kept with their modules, by the path of the module */
void far forgetTables(void);				/* those of all modules */
void far keepTable(char *path);				/* puts the current one away */
int far useTable(char *path);				/* takes the module's; 0 when it has none */
void far firstTable(void);				/* begins a walk through them with nextTable() of LOADPROG.H */
#ifdef PROFILER
void far searchTables(int (far *search)(void *what), int returns, void *what);	/* SEARCH gives 0 when it is not to go on */
#endif
#endif

#endif
