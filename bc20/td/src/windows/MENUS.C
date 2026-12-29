/* target: ovr076 */
/* tprof: ovr116 */
/* tdw: seg026_0000 */
/* opts: -mm -O -d -Y -Z */
/* MENUS.C: shows the menu line, the menus that hang from it and the local menus, lets the user pick a command with the keys or the
   mouse, and runs it. pickItem() does it for one menu, and calls itself for the menus that open from it. What another place wants of the
   menus, such as F10, waits in "requests" until the main loop or the open menu looks */
#include "MESSAGES.H"
#include "MOUSE.H"
#include "HINTTEXT.H"
#include "COMMANDS.H"

struct hints menuHints = { itemKeys, altKeys, menuCtrlHints, 0 };
struct hints noHints = { 0, 0, 0, 0 };	/* while a box with an error shows */
windowType menuType = { 0, SET_MENU, WB_NONE };
char ctrlKey[] = "Ctrl: A";
#define LETTER		6		/* where the letter is in it */

char lineHintText[81];
char barGap;				/* blanks between the items of the menu line */
hint commandHints[13];			/* made from a local menu; the last one stays 0 */
char menusOpen;
#ifdef INSTALLER
#define MAX_OPEN	10
#endif
char unreferencedInMenus;			/* nothing refers to it, but there was a variable of one byte here, as before menuWindow */
#ifdef INSTALLER
window *openWindows[MAX_OPEN];		/* the menus on the screen, the last one on top */
int depthTotal;				/* how many */
#endif
unsigned char openTheNext;			/* a menu of the menu line was open: with the next item its menu opens, too */
unsigned char requests;			/* MR_ */
#define MR_NUMBERED	1		/* open the menu wantedItem of the menu line */
#define MR_BAR		2		/* go to the menu line */
#define MR_LOCAL	4		/* open the local menu */
unsigned char wantedItem;
char spareInMenuCode;			/* nothing refers to this one either */
window *menuWindow;
int textShown;				/* HT_ */
window *worksOn;			/* the window that the next command gets, if not the current one */
place cursorInMenu;			/* where the cursor was when an item was chosen */

#ifdef INSTALLER
/* the "command" of a menu that was left with a click outside it: ends the menus, and with them the program */
int far leaveMenus(void)
{
	return 1;
}
#endif

/* the value of a menuItem.does.command that has nothing to do: the menus are only closed */
int far onlyClose(void)
{
	return 0;
}

hint * far menuCtrlHints(void)
{
	return ctrlKeys;
}

#define TEE_LEFT	0xC3		/* the ends of a line between items */
#define TEE_RIGHT	0xB4

