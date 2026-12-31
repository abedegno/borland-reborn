/* target: ovr103 */
/* tprof: ovr117 */
/* tdw: seg024_04DA */
/* td286: seg087 */
/* td286 bc30: seg091 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr126 */
/* tdw bc30: seg030_1202 */
/* tprofw bc30: seg030_0000 */
/* td bc30: ovr107 */
/* MAINLOOP.C: the main loop of the debugger, which waits for keys and the mouse and gives what comes to the menus and to the current
   window; the menu line; and updateScreen(), which draws everything anew */
#include "TOOLS.H"
#include "COMMANDS.H"
#include "KEYLOG.H"
#include "LOADPROG.H"
#include "CONFIG.H"
#include "MENUS.H"
#include "MESSAGES.H"

struct hints mainHints = { mainKeys, altKeys, ctrlHints, 0 };

#define HELP_NO_WINDOW	2		/* number of a help text */

static char scrolling;				/* the mouse is held at the edge of a pane, and the pane has scrolled already */
#ifdef BC30
char menuAtMouse;				/* the right button opens the local menu */
#endif

#define FIRST_WAIT	4		/* ticks before it scrolls again: after the first time, and after the others */
#define NEXT_WAIT	1

#define BAR_WIDTH	68		/* columns for the menu line's items */

/* ---- opening menus */

/* Show the menu line as a menu, and run the command that is chosen. The pane has no cursor while a menu is open.
   What it gives back, nobody looks at */
static int near openMainMenu(void)
{
	menuCommand command;
	rectangle line;
	int result;

	line.left = line.top = line.bottom = 0;
	line.right = BAR_WIDTH;
	tellPane(PS_LEAVE);
	if ((command = pickItem(menuBar, &line)) == 0)
		result = 1;
	else
		result = runCommand(command);
	menusOpen = 0;
	tellPane(PS_ENTER);
	return result;
}

/* the number of the menu, from 1 on, whose title is at E; else 0 */
static int near pascal menuUnder(mouseEvent *e)
{
#if defined(BC30) && !defined(TD286)
	menuItem MENU_FAR *item;
	int width;
	int length;
	int n;
	int at;
	int gap;
#else
	int width;
	int length;
	int n;
	int at;
	int gap;
	menuItem MENU_FAR *item;
#endif

	if (e->at.row == 0) {
		width = BY_VERSION(BAR_WIDTH - 1, BAR_WIDTH + 1);
		gap = itemSpacing(menuBar, width);
		at = gap;
		n = 0;
		for (item = menuBar->items; item->text; item++, n++) {
			length = strlen(item->text);
			if (at - 1 <= e->at.column && e->at.column <= at + length)
				return n + 1;
			at += length + gap;
		}
	}
	return 0;
}

/* the local menu, for the right button */
static void near openPopupNow(void)
{
	window *w;

	if ((w = frontWindow) != 0 && !(w->flags & WF_ICON))
#ifdef BC30
	{
		menuAtMouse = 1;
		runLocalMenu();
		menuAtMouse = 0;
	}
#else
		runLocalMenu();
#endif
	else
		shortBeep();
}

/* the item of M with the letter C, which is a capital; or -1 */
static int near pascal itemWithLetter(menu MENU_FAR *m, int c)
{
	int n;

	for (n = 0; m->items[n].text; n++)
		if (upperCase(m->items[n].key) == c && !(m->items[n].flags & MF_DISABLED))
			return n;
	return -1;
}

static int near pascal isCtrlLetter(int key)
{
	return key >= 1 && key <= 26;
}

/* ---- the main loop */

