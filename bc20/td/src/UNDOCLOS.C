/* target: seg013 */
/* tprof: seg041 */
/* tdw: seg002_0356 */
/* opts: -mm -O -d -Y -Z */
/* UNDOCLOS.C: closing windows, and opening the last one closed again */
#include "WINDOWS.H"

/* take the current window off the screen, and make the next one that is on it the current one */
void far closeCurrent(void)
{
	register int n = 1;

	frontWindow->flags |= WF_CLOSED;
	forgetClosed();
	yieldNumber(closedWindow = frontWindow);
	do
		bringToFront(windowAt(windows->count - n));
	while ((frontWindow->flags & WF_CLOSED) && n++ < windows->count);
	if (frontWindow->flags & WF_CLOSED)
		frontWindow = 0;
}

/* 0 when there is none to reopen */
int far undoClose(void)
{
	register window *w;

	if (closedWindow) {
		w = closedWindow;
		closedWindow = 0;
		w->flags = w->flags & ~WF_CLOSED | WF_CHANGED;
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

#ifdef PROFILER
int far isShownOfKind(register window *w, register int kind)
{
	return w->kind == kind && !(w->flags & WF_CLOSED) && !(w->flags & WF_ICON);
}

/* as findKind(), but no window that is an icon */
window * far pascal openWindowOfKind(register int kind)
{
	return findWindow((windowTest)isShownOfKind, (void *)kind);
}
#endif
