/* target: ovr172 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 42 at 0000 */
/* opts in 3.0: -y */
/* MAINLOOP.C: gives the keyboard and the mouse to one part of the IDE after the other: the menus, the editor, or what
   another window shows (runMenusAndWindows()), and obeys the orders that the parts give back (doOrder()). Also here:
   which commands of the menus are possible, moving windows and changing their size, and the list of windows.

   A window's record moves when another window comes to the top; so most functions work on activeWindow, or look for the
   window again */
#include "VERSION.H"
#include "NAMES30.H"
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "CATCH.H"
#include "SCREEN.H"
#include "VIDEO.H"
#include "MOUSE.H"
#include "KEYS.H"
#include "EDITOR.H"
#include "IDEWIN.H"
#include "SAVEDWIN.H"
#include "USERSCR.H"
#include "INSPECT.H"
#include "MSGWIN.H"
#include "MESSAGE.H"
#include "HELPPAGE.H"
#include "NOTICE.H"
#include "TEXTS.H"
#include "SHORTNAM.H"
#include "PROJECT.H"
#include "PROJFILE.H"
#include "LOADPROG.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "DLGVARS.H"
#include "HELPNUMS.H"
#include "TRANSFER.H"
#include "DEBUGGER.H"
#include "IDEMAIN.H"
#include "MENUS.H"
#include "ENABLE.H"
#include "MENUCMDS.H"
#include "MAINLOOP.H"
#include "EDBUFFER.H"
#include "WATCH.H"
#include "PROJWIN.H"

#define MENU_BAR	1			/* its row */
#define LINE_SIZE	80
#define EMPTY_PLACE	5			/* column and row for an input that no menu opens (inferred) */
#define DRAWING_PAUSE	10			/* milliseconds */

extern int waitInRegisters(void);

static int selectedLine;			/* of the list of windows: 1 is the user's screen */
int saveProjectNow;			/* the boxes of the dialog Save */
int saveDesktopNow;
int saveEnvironmentNow;
#ifdef BC30
int frameMoving;
#endif

/* ---- the mouse */
/* the right button, where there is no text: what it means, but without a word */
static void near obeyWithoutText(int order)
{
	switch (order) {
		case SK_HELP_RIGHT_BUTTON:
			pushKey(command(SK_HELP_INDEX));
			break;
		case ORDER_EVALUATE_AT_MOUSE:
			pushKey(command(ORDER_EVALUATE_EMPTY));
			break;
		case ORDER_ADD_WATCH_AT_MOUSE:
			pushKey(command(ORDER_ADD_WATCH_EMPTY));
			break;
		case ORDER_INSPECT_AT_MOUSE:
			pushKey(command(ORDER_INSPECT_EMPTY));
			break;
#ifdef BC30
		case ORDER_FIND_AT_MOUSE:
			pushKey(command(ORDER_FIND));
			break;
		case ORDER_SEARCH_AGAIN_AT_MOUSE:
			pushKey(command(ORDER_SEARCH_AGAIN));
			break;
		case ORDER_REPLACE_AT_MOUSE:
			pushKey(command(ORDER_REPLACE));
			break;
#endif
	}
}

/* A button is down: PRESSED_OUTSIDE is the left one, the others are what the right one can mean. The window under the mouse
   gets the keyboard, and then the order once more; the menu bar opens a menu.
   bug (read, not run): the first record has the address 0, so when the help window is the one behind all others, a topic
   search there shows the index */
static int near pressMouse(int order)
{
	struct window near *help;
	unsigned n;
	int pressed;
	unsigned inside, page, at;
	register struct window near *w;

	page = pageAt(lastKey->at, &at);
	inside = insideOf(lastKey->at, page);
	pressed = order == PRESSED_OUTSIDE ? 1 : 0;
	if (ROW_OF(lastKey->at) == MENU_BAR && pressed) {
		allMoves = 1;
		return SK_MENU;
	}
	help = topOfKind(HELP_WINDOW);
	for (n = 0, w = 0; n < windowCount; n++, w++) {
		if (OF(w, page) == page) {
			if (OF(w, editor)) {
				EDITED_WINDOW = OF(w, editor);
				if (inside) {
					switch (order) {
						case SK_HELP_RIGHT_BUTTON:
						case ORDER_GO_TO_MOUSE:
						case ORDER_EVALUATE_AT_MOUSE:
						case ORDER_BREAKPOINT_AT_MOUSE:
						case ORDER_ADD_WATCH_AT_MOUSE:
						case ORDER_INSPECT_AT_MOUSE:
#ifdef BC30
						case ORDER_FIND_AT_MOUSE:
						case ORDER_SEARCH_AGAIN_AT_MOUSE:
						case ORDER_REPLACE_AT_MOUSE:
#endif
							pushKey(command(order));
							break;
					}
				} else obeyWithoutText(order);
			} else if (order == SK_HELP_RIGHT_BUTTON && help && w == help) pushKey(command(inside ? order : SK_HELP_INDEX));
			else if (OF(w, inspector) && pressed) shownInspector = OF(w, inspector);
			else obeyWithoutText(order);
			if (ROW_OF(at) == 0 && pressed) pushKey(command(ORDER_DRAG_TITLE));
			return OF(w, kind)->part;
		}
	}
	obeyWithoutText(order);
	return STAY;
}

/* opens the menu of this item of the bar. Gives the part that comes next, or DONE when the item cannot be chosen */
static int near openMenuOfBar(register int item)
{
	menu far *bar;

	closeMenus(-1);
	if (canChoose(item) < 0) {
		watchMoves(0);
		return DONE;
	}
	bar = farAddress(&mainMenu);
	bar->current = item;
	pushMenu(((menuItem far *)farAddress(bar->items))[item].argument);
	return PART_MENUS;
}