/* draw M into the image of menuWindow. GAP: from one item to the next. Gives the column (or the row) of the selected item, or -1 */
static int near pascal drawMenu(menu *m, char gap)
{
	rectangle letterAt;
	place at;
	int n;
	int shown = -1;
	int width;
	char *along;
	int colour;
	char *text;
	int disabled;
	register menuItem *item;

	width = widthOf(&menuWindow->frame);
	colour = C_MENU;
	if (m->isBar) {
		along = &at.column;
		at.column = gap;
		menuWindow->attribute = colour;
		fillLine(menuWindow, 0, ' ');
	} else {
		along = &at.row;
		at.column = 1;
	}
	at.row = 0;
	for (n = 0, item = m->items; item->text; item++, *along += gap, n++) {
		text = item->text;
		disabled = item->flags & MF_DISABLED;
		if (shown == -1 && item[1].text == 0 && m->selected != NO_LINE)
			m->selected = n;
		menuWindow->attribute = m->selected == n ? (shown = *along, C_MENU_SELECTED) : disabled ? C_MENU_DISABLED : colour;
		if (!m->isBar)
			fillLine(menuWindow, at.row, ' ');
		else {
			place edge;

			edge = at;
			edge.column--;
			putCharacter(menuWindow, &edge, ' ');
			edge.column += strlen(text) + 1;
			putCharacter(menuWindow, &edge, ' ');
		}
		if (item->kind == MI_SETTING) {
			char *value;
			char *to;
			int length;

			value = (*item->setting)();
			to = strrchr(text, ' ');
			length = strlen(value);
			while (*++to)
				*to = ' ';
			strcpy(to - length, value);
		}
		putText(menuWindow, &at, text);
		if (!disabled) {
			char *letter;
			place end;

			if (item->flags & MF_ASKS) {
				end = at;
				end.column += strlen(item->text);
				putText(menuWindow, &end, "...");
			}
			if (item->flags & MF_ARROW) {
				end = at;
				end.column = width + end.column - 4;
				putText(menuWindow, &end, "\x10");		/* a triangle that points to the right */
			}
			if ((letter = strchr(item->text, item->key)) != 0) {
				FIRST(&letterAt) = WHOLE(at) + FIRST(&menuWindow->frame);
				letterAt.left += letter + !m->isBar - item->text;
				letterAt.top += !m->isBar;
				LAST(&letterAt) = FIRST(&letterAt);
				colourPart(areaAt(menuWindow->image), &menuWindow->frame, &letterAt,
					m->selected == n ? C_LETTER_SELECTED : C_MENU_LETTER);
			}
		}
		if (m->isBar)
			at.column += strlen(item->text);
		else if (item->lineBelow) {
			int far *cell;

			*along += gap;
			menuWindow->attribute = C_MENU;
			fillLine(menuWindow, at.row, horizontalLine);
			cell = (int far *)areaAt(menuWindow->image) + width * (at.row + 1);
			*cell = CELL(menuWindow->attribute, TEE_LEFT);
			cell += insideWidth(menuWindow) + 1;
			*cell = CELL(menuWindow->attribute, TEE_RIGHT);
		}
	}
	helpId = m->selected == NO_LINE ? 0 : m->items[m->selected].help;
	return shown;
}

/* select the item before, or the last one after the first; those that are disabled are passed over */
int far pascal previousItem(menu *m)
{
	register int n;

	n = m->selected;
	do {
		if (n == NO_LINE)
			n = 0;
		else if (n > 0)
			n--;
		else
			while (m->items[n + 1].text)
				n++;
		m->selected = n;
	} while (m->items[n].flags & MF_DISABLED);
	return m->selected;
}

int far pascal nextItem(register menu *m)
{
	register int n;

	n = m->selected;
	do {
		if (m->items[n + 1].text)
			n++;
		else
			n = 0;
		m->selected = n;
	} while (m->items[n].flags & MF_DISABLED);
	return m->selected;
}

#define MOST_GAP	3

/* the blanks between the items of a menu line of WIDTH columns: what is left is shared out, but no more than MOST_GAP each */
int far pascal itemSpacing(menu *m, int width)
{
	int used;
	char length;
	register menuItem *item;
	register int count;

	used = count = 1;
	for (item = m->items; item->text; item++, count++) {
		length = strlen(item->text) + 1;
		if (used + length > width)
			break;
		used += length;
	}
	return smaller((count + width - used) / count, MOST_GAP);
}

/* ---- what is wanted of the menus */
int far menuPressed(void)
{
	return requests & (MR_NUMBERED | MR_BAR);
}

int far paneMenuAsked(void)
{
	return requests & MR_LOCAL;
}

int far menuIsWanted(void)
{
	return requests & (MR_NUMBERED | MR_BAR | MR_LOCAL) || kindOfHotKey();
}

void far pascal openNumbered(register int n)
{
	requests = MR_NUMBERED;
	wantedItem = n;
}

/* explains an item, a dialog's item or a pane in the last line of the screen: text number N, HT_ */
void far setItemHint(register int n)
{
	textShown = n;
	hintText(lineHintText, n);
	itemKeys[0].key = lineHintText;
	itemKeys[0].text = 0;
	itemKeys[1].key = 0;
	hintsStale++;
	setHints(errorBoxRuns ? &noHints : &menuHints);
}

int far itemHint(void)
{
	return textShown;
}

/* LINE is only used for the menu line: the part of the screen that it takes. A menu that hangs from it gets the place of the
   cursor. Gives 0 when no command was chosen, and onlyClose when the menus go away for another reason */
