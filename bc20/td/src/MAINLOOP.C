/* target: ovr103 */
/* opts: -mm -O -d -Y -Z */
/* MAINLOOP.C: waits for keys and the mouse, and gives what comes to the menus and to the current window; and the menu
   line */
#include "B2.H"
#include "B4.H"
#include "C5.H"

extern struct hints mainHints;		/* 1FE4h */
extern char startingUp;			/* the screen has not been drawn yet */
extern char ctrlBreakHit, breakWanted;
extern char configurationRead;		/* 9730h: 0: the name of the configuration file was no good */
extern char ctrlShortcuts;		/* 2D22h: an option: Ctrl and a letter choose from the local menu */

int far upperCase(int c);
int far hasProgramName(void);
void far takeScreenBack(void);
void far flushKeysIfNeeded(void);	/* KEYLOG.C */
void far pascal sayWhatFailed(int number);	/* LOADUI.C */
#define BAD_CONFIGURATION 30		/* messages */

#define HELP_NO_WINDOW	2		/* number of a help text */

char scrolling;				/* the mouse is held at the edge of a pane, and the pane has scrolled already */

#define PANE(w)		((pane *)listItem((w)->panes, (w)->pane))

#define BAR_WIDTH	68		/* columns for the menu line's items */

static int near openMainMenu(void)
{
	menuCommand command;
	rectangle line;
	register int result;

	line.left = line.top = line.bottom = 0;
	line.right = BAR_WIDTH;
	tellPane(PS_LEAVE);
	if ((command = pickItem(mainMenu, &line)) == 0)
		result = 1;
	else
		result = runCommand(command);
	menusOpen = 0;
	tellPane(PS_ENTER);
	return result;
}

/* the number of the menu, from 1 on, whose title is at E; else 0 */
static int near pascal menuUnder(register mouseEvent *e)
{
	int width;
	int length;
	int n;
	int at;
	int gap;
	register menuItem *item;

	if (e->at.row == 0) {
		width = BAR_WIDTH - 1;
		at = gap = itemSpacing(mainMenu, width);
		n = 0;
		for (item = mainMenu->items; item->text; item++, n++) {
			length = strlen(item->text);
			if (at - 1 <= e->at.column && e->at.column <= at + length)
				return n + 1;
			at += length + gap;
		}
	}
	return 0;
}

static void near openPopupNow(void)
{
	register window *w;

	if ((w = currentWindow) != 0 && !(w->flags & WF_ICON))
		runLocalMenu();
	else
		shortBeep();
}

/* the item of M with the letter C, which is a capital; or -1 */
static int near pascal itemWithLetter(register menu *m, int c)
{
	register int n;

	for (n = 0; m->items[n].text; n++)
		if (upperCase(m->items[n].key) == c && !(m->items[n].flags & MF_DISABLED))
			return n;
	return -1;
}

static int near pascal isCtrlLetter(register int key)
{
	return key >= 1 && key <= 26;
}

/* the first two columns of the source, where a click sets a breakpoint */
#define EDGE		2
static int near pascal isOnEdge(register mouseEvent *e)
{
	if (currentWindow && !(currentWindow->flags & WF_ICON)
	&& (currentWindow->kind == W_MODULE || currentWindow->kind == W_CPU && currentWindow->pane == 1)
	&& isInside(&currentWindow->inside, &e->at))
		return e->at.column - currentWindow->inside.left < EDGE;
	return 0;
}

#define BREAKPOINT_POINTER	0xF	/* the character for setPointer() */

/* the symbols at the right end of the frame's top line: "[" up arrow, down arrow "]", or only one of them */
#define ON_SECOND_ARROW	((w->flags & (WF_ICON | WF_NOZOOM)) || width == 6 && between(e->at.column, w->frame.right - 4, w->frame.right - 2))
#define ON_CLOSE_BOX	between(e->at.column, w->frame.left + 2, w->frame.left + 4)
/* the frame can be dragged at the top and the left; elsewhere it changes its size */
#define DRAGS_SIZE	(e->at.row != w->frame.top && e->at.column != w->frame.left)

