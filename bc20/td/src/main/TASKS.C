/* target: seg027 */
/* tprof: seg038 */
/* tdw: seg004_182C */
/* td286: seg022 */
/* td286 bc30: seg023 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg045 */
/* tdw bc30: seg005_19D4 */
/* tprofw bc30: seg035_0000 */
/* td bc30: seg027 */
/* TASKS.C: tasks that work while the debugger waits for a key. The only one is the sorting of the symbol table. The overlay
   manager makes the switches: its task 0 is the debugger itself, and each other one has a stack in the near heap.
   Turbo Debugger for Windows and TD286.EXE have no overlay manager, and switch with setjmp() and longjmp() between the
   debugger's stack and the task's */
#if defined(TDW) || defined(TD286)
#include <dos.h>
#endif
#include "MEMORY.H"
#include "LISTS.H"
#include "TASKS.H"

typedef struct {
	taskState state;		/* where it goes on. Only TDW.EXE and TD286.EXE use it: the overlay manager keeps its own */
	void *stack;
	int number;			/* the overlay manager's; TDW.EXE and TD286.EXE count them themselves */
} task;

#define MOST_TASKS	8

static int turn = 0;			/* the task in the list that ran last */
static list *tasks = 0;
static char inTask = 0;			/* a task runs. Only TDW.EXE and TD286.EXE ask */
#if defined(TDW) || defined(TD286)
#if defined(TDW) && !defined(PROFILER)
char unusedInTasks;			/* nothing refers to it. That it belongs to this file is a guess */
#endif
static int nextNumber = 1;		/* for the next new task */

static taskState debugger;		/* where the debugger goes on when a task pauses or ends */
#else
static int ending = 0;			/* the number of a task that is to be removed */
#endif

void far startTasks(void)
{
	tasks = newList(0);
}

/* begin a task: it runs RUN at once until it calls pauseTask(). The result is its number, or -2 with too many tasks or
   -1 without memory for its stack */
int far newTask(void (far *run)(void), int stackSize)
{
	task *t;

	if (taskCount() >= MOST_TASKS)
		return -2;
	t = newZeroed(sizeof(task));
	if ((t->stack = newZeroed(stackSize)) == 0) {
		dispose(t);
		return -1;
	}
	addItem(tasks, t);
	turn = taskCount();
#if defined(TDW) || defined(TD286)
	t->number = nextNumber++;
	/* as if the task had called setjmp() at its first instruction, on its own stack */
	t->state.sp = (unsigned)t->stack + stackSize;
	t->state.ss = _DS;
	t->state.flags = _FLAGS;
	t->state.es = _ES;
	t->state.bp = _BP;
	t->state.ip = FP_OFF(run);
	t->state.cs = FP_SEG(run);
	t->state.di = 0;
	t->state.si = 0;
	t->state.ds = _DS;
	if (setjmp(&debugger) == 0) {
		inTask++;
		longjmp(&t->state, 1);
	}
#else
#ifdef BC30
	taskSwitch(t->number = taskCreate(run, t->stack, stackSize));
#else
	t->number = taskCreate(run, t->stack, stackSize);
	taskSwitch(t->number);
#endif
#endif
	inTask = 0;
	return t->number;
}

/* replaces the number of a task in *NUMBER by its place in the list */
int far findTask(task *t, int *number, int place)
{
	if (t->number == *number) {
		*number = place;
		return 0;
	}
	return 1;
}

#if defined(TDW) || defined(TD286)
/* end a task; 0 is for the task that calls this.
   bug (read, not run): a task that ends itself gives its own stack back, and runs on it until longjmp() has left it */
void far endTask(int number)
{
	if (number == 0)
		number = ((task *)listItem(tasks, turn))->number;
	if (!forEach(tasks, (visitor)findTask, &number)) {
		dispose(((task *)listItem(tasks, number))->stack);
		removeRange(tasks, number, 1, 1);
	}
	if (inTask)
		longjmp(&debugger, 1);
}

/* let the next task run until it pauses */
void far nextTask(void)
{
	int n;

	if ((n = taskCount()) > 0) {
		if (++turn > n)
			turn = 1;
		if (setjmp(&debugger) == 0) {
			inTask++;
			longjmp(&((task *)listItem(tasks, turn))->state, 1);
		}
		inTask = 0;
	}
}

/* called by a task: back to the debugger */
void far pauseTask(void)
{
	task *t = listItem(tasks, turn);

	if (setjmp(&t->state) == 0)
		longjmp(&debugger, 1);
}
#else
/* end a task; 0 is for the task that calls this. It cannot free the stack that it runs on, so nextTask() does */
void far endTask(int number)
{
	if (number == 0) {
		ending = ((task *)listItem(tasks, turn))->number;
		taskSwitch(0);
	} else {
		ending = number;
		nextTask();
	}
}

/* remove the task that has ended, and let the next one run until it pauses */
void far nextTask(void)
{
	int n, number;

	if ((number = ending) != 0 && !forEach(tasks, (visitor)findTask, &ending)) {
		dispose(((task *)listItem(tasks, ending))->stack);
		removeRange(tasks, ending, 1, 1);
		taskRemove(number);
		ending = 0;
	}
	if ((n = taskCount()) > 0) {
		if (++turn > n)
			turn = 1;
		inTask++;
		taskSwitch(((task *)listItem(tasks, turn))->number);
		inTask = 0;
	}
}

/* called by a task: back to the debugger */
void far pauseTask(void)
{
	taskSwitch(0);
}
#endif

int far taskCount(void)
{
	return listCount(tasks);
}