menuCommand far pickItem(register menu *m, rectangle *line)
{
	hintTable oldHints;
	menuItem *item;
	rectangle frame;
	window *w;
	place before;
	place at;
	int key = 1;			/* 0: the cursor stays where it is, for the mouse */
	int i;
	char gap;
	char shown;
	char *along;
	char look;			/* the state of the mouse counts even when nothing has happened */
	int hadKey;
	int round = 0;			/* 1 before anything was done in the menu, then 2 */
	int waits = 0;			/* for the button to be released, at the end */
	mouseEvent last;
	register mouseEvent *e;

#ifndef INSTALLER
	if (m == windowMenu)
		addWindows(m->items);
#endif
	menusOpen++;
	getPlace(&before);
	shown = hideCursor();
	WHOLE(at) = 0;
	if (m->prepare) {
		int first;

		if ((first = (*m->prepare)(frontWindow)) != -1)
			m->selected = first;
	}
	if (m->isBar) {
		along = &at.column;
		frame = *line;
		frame.bottom = frame.top;
		barGap = gap = itemSpacing(m, widthOf(&frame) - 2);
		menuType.border = WB_NONE;
	} else {
		place size;
		int arrows = 0;

		along = &at.row;
		menuType.border = WB_SINGLE;
		gap = 1;
		FIRST(&frame) = WHOLE(before);
		frame.top++;
		if (frame.left && m->level == ML_PULLED)
			frame.left--;
		size.column = size.row = 0;
		for (item = m->items; item->text; item++, size.row++) {
			i = strlen(item->text);
			if (item->flags & MF_ASKS)
				i += 3;
			else if (item->flags & MF_ARROW)
				arrows = 1;
			if (size.column < i)
				size.column = i;
			if (item->lineBelow)
				size.row++;
		}
		if (arrows)
			size.column++;
		LAST(&frame) = FIRST(&frame) + WHOLE(size) + FRAME_EDGE;
		frame.right = frame.right + 2;
		keepInside(&frame);
	}
	if ((menuWindow = w = buildWindow(&frame, &menuType)) == 0)
		return 0;
#ifdef INSTALLER
	openWindows[depthTotal++] = w;
#endif
	oldHints = setHints(errorBoxRuns ? &noHints : &menuHints);
	if ((e = lastMouseEvent()) != 0 && (e->buttons & (MB_LEFT | MB_RIGHT)) && !isWithin(menuWindow, &e->at)) {
#ifdef INSTALLER
		m->selected = 0;
		look = 0;
#else
		m->selected = NO_LINE;
		look = 0;
#endif
	} else {
		if (m->selected == NO_LINE)
#ifdef INSTALLER
			m->selected = 0;
		look = menusOpen == 2 ? 0 : 1;
#else
			m->selected = 0;
		look = 1;
#endif
	}
	if (m->items[m->selected].flags & MF_DISABLED)
		nextItem(m);
again:
	{
		menuCommand command;

		if (round < 2)
			round++;
		*along = drawMenu(m, gap);
		hadKey = key;
		key = 0;
		if (((requests & MR_NUMBERED) || openTheNext) && m == menuBar && !kindOfHotKey()) {
			if (requests & MR_NUMBERED) {
				m->selected = wantedItem;
				*along = drawMenu(m, gap);
			}
			if (m->items[m->selected].opensMenu)
				key = K_ENTER;
		}
		requests = 0;
		setItemHint(m->selected == NO_LINE ? HT_NONE : m->items[m->selected].line);
		showWindow(menuWindow);
		if (hadKey)
			putCursor(menuWindow, *along, m->isBar);
		if (key == 0)
			for (;;) {
				place start;
				char buttons;
				char hitColumn;
				int column;
				int length;
				int down;
				menuItem *item;
				char isNew;

				if (keyWaits()) {
					key = readKey();
					break;
				}
				start = *(place *)&w->inside;
				if ((e = lastMouseEvent()) != 0)
					last = *e;
				else
					last.changed = 0;
				if ((e = nextMouseEvent()) == 0 && look == 0)
					continue;
				if (!e) {
					isNew = 0;
					e = lastMouseEvent();
				} else
					isNew = 1;
				buttons = e->buttons;
				down = (char)e->changed & (ME_MOVED | ME_DOWN);
				if (down || look) {
					int reach;
					int row;

					reach = look;
					look = 0;
					if (buttons || (e->changed & ~ME_MOVED)) {
						column = gap;
						if (isWithin(menuWindow, &e->at)) {
							row = e->at.row - start.row;
							i = 0;
							for (item = m->items; item->text; item++, i++) {
								if (!(item->flags & MF_DISABLED)) {
									if (m->isBar) {
										length = strlen(item->text);
										if (column - reach <= e->at.column && e->at.column < column + length + reach) {
											hitColumn = column;
											break;
										}
										column += length + gap;
									} else if (i == row)
										break;
									else if (item->lineBelow)
										i++;
								} else if (!m->isBar && item->lineBelow)
									i++;
							}
							if (item->text) {
								m->selected = item - m->items;
								if (m->isBar) {
									e->at.column = hitColumn;
									openNumbered(m->selected);
								}
								placeCursor(&e->at);
								if (isNew == 0)
									goto again;
								if (isRelease(e))
									goto chosen;
								goto again;
							}
						} else if (isPress(e)) {
							if ((e->changed & ME_LEFT_DOWN) && isInside(&menuWindow->frame, &e->at)
							&& !isWithin(menuWindow, &e->at) && !m->isBar) {
								moveOrResize(1);
								goto again;
							}
							if (e->at.row || m->isBar || m->level != ML_PULLED) {
#ifdef INSTALLER
								command = (menuCommand)leaveMenus;
								goto close;
#else
								if (!m->isBar && (menusOpen != 2 || m->level == ML_PULLED || e->at.row == 0)
								&& e->at.row != ownScreen.bottom)
									putBackEvent(e);
								else
									waits = 1;
								goto none;
#endif
							} else {
								down = 1;
								m->selected = NO_LINE;
							}
						}
						if (isNew && m->selected != NO_LINE) {
							m->selected = NO_LINE;
							goto again;
						}
					}
				}
#ifndef INSTALLER
				if (down && (buttons || isRelease(e)) && e->at.row == 0 && !m->isBar && m->level == ML_PULLED) {
					menu *bar;
					int number;

					bar = menuBar;
					column = barGap;
					i = 0;
					for (item = bar->items; item->text; item++, i++) {
						length = strlen(item->text);
						if (e->at.column >= column && e->at.column < column + length && !(item->flags & MF_DISABLED)) {
							if (mainMenuNumber() != (number = item - bar->items)) {
								command = (menuCommand)onlyClose;
								openNumbered(number);
								e->at.column = column;
								placeCursor(&e->at);
								goto close;
							}
							hitColumn = column;
							break;
						}
						column += length + barGap;
					}
					if (requests == MR_NUMBERED && m == menuBar)
						requests = 0;
				}
#endif
				if (isNew == 0)
					continue;
				if (isRelease(e)) {
					if (isWithin(menuWindow, &e->at)) {
						e->at.column = m->isBar ? hitColumn : start.column;
						placeCursor(&e->at);
						goto chosen;
					}
					if (e->at.row || m->isBar || m->level != ML_PULLED) {
#ifdef INSTALLER
						if (menusOpen == 2)
							continue;
#endif
						if (!m->isBar) {
							if (isPress(&last))
								continue;
							if (round == 1)
								continue;
						}
						if (!m->isBar || menusOpen == 2 && m->level != ML_PULLED && e->at.row != ownScreen.bottom)
							putBackEvent(e);
						goto none;
					} else {
						if (m->selected != NO_LINE)
							continue;
						m->selected = 0;
						goto again;
					}
				} else if (isPress(e))
					look = 1;
			}
		switch (key) {
		case K_CTRL_E:
		case K_UP:
			if (m->isBar) {
				shortBeep();
				goto again;
			}
			previousItem(m);
			goto again;
		case K_CTRL_X:
		case K_DOWN:
			if (m->isBar) {
				if (m->items[m->selected].opensMenu)
					goto chosen;
				shortBeep();
				goto again;
			}
			nextItem(m);
			goto again;
		case K_CTRL_D:
		case K_CTRL_S:
		case K_LEFT:
		case K_RIGHT:
			if (!m->isBar) {
				if (m->level == ML_PULLED) {
					requests = MR_NUMBERED;
					command = (menuCommand)onlyClose;
					if (key == K_LEFT || key == K_CTRL_S)
						wantedItem = menuBefore();
					else
						wantedItem = nextMainMenu();
					goto close;
				}
				shortBeep();
			} else if (key == K_LEFT || key == K_CTRL_S)
				previousItem(m);
			else
				nextItem(m);
			goto again;
		case K_CTRL_A:
		case K_HOME:
			m->selected = 0;
			if (m->items->flags & MF_DISABLED)
				nextItem(m);
			goto again;
		case K_CTRL_F:
		case K_END:
			while (m->items[m->selected + 1].text)
				m->selected++;
			if (m->items[m->selected].flags & MF_DISABLED)
				previousItem(m);
			goto again;
		default:
			i = -1;
			if (HAS_CHARACTER(key)) {
				key &= 0xFF;
				key = upperCase(key);
				for (i = 0; m->items[i].text; i++)
					if (upperCase(m->items[i].key) == key && !(m->items[i].flags & MF_DISABLED)) {
						m->selected = i;
						break;
					}
			}
			if (i == -1 || m->items[i].text == 0) {
				errorBeep();
				goto again;
			}
			*along = drawMenu(m, gap);
			showWindow(menuWindow);
			putCursor(menuWindow, *along, m->isBar);
		case K_ENTER:
		chosen:
			getPlace(&cursorInMenu);
			if (m->selected == NO_LINE)
				goto again;
			look = 1;
			command = 0;
			i = m->items[m->selected].kind;
			if (m->items[m->selected].opensMenu) {
				if (m->isBar)
					openTheNext = 1;
				command = pickItem(m->items[m->selected].does.menu, 0);
			} else if (i == MI_SETTING) {
				if (!(*(int (far *)(void))m->items[m->selected].does.command)()) {
					menuWindow = w;
					goto again;
				}
				command = (menuCommand)onlyClose;
			} else if (i == MI_ASKS) {
				place now;

				getPlace(&at);
				if ((*m->items[m->selected].does.command)(frontWindow))
					command = (menuCommand)onlyClose;
				getPlace(&now);
				if (WHOLE(now) != WHOLE(before) && WHOLE(now) != WHOLE(at))
					WHOLE(before) = WHOLE(now);
			} else
				command = m->items[m->selected].does.command;
			menuWindow = w;
			if (m == menuBar) {
				if (requests & MR_NUMBERED)
					goto again;
				if (requests & MR_BAR)
					command = 0;
			}
			if (i == MI_RUNS && !menuIsWanted()) {
				place now;

				getPlace(&at);
				runCommand(command);
				getPlace(&now);
				if (WHOLE(now) != WHOLE(before) && WHOLE(now) != WHOLE(at))
					WHOLE(before) = WHOLE(now);
				goto again;
			}
			if (!command && m != menuBar)
#ifdef INSTALLER
				if (menuIsWanted())
					goto close;
				else {
					frameWindow(menuWindow);
					goto again;
				}
#else
				if (menuIsWanted())
					goto close;
				else
					goto again;
#endif
			goto close;
		case K_ESC:
		none:
			command = 0;
		close:
			look = 1;
			if (m == menuBar && kindOfHotKey() == 1)
				goto again;
			if (requests != MR_NUMBERED)
				if (m->level == ML_PULLED && kindOfHotKey() != 1)
					openTheNext = 0;
				else if (m == menuBar) {
					openTheNext = 0;
					if (requests != MR_LOCAL)
						requests = 0;
				}
			disposeWindow(menuWindow);
#ifdef INSTALLER
			depthTotal--;
#endif
			menuWindow = 0;
			placeCursor(&before);
			setCursorShown(shown);
			setHints(oldHints);
			menusOpen--;
			if (waits)
				waitForRelease();
			return command;
		case K_MENU:
			if (m == menuBar) {
				if (kindOfHotKey() == 1) {
					toScreen(menuWindow->covered, &menuWindow->frame);
					doHotKey(&before);
					command = (menuCommand)onlyClose;
					goto close;
				}
				command = (menuCommand)onlyClose;
				goto close;
			} else {
				if (m == menuBar && !paneMenuAsked())	/* never true here: M is not menuBar */
					goto again;
				if (m->level == ML_PULLED && requests == MR_NUMBERED) {
					openTheNext = 0;
					if (mainMenuNumber() == wantedItem) {
						requests = 0;
						goto again;
					}
					chooseMenu(wantedItem);
				}
			}
			command = (menuCommand)onlyClose;
			goto close;
		}
	}
}

