/* target: seg013 */
/* tprof: seg041 */
/* opts: -mm -O -d -Y -Z */
/* UNDOCLOS.C: closes windows, and opens the last one closed again ("undo close"): a closed window stays in the list with WF_CLOSED until
   the next one is closed. And finds the window of a kind. Turbo Debugger for Windows
   has these functions at the beginning of ICONS.C */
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

/* open the window that was closed last again; 0 when there is none */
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

/* now the last closed window is really closed */
void far forgetClosed(void)
{
	if (closedWindow) {
		disposeWindow(closedWindow);
		closedWindow = 0;
	}
}

/* bring the window of KIND to the front, out of its icon if need be; 0 when there is none. One that was closed is given up, for the
   caller opens a new one */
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

/* for findWindow */
int far isOpenOfKind(register window *w, register int kind)
{
	return w->kind == kind && !(w->flags & WF_CLOSED);
}

/* the first window of KIND from the front, or 0 */
window * far pascal findKind(register int kind)
{
	return findWindow((windowTest)isOpenOfKind, (void *)kind);
}

#ifdef PROFILER
/* for findWindow */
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