/* ---- orders */
/* ORDER is not in a menu, or its key was typed without one */
int doOrder(register int order)
{
	unsigned number, n;
	int item;
	register struct window near *w;

	if (!isEnabled(order)) order = STAY;
	switch (order) {
		case SK_HELP:
			return PART_HELP_F1;
		case SK_PREVIOUS_TOPIC:
			return PART_PREVIOUS_TOPIC;
		case SK_HELP_INDEX:
			return PART_HELP_INDEX;
		case SK_HELP_ON_WORD:
			return PART_TOPIC_SEARCH;
		case SK_HELP_CONTENTS:
			return PART_HELP_CONTENTS;
		case SK_HELP_ON_HELP:
			return PART_HELP_ON_HELP;
		case ORDER_MENU + BAR_SYSTEM:
		case ORDER_MENU + BAR_FILE:
		case ORDER_MENU + BAR_EDIT:
		case ORDER_MENU + BAR_SEARCH:
		case ORDER_MENU + BAR_RUN:
		case ORDER_MENU + BAR_COMPILE:
		case ORDER_MENU + BAR_DEBUG:
		case ORDER_MENU + BAR_PROJECT:
		case ORDER_MENU + BAR_OPTIONS:
		case ORDER_MENU + BAR_WINDOW:
		case ORDER_MENU + BAR_HELP:
			return openMenuOfBar(order - ORDER_MENU);
		case SK_MENU:
			if (allMoves) {
				/* pressMouse() was here: the button is down on the bar */
				if ((item = menuItemAtMouse(ROW_OF(lastKey->at), COLUMN_OF(lastKey->at))) != -1) return openMenuOfBar(item);
				watchMoves(0);
				break;
			}
			return PART_MENUS;
		case SK_OPEN:
			return loadOtherFileCommand();
		case SK_SAVE:
			return writeFileCommand();
#ifdef BC30
		case ORDER_SAVE_AS:
			return writeFileAs();
		case ORDER_SAVE_ALL:
			return saveChangedFilesCommand();
		case ORDER_CHANGE_DIRECTORY:
			return commandChdir();
#endif
		case ORDER_QUIT:
			return quitProgramCommand();
		case ORDER_ZOOM:
			return zoomThisWindowCommand();
#ifdef BC30
		case ORDER_TILE:
			return shareOut();
		case ORDER_CASCADE:
			return staggerAll();
#endif
		case SK_CLOSE:
			return closeActiveWindowCommand();
		case ORDER_USER_SCREEN:
			showUserScreenCommand();
			break;
		case ORDER_NEXT_WINDOW:
			return takeNextWindowCommand();
		case ORDER_NOTHING:
			return STAY;
		case DONE:
			return windowCount ? OF(activeWindow, kind)->part : PART_MENUS;
		case ORDER_WINDOW_1:
		case ORDER_WINDOW_1 + 1:
		case ORDER_WINDOW_1 + 2:
		case ORDER_WINDOW_1 + 3:
		case ORDER_WINDOW_1 + 4:
		case ORDER_WINDOW_1 + 5:
		case ORDER_WINDOW_1 + 6:
		case ORDER_WINDOW_1 + 7:
		case ORDER_WINDOW_1 + 8:
			number = order - (ORDER_WINDOW_1 - 1);
			for (n = 0, w = 0; n < windowCount; n++, w++) {
				if (OF(w, number) == number) {
					if (OF(w, editor)) EDITED_WINDOW = OF(w, editor);
					if (OF(w, inspector)) shownInspector = OF(w, inspector);
					return OF(w, kind)->part;
				}
			}
			break;
		case ORDER_WINDOW_LIST:
			return commandListWindows();
		case SK_COMPILE:
			return compileOnTop();
		case SK_MAKE:
			return makeProgram();
		case SK_PREVIOUS_MESSAGE:
			return toErrorLine(-1);
		case SK_NEXT_MESSAGE:
			return toErrorLine(1);
		case GO_RUN:
		case GO_TRACE:
		case GO_STEP:
		case GO_TO_CURSOR:
			if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) return runFromStart(order);
			return continueProgram(order);
		case ORDER_RESET:
			programReset();
#ifndef TC101
			checkNewerFiles();
#endif
			return DONE;
		case ORDER_EVALUATE:
			return evaluateCommand();
		case ORDER_EVALUATE_EMPTY:
			return evaluateEvaluateDialog(0);
		case PRESSED_OUTSIDE:
		case SK_HELP_RIGHT_BUTTON:
		case ORDER_GO_TO_MOUSE:
		case ORDER_EVALUATE_AT_MOUSE:
		case ORDER_BREAKPOINT_AT_MOUSE:
		case ORDER_ADD_WATCH_AT_MOUSE:
		case ORDER_INSPECT_AT_MOUSE:
#ifdef BC30
		case ORDER_FIND_AT_MOUSE:
		case ORDER_SEARCH_AGAIN_AT_MOUSE:
		case ORDER_REPLACE_AT_MOUSE:
#endif
			return pressMouse(order);
		case ORDER_DRAG_TOP_LEFT:
		case ORDER_DRAG_TOP_RIGHT:
		case ORDER_DRAG_BOTTOM_LEFT:
		case ORDER_DRAG_CORNER:
		case ORDER_DRAG_TITLE:
			return moveWindow(order);
		case ORDER_ADD_WATCH:
		case ORDER_ADD_WATCH_EMPTY:
			menuLine.column = menuLine.row = EMPTY_PLACE;
			return enterWatchExpression(order == ORDER_ADD_WATCH ? 1 : 0);
		case ORDER_TOGGLE_BREAKPOINT:
			return commandToggleBreakpoint();
		case ORDER_CALL_STACK:
			return showActiveCallsCommand();
		case ORDER_INSPECT:
			return inspectName();
		case ORDER_INSPECT_EMPTY:
			return inspectWord(0);
		case ORDER_COPY:
			return copyTextCommand();
		case ORDER_CUT:
			if (OF(activeWindow, editor)) return cutBlock();
			return DONE;
		case ORDER_CLEAR:
			if (OF(activeWindow, editor)) return clearBlock();
			return DONE;
		case ORDER_PASTE:
			if (OF(activeWindow, editor)) return pasteFromClipboardCommand();
			return DONE;
		case ORDER_SHOW_CLIPBOARD:
			return clipboardWindowCommand();
		case ORDER_SIZE_MOVE:
			return sizeMoveCommand();
#ifdef BC30
		case ORDER_FIND:
			return searchForStringCommand();
		case ORDER_SEARCH_AGAIN:
			return commandRepeatFind();
		case ORDER_REPLACE:
			return commandSearchReplace();
		case ORDER_GO_TO_LINE:
			return askForLineNumber();
#endif
		case SHIFT_F2:
		case SHIFT_F3:
		case SHIFT_F4:
		case SHIFT_F5:
		case SHIFT_F6:
		case SHIFT_F7:
		case SHIFT_F8:
		case SHIFT_F9:
		case SHIFT_F10:
			return runProgramByKey(order);
	}
	return STAY;
}