/* ---- what the next look at the menus will find: nothing, F10, or Alt-F10 */
void far closeMenu(void)
{
	requests = 0;
}

void far openMenuBar(void)
{
	requests = MR_BAR;
	openTheNext = 0;
}

void far openPopup(void)
{
	requests = MR_LOCAL;
	openTheNext = 0;
}

/* show M at the cursor and run the command that is chosen; its answer, or 0. Without a menu, nothing is wanted any more */
int far pascal runMenu(register menu *m)
{
	menuCommand command;
	int answer;

	if (!m)
		return openTheNext = requests = 0;
	menusOpen = 1;
	command = pickItem(m, 0);
	menusOpen = 0;
	answer = runCommand(command);
	requests = requests & ~MR_LOCAL;
	return answer;
}

/* run COMMAND, or nothing with 0, for the window worksOn or else the current one. It gets the cursor where it was in the menu. When it neither shows nor moves it, the cursor goes back */
int far pascal runCommand(menuCommand command)
{
#ifdef INSTALLER
	register int answer = 0;

	if (command)
		if (worksOn) {
			answer = (*command)(worksOn);
			worksOn = 0;
		} else
			answer = (*command)(frontWindow);
#else
	place before;
	place now;
	place was;
	register int answer = 0;
	register int shown;

	if (command) {
		shown = hideCursor();
		was = cursorInMenu;
		getPlace(&before);
		placeCursor(&cursorInMenu);
		if (worksOn) {
			answer = (*command)(worksOn);
			worksOn = 0;
		} else
			answer = (*command)(frontWindow);
		getPlace(&now);
		if (!cursorIsShown() && WHOLE(now) == WHOLE(was)) {
			placeCursor(&before);
			setCursorShown(shown);
		}
	}
#endif
	return answer;
}