/* the first columns of the source, where a click sets a breakpoint, or in Turbo Profiler an area */
#ifdef PROFILER
#define EDGE		3
#ifdef BC30
#define HAS_EDGE(w)	((w)->kind == W_MODULE || (w)->kind == W_CPU)
#define CPU_EDGE	2
#else
#define HAS_EDGE(w)	((w)->kind == W_MODULE)
#endif
#else
#define EDGE		2
#define HAS_EDGE(w)	((w)->kind == W_MODULE || (w)->kind == W_CPU && (w)->pane == 1)
#endif
static int near pascal isOnEdge(mouseEvent *e)
{
#if defined(PROFILER) && defined(BC30)
	int edge = frontWindow->kind == W_MODULE ? EDGE : CPU_EDGE;	/* bug (read, not run): also when there is no window */
#else
#define edge	EDGE
#endif

	if (frontWindow && !(frontWindow->flags & WF_ICON)
	&& HAS_EDGE(frontWindow)
	&& isInside(&frontWindow->inside, &e->at))
		return e->at.column - frontWindow->inside.left < edge;
	return 0;
}

#define BREAKPOINT_POINTER	0xF	/* the character for setPointer() */

/* the symbols at the right end of the frame's top line: "[" up arrow, down arrow "]", or only one of them */
#define ONE_ARROW	3		/* columns */
#define TWO_ARROWS	6
#define ON_SECOND_ARROW	((w->flags & (WF_ICON | WF_NOZOOM)) || width == TWO_ARROWS && between(e->at.column, w->frame.right - 4, w->frame.right - 2))
#define ON_CLOSE_BOX	between(e->at.column, w->frame.left + 2, w->frame.left + 4)
/* the frame can be dragged at the top and the left; elsewhere it changes its size */
#define DRAGS_SIZE	(e->at.row != w->frame.top && e->at.column != w->frame.left)

/* It never comes back: leave() ends the debugger. Each time round it first opens the menu that was asked for. Then, until a key
   is there, it handles the mouse; and then the key: Shift and an arrow go to another pane, a character or a letter with Ctrl may
   choose from the local menu of the pane, and the window gets all others */