/* ---- Window|List. The first line is the user's screen; then come the windows, those with a number first, and then the
   closed ones, the last one that was closed first. While the dialog is open it is a window, too, and so is its list
   while that has the keys */
/* the window of a line; LINE 1 is the first window */
static struct window near *near windowOfLine(unsigned line)
{
	unsigned found = 0;
	unsigned number;
	register struct window near *w;

	for (number = 1; number <= NUMBERS; number++)
		if (numbersInUse[number - 1] && ++found == line) break;
	w = 0;
	if (number <= NUMBERS) while (OF(w, number) != number) w++;
	else {
		line -= found;
		for (;; w++) if (!OF(w, number) && --line == 0) break;
	}
	return w;
}

static char far *near textOfLine(register char *to, unsigned line)
{
	unsigned last;
	char far *from;
	int kind;
	char name[LINE_SIZE];
	register struct window near *w;

	*(int *)to = ' ';			/* and the end of the text */
	last = windowCount - 2;
	if (--line == 0) {
		STRING_COPY(to, OVR_ENSURE_IMAGE_LOADED(userScreenTitle));
		goto done;
	}
	if (line <= last) {
		from = emptyText;
		w = windowOfLine(line);
		if (OF(w, number)) *(int *)to = OF(w, number) + '0';
		kind = ((unsigned)OF(w, kind) - (unsigned)windowKinds) / sizeof(struct windowKind);
		if (kind >= 0 && kind < WINDOW_KINDS) {
			switch (kind) {
				case EDITOR_WINDOW:
					if (getFixedName(OF(w, editor), to + STRING_LENGTH(to))) goto done;
					STRING_APPEND(to, (char far *)OVR_ENSURE_IMAGE_LOADED(editTitle) + 1);
					if (!hasModified(OF(w, editor))) joinText(to, " ");
					else joinText(to, "*");
					shortPath(whichFile(OF(w, editor)), name, LINE_SIZE - 1);
					joinText(to, name);
					/* fall through */
				default:
					goto done;
				case OUTPUT_WINDOW:
					from = (char far *)outputTitle;
					STRING_APPEND(to, OVR_ENSURE_IMAGE_LOADED(from));
					break;
				case WATCH_WINDOW:
					from = (char far *)watchTitle;
					STRING_APPEND(to, OVR_ENSURE_IMAGE_LOADED(from));
					break;
				case HELP_WINDOW:
					from = (char far *)helpTitle;
					STRING_APPEND(to, OVR_ENSURE_IMAGE_LOADED(from));
					break;
				case MESSAGE_WINDOW:
					from = (char far *)messageTitle;
					STRING_APPEND(to, OVR_ENSURE_IMAGE_LOADED(from));
					break;
				case REGISTER_WINDOW:
					from = (char far *)cpuTitle;
					STRING_APPEND(to, OVR_ENSURE_IMAGE_LOADED(from));
					break;
				case INSPECTOR_WINDOW:
					from = (char far *)inspectTitle;
					STRING_APPEND(to, OVR_ENSURE_IMAGE_LOADED(from));
					break;
				case PROJECT_WINDOW:
					from = (char far *)projectWindowName;
					STRING_APPEND(to, OVR_ENSURE_IMAGE_LOADED(from));
					break;
			}
			goto done;
		}
	} else {
		from = (char far *)usualRecord(recordCount(EDITOR_WINDOW) - (line - last - 1), EDITOR_WINDOW);
		if (from) {
			/* match: MK_FP(FP_SEG(handleAddress(...)), ...) puts the offset into the pointer without AX */
			handleAddress(FP_SEG(from));
			_AX = FP_OFF(from) + sizeof(struct saved);
			from = MK_FP(_DX, _AX);
			STRING_COPY(name, from);
			STRING_COPY(to, OVR_ENSURE_IMAGE_LOADED(closedTitle));
			shortPath(name, name, LINE_SIZE - 3);
			joinText(to, name);
		}
	}
done:
	return to;
}

