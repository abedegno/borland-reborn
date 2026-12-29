/* TASKS.H: tasks in the background (TASKS.C), and the overlay manager (OVRMAN.ASM), which switches them */
#ifndef TASKS_H
#define TASKS_H

/* ---- tasks in the background (TASKS.C) */
void far startTasks(void);
int far newTask(void (far *run)(void), int stackSize);
void far endTask(int number);
void far nextTask(void);
void far pauseTask(void);
int far taskCount(void);
/* the overlay manager's part of it */
int far pascal taskCreate(void (far *run)(void), void far *stack, int stackSize);
void far pascal taskSwitch(int number);
int far pascal taskRemove(int number);
void far overlayFileClose(void);
void far overlayFileOpen(void);
void far closeOverlays(void);
void far openOverlays(void);
void far pascal __OvrExit(void);		/* the overlay manager ends */

/* ---- the overlay manager's setjmp() and longjmp(). Turbo Debugger for Windows has no overlays, and takes
   the library's longjmp() for DOS (setjmp.h declares another one for Windows programs), and a setjmp() of its own with the library's code.
   TD286.EXE has no overlays either, and takes both from the library */
#if defined(TDW) || defined(TD286)
typedef struct {
	unsigned sp, ss, flags, cs, ip, bp, di, es, si, ds;
} taskState;
int far setjmp(taskState *state);
void far longjmp(taskState *state, int value);
#define saveFrame	setjmp
#define jumpFrame	longjmp
extern taskState atEnd;		/* WINMAIN.C: where the end of the debugger jumps, with the exit code + 1 */
#else
typedef struct {
	int frame, bp, ip, cs, di, ds, si;
} taskState;
int far pascal saveFrame(taskState *state);		/* 0, and later the value of jumpFrame() */
void far pascal jumpFrame(taskState *state, int value);
#endif

#endif
