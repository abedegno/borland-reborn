/* tprof: seg003 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg003 */
/* tprofw bc30: seg008_0000 */
/* TIMES.C: times and percentages as text, the order of far arrays, and the windows for a program that has been loaded */
#include "AREAS.H"
#include "AREAWIN.H"
#include "CLIB.H"
#include "CODEWIN.H"
#include "CONFIG.H"
#ifdef BC30
#include "COVERAGE.H"
#endif
#include "FILES.H"
#include "KEYS.H"
#include "LOADPROG.H"
#include "MODWIN.H"
#include "PROFWIN.H"
#include "SCREEN.H"
#include "TIMES.H"
#include "TOOLS.H"

#define TIMER_HERTZ	1193180L	/* ticks of the timer in a second */
#define TIME_DIGITS	5		/* in a time, if it has as many */

#define TIME_TOO_LONG	0xFFFFFFFFL	/* what a counter shows that has run over: ">" and the time */

/* match: the names of these have to give their order in memory */
unsigned elementBytes;			/* of the array that is put in order */
farComparison whichFirst;
#ifdef BC30
char clockText[16];
#else
char clockText[15];
#endif
char percentString[5];

static place newWindows = { 0, 1 };	/* the first window goes under the menu */

/* the windows when there is no configuration that has some: the source at AT, or a CPU window, and under it the profile */
static void far showUsualWindows(address *at)
{
	window *w;
	sourcePlace line;
	place half;

	placeCursor(&newWindows);
	if (PLACE_OF(at, &line) > 0 && !buildModuleWindow(-1, &line, 0) && waitAfterMessage == 1)
		readKey();
	if (!frontWindow)
		makeCpuWindow(at, 0, MIX_YES);
	w = frontWindow;
	half.column = 0;
	half.row = heightOf(&ownScreen) / 2 + 2;
	placeCursor(&half);
#ifdef BC30
	if (profileMode == MODE_COVERAGE)
		newCoverageWindow(0, -1);
	else
#endif
	newProfileWindow(0, 0, -1);
	bringToFront(w);
}

/* the windows for the program, after it has been loaded or for "Restore standard" */
void far pascal showNewProgram(int isNew)
{
	place cursor;
	address start;
	sourcePlace line;

	rectanglesGiven = 1;
	getPlace(&cursor);
	placeCursor(&origin);
	rectanglesGiven = 1;
	if (isNew)
		chooseFirstAreas();
	if (hasProgramName()) {
		start.segment = 0;
		programStartPlace(&start);
#ifdef BC30
		if (!isNew || !loadWindowsFromFile(0))
#else
		if (!loadWindowsFromFile(0))
#endif
			showUsualWindows(&start);
		else if (findKind(W_MODULE) && PLACE_OF(&start, &line) > 0 && !bringSourceLine(&line, 0) && waitAfterMessage == 1)
			readKey();
	} else
		hideCursor();
	if (programShown)
		moveCursor(&cursor);
	rectanglesGiven = 0;
}

/* ---- the order of far arrays */

static void far pascal swapElements(char far *a, char far *b)
{
	int left = elementBytes;
	int c;

	while (left > 0) {
		c = *a;
		*a = *b;
		*b = c;
		left--;
		a++;
		b++;
	}
}

#ifdef BC30
/* as qsort() of the library of 3.0: the elements that are equal to the first one are gathered at the beginning, and moved to the middle
   in the end */
static void near pascal sortPart(char far *array, unsigned count)
{
	char far *middle;
	char far *last;
	char far *behindEqual;
	char far *equal;
	char far *smaller;
	unsigned below;
	int order;

again:
	if (count <= 2) {
		if (count == 2) {
			if (whichFirst(array, last = array + elementBytes) > 0)
				swapElements(array, last);
		}
		return;
	}
	last = array + (count - 1) * elementBytes;
	middle = array + (count >> 1) * elementBytes;
	if (whichFirst(middle, last) > 0)
		swapElements(middle, last);
	if (whichFirst(middle, array) > 0)
		swapElements(middle, array);
	else if (whichFirst(array, last) > 0)
		swapElements(array, last);
	if (count == 3) {
		swapElements(array, middle);
		return;
	}
	middle = behindEqual = array + elementBytes;
	do {
		while ((order = whichFirst(middle, array)) <= 0) {
			if (order == 0) {
				swapElements(middle, behindEqual);
				behindEqual += elementBytes;
			}
			if (middle < last)
				middle += elementBytes;
			else
				goto divided;
		}
		while (middle < last) {
			if ((order = whichFirst(array, last)) < 0)
				last -= elementBytes;
			else {
				swapElements(middle, last);
				if (order != 0) {
					middle += elementBytes;
					last -= elementBytes;
				}
				break;
			}
		}
	} while (middle < last);
divided:
	if (whichFirst(middle, array) <= 0)
		middle = middle + elementBytes;
	smaller = middle - elementBytes;
	equal = array;
	while (equal < behindEqual && smaller >= behindEqual) {
		swapElements(equal, smaller);
		equal += elementBytes;
		smaller -= elementBytes;
	}
	below = (middle - behindEqual) / elementBytes;
	count = (array + count * elementBytes - middle) / elementBytes;
	if (count < below) {
		sortPart(middle, count);
		count = below;
	} else {
		sortPart(array, below);
		array = middle;
	}
	goto again;
}
#else
/* as qsort() of the library. bug (read, not run): the case of two elements is never reached, as `< 2' should be `<= 2'; they
   go the long way */