/* listPane.does */
void drawWindowLine(void far *list, register int line, REGISTER_20 int event)
{
	char text[LINE_SIZE + 8];

	if (event & (CD_SECOND | CD_ACTIVE)) selectedLine = line;
	displayListText(list, textOfLine(text, line), line, event);
}

/* The button Delete: closes the window of a file, or forgets a closed one. Windows without a file stay */
int pressedDelete(void)
{
	int last;
	struct saved far *closed;
	register struct window near *w;

	selectThisControl(&windowsList);
	if (--selectedLine) {
		if ((last = windowCount - 1) >= selectedLine) {
			w = windowOfLine(selectedLine);
			if (OF(w, editor) && offerSave(OF(w, editor))) {
				forgetClosed = 1;
				endOneWindow(w);
				forgetClosed = 0;
				((listPane far *)farAddress(&windowsList))->count--;
			}
		} else {
			closed = usualRecord(recordCount(EDITOR_WINDOW) - (selectedLine - last - 1), EDITOR_WINDOW);
			if (closed) {
				((listPane far *)farAddress(&windowsList))->count--;
				forgetRecord(closed);
			}
		}
		paintControls();
	}
	return 0;
}

int commandListWindows(void)
{
	listPane far *list;
	unsigned count;
	register struct window near *w;
	register unsigned line;

	count = windowCount + recordCount(EDITOR_WINDOW) + 1;
	list = farAddress(&windowsList);
	list->count = count;
	list->current = list->top = 1;
#ifdef BC30
	list->shift = 0;
#endif
	if (showDialog(&windowListDialog) != ANSWER_OK) return DONE;
	if ((line = ((listPane far *)farAddress(&windowsList))->current - 1) != 0) {
		if (line <= windowCount) {
			w = windowOfLine(line);
			if (OF(w, editor)) EDITED_WINDOW = OF(w, editor);
			if (OF(w, inspector)) shownInspector = OF(w, inspector);
			return OF(w, kind)->part;
		}
		reopenRecord(recordCount(EDITOR_WINDOW) - (line - windowCount - 1), EDITOR_WINDOW);
		return DONE;
	}
	return ORDER_USER_SCREEN;
}

/* ---- moving windows and changing their size */
/* the window of an editor has another size: its cursor must be in it */
static void fitEditor(void)
{
	if (OF(activeWindow, editor)) {
#ifdef TC101
		CallEditor(OF(activeWindow, editor), ED_FIX_CURSOR_POS);
#else
		CallEditor(OF(activeWindow, editor), ED_FIX_SCREEN_POS);
#endif
		showScrolled(OF(activeWindow, editor));
	}
}

int zoomThisWindowCommand(void)
{
	toggleZoom();
	fitEditor();
	return DONE;
}

#ifdef BC30
#define DISTANCE	int
#else
#define DISTANCE	char
#endif
/* these six only change the record of the active window: where it is, and where it goes back to after a zoom */
static void near moveTop(DISTANCE lines)
{
	OF(activeWindow, unzoomed.top) = OF(activeWindow, place.top) += lines;
}

static void near moveBottom(DISTANCE lines)
{
	OF(activeWindow, unzoomed.bottom) = OF(activeWindow, place.bottom) += lines;
}

static void near moveLines(DISTANCE lines)
{
	moveTop(lines);
	moveBottom(lines);
}

static void near moveLeft(DISTANCE columns)
{
	OF(activeWindow, unzoomed.left) = OF(activeWindow, place.left) += columns;
}

static void near moveRight(DISTANCE columns)
{
	OF(activeWindow, unzoomed.right) = OF(activeWindow, place.right) += columns;
}

static void near moveColumns(DISTANCE columns)
{
	moveLeft(columns);
	moveRight(columns);
}

/* Moves the upper edge of the active window by TOP lines and the lower one by BOTTOM lines, down or up, as far as the
   screen and the least size of the window allow. 1: its size is another one now */
static int near shiftLines(register int top, register int bottom)
{
	int changed = 0;
	struct windowKind *kind;
	int most, direction;

	kind = OF(activeWindow, kind);
	if (bottom) {
		if (top == bottom) {
			if (top < 0) {
				most = OF(activeWindow, place.top) - 1;
				top = -top;
				direction = MOVE_UP;
			} else {
				most = ideScreen.rows - 2 - OF(activeWindow, place.bottom);
				direction = MOVE_DOWN;
			}
			if (top < most) most = top;
			movePage(direction, most);
			moveLines(direction == MOVE_DOWN ? most : -most);
			return changed;
		}
		if (bottom < 0) {
			most = kind->height - windowLines(activeWindow);
			if (bottom > most) most = bottom;
		} else {
			most = ideScreen.rows - 2 - OF(activeWindow, place.bottom);
			if (bottom < most) most = bottom;
		}
		if (most) {
			movePageEdge(BOTTOM_EDGE, most);
			moveBottom(most);
			OF(activeWindow, zoomed) = 0;
			changed = 1;
			pause(DRAWING_PAUSE);
		}
	}
	if (top) {
		if (top < 0) {
			most = 1 - OF(activeWindow, place.top);
			if (top > most) most = top;
		} else {
			most = windowLines(activeWindow) - kind->height;
			if (top < most) most = top;
		}
		if (most) {
			movePageEdge(TOP_EDGE, -most);
			moveTop(most);
			OF(activeWindow, zoomed) = 0;
			changed = 1;
			pause(DRAWING_PAUSE);
		}
	}
	return changed;
}

