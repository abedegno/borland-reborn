/* WINPROG.H: a Windows program and its libraries: their modules (DLLS.C, seg047). They are numbered from 1; the last one that was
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
extern char emulatorInUse;		/* 79EEh */
void far importAddress(char *module, int number, address *to);
int far windowsModules(void);
int far moduleHasSymbols(int number);		/* bit 0 of its flags */
int far moduleRejected(int number);		/* bit 2: rejectModule() was called */
void far rejectModule(int number);
int far moduleHandle(int number);
char * far dllName(int number);
int far moduleOfSegment(unsigned segment);
extern int symbolsModuleHandle;			/* the module that the symbol table belongs to */
typedef void (far *segmentVisitor)(int segment, int number, int context);
void far forEachSegment(segmentVisitor visit, int context);	/* seg047_0506: segments of the Windows program */

#endif
