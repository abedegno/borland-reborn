/* target: seg013 */
/* opts: -mm -O -d -Y -Z */
/* UNDOCLOS.C: closing windows, and opening the last one closed again */
#include "TD.H"

extern window *closedWindow;		/* the last one closed, or 0 */

/* take the current window off the screen, and make the next one that is on it the current one */
void far closeCurrent(void)
{
	register int n = 1;

	currentWindow->flags |= WF_CLOSED;
	forgetClosed();
	yieldNumber(closedWindow = currentWindow);
	do
		bringToFront(windowAt(windows->count - n));
	while ((currentWindow->flags & WF_CLOSED) && n++ < windows->count);
	if (currentWindow->flags & WF_CLOSED)
		currentWindow = 0;
}

/* 0 when there is none to reopen */
int far undoClose(void)
{
	register window *w;

	if (closedWindow) {
		w = closedWindow;
		closedWindow = 0;
		w->flags = w->flags & ~WF_CLOSED | WF_REOPENED;
		takeNumber(w);
		bringToFront(w);
		return 1;
	}
	return 0;
}

void far forgetClosed(void)
{
	if (closedWindow) {
		disposeWindow(closedWindow);
		closedWindow = 0;
	}
}

/* bring the window of KIND to the front, out of its icon if need be; 0 when there is none */
int far pascal showKind(int kind)
{
	register window *w;
	register int n;

	for (n = listCount(windows); n > 0; n--) {
		w = listItem(windows, n);
		if (w->kind == kind) {
			if (w->flags & WF_CLOSED)
				forgetClosed();
			else {
				if (w->flags & WF_ICON)
					toggleIcon(w);
				bringToFront(w);
				return 1;
			}
		}
	}
	return 0;
}

int far isOpenOfKind(register window *w, register int kind)
{
	return w->kind == kind && !(w->flags & WF_CLOSED);
}

window * far pascal findKind(register int kind)
{
	return findWindow((windowTest)isOpenOfKind, (void *)kind);
}