/* the same for the left and the right edge */
static int near shiftColumns(register int left, register int right)
{
	int changed = 0;
	struct windowKind *kind;
	int most, direction;

	kind = OF(activeWindow, kind);
	if (right) {
		if (left == right) {
			if (left < 0) {
				most = OF(activeWindow, place.left);
				left = -left;
				direction = MOVE_LEFT;
			} else {
				most = ideScreen.columns - 1 - OF(activeWindow, place.right);
				direction = MOVE_RIGHT;
			}
			if (left < most) most = left;
			movePage(direction, most);
			moveColumns(direction == MOVE_RIGHT ? most : -most);
			return changed;
		}
		if (right < 0) {
			most = kind->width - windowWidth(activeWindow);
			if (right > most) most = right;
		} else {
			most = ideScreen.columns - 1 - OF(activeWindow, place.right);
			if (right < most) most = right;
		}
		if (most) {
			movePageEdge(RIGHT_EDGE, most);
			moveRight(most);
			OF(activeWindow, zoomed) = 0;
			changed = 1;
		}
	}
	if (left) {
		if (left < 0) {
			most = -OF(activeWindow, place.left);
			if (left > most) most = left;
		} else {
			most = windowWidth(activeWindow) - kind->width;
			if (left < most) most = left;
		}
		if (most) {
			movePageEdge(LEFT_EDGE, -most);
			moveLeft(most);
			OF(activeWindow, zoomed) = 0;
			changed = 1;
		}
	}
	return changed;
}

/* Moves the four edges of the active window. 1: its size is another one now, and somebody must draw its contents. When it
   gets higher, the columns come first: so less is drawn twice (inferred) */
int shiftActiveWindow(register int top, register int bottom, int left, int right)
{
	if (top - bottom < 0) return shiftColumns(left, right) | shiftLines(top, bottom);
	return shiftLines(top, bottom) | shiftColumns(left, right);
}

static void near drawContents(void)
{
	OF(activeWindow, kind)->open(activeWindow);
}

/* the frame while the window moves: a single line without a title */
#define MOVING_FRAME	1

/* Follows the mouse while its button is down on the frame of the active window. ORDER says where: at the upper edge
   (ORDER_DRAG_TITLE) the window moves, at a corner its size changes */
int moveWindow(int order)
{
	struct windowKind *kind;
	register int changed = 0;
	REGISTER_20 int across;
	REGISTER_101 int down;
	int row, column, newRow, newColumn, key, fromLeft, meaning, flags;

	setMousePlace(column = COLUMN_OF(lastKey->at), row = ROW_OF(lastKey->at));
	watchMoves(1);
#ifdef BC30
	frameMoving = 1;
#endif
	kind = OF(activeWindow, kind);
	usePage(OF(activeWindow, page));
#ifndef TC101
	if (kind->flags & HAS_SHADOW) closeBothShadows();
#endif
	if (OF(activeWindow, inspector)) adjustInspectorWindow(activeWindow);
	else {
		setBorder(MOVING_FRAME, kind->colours[ICON_COLOUR]);
		setTitle(emptyText, 0);
	}
	column = COLUMN_OF(lastKey->at);
	row = ROW_OF(lastKey->at);
	fromLeft = column - OF(activeWindow, place.left);
	for (;;) {
		helpNumber = HC_SIZE_MOVE;
		if (order == ORDER_DRAG_TITLE) statusText = dragTitleStatus;
		else statusText = dragCornerStatus;
		if ((key = PEEK_KEY()) != 0) {
			READ_KEY();
			if ((meaning = keyOf(key)) == MOUSE_UP) {
				watchMoves(0);
				if (changed) drawContents();
#ifdef BC30
				if (order != ORDER_DRAG_TITLE) fitEditor();
				showLastWindow();
				frameMoving = 0;
#else
				fitEditor();
				showLastWindow();
#endif
				return DONE;
			}
			if (meaning != MOUSE_MOVED) continue;
		} else {
			/* the mouse stands still: time to draw what is in the window, without its icons and scroll bars */
			if (changed) {
				flags = OF(activeWindow, flags);
				OF(activeWindow, flags) = 0;
				drawContents();
				changed = 0;
				OF(activeWindow, flags) = flags;
			}
			continue;
		}
		lastKey->at = mousePlace();
		down = ROW_OF(lastKey->at) - row;
		across = COLUMN_OF(lastKey->at) - column;
		if (!across && !down) continue;
		switch (order) {
			case ORDER_DRAG_TITLE:
				shiftActiveWindow(down, down, across, across);
				newRow = OF(activeWindow, place.top) + 1;
				newColumn = OF(activeWindow, place.left) + fromLeft;
				break;
			case ORDER_DRAG_CORNER:
				changed |= shiftActiveWindow(0, down, 0, across);
				newRow = OF(activeWindow, place.bottom) + 1;
				newColumn = OF(activeWindow, place.right) + 1;
				break;
			case ORDER_DRAG_TOP_LEFT:
				changed |= shiftActiveWindow(down, 0, across, 0);
				newRow = OF(activeWindow, place.top) + 1;
				newColumn = OF(activeWindow, place.left) + 1;
				break;
			case ORDER_DRAG_TOP_RIGHT:
				changed |= shiftActiveWindow(down, 0, 0, across);
				newRow = OF(activeWindow, place.top) + 1;
				newColumn = OF(activeWindow, place.right) + 1;
				break;
			case ORDER_DRAG_BOTTOM_LEFT:
				changed |= shiftActiveWindow(0, down, across, 0);
				newRow = OF(activeWindow, place.bottom) + 1;
				newColumn = OF(activeWindow, place.left) + 1;
				break;
		}
		/* where the mouse would be, had it stopped with the window */
		column = newColumn;
		row = newRow;
	}
}