static void near pascal sortPart(char far *array, unsigned count)
{
	char far *middle;
	char far *last;
	unsigned below;

again:
	if (count < 2) {
		if (count == 2) {
			if (whichFirst(array, last = array + elementBytes) > 0)
				swapElements(array, last);
		}
		return;
	}
	last = array + (count - 1) * elementBytes;
	middle = array + (count >> 1) * elementBytes;
	if (whichFirst(middle, last) > 0)
		swapElements(middle, last);
	if (whichFirst(middle, array) > 0)
		swapElements(middle, array);
	else if (whichFirst(array, last) > 0)
		swapElements(array, last);
	if (count == 3) {
		swapElements(array, middle);
		return;
	}
	middle = array + elementBytes;
	do {
		while (whichFirst(middle, array) < 0) {
			if (middle >= last)
				goto divided;
			middle += elementBytes;
		}
		while (middle < last) {
			if (whichFirst(array, last) <= 0)
				last -= elementBytes;
			else {
				swapElements(middle, last);
				middle += elementBytes;
				last -= elementBytes;
				break;
			}
		}
	} while (middle < last);
divided:
	if (whichFirst(middle, array) < 0)
		swapElements(middle, array);
	below = (middle - array) / elementBytes;
	if ((count -= below) != 0)
		sortPart(middle, count);
	count = below;
	goto again;
}
#endif

void far pascal farQuickSort(void far *array, int count, int size, farComparison compare)
{
	if ((elementBytes = size) != 0) {
		whichFirst = compare;
		sortPart(array, count);
	}
}

int far pascal compareFarAddresses(address far *a, address far *b)
{
	int difference;

	return (difference = a->segment - b->segment) != 0 ? difference : a->offset - b->offset;
}

char * far pascal newNameWith(char *extension)
{
	char *name;
	char *new;

	if (hasProgramName())
		name = nameIn(programPath());
	else
		name = "tp";
	new = newZeroed(strlen(name) + 5);
	if (new) {
		strcpy(new, name);
		changeExt(new, extension);
	}
	return new;
}

/* ---- numbers as text */

char * far percentage(unsigned long part, unsigned long whole)
{
	unsigned percent;

	percentString[0] = ' ';
	percentString[1] = ' ';
	if (!whole)
		percentString[2] = '0';
	else {
		if (whole > 0x1000000L)
			percent = (part >> 16) * 100 / (whole >> 16);
		else
			percent = part * 100 / whole;
		if (!percent && part) {
			percentString[1] = '<';
			percentString[2] = '1';
		} else
			sprintf(percentString, "%3d", percent);
	}
	percentString[3] = '%';
	return percentString;
}

void far fillText(char *to, char c, int n)
{
	if (n > 0)
		while (n--)
			*to++ = c;
	*to = 0;
}

char * far longTimeText(unsigned long time, int places)
{
	unsigned long second;
	unsigned number;
	unsigned long smallest;		/* a time below half of the last digit is not worth another one */
	unsigned digits;
	char *p;

	second = profileMode ? (unsigned)ticksPerSecond : TIMER_HERTZ;
	number = time / second;
	smallest = second;
	if (number < 0) {		/* match: never true, for it is unsigned */
		number = 0;
		time = 0;
	}
#ifdef BC30
	p = clockText;
	if (time == TIME_TOO_LONG)
		*p++ = '>';
	sprintf(p, "%d", number);
#else
	sprintf(clockText, "%d", number);
#endif
	digits = strlen(clockText);
	if (time) {
		if (!places)
			strcat(clockText, ".");
		else {
			p = clockText + digits - 1;
			p[2] = 0;
			while (places--)
				if (p >= clockText) {
					p[1] = p[0];
					*p = '.';
					p--;
				} else {
					movmem(p + 2, p + 3, ++digits);
					p[2] = '0';
				}
		}
		if (digits < TIME_DIGITS)
#ifdef BC30
			for (;;) {
				smallest /= 10;
				number = (time = time % second * 10) / second;
				sprintf(clockText + strlen(clockText), "%d", number);
				if (smallest < 5 || !time || ++digits >= TIME_DIGITS)
					break;
			}
#else
			do {
				smallest /= 10;
				number = (time = time % second * 10) / second;
				sprintf(clockText + strlen(clockText), "%d", number);
			} while (smallest >= 5 && time && ++digits < TIME_DIGITS);
#endif
	}
	strcat(clockText, " sec");
	return clockText;
}

char * far timeText(unsigned long time)
{
	return longTimeText(time, 0);
}