void far mainLoop(void)
{
	window *current;
	int key;
	int pointer;
	int openBar = 0;

	breakWanted = 0;
#if defined(TDW) || defined(TD286)
	ctrlBreakHit = 0;
#endif
	if (startingUp) {
		takeScreenBack();
		tellPane(PS_ENTER);
		if (hasProgramName())
			startingUp = 0;
#ifdef PROFILER
		else {
			openBar = 1;
#ifdef BC30
			showPointer();
#endif
			keyWaits();
		}
#endif
	}
	if (!configurationRead) {
		int shown;

		redrawOrShow();
		shown = hideCursor();
		sayWhatFailed(BAD_CONFIGURATION);
		setCursorShown(shown);
		configurationRead = 1;
	}
	setPointer(pointer = 0);
	showPointer();
	setHints(&mainHints);
	menusOpen = 0;
	worksOn = 0;
	for (;;) {
		menu MENU_FAR *local;
		int typedKey;
		char typed;

		typed = 0;
		if (openBar) {
			openBar = 0;
			openMenuBar();
		}
		scrolling = 0;
		ctrlBreakHit = 0;
		if (menuIsWanted()) {
			redrawOrShow();
			if (menuPressed())
				openMainMenu();
			else if (paneMenuAsked()) {
				if (frontWindow)
					runLocalMenu();
				else
					shortBeep();
			} else if (hotKey)
				doHotKey(0);
		}
		if (!frontWindow && !menuIsWanted()) {
			helpId = HELP_NO_WINDOW;
			hideCursor();
			openBar = 1;
			continue;
		}
#ifndef PROFILER
		flushKeysIfNeeded();
#endif
		while ((key = keyWaits()) == 0) {
			mouseEvent *e;
			window *w;

			if (mousePresent && (e = nextMouseEvent()) != 0) {
				int hit;
				char bar;
				char changed;

				bar = 0;
				changed = e->changed;
				if (isOnEdge(e)) {
					if (pointer == 0)
						setPointer(pointer = BREAKPOINT_POINTER);
				} else if (pointer)
					setPointer(pointer = 0);
				if (e->at.row == 0 && isPress(e)) {
					if ((hit = menuUnder(e)) != 0 && (changed & ~ME_MOVED)) {
						menuBar->selected = hit - 1;
						openMainMenu();
					} else
						waitForRelease();
					continue;
				}
				if ((w = windowAtPlace(&e->at)) != 0 && w == frontWindow) {
					if (isPress(e)) {
						rectangle vertical, horizontal;

						barAreas(w, &vertical, &horizontal);
						if (isInside(&vertical, &e->at))
							bar = markLine(w, changed & ME_LEFT_DOWN ? BA_PRESSED : BA_HELD);
						else if (isInside(&horizontal, &e->at))
							bar = markLine(w, changed & ME_LEFT_DOWN ? BA_PRESSED_HORIZONTAL : BA_HELD_HORIZONTAL);
						e = lastMouseEvent();
						if (bar) {
							if (e && isPress(e))
								waitForRelease();
							continue;
						}
						changed = e->changed;
					}
					if ((key = keyAboveBelow(e, w)) != 0) {
						keyToWindow(key);
						waitTicks(scrolling ? NEXT_WAIT : FIRST_WAIT);
						scrolling = 1;
						continue;
					}
					if ((key = keyLeftRight(e, w)) != 0) {
						keyToWindow(key);
						waitTicks(scrolling ? NEXT_WAIT : FIRST_WAIT);
						scrolling = 1;
						continue;
					}
					if (isWithin(w, &e->at)) {
						int line;
						int onEdge;

						line = paneAt(w, &e->at, changed & ME_LEFT_DOWN);
						onEdge = isOnEdge(e);
						if (line >= 0) {
							/* from 3.0 on the right button leaves the cursor where it is */
							if (changed & ~BY_VERSION(ME_MOVED, (ME_MOVED | ME_RIGHT_DOWN))) {
								place at;

								at = e->at;
								if (onEdge)
									at.column = frontWindow->inside.left + EDGE;
								clickPlace(&at);
							} else if ((changed & ME_MOVED) && e->buttons)
								keyToWindow(line + K_MOUSE);
							if ((changed & ME_RIGHT_DOWN) && !onEdge)
								openPopupNow();
							else if (changed & ME_LEFT_DOWN)
								keyToWindow(K_CLICK);
						}
					} else {
						if (e->at.row == w->frame.top) {
							int width;
							int onSecond;

							width = w->flags & (WF_ZOOMED | WF_ICON | WF_NOZOOM) ? ONE_ARROW : TWO_ARROWS;
							onSecond = ON_SECOND_ARROW;
							if (between(e->at.column, w->frame.right - width - 1, w->frame.right - 2)) {
								if (isPress(e)) {
									int stillThere;

									waitForRelease();
									e = lastMouseEvent();
									stillThere = ON_SECOND_ARROW;
									if (stillThere != onSecond)
										continue;
								}
								if (isRelease(e)) {
									if (onSecond)
										toggleIcon(w);
									else
										fullOrNormal();
								}
								continue;
							}
							if (ON_CLOSE_BOX) {
								if (isPress(e)) {
									waitForRelease();
									e = lastMouseEvent();
									if (!ON_CLOSE_BOX)
										continue;
								}
								if (isRelease(e)) {
									leaveTiling(w);
									closeCurrent();
									if (!frontWindow)
										hideCursor();
								}
								continue;
							}
							if (between(e->at.column, w->frame.left + 6, w->frame.right - width - 2) && isDoubleClick(e)) {
								fullOrNormal();
								waitForRelease();
								continue;
							}
						}
						if ((changed & ME_LEFT_DOWN) && !dragging)
							moveOrResize(DRAGS_SIZE);
					}
				} else if (w && isPress(e)) {
					bringToFront(w);
					if (isWithin(w, &e->at)) {
						putBackEvent(e);
						clickPlace(&e->at);
					} else if ((changed & ME_LEFT_DOWN) && !dragging)
						moveOrResize(DRAGS_SIZE);
				}
			}
			if (!frontWindow || (frontWindow->flags & WF_ICON))
				helpId = HELP_NO_WINDOW;
			else
				helpId = PANE(frontWindow)->type.help;
		}
		if (!frontWindow) {
			hideCursor();
			if ((key = readKey()) != K_MENU)
				errorBeep();
			continue;
		}
		current = frontWindow;
		helpId = PANE(current)->type.help;
		local = !(current->flags & WF_ICON) ? (menu MENU_FAR *)PANE(current)->type.localMenu : 0;
		if (moveFreely(key)) {
			readKey();
			continue;
		}
		if (HAS_CHARACTER(key) && (char)key >= ' ' && (char)key < 0x7F && local && local->typed) {
			typedKey = key;
			key = local->typed;
			typed++;
		}
		if (local && (typed || isCtrlLetter(key) && ctrlShortcuts)) {
			int n;

			redrawOrShow();
			readKey();
			if ((n = itemWithLetter(local, key + '@')) != -1) {
				getPlace(&cursorInMenu);
				if (typed)
					waitingKey = typedKey;
				if (local->items[n].opensMenu)
					runMenu(local->items[n].does.menu);
				else
					runCommand(local->items[n].does.command);
				waitingKey = 0;
				continue;
			}
#if defined(BC30) && !defined(TD286)
			if (key == K_CTRL_Y)
				goto toWindow;
			else {
				errorBeep();
				continue;
			}
		} else {
			if ((key = readKey()) == K_MENU)
				continue;
toWindow:
			if (!keyToWindow(key))
				errorBeep();
		}
#else
			if (key != K_CTRL_Y) {
				errorBeep();
				continue;
			}
		} else if ((key = readKey()) == K_MENU)
			continue;
		if (!keyToWindow(key))
			errorBeep();
		continue;
#endif
	}
}