/* 3.0 leaves the cursor alone when the window has only moved */
#ifdef BC30
#define RESIZE(moved)	{ changed |= moved; resized = 1; }
#else
#define RESIZE(moved)	changed |= moved
#endif
#define FAR_AWAY	80		/* lines or columns: to the edge of the screen, or to the least size */

/* Size/Move: the arrows move the window; with Shift they move its lower or right edge. Another order ends it, too */
int sizeMoveCommand(void)
{
#ifdef BC30
	int resized;
#endif
	int done, key;
	struct windowKind *kind;
	int flags;
	register int changed = 0;
	register int allowed;

#ifdef BC30
	resized = 0;
#endif
	done = 0;
	kind = OF(activeWindow, kind);
	closeMenus(-1);
	putWindowOnTop(activeWindow);
	flags = allowed = OF(activeWindow, flags);
#ifdef BC30
	frameMoving = 1;
#endif
	OF(activeWindow, flags) = allowed = flags & (CAN_MOVE | HAS_CORNER);
#ifndef TC101
	if (kind->flags & HAS_SHADOW) closeBothShadows();
#endif
	if (OF(activeWindow, inspector)) adjustInspectorWindow(activeWindow);
	else {
		setBorder(MOVING_FRAME, kind->colours[ICON_COLOUR]);
		setTitle(emptyText, 0);
	}
	while (!done) {
		helpNumber = HC_SIZE_MOVE;
		statusText = moveStatus;
		if (changed && !PEEK_KEY()) {
			OF(activeWindow, flags) = 0;
			drawContents();
			changed = 0;
			OF(activeWindow, flags) = allowed;
		}
		switch (key = keyOf(READ_KEY())) {
			case LINE_UP:
				shiftActiveWindow(-1, -1, 0, 0);
				break;
			case LINE_DOWN:
				shiftActiveWindow(1, 1, 0, 0);
				break;
			case COLUMN_LEFT:
				shiftActiveWindow(0, 0, -1, -1);
				break;
			case COLUMN_RIGHT:
				shiftActiveWindow(0, 0, 1, 1);
				break;
			case MARK_UP:
				if (allowed & HAS_CORNER) RESIZE(shiftActiveWindow(0, -1, 0, 0));
				break;
			case MARK_DOWN:
				if (allowed & HAS_CORNER) RESIZE(shiftActiveWindow(0, 1, 0, 0));
				break;
			case MARK_LEFT:
				if (allowed & HAS_CORNER) RESIZE(shiftActiveWindow(0, 0, 0, -1));
				break;
			case MARK_RIGHT:
				if (allowed & HAS_CORNER) RESIZE(shiftActiveWindow(0, 0, 0, 1));
				break;
#ifndef TC101
			case PAGE_UP:
				shiftActiveWindow(-FAR_AWAY, -FAR_AWAY, 0, 0);
				break;
			case PAGE_DOWN:
				shiftActiveWindow(FAR_AWAY, FAR_AWAY, 0, 0);
				break;
			case LEFT_END:
				shiftActiveWindow(0, 0, -FAR_AWAY, -FAR_AWAY);
				break;
			case RIGHT_END:
				shiftActiveWindow(0, 0, FAR_AWAY, FAR_AWAY);
				break;
			case MARK_PAGE_UP:
				if (allowed & HAS_CORNER) RESIZE(shiftActiveWindow(-FAR_AWAY, 0, 0, 0));
				break;
			case MARK_PAGE_DOWN:
				if (allowed & HAS_CORNER) RESIZE(shiftActiveWindow(0, FAR_AWAY, 0, 0));
				break;
			case MARK_LEFT_END:
				if (allowed & HAS_CORNER) RESIZE(shiftActiveWindow(0, 0, -FAR_AWAY, 0));
				break;
			case MARK_RIGHT_END:
				if (allowed & HAS_CORNER) RESIZE(shiftActiveWindow(0, 0, 0, FAR_AWAY));
				break;
#endif
			case ENTER:
			case ESCAPE:
				key = DONE;
				done = 1;
				break;
			case MOUSE_DOWN:
				if (ROW_OF(lastKey->at) == MENU_BAR) {
					pushKey(command(key));
					key = DONE;
				} else key = PRESSED_OUTSIDE;
				done = 1;
				break;
			default:
				if (key < -1) done = 1;
				break;
		}
	}
	OF(activeWindow, flags) = flags;
	if (changed) drawContents();
#ifdef BC30
	if (resized) fitEditor();
	showLastWindow();
	frameMoving = 0;
#else
	fitEditor();
	showLastWindow();
#endif
	return key;
}

/* ---- more commands */
/* Options|Save */
int commandSaveOptions(void)
{
	saveEnvironmentNow = saveDesktopNow = saveProjectNow = 1;
#ifdef TC101
	if (!shortMenus && showDialog(&saveOptionsDialog) == ANSWER_LEFT) return DONE;
	if (saveEnvironmentNow) saveConfig();
	if (saveDesktopNow) saveDesktopFile(0);
	if (saveProjectNow) saveProject();
#else
	if (showDialog(&saveOptionsDialog) == ANSWER_LEFT) return DONE;
	if (saveEnvironmentNow) saveConfig();
	if (saveDesktopNow) saveDesktopFile(0, 1);
	if (saveProjectNow) {
		mustSaveProject = 1;
		saveProject();
	}
#endif
	return DONE;
}