void far mainLoop(void)
{
	window *current;
	int key;
	int pointer;
	int openBar = 0;
	menu *local;
	int typedKey;
	char typed;

	breakWanted = 0;
	if (startingUp) {
		takeScreenBack();
		tellPane(PS_ENTER);
		if (hasProgramName())
			startingUp = 0;
	}
	if (!configurationRead) {
		register int shown;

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
				if (currentWindow)
					runLocalMenu();
				else
					shortBeep();
			} else if (hotKey)
				doHotKey(0);
		}
		if (!currentWindow && !menuIsWanted()) {
			helpNumber = HELP_NO_WINDOW;
			hideCursor();
			openBar = 1;
			continue;
		}
		flushKeysIfNeeded();
		while ((key = keyWaits()) == 0) {
			register mouseEvent *e;
			register window *w;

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
						mainMenu->selected = hit - 1;
						openMainMenu();
					} else
						waitForRelease();
					continue;
				}
				if ((w = windowAtPlace(&e->at)) != 0 && w == currentWindow) {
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
						waitTicks(scrolling ? 1 : 4);
						scrolling = 1;
						continue;
					}
					if ((key = keyLeftRight(e, w)) != 0) {
						keyToWindow(key);
						waitTicks(scrolling ? 1 : 4);
						scrolling = 1;
						continue;
					}
					if (isWithin(w, &e->at)) {
						int line;
						int onEdge;
						place at;

						line = paneAt(w, &e->at, changed & ME_LEFT_DOWN);
						onEdge = isOnEdge(e);
						if (line >= 0) {
							if (changed & ~ME_MOVED) {
								at = e->at;
								if (onEdge)
									at.column = currentWindow->inside.left + EDGE;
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
							int stillThere;

							width = w->flags & (WF_ZOOMED | WF_ICON | WF_NOZOOM) ? 3 : 6;
							onSecond = ON_SECOND_ARROW;
							if (between(e->at.column, w->frame.right - width - 1, w->frame.right - 2)) {
								if (isPress(e)) {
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
									if (!currentWindow)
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
			if (!currentWindow || (currentWindow->flags & WF_ICON))
				helpNumber = HELP_NO_WINDOW;
			else
				helpNumber = PANE(currentWindow)->type.help;
		}
		if (!currentWindow) {
			hideCursor();
			if ((key = readKey()) == K_MENU)
				continue;
			errorBeep();
			continue;
		}
		current = currentWindow;
		helpNumber = PANE(current)->type.help;
		local = !(current->flags & WF_ICON) ? (menu *)PANE(current)->type.localMenu : 0;
		if (moveFreely(key)) {
			readKey();
			continue;
		}
		if ((key & 0xFF00) != 0x100 && (char)key >= ' ' && (char)key < 0x7F && local && local->typed) {
			typedKey = key;
			key = local->typed;
			typed++;
		}
		if (local && (typed || isCtrlLetter(key) && ctrlShortcuts)) {
			register int n;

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
			if (key != K_CTRL_Y) {
				errorBeep();
				continue;
			}
		} else if ((key = readKey()) == K_MENU)
			continue;
		if (!keyToWindow(key))
			errorBeep();
	}
}

/* draws everything anew, with the open menu and the open dialog. With HIDE the pane has lost the cursor */
void far pascal updateScreen(register int hide)
{
	place at;
	int menus;
	register int shown;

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

int far pascal lookUpMenu(register int letter)
{
	return itemWithLetter(mainMenu, letter);
}

int far mainMenuNumber(void)
{
	return mainMenu->selected;
}

void far pascal chooseMenu(register int n)
{
	mainMenu->selected = n;
}

int far nextMainMenu(void)
{
	return nextItem(mainMenu);
}

int far menuBefore(void)
{
	return previousItem(mainMenu);
}

#define STATE_WIDTH	11		/* columns at the right for drawState() */

/* the menu line, but only into the image of the screen */
void far drawKeyLine(void)
{
	menuItem *item;
	int *cells;
	rectangle line;
	int left;
	int gap;
	int colour;
	int length;
	register int *p;
	register unsigned char *s;

	line = ownScreen;
	line.bottom = line.top;
	line.right -= STATE_WIDTH;
	left = widthOf(&line);
	p = cells = newZeroed(left * sizeof(int));
	if (p) {
		colour = C_MENU;
		fillWords(p, CELL(colour, ' '), left);
		gap = itemSpacing(mainMenu, left - 2);
		left -= gap;
		item = mainMenu->items;
		while (item->text) {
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
