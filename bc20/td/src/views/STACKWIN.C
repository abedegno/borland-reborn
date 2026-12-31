/* target: ovr184 */
/* tdw: seg020_1C30 */
/* td286: seg065 */
/* td286 bc30: seg069 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr185 */
/* tdw bc30: seg025_0000 */
/* td bc30: ovr194 ovr195 */
/* STACKWIN.C: the Stack window, and the list of the active functions that it shows. The functions of the pane and of the
   list are in an overlay of their own */
#include "MENUS.H"
#include "HINTTEXT.H"
#include "WATCHES.H"
#include "MODWIN.H"
#include "STACKWIN.H"
#include "TEXTS.H"
#ifdef BC30
#include "CLIPBRD.H"
#include "MEMORY.H"
#include "SYMBOLS.H"
#ifndef TD286
#include "TOOLS.H"
#include "WINPROG.H"
#include "SYMLOAD.H"
#include "COMMANDS.H"
#endif
#endif

char staleStack;			/* stackCalls is not up to date */
static pairs *stackCalls;				/* the active functions: names, and activations */

extern menuItem MENU_FAR callItems[];
menu MENU_FAR callMenu = { callItems, 0, 0, 0, ML_FIRST, 0 };
menuItem MENU_FAR callItems[] = {
	{ inspectText, 'I', showCodeOfCall, 0, 0, BY_VERSION(240, 242), 0, 0, MI_CLOSES, HT_CALLS_SOURCE },
	{ "Locals", 'L', showLocalsOfCall, 0, 0, BY_VERSION(380, 391), 0, 0, MI_CLOSES, HT_CALLS_LOCALS },
	{ 0 }
};
#define STACK_HELP	BY_VERSION(138, 141)
paneType callsPane = { showActiveCalls, callStackKey, BY_VERSION(0, clipCalls), markCallLine, &callMenu, CLICK_AND_HELP(0, STACK_HELP) };
place leastStack = { 18, 6 }, usualStackSize = { 33, 7 };
windowType stackWindow = { &leastStack, SET_DATA, WB_SINGLE, addStackPane, disposeCallPane, W_STACK, sizeof(listPane *), STACK_HELP };

#ifndef TDW
#pragma codeseg CALLPANE_TEXT
#endif
void far showActiveCalls(window *w, int what)
{
	if (what == PS_DRAW)
		updateCalls();
	showList(w, *(listPane **)w->data, what);
}

int far markCallLine(window *w, int what)
{
	return markCurrentItem(w, *(listPane **)w->data, what, 0);
}

int far callStackKey(window *w, int key)
{
	listPane **l = w->data;

	if (key == K_ENTER) {
		showCodeOfCall(w);
		return 1;
	}
	return listKey(w, *l, key);
}

#ifdef BC30
/* line N of the list goes to the clipboard, as the address where that function runs */
int far copyCall(int n, listPane *l)
{
	clip *c;
	int line;
	activation *call;

	if ((c = newZeroed(sizeof(clip))) != 0) {
		line = l->line;
		l->line = n;
		if ((call = selectedValue(l)) != 0) {
			c->kind = CK_ADDRESS;
			c->of.place.at = call->at;
			c->of.place.nameKind = NAME_ANY;
			addToClipboard(c);
		} else
			dispose(c);
		l->line = line;
		return 1;
	}
	return 0;
}

/* the pane's function for the clipboard. Nothing can be pasted here */
void far clipCalls(window *w, int what)
{
	listPane **l = w->data;

	if (what == PC_COPY)
		forSelectedLines(w, *l, (int (far *)(int n, void *context))copyCall, *l);
}

#endif
void far disposeCallPane(window *w)
{
	listPane **l = w->data;

	if (w && l)
		dispose(*l);
}

void far addStackPane(window *w)
{
	addPane(w, 0, 0, &callsPane);
}

#ifndef TDW
#pragma codeseg
#endif
int far pascal callInStack(window *w, activation **to)
{
	listPane *l = *(listPane **)w->data;

	if (getSizeOfList(l) > 0) {
		*to = selectedValue(l);
		return 1;
	}
	return 0;
}

int far showCodeOfCall(window *w)
{
	activation *call;

	if (callInStack(w, &call)) {
		address at = call->at;

#if defined(BC30) && !defined(TD286)
		if (isWindows()) {			/* the function may be in a library, whose symbols have to be there then */
			int module = moduleOfSegment(at.segment);
			char *name = dllName(module);

			if (module > 0 && moduleHandle(module) != symbolsModuleHandle && hasSymbolFile(name))
				loadNewTable(name, 0);
		}
#endif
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
	window *w;

	if (!showKind(W_STACK)) {
		wanted = size ? size : &usualStackSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &stackWindow)) != 0) {
			listPane **l = w->data;

			staleStack = 1;
			if ((*l = buildListPane(0, stackCalls, LP_PAIRS)) == 0)
				return noRoomForWindow(w);
			redraw = 1;
			setCurrentTitle(w, stackTitle);
			addWindow(w);
		} else
			return 0;
	}
	return 1;
}

/* ---- the pane */
#ifndef TDW
#pragma codeseg CALLPANE_TEXT
#endif
/* a windowTest: the first Stack window is drawn again */
int far renewStack(window *w)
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

#ifndef TDW
#pragma codeseg
#endif
int far pascal placeOfCall(window *w, address *to)
{
	activation *call;

	if (callInStack(w, &call)) {
		*to = call->at;
		return 1;
	}
	return 0;
}

int far showLocalsOfCall(window *w)
{
	activation *call;

	if (callInStack(w, &call) && openVariableWindow(0)) {
		showLocalsAt(frontWindow, &call->at, call->bp, 1);
		changeOfKind(frontWindow, W_VARIABLES);
		return 1;
	}
	return 0;
}