int showActiveCallsCommand(void)
{
	sourceLine chosen;

	if (DEBUG_PROGRAM_STATE != PROGRAM_LOADED) return DONE;
	closeMenus(-1);
	return showCallList(&chosen);
}

int askTableOfContentsCommand(void)
{
	return SK_HELP_CONTENTS;
}

int openAboutHelpCommand(void)
{
	return SK_HELP_ON_HELP;
}

int showHelpIndexCommand(void)
{
	return SK_HELP_INDEX;
}

int lastTopicCommand(void)
{
	return SK_PREVIOUS_TOPIC;
}

int findTopicCommand(void)
{
	return SK_HELP_ON_WORD;
}

/* ---- which commands are possible now */
static int near runMenus(void)
{
#ifndef BC30
	nameResults();				/* the menus show them */
#endif
	return doMenu();
}

#ifdef BC30
/* is the active window that of the project, */
int isProjectActive(void)
{
	return windowCount && OF(activeWindow, kind) == &windowKinds[PROJECT_WINDOW] ? 1 : 0;
}

/* or that of the messages? */
int areMessagesActive(void)
{
	return windowCount && OF(activeWindow, kind) == &windowKinds[MESSAGE_WINDOW] ? 1 : 0;
}
#endif

int isSpecialWindow(windowHandle window)
{
	if (window && (window == programOutputWindow || window == clipboardEditor || window == projectNotes)) return 1;
	return 0;
}

/* has a window a file; the clipboard, the notes and the like are none */
static int near isFileOpen(void)
{
	register struct window near *w;
	register int left;

	w = (struct window near *)0 + windowCount - 1;
	for (left = windowCount; left--; w--)
		if (OF(w, editor) && !isSpecialWindow(OF(w, editor))) return 1;
	return 0;
}

#ifndef TC101
static int near hasBlock(windowHandle window)
{
	window = farAddress(window);
	if (!(((struct editorWindow far *)window)->flags & BLOCK_HIDDEN)
	 && (((struct editorWindow far *)window)->blockStart.column != ((struct editorWindow far *)window)->blockEnd.column
	  || ((struct editorWindow far *)window)->blockStart.line != ((struct editorWindow far *)window)->blockEnd.line)) return 1;
	return 0;
}

/* bits of editorText.status */
#define CAN_UNDO	8
#define CAN_REDO	0x10

#ifdef BC30
#pragma option -1			/* from here to the end of the file 3.0 has instructions of the 80186 */
static void near enableEditing(void)
{
	unsigned far *text;
	register int status = 0;

	enableCommands(COMMAND_BIT(CB_SAVE_ALL), !isFileOpen());
	if (windowCount && OF(activeWindow, editor)) {
		enableCommands(COMMAND_BIT(CB_COPY) | COMMAND_BIT(CB_CUT), !hasBlock(EDITED_WINDOW));
		text = EDITOR_RECORD(EDITED_WINDOW)->text;
		NEED(text);
		status = ((struct editorText _seg *)*text)->status;
		enableCommands(COMMAND_BIT(CB_PASTE), !hasBlock(clipboardEditor));
		(void)0;			/* match: without it the compiler joins this call with the one below */
	} else enableCommands(COMMAND_BIT(CB_PASTE) | COMMAND_BIT(CB_CUT), 1);
	enableCommands(COMMAND_BIT(CB_UNDO), !(status & CAN_UNDO));
	enableCommands(COMMAND_BIT(CB_REDO), !(status & CAN_REDO));
}
#else
static void near enableEditing(void)
{
	windowHandle window;
	unsigned far *text;
	register int status = 0;

	enableCommands(COMMAND_BIT(CB_SAVE_ALL), !isFileOpen());
	if (windowCount && OF(activeWindow, editor) && (window = findTopmost()) != 0) {
		enableCommands(COMMAND_BIT(CB_COPY) | COMMAND_BIT(CB_CUT), !hasBlock(window));
		text = EDITOR_RECORD(window)->text;
		if (text) {
			NEED(text);
			status = ((struct editorText _seg *)*text)->status;
		}
		enableCommands(COMMAND_BIT(CB_PASTE), !hasBlock(clipboardEditor));
		(void)0;			/* match: without it the compiler joins this call with the one below */
	} else enableCommands(COMMAND_BIT(CB_PASTE) | COMMAND_BIT(CB_CUT), 1);
	enableCommands(COMMAND_BIT(CB_UNDO), !(status & CAN_UNDO));
	enableCommands(COMMAND_BIT(CB_REDO), !(status & CAN_REDO));
}
#endif
#endif

static void near enableUsual(void)
{
	disabledCommands &= 0;
	enableCommands(COMMAND_BIT(CB_CALL_STACK), DEBUG_PROGRAM_STATE != PROGRAM_LOADED ? 1 : 0);
	enableCommands(COMMAND_BIT(CB_DEBUGGING), DEBUG_PROGRAM_STATE != PROGRAM_LOADED ? 1 : 0);
	enableCommands(COMMAND_BIT(CB_MESSAGES), countedLines == 0 ? 1 : 0);
	enableCommands(COMMAND_BIT(CB_PREVIOUS_ERROR), countedLines == 0 || nextMessage(-1) == currentLine ? 1 : 0);
	enableCommands(COMMAND_BIT(CB_NEXT_ERROR), countedLines == 0 || nextMessage(1) == currentLine ? 1 : 0);
#ifdef TC101
	enableCommands(COMMAND_BIT(CB_SAVE_ALL), !isFileOpen());
	enableCommands(COMMAND_BIT(CB_PROJECT), defaultProject);
#else
	enableCommands(COMMAND_BIT(CB_PROJECT), defaultProject);
	enableEditing();
#endif
}