/* ---- the screen and the menu line */

/* if something has changed, draws everything anew, with the open menu and the open dialog. With HIDE the pane has lost the cursor */
void far pascal updateScreen(int hide)
{
	place at;
	int shown;
	int menus;

	if (redraw && menusOpen < 3) {
		shown = cursorIsShown();
		menus = menusOpen;
		menusOpen = 0;
		getPlace(&at);
		if (dialogWindow)
			uncover(dialogWindow);
		if (menuWindow)
			uncover(menuWindow);
		redrawOrShow();
		if (hide) {
			tellPane(PS_LEAVE);
			hideCursor();
			placeCursor(&at);
		}
		menusOpen = menus;
		showNewWindow(menuWindow);
		showNewWindow(dialogWindow);
		setCursorShown(shown);
	}
}

int far pascal lookUpMenu(int letter)
{
	return itemWithLetter(menuBar, letter);
}

int far mainMenuNumber(void)
{
	return menuBar->selected;
}

void far pascal chooseMenu(int n)
{
	menuBar->selected = n;
}

int far nextMainMenu(void)
{
	return nextItem(menuBar);
}

int far menuBefore(void)
{
	return previousItem(menuBar);
}

#ifdef TD286
#undef register			/* match: here Turbo C 2.01 needs the keyword (README.md, `register') */
#endif
/* the menu line, but only into the image of the screen */
void far drawTopLine(void)
{
	menuItem MENU_FAR *item;
	int *cells;
	rectangle line;
	int left;
	int gap;
	register int *p;
	register unsigned char *s;

	line = ownScreen;
	line.bottom = line.top;
	line.right -= STATE_WIDTH;
	left = widthOf(&line);
	p = cells = newZeroed(left * sizeof(int));
	if (p) {
		int colour;

		colour = C_MENU;
		fillWords(p, CELL(colour, ' '), left);
		gap = itemSpacing(menuBar, left - BY_VERSION(2, 0));
		left -= gap;
		item = menuBar->items;
		while (item->text) {
			int length;

			s = (unsigned char *)item->text;
			length = strlen((char *)s);
			if (length > left)
				break;
			left -= length;
			p += gap;
			*p++ = CELLOF(C_MENU_LETTER, *s++);
			while (*s)
				*p++ = CELLOF(colour, *s++);
			item++;
			left -= gap;
		}
		drawPart(cells, &line);
		dispose(cells);
	}
}
