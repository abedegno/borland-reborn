/* target: ovr184 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr185 */
/* STACKWIN.C: the Stack window, and the list of the active functions that it shows. The functions of the pane and of the
   list are in an overlay of their own, ovr185 */
#include "B2.H"
#include "B3.H"
#include "E1.H"
#include "A2.H"
#include "A4.H"
#include "E8.H"
#include "E3.H"
#include "D6.H"

int far pascal openVariableWindow(place *size);		/* VARWIN.C, as the next one */
void far pascal showLocalsAt(window *w, address *at, unsigned bp, char toLocals);

char staleStack;			/* stackCalls is not up to date */
pairs *stackCalls;

extern menuItem callItems[];
extern char inspectText[];
menu callMenu = { callItems, 0, 0, 0, ML_BAR, 0 };
menuItem callItems[] = {
	{ inspectText, 'I', showCodeOfCall, 0, 0, 240, 0, 0, MI_CLOSES, HT_CALLS_SOURCE },
	{ "Locals", 'L', showLocalsOfCall, 0, 0, 380, 0, 0, MI_CLOSES, HT_CALLS_LOCALS },
	{ 0 }
};
#define STACK_HELP	138
paneType callsPane = { showActiveCalls, callStackKey, 0, markCallLine, &callMenu, STACK_HELP };
place leastStack = { 18, 6 }, usualStackSize = { 33, 7 };
windowType stackWindow = { &leastStack, 3, WB_SINGLE, addStackPane, disposeCallPane, W_STACK, sizeof(listPane *), STACK_HELP };

int far pascal callInStack(window *w, register activation **to)
{
	register listPane *l = *(listPane **)w->data;

	if (lineCount(l) > 0) {
		*to = selectedValue(l);
		return 1;
	}
	return 0;
}

int far showCodeOfCall(register window *w)
{
	activation *call;
	address at;

	if (callInStack(w, &call)) {
		at = call->at;
		if (showCode(&at, 1))
			return 1;
	} else
		shortBeep();
	return 0;
}

int far pascal openStack(place *size)
{
	rectangle frame;
	place *wanted;
	register window *w;
	register listPane **l;

	if (!showKind(W_STACK)) {
		wanted = size ? size : &usualStackSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &stackWindow)) != 0) {
			l = w->data;
			staleStack = 1;
			if ((*l = newListPane(0, stackCalls, LP_PAIRS)) == 0)
				return noRoomForWindow(w);
			redraw = 1;
			setCurrentTitle(w, stackTitle);
			addWindow(w);
		} else
			return 0;
	}
	return 1;
}

int far pascal placeOfCall(register window *w, register address *to)
{
	activation *call;

	if (callInStack(w, &call)) {
		*to = call->at;
		return 1;
	}
	return 0;
}

int far showLocalsOfCall(register window *w)
{
	activation *call;

	if (callInStack(w, &call) && openVariableWindow(0)) {
		showLocalsAt(currentWindow, &call->at, call->bp, 1);
		changeOfKind(currentWindow, W_VARIABLES);
		return 1;
	}
	return 0;
}

/* ---- the pane */
#pragma codeseg CALLPANE_TEXT

void far showActiveCalls(register window *w, register int what)
{
	if (what == PS_DRAW)
		updateCalls();
	showList(w, *(listPane **)w->data, what);
}

int far markCallLine(register window *w, register int what)
{
	return markList(w, *(listPane **)w->data, what, 0);
}

int far callStackKey(register window *w, int key)
{
	listPane **l = w->data;

	if (key == K_ENTER) {
		showCodeOfCall(w);
		return 1;
	}
	return listKey(w, *l, key);
}

void far disposeCallPane(window *w)
{
	register listPane **l = w->data;

	if (w && l)
		dispose(*l);
}

void far addStackPane(register window *w)
{
	addPane(w, 0, 0, &callsPane);
}

int far renewStack(register window *w)
{
	if (w->kind == W_STACK) {
		updateCalls();
		changedKind(W_STACK);
		return 1;
	}
	return 0;
}

/* ---- the list */
void far updateCalls(void)
{
	if (staleStack) {
		activeCalls(stackCalls, &programAt, programBp);
		staleStack = 0;
	}
}

void far refreshStackWindows(void)
{
	findWindow((windowTest)renewStack, 0);
}

pairs * far callList(void)
{
	updateCalls();
	return stackCalls;
}

void far createCallList(void)
{
	stackCalls = newPairList(5);
}

void far dropHistory(void)
{
	emptyPairList(stackCalls);
}
#pragma codeseg
