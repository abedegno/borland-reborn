/* TASKS.H: tasks in the background (TASKS.C), and the overlay manager (OVERLAY.ASM, seg002), which switches them */
#ifndef TASKS_H
#define TASKS_H

/* ---- tasks in the background (TASKS.C) */
void far startTasks(void);
int far newTask(void (far *run)(void), int stackSize);
void far endTask(int number);
void far nextTask(void);
void far pauseTask(void);
int far taskCount(void);
/* the overlay manager's part of it (seg002) */
int far pascal taskCreate(void (far *run)(void), void far *stack, int stackSize);
void far pascal taskSwitch(int number);
int far pascal taskRemove(int number);
void far overlayFileClose(void);
void far overlayFileOpen(void);
void far closeOverlays(void);
void far openOverlays(void);
void far pascal __OvrExit(void);		/* seg002_019C: the overlay manager ends */

/* ---- the overlay manager's setjmp() and longjmp() */
typedef struct {
	int frame, bp, ip, cs, di, ds, si;
} taskState;
int far pascal saveFrame(taskState *state);		/* 0, and later the value of jumpFrame() */
void far pascal jumpFrame(taskState *state, int value);

#endif