/* Make and Run without a file in an editor window: they need a project with items. Run can also go on with a program */
static void near enableOfProject(void)
{
	int loaded;
	register int files;

	files = countOfFiles();
	loaded = DEBUG_PROGRAM_STATE ? 1 : 0;
	enableCommands(COMMAND_BIT(CB_MAKE), !(!defaultProject && files) ? 1 : 0);
	enableCommands(COMMAND_BIT(CB_RUN), !(!defaultProject && files) && !loaded ? 1 : 0);
}

#define DISABLE(commands)	(disabledCommands |= (commands))
#define NEEDS_FILE	(COMMAND_BIT(CB_COPY_EXAMPLE) | COMMAND_BIT(CB_EDITOR) | COMMAND_BIT(CB_SOURCE) \
			 | COMMAND_BIT(CB_COPY) | COMMAND_BIT(CB_PASTE) | COMMAND_BIT(CB_CUT))
#ifdef TC101
#define NEEDS_EDITOR	COMMAND_BIT(CB_PRINT)
#else
#define NEEDS_EDITOR	(COMMAND_BIT(CB_UNDO) | COMMAND_BIT(CB_PRINT) | COMMAND_BIT(CB_REDO))
#endif
#define NEEDS_WINDOW	(COMMAND_BIT(CB_ZOOM) | COMMAND_BIT(CB_WINDOW))
#define NEEDS_ITEM	(COMMAND_BIT(CB_ADD_ITEM) | COMMAND_BIT(CB_DELETE_ITEM))

#ifdef BC30
#define NEEDS_SOURCE	COMMAND_BIT(CB_COMPILE)
#else
#define NEEDS_SOURCE	0
#endif

/* ---- the main loop. PART gets the keyboard first; it never returns. An error that comes back to here opens the menus */
void runMenusAndWindows(register int part)
{
	register struct window near *w;

	if (CATCH_ERROR()) part = PART_MENUS;
	for (;;) {
		if (part == STAY || part == PART_WINDOW) part = windowCount ? OF(activeWindow, kind)->part : PART_MENUS;
		if (part < 0) {
#ifndef TC101
			enableEditing();
#endif
			part = doOrder(part);
			continue;
		}
		switch (part) {
			case PART_MENUS:
				if (!windowCount) {
					enableUsual();
					enableOfProject();
					DISABLE(NEEDS_FILE | NEEDS_EDITOR | NEEDS_WINDOW | NEEDS_ITEM | COMMAND_BIT(CB_INCLUDES) | NEEDS_SOURCE);
#ifdef TC101
				}
#else
				} else enableEditing();
#endif
				part = runMenus();
				continue;
		}
		enableUsual();
		DISABLE(COMMAND_BIT(CB_COPY_EXAMPLE));		/* the help window allows it */
		if (part != PART_EDITOR) {
			enableOfProject();
			DISABLE(NEEDS_FILE | NEEDS_EDITOR);
		} else if (isSpecialWindow(EDITED_WINDOW)) {
			enableOfProject();
			DISABLE(COMMAND_BIT(CB_SOURCE));
		}
		if (part != PART_PROJECT) {
			DISABLE(NEEDS_ITEM);
#ifdef BC30
			if (defaultProject) DISABLE(COMMAND_BIT(CB_INCLUDES));
			if (part != PART_EDITOR || isSpecialWindow(EDITED_WINDOW)) {
				DISABLE(COMMAND_BIT(CB_INCLUDES));
				if (part != PART_MESSAGES) DISABLE(NEEDS_SOURCE);
			}
#else
			if (defaultProject || part != PART_EDITOR || isSpecialWindow(EDITED_WINDOW)) DISABLE(COMMAND_BIT(CB_INCLUDES));
#endif
		}
		switch (part) {
			case PART_EDITOR:
				if (!EDITED_WINDOW) {
					part = DONE;
					break;
				}
				for (w = 0; OF(w, editor) != EDITED_WINDOW; w++);
				putWindowOnTop(w);
				part = workEdit(EDITED_WINDOW);
				break;
			case PART_MESSAGES:
				openMessages();
				part = useMessages();
				break;
			case PART_OUTPUT:
#ifdef TC101
				putWindowOnTop(topOfKind(OUTPUT_WINDOW));
#else
				commandOutputPage();
#endif
				part = keyInOutput();
				break;
			case PART_WATCHES:
				putWindowOnTop(topOfKind(WATCH_WINDOW));
				part = visitWatches();
				break;
			case PART_HELP:
			case PART_HELP_ON_HELP:
			case PART_HELP_CONTENTS:
			case PART_HELP_F1:
			case PART_PREVIOUS_TOPIC:
			case PART_HELP_INDEX:
			case PART_TOPIC_SEARCH:
				part = chooseHelp(part);
				break;
			case PART_REGISTERS:
				DISABLE(COMMAND_BIT(CB_ZOOM));
				commandRegisters();
				part = waitInRegisters();
				break;
			case PART_INSPECTOR:
				for (w = 0; OF(w, inspector) != shownInspector; w++);
				putWindowOnTop(w);
				part = useInspector();
				break;
			case PART_PROJECT:
				if (!defaultProject) {
					commandProjectItems();
					part = visitProject();
				} else part = DONE;
				break;
			default:
				part = PART_MENUS;
				(void)0;	/* match: without it the compiler takes the same assignment before the loop for this one */
				break;
		}
	}
}
