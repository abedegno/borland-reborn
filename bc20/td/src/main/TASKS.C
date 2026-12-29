/* target: seg027 */
/* tprof: seg038 */
/* opts: -mm -O -d -Y -Z */
/* TASKS.C: tasks that work while the debugger waits for a key. The only one is the sorting of the symbol table. The overlay
   manager makes the switches: its task 0 is the debugger itself, and each other one has a stack in the near heap */
#include "MEMORY.H"
#include "LISTS.H"
#include "TASKS.H"

typedef struct {
	int unused[7];			/* no code uses them */
	void *stack;
	int number;			/* the overlay manager's */
} task;

#define MOST_TASKS	8

static int turn = 0;			/* the task in the list that ran last */
static list *tasks = 0;
static char inTask = 0;			/* only set here */
static int ending = 0;			/* the number of a task that is to be removed */

void far startTasks(void)
{
	tasks = newList(0);
}

/* begin a task: it runs RUN at once until it calls pauseTask(). The result is its number, or -2 with too many tasks or
   -1 without memory for its stack */
int far newTask(void (far *run)(void), register int stackSize)
{
	register task *t;

	if (taskCount() >= MOST_TASKS)
		return -2;
	t = newZeroed(sizeof(task));
	if ((t->stack = newZeroed(stackSize)) == 0) {
		dispose(t);
		return -1;
	}
	addItem(tasks, t);
	turn = taskCount();
	t->number = taskCreate(run, t->stack, stackSize);
	taskSwitch(t->number);
	inTask = 0;
	return t->number;
}

/* replaces the number of a task in *NUMBER by its place in the list */
int far findTask(register task *t, register int *number, register int place)
{
	if (t->number == *number) {
		*number = place;
		return 0;
	}
	return 1;
}

/* end a task; 0 is for the task that calls this. It cannot free the stack that it runs on, so nextTask() does */
void far endTask(register int number)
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
	register int n, number;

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

int far taskCount(void)
{
	return listCount(tasks);
}
