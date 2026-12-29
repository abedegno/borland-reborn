/* opts: -mm -O -d */
/*
 * For every module, how many records it has in each segment.
 */
#include <mem.h>
#include "TDCONVRT.H"

#define MORE	4		/* lists and counts are allocated so many at a time */

unsigned numberOfLists;
struct LIST *lists;

/* room for MORE lists */
static void growLists(void)
{
	if (numberOfLists == 0)
		lists = allocate(MORE * sizeof *lists);
	else
		lists = resize(lists, numberOfLists * sizeof *lists, (numberOfLists + MORE) * sizeof *lists);
	if (lists == 0)
		fatal(noMemory);
}

/* an empty list, which has only the record that ends it */
void initList(register struct LIST *list)
{
	release(list->counts);
	list->counts = allocate(MORE * sizeof *list->counts);
	list->n = 1;
	list->counts->segment = LAST_SEGMENT;
}

/* one more list. All lists may move, so a pointer to an older one is not valid after this */
struct LIST *newList(void)
{
	register struct LIST *list;

	if (numberOfLists % MORE == 0)
		growLists();
	initList(list = &lists[numberOfLists++]);
	return list;
}

/* room for MORE counts in a list */
static void growList(register struct LIST *list)
{
	list->counts = resize(list->counts, list->n * sizeof *list->counts,
		(list->n + MORE) * sizeof *list->counts);
}

/* one more record in SEGMENT. The list is in the order of the segments. */
void countRecord(register struct LIST *list, unsigned segment)
{
	register struct COUNT *count;
	int i;

	i = 0;
	if (list->n && list->n % MORE == 0)
		growList(list);
	for (count = list->counts; count->segment < segment; count++)
		i++;
	if (count->segment != segment) {
		movmem(count, count + 1, (list->n - i) * sizeof *count);
		count->segment = segment;
		count->n = 1;
		count->used = 0;
		list->n++;
	} else
		count->n++;
}

/* the records in all segments of a list */
int totalOf(register struct LIST *list)
{
	register struct COUNT *count;
	int i;
	int total;

	total = 0;
	for (count = list->counts, i = list->n; i > 0; i--, count++)
		total = total + count->n;
	return total;
}
