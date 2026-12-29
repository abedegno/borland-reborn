/* tprof: seg003 */
/* opts: -mm -O -d -Y -Z */
/* TIMES.C: times and percentages as text, the order of far arrays, and the windows for a program that has been loaded */
#include "CLIB.H"
#include "P2.H"
#include "SCREEN.H"
#include "FILES.H"
#include "KEYS.H"
#include "LOADPROG.H"
#include "CONFIG.H"
#include "MODWIN.H"

#define TIMER_HERTZ	1193180L	/* ticks of the timer in a second */
#define TIME_DIGITS	5		/* in a time, if it has as many */

/* the variables' names put them where the original has them */
char percentString[5];
char clockText[15];
unsigned elementBytes;			/* of the array that is put in order */
farComparison whichFirst;

extern char option2D25;			/* 5F3Fh: see KEYS.C of Turbo Debugger */

/* of other packages */
void far chooseFirstAreas(void);		/* loads the areas and statistics that belong to the program (inferred) */
void far pascal ovr085_1524(address *at, place *size, int what);	/* opens a CPU window */
int far pascal newProfileWindow(place *size, int number, int height);	/* the Execution Profile window */

static place newWindows = { 0, 1 };	/* the first window goes under the menu */

/* the windows when there is no configuration that has some: the source at AT, or a CPU window, and under it the profile */
static void far showUsualWindows(register address *at)
{
	sourcePlace line;
	place half;
	window *w;

	placeCursor(&newWindows);
	if (placeOf(at, &line) > 0 && !buildModuleWindow(-1, &line, 0) && option2D25 == 1)
		readKey();
	if (!currentWindow)
		ovr085_1524(at, 0, 1);
	w = currentWindow;
	half.column = 0;
	half.row = heightOf(&ownScreen) / 2 + 2;
	placeCursor(&half);
	newProfileWindow(0, 0, -1);
	bringToFront(w);
}

/* the windows for the program, after it has been loaded or for "Restore standard" */
void far pascal showNewProgram(register int isNew)
{
	place cursor;
	address start;
	sourcePlace line;

	placesGiven = 1;
	getPlace(&cursor);
	placeCursor(&origin);
	placesGiven = 1;
	if (isNew)
		chooseFirstAreas();
	if (hasProgramName()) {
		start.segment = 0;
		programStartPlace(&start);
		if (!loadWindowsFromFile(0))
			showUsualWindows(&start);
		else if (findKind(W_MODULE) && placeOf(&start, &line) > 0 && !findPlaceInModule(&line, 0) && option2D25 == 1)
			readKey();
	} else
		hideCursor();
	if (programShown)
		moveCursor(&cursor);
	placesGiven = 0;
}

/* ---- the order of far arrays */

static void far pascal swapElements(char far *a, char far *b)
{
	register int left = elementBytes;
	register int c;

	while (left > 0) {
		c = *a;
		*a = *b;
		*b = c;
		left--;
		a++;
		b++;
	}
}

/* as qsort() of the library. bug: the case of two elements is never reached (the library has `<= 2'); they go the long way (read) */
static void near pascal sortPart(char far *array, register unsigned count)
{
	char far *middle;
	char far *last;
	register unsigned below;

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

void far pascal farQuickSort(void far *array, register int count, register int size, farComparison compare)
{
	if ((elementBytes = size) != 0) {
		whichFirst = compare;
		sortPart(array, count);
	}
}

int far pascal compareFarAddresses(address far *a, address far *b)
{
	register int difference;

	return (difference = a->segment - b->segment) != 0 ? difference : a->offset - b->offset;
}

char * far pascal newNameWith(char *extension)
{
	register char *name;
	register char *new;

	if (hasProgramName())
		name = nameIn(programPath());
	else
		name = "tp";
	if ((new = newZeroed(strlen(name) + 5)) != 0) {
		strcpy(new, name);
		changeExt(new, extension);
	}
	return new;
}

/* ---- numbers as text */

char * far percentage(unsigned long part, unsigned long whole)
{
	register unsigned percent;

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

void far fillText(register char *to, register char c, register int n)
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
	register unsigned digits;
	register char *p;

	second = profileMode ? (unsigned)ticksPerSecond : TIMER_HERTZ;
	number = time / second;
	smallest = second;
	if (number < 0) {		/* match: never true, for it is unsigned */
		number = 0;
		time = 0;
	}
	sprintf(clockText, "%d", number);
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
			do {
				smallest /= 10;
				number = (time = time % second * 10) / second;
				sprintf(clockText + strlen(clockText), "%d", number);
			} while (smallest >= 5 && time && ++digits < TIME_DIGITS);
	}
	strcat(clockText, " sec");
	return clockText;
}

char * far timeText(unsigned long time)
{
	return longTimeText(time, 0);
}