#define LETTER_HINTS	12			/* as many as commandHints[] has room for */
#define CTRL(letter)	((letter) - '@')	/* the key with Ctrl */

/* the hints while Ctrl is down: the letters of the current pane's local menu, each with the first word of its item; when Ctrl and a
   letter are other keys (ctrlShortcuts 0), the ones that work everywhere */
hint * far ctrlHints(void)
{
	window *w;
	menu *local;
	char *key;
	char *to;
	char text[20];
	register int i;
	register char *s;

	if (ctrlShortcuts) {
		if ((w = frontWindow) != 0) {
			local = (menu *)PANE(w)->type.localMenu;
			key = ctrlKey;
			for (i = 0; i < LETTER_HINTS; i++) {
				dispose(commandHints[i].key);
				dispose(commandHints[i].text);
			}
			setmem(commandHints, LETTER_HINTS * sizeof(hint), 0);
			if (!local || !local->items)
				return 0;
			for (i = 0; i < LETTER_HINTS; i++) {
				to = text;
				if ((s = local->items[i].text) == 0)
					break;
				ctrlKey[LETTER] = *s;
				if (i > 0)
					key = &ctrlKey[LETTER];
				while (*s && *s != ' ' && *s != '.')
					*to++ = *s++;
				*to = 0;
				commandHints[i].key = copyText(key);
				commandHints[i].text = copyText(text);
				commandHints[i].code = CTRL(ctrlKey[LETTER]);
			}
			return commandHints;
		}
		return 0;
	}
	return ctrlKeys;
}

#ifdef INSTALLER
/* after the colours have changed: the desktop and the open menus again */
void far redrawMenus(void)
{
	register int i;

	clearDesktop();
	showWindowsArea();
	for (i = 0; i < depthTotal; i++)
		showNewWindow(openWindows[i]);
}
#endif
