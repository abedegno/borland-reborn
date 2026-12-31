/* target: ovr117 */
/* tprof: ovr133 */
/* tdw: seg035_0000 */
/* td286: seg115 */
/* td286 bc30: seg122 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr140 */
/* tdw bc30: seg045_0000 */
/* tprofw bc30: seg034_0000 */
/* td bc30: ovr122 */
/* DIALOG.C: dialog boxes: check boxes, radio buttons, buttons, lists, and input lines with a history that can be opened below them.
   runDialogBox() shows a dialog and goes on until a button or its handler closes it; the functions at the end are for the handlers.
   A dialog is a window with one pane, which becomes in turn each list and input line that is drawn or used. The names of the
   uninitialised variables and of the functions with stubs fit the order in which the compiler and the linker put them */
#include "DIALOG.H"
#include "ASK.H"
#include "HELP.H"
#include "SYMBOLS.H"
#include "TEXTS.H"
#if defined(BC30) && !defined(INSTALLER)
#include "KEYS.H"
#ifndef PROFILER
#define HAS_CLIPBOARD
#include "CLIPBRD.H"
#endif
#endif

/* characters */
#define ARROW_DOWN	0x19
#define LEFT_HALF	0xDD
#define RIGHT_HALF	0xDE
#define MARK_LEFT	0xAF			/* around the current item, on a screen without colours */
#define MARK_RIGHT	0xAE
#define SMALL_LEFT	0x1A			/* around a line that is selected but not current, there */
#define SMALL_RIGHT	0x1B
#define DOT		7
#ifdef TD286
#define PRESSED		'\xFF\xDB'		/* two characters: %c shows the first, a blank */
#else
#define PRESSED		'\xDB'
#endif
#define SECTION_SIGN	0x15			/* on the screen; Ctrl-U gives this number, too. TDW takes it in an input line */

#define BLANK_PLACE	(-1)			/* in an item's place: below or beside the last one */

/* an attribute of the window's colours by its place in the set, where the place depends on something */
#define C_INPUT_BACK	10
#define C_LIST_BACK	11

/* TD286 calls three functions as static ones; in the overlays of the other programs they have entries in the stub */
#ifdef TD286
#define LOCAL		static
#else
#define LOCAL
#endif

/* how an item is drawn */
#define DS_PLAIN	0
#define DS_CURRENT	1
#define DS_PRESSED	2			/* by the mouse */
#define DS_TITLE	4			/* the title of a group again, but not its box */

typedef int (far pascal *listKeys)(window *w, listPane *l, int key);

LOCAL int far inputKey(window *w, int key);
#ifndef BC30
int far lineWasClicked(window *w, int row, int line);
#endif
LOCAL int far scrollListPane(window *w, int what);
LOCAL void far rememberInput(dialog *d, int item, char *text, int flags);
void far showPane(window *w, int what);
int far dialogToKey(window *w, int key);

/* by FIND_ */
static listKeys keyFunctions[] = { listKey, findSortedLine, findAnyLine };
/* keys that belong to the text and not to its history */
static int editingKeys[] = { K_LEFT, K_RIGHT, K_HOME, K_END, K_BACKSPACE, K_CTRL_S, K_CTRL_D, K_CTRL_H, 0 };
#ifdef BC30
static paneType inputPane = { showPane, inputKey, 0, scrollListPane, 0, 0 };
static paneType linesPane = { showPane, dialogToKey, 0, scrollListPane, 0, 0 };
#else
static paneType inputPane = { showPane, inputKey, lineWasClicked, scrollListPane, 0, 0 };
static paneType linesPane = { showPane, dialogToKey, lineWasClicked, scrollListPane, 0, 0 };
#endif
static windowType dialogType = { 0, SET_DIALOG, WB_SINGLE, 0, 0, W_NONE, 0, 0 };
static char idleTimes[] = { 0, 4, 1 };		/* clock ticks between lines, while the mouse is held on an edge */

char dialogState;			/* DIALOG_ */
static itemState *activeItem;		/* the input line or list that is being used */
static char findMethod;		/* FIND_ of the current list */
static char showLetters;		/* LS_ */
#define LS_NO		0
#define LS_YES		1		/* the letters that select an item have another colour */
#define LS_REDRAW	2		/* they are to have it: draw all items again */
static char historyLinesWanted;		/* the user wants to see the history of an input line */
static char screenIsOld;		/* it has to be brought to the screen */
static int backColour;		/* the background that the dialog's colours really have; it changes for lists and lines */
static char isNarrowed;		/* the current pane is 2 columns shorter, for the arrow beside an input line */
char moreAtEdges;			/* TC_: there is text out of sight */
#define TC_LEFT		1
#define TC_RIGHT	2
static place nextBoxPosition;		/* where a check box without a place of its own goes */

/* what a dialog that is opened on top of another has to put back */
typedef struct {
	itemState *activeItem;
	char findMethod;
	char showLetters;
	char historyLinesWanted;
	char screenIsOld;
	int backColour;
	char isNarrowed;
} savedState;

static void near pascal clearBox(window *w, rectangle *r, int colour);
static void near pascal drawItem(dialogItem *i, int state, window *w);
static int near pascal editKey(window *w, int key);

/* is the current item an input line in which one can type? */
static int near canType(void)
{
	return activeItem->isInput && activeItem->editable;
}

/* does the current pane have an arrow that opens the history? It needs more than one line there */
static int near pascal hasArrow(window *w)
{
	return insideHeight(w) == 1 && getSizeOfList(activeItem->lines) > 1;
}

/* the pane without the place of the arrow; gives back whether it was so before */
static int near reserveRight(window *w)
{
	int was = isNarrowed;

	if (activeItem->isInput && !isNarrowed) {
		w->inside.right -= 2;
		isNarrowed = 1;
	}
	return was;
}

static void near releaseRight(window *w, int was)
{
	if (was == 0 && activeItem->isInput && isNarrowed != 0) {
		w->inside.right += 2;
		isNarrowed = 0;
	}
}

/* the show function of the panes: draws the current list, or the open history. WHAT is SL_. On a screen without colours, marks beside
   the line show which one is selected */
void far showPane(window *w, int what)
{
	place at;
	int background = w->colours->background;
	int changed = 0;
	int was;
	int stateBefore = dialogState;

	if (canType()) {
		w->colours->background = w->colours->inputBackground;
		if (what == SL_SELECTED)
			dialogState = DIALOG_HISTORY;
		else if (what == SL_ALL)
			activeItem->lines->typed = strlen(listItem(activeItem->lines->from.items.lines, activeItem->lines->line));
	} else
		w->colours->background = w->colours->barBackground;
	was = reserveRight(w);
	if (findMethod)
		showListAndCursor(w, activeItem->lines, what);
	else
		showList(w, activeItem->lines, what);
	releaseRight(w, was);
	if (w->colours->flat) {
		w->attribute = what == SL_SELECTED ? w->colours->selectedText | w->colours->background2
			: w->colours->titleText | w->colours->background;
		if (what != SL_ALL) {
			at.column = 0;
			at.row = activeItem->lines->line - activeItem->lines->top;
			putCharacter(w, &at, what == SL_SELECTED ? MARK_LEFT : ' ');
			at.column = insideWidth(w) - 1;
			putCharacter(w, &at, what == SL_SELECTED ? MARK_RIGHT : ' ');
		}
		if (what != SL_SELECTED && activeItem->lines->marked != 0) {
			at.column = 0;
			at.row = activeItem->lines->marked - activeItem->lines->top;
			if (between(at.row, 0, insideHeight(w) - 1)) {
				putCharacter(w, &at, SMALL_LEFT);
				at.column = insideWidth(w) - 1;
				putCharacter(w, &at, SMALL_RIGHT);
			}
		}
		changed = 1;
	}
	if (changed != 0 && !screenIsOld)
		showWindow(w);
	if (!screenIsOld && what == SL_SELECTED)
		scrollListPane(w, 0);
	w->colours->background = background;
	dialogState = stateBefore;
}

#ifndef BC30
/* the click function of the panes: the line stays coloured */
int far lineWasClicked(window *w, int row, int line)
{
	return activeItem->lines->marked = row;
}
#endif

/* the mark function of the panes: the scroll bars of a list, the arrow of an input line, or a click on the ends of a text that is too long for its line.
   WHAT is as for useBars() */
LOCAL int far scrollListPane(window *w, int what)
{
	rectangle vertical;
	rectangle horizontal;
	int background = w->colours->background;
	int result = 0;
	int first = 1;

	w->colours->background = canType() ? w->colours->inputBackground : w->colours->barBackground;
	if (activeItem->lines == 0)
		result = 0;
	else if (what & PM_SIDEWAYS) {
		what &= 0x7FFF;
		if (what == BA_PRESSED) {
			place at;

			WHOLE(at) = WHOLE(lastMouseEvent()->at);
			barAreas(w, &vertical, &horizontal);
			for (;;) {
				if (at.column == horizontal.left) {
					result = 1;
					if ((moreAtEdges & TC_LEFT) && activeItem->shift != 0) {
						activeItem->shift--;
#ifdef BC30
						if (0)			/* match: a test that is never true, here and below; what it was is not known */
							result = 1;
#endif
						activeItem->cursor--;
						result = 2;
					}
				} else if (at.column == horizontal.right) {
					result = 1;
					if (moreAtEdges & TC_RIGHT) {
						int width = widthOf(&horizontal) - 3;

						if (strlen(activeItem->text) - width > activeItem->shift) {
							activeItem->shift++;
#ifdef BC30
							if (0)
								result = 1;
#endif
							activeItem->cursor++;
							result = 2;
						}
					}
				}
				if (result != 2)
					break;
				editKey(w, 0);
				if (!stillPressed(what, first))
					break;
				first = 0;
				markLine(w, PM_SHOW);
			}
		}
	} else if (canType() && hasArrow(w)) {
		int several = getSizeOfList(activeItem->lines) > 1;

		if (what == BA_DRAW) {
			place at;

			w->colours->background = backColour;
			at.column = insideWidth(w) - 1;
			at.row = 0;
			w->attribute = w->colours->arrowText | w->colours->background;
			putCharacter(w, &at, several ? RIGHT_HALF : ' ');
			at.column += 2;
			putCharacter(w, &at, several ? LEFT_HALF : ' ');
			at.column--;
			w->attribute = several ? w->colours->selectedText | w->colours->buttonBackground
				: w->colours->shadow | w->colours->background;
			putCharacter(w, &at, ARROW_DOWN);
			toScreen(areaAt(w->image), &w->frame);
		} else if (several && what == BA_PRESSED)
			result = historyLinesWanted = 1;
	} else if (what == BA_DRAW) {
		int count = getSizeOfList(activeItem->lines);
		int position;
		place at;
		int height;
		int was = isNarrowed;

		if (isNarrowed != 0) {
			w->inside.right += 2;
			isNarrowed = 0;
		}
		barAreas(w, &vertical, &horizontal);
		if (was) {
			w->inside.right -= 2;
			isNarrowed = 1;
		}
		height = heightOf(&vertical);
		if (insideHeight(w) == 1 || count <= height)
			position = -1;
		else {
			height -= 2;
			if (height > 1) {
#ifdef BC30
				register int range;

				range = count - height - 2;
				position = (range ? (activeItem->lines->top - 1) * (height - 1) / range : 0) + 1;
#else
				int range;

				position = ((range = count - height - 2) != 0 ? (activeItem->lines->top - 1) * (height - 1) / range : 0) + 1;
#endif
			} else
				position = 0;
		}
		if (isNarrowed != 0)
			w->inside.right += 2;
		useBars(w, what, &at, &vertical, &horizontal, position, -1);
		if (isNarrowed != 0)
			w->inside.right -= 2;
	} else {
		int stateBefore = dialogState;
		int function = findMethod;

		if (canType()) {
			dialogState = DIALOG_HISTORY;
			findMethod = FIND_SORTED;
		}
		result = markCurrentItem(w, activeItem->lines, what, findMethod);
		scrollListPane(w, 0);
		dialogState = stateBefore;
		findMethod = function;
	}
	w->colours->background = background;
	return result;
}

/* write TEXT, with another colour for the letter that selects the item */
static void near pascal putLabel(window *w, place *where, dialogItem *i, char *text)
{
	place at;
	char *rest;
	char buffer[64];

	WHOLE(at) = WHOLE(*where);
	rest = 0;
	strcpy(buffer, text);
	if ((i->flags & DF_CENTRED) || i->kind == DI_BUTTON)
		at.column += (insideWidth(w) - strlen(buffer)) / 2;
	if (i->key != 0 && !(i->flags & DF_HIDDEN))
		rest = strchr(buffer, i->key);
	if (rest == 0)
		putText(w, &at, text);
	else {
		char letter[2];
		int attribute = w->attribute;

		letter[0] = *rest;
		letter[1] = 0;
		*rest = 0;
		rest++;
		putText(w, &at, buffer);
		at.column += strlen(buffer);
		if (showLetters != 0)
			if (w->colours->flat)
				w->attribute = w->colours->letterText;
			else
				w->attribute = (w->attribute & 0xF0) | w->colours->letterText;
		putText(w, &at, letter);
		at.column++;
		w->attribute = attribute;
		putText(w, &at, rest);
	}
}

/* the key function of a list; 0 when KEY is one of the dialog, -1 when the list says that it is like Enter */
int far dialogToKey(window *w, int key)
{
	int result;

	if (key != 0) {
		int background = w->colours->background;
		int was;

		if (key & K_MOUSE)			/* line 0 is that of the title */
			key -= FRAME_EDGE;
		w->colours->background = canType() ? w->colours->inputBackground : w->colours->barBackground;
		showPane(w, SL_PLAIN);
		was = reserveRight(w);
		result = keyFunctions[findMethod](w, activeItem->lines, key);
		releaseRight(w, was);
		if (result == 0 && KEYOF(activeItem) != 0) {
			result = KEYOF(activeItem)(activeItem->lines, key);
			showPane(w, SL_ALL);
		}
		showPane(w, SL_SELECTED);
		w->colours->background = background;
		if (result == 0 && altCharacter(key))
			return 0;
		if (result == -1)
			return -1;
	}
	return 1;
}

static int near currentRow(void)
{
	return activeItem->lines->line - activeItem->lines->top;
}

/* in the columns on both sides of the text, show whether it goes on there */
static void near pascal showSides(window *w, char *text, int shift, int row, int width, int colour)
{
	int far *cell = (int far *)areaAt(w->image) + widthOf(&w->frame) * (row + w->inside.top - w->frame.top)
		+ w->inside.left - w->frame.left;

	moreAtEdges = 0;
	if (shift) {
		*cell = CELLOF(colour, TO_LEFT);
		moreAtEdges |= TC_LEFT;
	}
	if (strlen(text) > shift + width - 1) {
		cell += width + 1;
		*cell = CELLOF(colour, TO_RIGHT);
		moreAtEdges |= TC_RIGHT;
	}
}

static void near pascal clearSides(window *w, int row, int width, int colour)
{
	int far *cell = (int far *)areaAt(w->image) + widthOf(&w->frame) * (row + w->inside.top - w->frame.top)
		+ w->inside.left - w->frame.left;

	moreAtEdges = 0;
	*cell = CELLOF(colour, ' ');
	cell += width;
	*cell = CELLOF(colour, ' ');
	cell++;
	*cell = CELLOF(colour, ' ');
	showLine(w, row);
}

#ifndef INSTALLER
/* for pickFromList(): the names that can complete what is typed */
char * far completionName(int n, list *names)
{
	if (n == 0)
		return "---List truncated---";
	nameText((int)listItem(names, n), scratch);
	return scratch;
}

int far listNamesCount(list *names)
{
	return listCount(names);
}

static int near pascal underscores(char *name)
{
	char *s;

	for (s = name; *s != 0 && *s == '_'; s++)
		;
	return s - name;
}

/* how many underscores NAME has at its beginning that were not typed */
static int near pascal extraUnderscores(char *name, char *typed)
{
	return underscores(name) - underscores(typed);
}

#endif
/* do what KEY says to the text of the current input line, and draw it; with 0, only draw it. Gives back a key for the
   dialog, or 0. Ctrl-N completes the name before the cursor, or shows a list of the names that would complete it */
static int near pascal editKey(window *w, int key)
{
	int position;
	int width;
#ifdef HAS_CLIPBOARD
	int background;
#endif
	int shift;
	int length;
	int column;
	char *initial;
#ifdef HAS_CLIPBOARD
	char *pasted;
#endif
	char *cursor;
	place onScreen;
	place at;
	int rest;				/* characters from the cursor on, with the 0 */
	int colour;
	char *text;

	width = insideWidth(w) - 2 - hasArrow(w);
	shift = activeItem->shift;
	initial = listItem(activeItem->lines->from.items.lines, activeItem->lines->line);
	text = activeItem->text;
	cursor = activeItem->cursor;
	colour = w->colours->selectedText | w->colours->background;
	WHOLE(at) = 1;
	if (activeItem->untouched != 0) {
		strcpy(text, initial);
		cursor = text + (length = strlen(text));
	}
	rest = (length = strlen(text)) + 1 - (cursor - text);
	if (menuPressed())
		key = K_MENU;
	switch (key) {
	case K_DEL:
	case K_CTRL_G:
		if (activeItem->editable != 0)
			movmem(cursor + 1, cursor, rest - 1);
		break;
	case K_LEFT:
	case K_CTRL_S:
		if (cursor > text)
			cursor--;
		break;
	case K_RIGHT:
	case K_CTRL_D:
		if (*cursor != 0)
			cursor++;
		break;
	case K_HOME:
		cursor = text;
		break;
	case K_END:
		cursor += rest - 1;
		break;
	case K_CTRL_LEFT:
	case K_CTRL_A:
		nameLeft(&cursor, text);
		break;
	case K_CTRL_RIGHT:
	case K_CTRL_F:
		nameRight(&cursor);
		break;
#ifndef INSTALLER
	case K_CTRL_N:
		if (activeItem->editable != 0) {
			int start = cursor - text;
			char *typed = findName(text, &start);
			if (nameCase == CASE_SMALL)
				lowerCase(typed);
			else if (nameCase == CASE_CAPITALS)
				toCapitals(typed);
			if (typed != 0) {
				int skipped = 0;
				list *names;
				switch (listCount(names = namesBeginning(typed))) {
				case 0:
					break;
				case 1:
					nameText((int)listItem(names, 1), scratch);
					skipped = extraUnderscores(scratch, typed);
					cursor += changeName(text, cursor - text, strlen(typed), scratch + skipped);
					break;
				default: {
					itemState *state = activeItem;
					int background = w->colours->background;
					int chosen;

					w->colours->background = backColour;
#ifdef BC30
					chosen = pickToPaste(&listTitles[PICK_NAME], (lineText)completionName, (lineCounter)listNamesCount, 0L,
						(void far *)names, FIND_SORTED);
#else
					chosen = pickFromList(&listTitles[PICK_NAME], (lineText)completionName, 0L, (lineCounter)listNamesCount, 0L,
						(void far *)names, FIND_SORTED);
#endif
					activeItem = state;
					w->colours->background = background;
#ifdef BC30
					if (chosen != 0) {
						if (chosen < 0) {	/* the button "Paste": the name enters the line, too */
							chosen = -chosen;
							waitingKey = K_ENTER;
						}
#else
					if (chosen > 0) {
#endif
						nameText((int)listItem(names, chosen), scratch);
						skipped = extraUnderscores(scratch, typed);
						cursor += changeName(text, cursor - text, strlen(typed), scratch + skipped);
					}
					break;
				}
				}
				disposeList(names);
				dispose(typed);
			}
		}
		break;
#endif
	case K_CTRL_Y:
		/* bug (read, not run): from the cursor on, it also erases a text that cannot be edited */
		if (cursor != text && activeItem->editable != 0)
			cursor = text;
		*cursor = 0;
		break;
	case K_CTRL_L:
		cursor = text;
		strcpy(cursor, initial);
		break;
	case K_BACKSPACE:
	case K_CTRL_H:
		if (cursor > text && activeItem->editable != 0) {
			cursor--;
			movmem(cursor + 1, cursor, rest);
			if (shift)
				shift--;
		}
		break;
	case K_RIGHT_CLICK:
		return K_ENTER;
	case K_CLICK: {
		mouseEvent *e = lastMouseEvent();

		if ((column = paneAt(w, &e->at, 1)) >= 0) {
			column = (column >> 8) & 0x7F;
			goto toColumn;		/* match: as if the mouse had been moved there */
		}
#if defined(BC30) && (defined(TD286) || !defined(HAS_CLIPBOARD))
		else
			break;
#endif
		break;
	}
#ifdef HAS_CLIPBOARD
	case K_PASTE:
		background = w->colours->background;
		w->colours->background = backColour;
		if (activeItem->editable != 0) {
			int enters = activeItem->pasteAs & PASTE_ENTERS;

			if ((pasted = clipToPaste((unsigned char)activeItem->pasteAs, &enters, w->title)) != 0) {
				if (activeItem->untouched || enters)
					cursor = text;
				else {
					int added;

					if (cursor + (added = strlen(pasted)) < text + INPUT_ROOM)
						movmem(cursor, cursor + length, INPUT_ROOM - added - (cursor - text));
				}
				strncpy(cursor, pasted, INPUT_ROOM - (cursor - text));
				dispose(pasted);
				if (enters)
					waitingKey = K_ENTER;
			}
		}
		w->colours->background = background;
		break;
#endif
	default:
		if (key & K_MOUSE) {
			mouseEvent *e = lastMouseEvent();

			column = ((key >> 8) & 0x7F) - 1;
			if ((e->buttons & MB_LEFT) && column >= 0) {
toColumn:
				cursor = text + smaller(strlen(text), shift + column);
				if (currentRow() != (key & 0xFF)) {
					activeItem->lines->typed = column;
					if (getSizeOfList(activeItem->lines) > 1) {
						showPane(w, SL_ALL);
						clearSides(w, at.row, width, colour);
						inputKey(w, key);
						return 0;
					}
				}
			}
		} else {
			char *end;

			if ((end = text + strlen(text)) < cursor) {
				rest += cursor - end;
				cursor = end;
			}
			if (HAS_CHARACTER(key) && activeItem->editable != 0) {
				key &= 0xFF;
#ifdef TDW
				if (key >= ' ' || key == SECTION_SIGN) {
#else
				if (key >= ' ') {
#endif
					if (activeItem->untouched != 0) {
						cursor = text;
						*cursor = 0;
						shift = 0;
						rest = 1;
					}
					if (cursor + rest < text + INPUT_ROOM) {
						movmem(cursor, cursor + 1, rest);
						*cursor++ = key;
					} else
						shortBeep();
					break;
				}
			}
			if (altCharacter(key))
				return key;
			if (key != 0)
				errorBeep();
		}
#ifndef BC30
		break;
#endif
	case K_INS:
#if defined(BC30) && !defined(HAS_CLIPBOARD)
	case K_PASTE:
#endif
		break;
	}
	length = strlen(text);
	position = cursor - text;
	shift = position < shift ? position : shift + width - 1 > position ? shift : position - width + 1;
	WHOLE(onScreen) = FIRST(&w->inside);
	onScreen.row += at.row = currentRow();
	onScreen.column += (activeItem->lines->typed = position - shift) + 1;
	placeCursor(&onScreen);
	w->attribute = colour;
	fillLine(w, at.row, ' ');
	putText(w, &at, text + shift);
	showSides(w, text, shift, at.row, width, w->colours->symbol | w->colours->background);
	showWindow(w);
	activeItem->untouched = 0;
	activeItem->cursor = cursor;
	activeItem->shift = shift;
	return 0;
}

static int near pascal isEditingKey(int key)
{
	int *k = editingKeys;

	while (*k)
		if (*k++ == key)
			return 1;
	return 0;
}

/* the key function of an input line */
LOCAL int far inputKey(window *w, int key)
{
	int result = 1;
	int background = w->colours->background;

	w->colours->background = canType() ? w->colours->inputBackground : w->colours->barBackground;
	switch (key) {
	case K_DOWN:
		if (!historyLinesWanted && hasArrow(w)) {
			historyLinesWanted = 1;
			break;
		}
	case K_UP:
	case K_PGUP:
	case K_PGDN:
	case K_CTRL_PGUP:
	case K_CTRL_PGDN:
	case K_CTRL_C:
	case K_CTRL_E:
	case K_CTRL_R:
	case K_CTRL_X:
		clearSides(w, currentRow(), insideWidth(w) - 2 - hasArrow(w), w->colours->selectedText | w->colours->background);
		showPane(w, SL_ALL);
	}
	if (key == K_CTRL_L || key == K_CLICK || isEditingKey(key) || altCharacter(key)
			|| HAS_CHARACTER(key) && (key & 0xFF) >= ' ' && (key & 0xFF) < 0x7F)
		result = 0;
	else {
		int line = activeItem->lines->line;
		int was;

		if (key & K_MOUSE)			/* line 0 is that of the title */
			key -= FRAME_EDGE;
		was = reserveRight(w);
		result = keyForHistory(w, activeItem->lines, key);
		releaseRight(w, was);
		if (!(key & K_MOUSE)) {
			activeItem->lines->typed = strlen(listItem(activeItem->lines->from.items.lines, activeItem->lines->line));
			showPane(w, SL_ALL);
		} else {
			if (activeItem->lines->line != line) {
				showPane(w, SL_ALL);
				activeItem->untouched = 1;
			}
			result = 0;
		}
		if (result != 0)
			showPane(w, SL_SELECTED);
	}
	showCursor();
	if (result == 0)
		result = editKey(w, key);
	else {
		activeItem->lines->shift = 0;
		activeItem->untouched = 1;
		activeItem->shift = 0;
		result = 0;
	}
	w->colours->background = background;
	return result;
}

/* the number of the item at a place of the dialog, or NO_ITEM */
static int near pascal itemAt(dialog *d, place *at)
{
	int n;
	dialogItem *i;

	for (n = 0; (i = &d->items[n])->kind != DI_END; n++) {
		rectangle r;

		r = *(rectangle *)&i->at;
		if (i->flags & DF_HIDDEN)
			continue;
		switch (i->kind) {
		case DI_CHECK:
		case DI_RADIO:
			LAST(&r) = FIRST(&r);
			r.right += strlen(i->text) + 4;
			break;
		case DI_INPUT:
			if (heightOf((rectangle *)&i->at) == 1 && getSizeOfList(STATEOF(i)->lines) > 1)
				r.right += 2;
		case DI_LIST:
			LAST(&r) += FIRST(&r) + 1;
			break;
		case DI_BUTTON:
			if (i->size.column == 0)
				r.right = strlen(i->text) + 1;
			else
				r.right = i->size.column + 1;
			r.bottom = 0;
			LAST(&r) += FIRST(&r);
			break;
		default:
			continue;
		}
		if (isInside(&r, at))
			return n;
	}
	return NO_ITEM;
}

static void near pascal clearBox(window *w, rectangle *r, int colour)
{
	w->attribute = colour;
	placePane(w, r);
	clearInside(w);
}

/* draw item I in the image; STATE is DS_. An input line or a list is the current one from then on */
static void near pascal drawItem(dialogItem *i, int state, window *w)
{
	int flat = w->colours->flat;
	int framed;
	char buffer[80];
	rectangle r;
	place at;
	int titleColour;
	int listColour;
	int inputColour;
	int plainColour;
	int on;

	WHOLE(at) = WHOLE(i->at);
	on = i->flags & DF_ON;
	FIRST(&r) = WHOLE(at);
	plainColour = w->colours->text | w->colours->background;
	inputColour = w->colours->markedText | w->colours->inputBackground;
	if (state & DS_CURRENT) {
		titleColour = w->colours->selectedText | w->colours->background;
		listColour = w->colours->selectedText | w->colours->barBackground;
	} else {
		titleColour = w->colours->titleText | w->colours->background;
		listColour = w->colours->titleText | w->colours->barBackground;
	}
	FIRST(&r) += FRAME_EDGE;
	LAST(&r) = FIRST(&r);
	LAST(&r) += WHOLE(i->size) + FRAME_EDGE;
	selectPane(w, -1);
	hideCursor();
	if (i->flags & DF_ERASED) {
		switch (i->kind) {
		case DI_LINE:
		case DI_LIST:
		case DI_INPUT:
			clearBox(w, &r, plainColour);
		}
	} else
		switch (i->kind) {
		case DI_RADIO:
			sprintf(buffer, "%c(%c) ", (state & DS_CURRENT) && flat ? MARK_LEFT : ' ', on ? DOT : ' ');
			goto drawBox;			/* match: the two cases share all that follows */
		case DI_CHECK:
			sprintf(buffer, "%c[%c] ", (state & DS_CURRENT) && flat ? MARK_LEFT : ' ', state & DS_PRESSED ? PRESSED : on ? 'X' : ' ');
drawBox:
			w->attribute = listColour;
			if (at.column == BLANK_PLACE) {
				WHOLE(at) = WHOLE(i->at) = WHOLE(nextBoxPosition);
				nextBoxPosition.column += strlen(i->text) + 8;
			}
			if (at.row == BLANK_PLACE) {
				WHOLE(at) = WHOLE(i->at) = WHOLE(nextBoxPosition);
				nextBoxPosition.row++;
			}
			putText(w, &at, buffer);
			if (state & DS_CURRENT) {
				place cursor;

				WHOLE(cursor) = WHOLE(at);
				cursor.column += w->frame.left + 3;
				cursor.row += w->frame.top + 1;
				placeCursor(&cursor);
				showCursor();
			}
			at.column += 5;
			putLabel(w, &at, i, i->text);
			break;
		case DI_LINE:
			if (i->size.column != 0) {
				LAST(&r) -= 2 * FRAME_EDGE;
				clearBox(w, &r, plainColour);
				selectPane(w, -1);
			}
			if (i->text != 0) {
				if (i->flags & DF_CENTRED)
					at.column += (insideWidth(w) - strlen(i->text)) / 2;
				w->attribute = plainColour;
				strcpy(buffer, i->text);
				shortenText(buffer, insideWidth(w));
				putText(w, &at, buffer);
			}
			break;
		case DI_BUTTON:
			if (i->size.column == 0)
				r.right = strlen(i->text) + 1;
			else
				r.right = i->size.column + 1;
			r.bottom = 0;
			LAST(&r) += FIRST(&r) + FRAME_EDGE;
			clearBox(w, &r, plainColour);
			LAST(&r) -= FRAME_EDGE;
			if (state & DS_PRESSED) {
				r.left++;
				r.right++;
			}
			clearBox(w, &r, i->flags & DF_HIDDEN ? w->colours->shadow | w->colours->background
				: state & DS_CURRENT ? w->colours->selectedText | w->colours->buttonBackground
				: on ? w->colours->defaultText | w->colours->buttonBackground
				: w->colours->titleText | w->colours->buttonBackground);
			LAST(&r) -= FIRST(&r);
			FIRST(&r) = 0;
			if (flat) {
				if (!(state & DS_PRESSED)) {
					putCharacter(w, (place *)&r.left, '[');
					putCharacter(w, (place *)&r.right, ']');
				}
			} else if (!(state & DS_PRESSED)) {
				int attribute = w->attribute;

				w->attribute = w->colours->titleText | w->colours->background;
				shadowButton(w, &r);
				w->attribute = attribute;
			}
			putLabel(w, (place *)&r.left, i, i->text);
			if (flat) {
				char left;
				char right;

				if (state & DS_CURRENT) {
					left = MARK_LEFT;
					right = MARK_RIGHT;
				} else if (on) {
					left = SMALL_LEFT;
					right = SMALL_RIGHT;
				} else
					left = right = ' ';
				w->attribute = w->colours->text | w->colours->background;
				r.left--;
				r.right++;
				if (state & DS_PRESSED) {
					r.left--;
					putCharacter(w, (place *)&r.left, ' ');
					r.left++;
				} else {
					r.right++;
					putCharacter(w, (place *)&r.right, ' ');
					r.right--;
				}
				putCharacter(w, (place *)&r.left, left);
				putCharacter(w, (place *)&r.right, right);
			}
			break;
		case DI_LIST:
		case DI_INPUT:
			activeItem = STATEOF(i);
			/* match: written as a denial, or the last test compiles to another instruction */
			framed = !(i->kind == DI_INPUT && !activeItem->untouched);
			if (i->flags & DF_OPEN) {
				w->attribute = w->colours->selectedText | w->colours->inputBackground;
				if (framed) {
					r.left--;
					r.right++;
					drawInnerBox(w, &r, WB_DOUBLE, w->attribute);
					r.left++;
					r.right--;
				}
			} else
				w->attribute = flat ? plainColour : titleColour;
			putLabel(w, &at, i, STATEOF(i)->title);
#ifdef BC30
			if (i->kind == DI_LIST || i->of.input.pasteAs == 0)
#else
			if (i->kind == DI_LIST || (i->flags & DF_FROM_HISTORY))
#endif
				w->attribute = listColour;
			else
				w->attribute = inputColour;
			WHOLE(nextBoxPosition)++;
			r.bottom--;
			r.top++;
			if (!(i->flags & DF_OPEN)) {
				int height = heightOf(&r);

				if (framed)
					drawInnerBox(w, &r, WB_BLANK, w->attribute);
				if (height > 1 && getSizeOfList(activeItem->lines) > height)
					r.right--;
			}
			placePane(w, &r);
			if (i->kind == DI_INPUT && (i->flags & DF_HIDDEN)) {
#ifdef BC30
				clearBox(w, &r, w->colours->fieldText | COLOUR(w, i->of.input.pasteAs == 0 ? C_LIST_BACK : C_INPUT_BACK));
#else
				clearBox(w, &r, w->colours->fieldText | COLOUR(w, i->flags & DF_FROM_HISTORY ? C_LIST_BACK : C_INPUT_BACK));
#endif
				putText(w, &origin, "<Not available>");
				if (hasArrow(w)) {
					place arrow;

					arrow.column = insideWidth(w) - 1;
					arrow.row = 0;
					w->attribute = plainColour;
					putCharacter(w, &arrow, ' ');
					arrow.column++;
					putCharacter(w, &arrow, ARROW_DOWN);
					arrow.column++;
					putCharacter(w, &arrow, ' ');
				}
				break;
			}
			if (state == DS_PLAIN && !(i->flags & DF_NO_LINE))
				activeItem->lines->marked = activeItem->lines->line;
			else
				activeItem->lines->marked = 0;
			switch (i->kind) {
			case DI_INPUT:
				addPane(w, 0, 0, &inputPane);
#ifdef BC30
				activeItem->pasteAs = i->of.input.pasteAs;
#else
				activeItem->editable = !(i->flags & DF_FROM_HISTORY);
#endif
				if (!activeItem->untouched) {
					showCursor();
					break;
				}
#ifdef BC30
				else
#endif
				clearBox(w, &r, w->attribute);
				if (insideHeight(w) == 1) {
					place end;

					w->attribute = plainColour;
					end.column = insideWidth(w);
					end.row = 0;
					putCharacter(w, &end, ' ');
					end.column++;
					if (end.column + w->inside.left < w->frame.right)
						putCharacter(w, &end, ' ');
				}
				showPane(w, SL_ALL);
				if (state == DS_CURRENT) {
					showPane(w, SL_SELECTED);
					showCursor();
					findMethod = FIND_NOTHING;
				}
				break;
			case DI_LIST:
				addPane(w, 0, 0, &linesPane);
				showPane(w, SL_ALL);
				if (state != DS_PLAIN) {
					findMethod = i->of.choice.flags & DC_KEYS;
					showPane(w, SL_SELECTED);
				}
#ifdef BC30
				break;
#endif
			}
			break;
		case DI_TEXT:
			w->attribute = titleColour;
			WHOLE(nextBoxPosition) = FIRST(&r);
			/* bug (read, not run): the ! takes the flags and not the test, so that no frame is ever drawn */
			if (state == DS_PLAIN && !i->flags & DF_GROUP)
				drawInnerBox(w, &r, WB_SINGLE, titleColour);
			at.column++;
			if (flat)
				w->attribute = plainColour;
			putText(w, &at, i->text);
			if ((i->flags & DF_GROUP) && state == DS_PLAIN) {
				FIRST(&r) += FRAME_EDGE;
				LAST(&r) -= FRAME_EDGE;
				clearBox(w, &r, listColour);
			}
#ifdef BC30
			break;
#endif
		}
}

/* ---- the groups of items, and which item can be reached */
static int near pascal beginsGroup(dialog *d, int item)
{
	return d->items[item].flags & DF_GROUP;
}

static int near pascal canStop(dialog *d, int item)
{
	return (d->items[item].flags & (DF_STOP | DF_HIDDEN)) == DF_STOP;
}

static int near pascal isRadioButton(dialogItem *i)
{
	return i->kind == DI_RADIO;
}

/* the item is no longer the current one; of a group, no longer the one that is on */
static void near pascal leaveItem(dialog *d, int item, window *w)
{
	dialogItem *i;

	i = &d->items[item];
	if (isRadioButton(i))
		i->flags &= ~DF_ON;
	drawItem(i, DS_PLAIN, w);
}

static void near pascal enterItem(dialog *d, int item)
{
	dialogItem *i;

	i = &d->items[item];
	if (isRadioButton(i))
		i->flags |= DF_ON;
}

/* for forEach(): if ITEM is the same text as TEXT, take it out of the history; 0 then, which ends the search */
int far removeCopy(char *item, char *text, int number)
{
	if (strcmp(item, text) == 0) {
		removeRange(activeItem->history, number, 1, 1);
		return 0;
	}
	return 1;
}

static int near pascal hasLines(dialogItem *i)
{
	return i->kind == DI_INPUT || i->kind == DI_LIST;
}

/* the first item of the group that ITEM is in; before the first group begins, the last item of the dialog */
static int near pascal groupStart(dialog *d, int item)
{
	while (!beginsGroup(d, item))
		if (--item < 0) {
			do
				item++;
			while (d->items[item].kind != DI_END);
			item--;
		}
	return item;
}

/* for waitDialogKey(), while no key waits: tells the handler, and draws what it has changed */
void far onNoKey(window *w, idleState *s)
{
	dialogItem *i;
	int n;
	int k;

	if (showLetters == LS_REDRAW) {
		for (i = s->d->items, n = 0; i->kind != DI_END; i++, n++)
			if (s->item != n && i->kind != DI_TEXT)
				drawItem(i, DS_PLAIN, w);
		drawItem(&s->d->items[s->item], DS_CURRENT, w);
		showLetters = LS_YES;
		showWindow(w);
	}
	if ((n = s->handler(s->d, s->item, DE_IDLE, s->context, 0)) != 0) {
		n--;
		for (k = 0; (i = &s->d->items[k])->kind != DI_END; k++)
			if (i->flags & DF_CHANGED) {
				i->flags &= ~DF_CHANGED;
				drawItem(i, DS_PLAIN, w);
				if (s->item == k)
					drawItem(i, DS_CURRENT, w);
			}
		drawItem(&s->d->items[n], s->item == n, w);
		showWindow(w);
	}
}

/* a button is the default one while it is the current item; when none is, the one that was so at the start */
static void near pascal chooseDefault(dialog *d, int item, window *w)
{
	dialogItem *i = &d->items[item];
	int n;
	int isButton = i->kind == DI_BUTTON;

	for (n = 0; (i = &d->items[n])->kind != DI_END; n++)
		if (i->kind == DI_BUTTON) {
			if (isButton && n == item || !isButton && (i->flags & DF_AT_START))
				i->flags |= DF_ON;
			else
				i->flags &= ~DF_ON;
			drawItem(i, n == item, w);
		}
}

static void near showDialogTitle(window *w, char far *title)
{
	farStrcpy(scratch, title);
	setCurrentTitle(w, scratch);
	addCloseBox(w);
}

/* closes the history below an input line, and draws all that it covered */
static void near pascal closeHistory(window *w, dialog *d, int item)
{
	dialogItem *i;
	int n;

	i = &d->items[item];
	if (i->flags & DF_OPEN) {
		rectangle r;
		itemState *state = STATEOF(i);
		int background = w->colours->background;
		i->flags &= ~DF_OPEN;
		i->size.row = 1;
		for (n = 0; (i = &d->items[n])->kind != DI_END; n++)
			i->flags |= DF_CHANGED;
		selectPane(w, -1);
		w->colours->background = backColour;
		w->attribute = w->colours->text | w->colours->background;
		clearInside(w);
		FIRST(&r) = WHOLE(origin);
		LAST(&r) = LAST(&w->frame) - FIRST(&w->frame);
		drawInnerBox(w, &r, WB_DOUBLE, w->colours->frame | w->colours->background);
#ifdef BC30
		dispose(w->title);
		w->title = 0;
#endif
		showDialogTitle(w, d->title);
		setInputString(d, item, 0, KEEP_TEXT);
		w->colours->background = background;
		state->lines->shift = 0;
		state->untouched = 1;
		state->shift = 0;
	}
}

static int near pascal keyToInput(window *w, itemState *state, int key)
{
	activeItem = state;
	return inputKey(w, key);
}

/* draw the title of ITEM's group anew */
static void near pascal drawGroupTitle(window *w, dialog *d, int item)
{
	if (isRadioButton(&d->items[item])) {
		int first = groupStart(d, item);

		if (first > 0) {
			dialogItem *i = &d->items[first - 1];

			if (i->kind == DI_TEXT && (i->flags & DF_GROUP) && i->text != 0)
				drawItem(i, DS_TITLE, w);
		}
	}
}

/* draws the first COUNT items as far as they have changed, and the titles of the groups: that of the group with CURRENT
   as current. Gives back whether there was one */
static int near pascal drawChanged(dialog *d, window *w, dialogItem *current, int count)
{
	dialogItem *i;
	dialogItem *first;
	int n;
	int any = 0;

	for (n = 0; n < count; n++) {
		i = &d->items[n];
		if (i->flags & DF_CHANGED) {
			i->flags &= ~DF_CHANGED;
			drawItem(i, DS_PLAIN, w);
			any = 1;
		}
		if (i->kind == DI_TEXT && (i->flags & DF_GROUP) && i->text != 0 && !(current->flags & DF_OPEN)) {
			any = 1;
			for (first = current; first != 0 && !(first->flags & DF_GROUP); first--)
				;
			if (i + 1 == first)
				drawItem(i, DS_CURRENT, w);
			else
				drawItem(i, DS_TITLE, w);
		}
	}
	return any;
}

#define MOST_SHOWN	5			/* lines of an open history */

/* if the user wants to see the history of input line I, make room for it */
static void near pascal openHistory(dialog *d, dialogItem *i)
{
	if (historyLinesWanted != 0 && !(i->flags & DF_OPEN)) {
		historyLinesWanted = 0;
		i->flags |= DF_OPEN | DF_CHANGED;
		i->size.row = smaller(getSizeOfList(activeItem->lines), smaller(MOST_SHOWN, heightOf((rectangle *)d) - 2 - i->at.row));
	}
}

static void near pascal saveState(savedState *s)
{
	s->activeItem = activeItem;
	s->findMethod = findMethod;
	s->showLetters = showLetters;
	s->historyLinesWanted = historyLinesWanted;
	s->screenIsOld = screenIsOld;
	s->backColour = backColour;
	s->isNarrowed = isNarrowed;
}

static void near pascal restoreState(savedState *s)
{
	activeItem = s->activeItem;
	findMethod = s->findMethod;
	showLetters = s->showLetters;
	historyLinesWanted = s->historyLinesWanted;
	screenIsOld = s->screenIsOld;
	backColour = s->backColour;
	isNarrowed = s->isNarrowed;
}

/* show the dialog, and let the user work with it until a button or HANDLER closes it: 0 when it was Esc */
int far runDialogBox(dialog *d, dialogHandler handler, void *context)
{
	dialogItem *i;
	int result = 1;
	int repeats = 0;
	int helpLine;
	int item;
	int n;
	int count;
	int cursorShown;
	window *w;
	window *before;
	dialogItem *left = 0;			/* the item that was the current one */
	rectangle r;
	place cursor;
	hintTable hints = setHints(0);
	char stateBefore = dialogState;
	savedState saved;

	d->open = 0;
	getPlace(&cursor);
	handler(d, NO_ITEM, DE_PREPARE, context, 0);
	r = *(rectangle *)&d->at;
	LAST(&r) += FRAME_EDGE;
	for (count = 0; (i = &d->items[count])->kind != DI_END; count++)
		if (i->flags & DF_AT_START)
			i->flags |= DF_ON;
		else
			i->flags &= ~DF_ON;
	if (d->atCursor) {
		FIRST(&r) += WHOLE(cursor) + FRAME_EDGE;
		LAST(&r) += WHOLE(cursor) + FRAME_EDGE;
	}
	dialogState = DIALOG_OPEN;
	if ((w = buildWindow(&r, &dialogType)) == 0) {
		handler(d, NO_ITEM, DE_CLOSED, context, 0);
		dialogState = stateBefore;
		setHints(hints);
		return 0;
	}
	if (menusOpen)
		helpLine = itemHint();
	saveState(&saved);
	isNarrowed = 0;
	backColour = w->colours->background;
	showLetters = LS_REDRAW;
	before = dialogWindow;
	dialogWindow = w;
	cursorShown = cursorIsShown();
	hideCursor();
	w->flags |= WF_CLOSEBOX | WF_CENTRED;
	if (d->title == 0)
		d->title = noText;
	showDialogTitle(w, d->title);
	w->flags |= WF_CLOSED;
	handler(d, NO_ITEM, DE_OPENED, context, 0);
	item = d->first;
	for (n = 0; n < count; n++) {
		dialogItem *i = &d->items[n];

		switch (i->kind) {
		case DI_INPUT: {
			list *history;
			char *initial = i->of.input.initial;
			itemState *s;

			s = activeItem = newZeroed(sizeof(itemState));
			if (i->of.input.history == 0) {
				history = newList(0);
				s->ownHistory = 1;
			} else {
				if (*i->of.input.history == 0)
					history = *i->of.input.history = newList(0);
				else
					history = *i->of.input.history;
				s->ownHistory = 0;
			}
#ifdef BC30
			s->history = history;
			if (!(i->flags & DF_FIXED_LINES)) {
				if (initial == 0)
					initial = noText;
				s->added = forEach(history, (visitor)removeCopy, initial);
				pushAndDispose(history, copyText(initial), historyLength + 1);
			}
#ifdef TD286				/* match: each compiler shows which way it was */
			s->lines = buildListPane(0L, history, LP_LIST);
			selectFirst(s->lines);
#else
			selectFirst(s->lines = buildListPane(0L, history, LP_LIST));
#endif
#else
			if (initial == 0)
				initial = noText;
			s->added = forEach(s->history = history, (visitor)removeCopy, initial);
			pushAndDispose(history, copyText(initial), historyLength + 1);
			s->lines = buildListPane(0L, history, LP_LIST);
			selectFirst(s->lines);
#endif
			s->lines->typed = strlen(listItem(s->lines->from.items.lines, s->lines->line));
			s->untouched = 1;
			s->title = i->text;
			s->text = newZeroed(INPUT_ROOM + 1);
			s->isInput = 1;
			i->text = (char *)s;
			break;
		}
		case DI_LIST: {
			itemState *s;

			s = activeItem = newZeroed(sizeof(itemState));
			if (i->of.choice.flags & DC_LIST)
				s->lines = buildListPane(0L, *LISTOF(i), LP_LIST);
			else {
#ifdef BC30
				s->lines = newFunctionPane(i->of.choice.source->text, i->of.choice.source->count,
					i->of.choice.source->colour, i->of.choice.source->context);
#else
				s->lines = newFunctionPane(i->of.choice.source->text, i->of.choice.source->value,
					i->of.choice.source->count, i->of.choice.source->context);
#endif
				KEYOF(s) = i->of.choice.source->key;
			}
			s->title = i->text;
			s->isInput = 0;
			i->text = (char *)s;
		}
		break;
		}
		drawItem(i, DS_PLAIN, w);
	}
	w->flags &= ~WF_CLOSED;
	screenIsOld = 1;
	d->open = 1;
	for (;;) {
		int key;
		int previous;
		char redrawn = 0;

		i = &d->items[item];
		setItemHint(i->line);
		helpId = i->help;
		openHistory(d, i);
		handler(d, item, DE_ENTERED, context, 0);
		if (drawChanged(d, w, i, count))
			screenIsOld = redrawn = 1;
		if (redrawn != 0)
			drawItem(i, DS_CURRENT, w);
		else if (!hasLines(i) || i != left) {
			drawItem(i, DS_CURRENT, w);
			screenIsOld = 1;
		}
		if (screenIsOld != 0) {
			showWindow(w);
			screenIsOld = 0;
		}
		while (!screenIsOld) {
			int edge;
			mouseEvent *e;
			char changed;
			idleState idle;

			idle.item = item;
			idle.d = d;
			idle.context = context;
			idle.handler = handler;
			key = waitDialogKey(w, (idler)onNoKey, &idle);
			if (handler(d, item, DE_KEY, context, key))
				key = K_ESC;
			if (historyLinesWanted != 0 || !(key & K_MOUSE) && key != K_CLICK && key != K_RIGHT_CLICK) {
				repeats = 0;
				break;
			}
			e = lastMouseEvent();
			if (hasLines(i) && (edge = keyAboveBelow(e, w)) != 0) {
				key = edge;
				waitTicks(idleTimes[repeats]);
				if (repeats < 2)
					repeats++;
#ifdef BC30
				markLine(w, PM_SHOW);
#endif
				break;
			}
			changed = e->changed;
			repeats = 0;
			if (changed & (ME_LEFT_DOWN | ME_RIGHT_DOWN)) {
				int clicked;
				int kind;
				place at;
				WHOLE(at) = WHOLE(e->at);
				WHOLE(at) -= FIRST(&w->frame) + FRAME_EDGE;
				clicked = itemAt(d, &at);
#ifdef BC30
				if (clicked != NO_ITEM && ((kind = d->items[clicked].kind) == DI_BUTTON || kind == DI_CHECK) || clicked != item) {
#else
				if ((clicked == NO_ITEM || (kind = d->items[clicked].kind) != DI_BUTTON && kind != DI_CHECK) && clicked == item)
					break;
				else {
#endif
					int pressed = 1;
					int flags = i->flags;
					place pressedAt;

					WHOLE(pressedAt) = WHOLE(at);
					onNoKey(w, &idle);
					if (clicked != NO_ITEM) {
						dialogItem *c = &d->items[clicked];

						closeHistory(w, d, item);
						i->flags |= DF_CHANGED;
						if (c->kind == DI_LIST || c->kind == DI_INPUT) {
							activeItem = STATEOF(c);
							activeItem->lines->line = activeItem->lines->top + at.row - c->at.row - 1;
						}
						drawChanged(d, w, c, count);
						drawGroupTitle(w, d, item);
						handler(d, clicked, DE_ENTERED, context, 0);
						drawChanged(d, w, c, count);
						drawItem(c, DS_CURRENT | DS_PRESSED, w);
						showWindow(w);
					}
					while ((e = nextMouseEvent()) == 0 || e->buttons != 0) {
						if (e != 0) {
							WHOLE(at) = WHOLE(e->at);
							WHOLE(at) -= FIRST(&w->frame) + FRAME_EDGE;
						}
						if (clicked != NO_ITEM) {
							if (itemAt(d, &at) == clicked) {
								if (pressed == 0) {
									dialogItem *c = &d->items[clicked];

									if (c->kind == DI_LIST || c->kind == DI_INPUT) {
										/* bug (read, not run): this is the item that was the current one, and not C */
										activeItem = STATEOF(i);
										activeItem->lines->line = activeItem->lines->top + at.row - i->at.row - 1;
									}
									drawItem(c, DS_CURRENT | DS_PRESSED, w);
									showWindow(w);
									pressed = 1;
								}
							} else if (pressed != 0) {
								drawItem(&d->items[clicked], DS_PLAIN, w);
								showWindow(w);
								pressed = 0;
							}
						}
						keyWaits();
					}
					if (clicked != NO_ITEM) {
						WHOLE(at) = WHOLE(e->at);
						WHOLE(at) -= FIRST(&w->frame) + FRAME_EDGE;
						if (itemAt(d, &at) == clicked) {
							setInputString(d, item, 0, KEEP_TEXT);
							i = &d->items[clicked];
							helpId = i->help;
							previous = item;
							item = clicked;
							switch (i->kind) {
							case DI_INPUT:
								if (hasArrow(w)) {
									rectangle horizontal;
									rectangle vertical;

									barAreas(w, &vertical, &horizontal);
									vertical.bottom -= w->frame.top + 1;
									vertical.top -= w->frame.top + 1;
									vertical.right -= w->frame.left - 1;
									vertical.left -= w->frame.left + 1;
									if (isInside(&vertical, &pressedAt) && isInside(&vertical, &at)) {
										screenIsOld = historyLinesWanted = 1;
										activeItem->untouched = 1;
										openHistory(d, i);
									}
								}
								break;
							case DI_BUTTON:
#ifdef BC30
								if ((i->flags & DF_CANCEL) && (flags & DF_OPEN)) {
									/* Cancel only closes the history */
									item = previous;
									closeHistory(w, d, item);
									screenIsOld = 1;
									break;
								}
								goto finish;
#else
								if (!(i->flags & DF_CANCEL) || !(flags & DF_OPEN))
									goto finish;
								/* Cancel only closes the history */
								item = previous;
								closeHistory(w, d, item);
								screenIsOld = 1;
								break;
#endif
							case DI_CHECK:
							case DI_RADIO:
								if (i->kind == DI_CHECK)
									i->flags ^= DF_ON;
								else {
									int first = groupStart(d, clicked);

									leaveItem(d, first + whichIsOn(d, first), w);
									enterItem(d, clicked);
								}
								handler(d, clicked, DE_CHANGED, context, 0);
								screenIsOld = 1;
								key = 0;
							}
						}
						drawItem(i, DS_CURRENT, w);
						if (!screenIsOld) {
							setItemHint(i->line);
							showWindow(w);
						}
					}
				}
#ifdef BC30
				else
					break;
#endif
			}
		}
		if (!hasLines(i))
			drawItem(i, DS_PLAIN, w);
		left = i;
		switch (key) {
		case K_TAB:
		case K_SHIFT_TAB:
			setInputString(d, item, 0, KEEP_TEXT);
			break;
#ifdef BC30
		case K_ESC:
		case K_MENU:
		case K_ENTER:
		case K_DOUBLE_CLICK:
			break;
#endif
		case K_SPACE:
			if (i->kind == DI_BUTTON)
				key = K_ENTER;
		default:
			if (i->kind == DI_INPUT || i->kind == DI_LIST) {
				if (key & K_MOUSE) {
					key -= i->at.row | ((i->at.column - 1) << 8);
					if (!(key & 0xFF))
						continue;
				}
				if (i->kind == DI_INPUT) {
					if (!keyToInput(w, STATEOF(i), key))
						continue;
				} else {
					int answer;

					if ((answer = dialogToKey(w, key)) > 0)
						continue;
#ifdef BC30
					else
#endif
					if (answer < 0)
						key = K_ENTER;
				}
			}
			break;
#ifndef BC30
		case K_ESC:
		case K_MENU:
		case K_ENTER:
		case K_DOUBLE_CLICK:
			break;
#endif
		}
		switch (key) {
		case K_UP:
		case K_LEFT:
			leaveItem(d, item, w);
			do {
				if (beginsGroup(d, item) || item == 0) {
					if (count > 1)
						while (item < count - 1 && !beginsGroup(d, item + 1))
							item++;
				} else
					item--;
				i = &d->items[item];
			} while (i->flags & DF_HIDDEN);
			enterItem(d, item);
			if (i->kind == DI_RADIO)
				handler(d, item, DE_CHANGED, context, 0);
			continue;
		case K_RIGHT:
		case K_DOWN:
			leaveItem(d, item, w);
			do {
				if (item == count - 1 || beginsGroup(d, item + 1)) {
					while (!beginsGroup(d, item))
						item--;
				} else
					item++;
				i = &d->items[item];
			} while (i->flags & DF_HIDDEN);
			enterItem(d, item);
			if (i->kind == DI_RADIO)
				handler(d, item, DE_CHANGED, context, 0);
			continue;
		case K_TAB:
		case K_SHIFT_TAB:
			closeHistory(w, d, item);
			if (hasLines(i))
				drawItem(i, DS_PLAIN, w);
			if (key == K_TAB) {
				do {
					item++;
					if (item >= count)
						item = 0;
				} while (!canStop(d, item));
				while (!((i = &d->items[item])->flags & DF_ON) && isRadioButton(i))
					item++;
			} else {
				while (!canStop(d, item))
					if (--item < 0)
						item = count - 1;
				do {
					if (--item < 0)
						item = count - 1;
				} while (!((i = &d->items[item])->flags & DF_ON) && isRadioButton(i) || (i->flags & DF_HIDDEN));
			}
			chooseDefault(d, item, w);
			break;
		case K_DOUBLE_CLICK:
#ifdef BC30
			if (i->kind == DI_INPUT || i->kind == DI_LIST)
				key = K_ENTER;
			else
				continue;
#else
			if (i->kind != DI_INPUT && i->kind != DI_LIST)
				continue;
			key = K_ENTER;
#endif
		case K_ESC:
			if (i->flags & DF_OPEN) {
				closeHistory(w, d, item);
				continue;
			}
		case K_MENU:
		case K_ENTER:
			previous = item;
finish:
			closeHistory(w, d, item);
			if (key == K_ESC || key == K_MENU) {
				result = 0;
				item = NO_ITEM;
			}
			if (result != 0) {
				if (i->kind == DI_BUTTON) {
					if (i->flags & DF_HELP) {
						showHelp(0);
						continue;
					}
					if (i->flags & DF_CANCEL) {
						result = 0;
						item = NO_ITEM;
					} else if (!(i->flags & DF_DEFAULT)) {
#ifdef BC30
						if ((n = handler(d, item, DE_PRESSED, context, 0)) != 0)
							goto toItem;
						continue;
#else
						handler(d, item, DE_PRESSED, context, 0);
						continue;
#endif
					}
				} else if (key == K_ENTER) {
					for (item = 0; item < count && !(d->items[item].flags & DF_DEFAULT); item++)
						;
					if (item == count)
						item = previous;
				}
			}
			if (drawChanged(d, w, i, count)) {
				drawItem(i, DS_CURRENT, w);
				showWindow(w);
			}
			if ((n = handler(d, item, DE_DONE, context, previous)) != 0) {
#ifdef BC30
toItem:
#endif
				/* bug (read, not run): after Esc, ITEM is NO_ITEM, and this writes in front of the items */
				d->items[item].flags |= DF_CHANGED;
				if (n - 1 == item)
					continue;
#ifdef BC30
				else {
#endif
				closeHistory(w, d, item);
				if (hasLines(i)) {
					if (i->kind == DI_INPUT) {
						rememberInput(d, item, 0, KEEP_TEXT);
						STATEOF(i)->untouched = 1;
					}
					drawItem(i, DS_PLAIN, w);
				}
				item = n - 1;
#ifdef BC30
				chooseDefault(d, item, w);
				}
#endif
				continue;
			}
			for (n = 0; n < count; n++) {
				i = &d->items[n];
				switch (i->kind) {
				case DI_INPUT: {
					itemState *s = STATEOF(i);

					if (result != 0)
						rememberInput(d, n, 0, KEEP_TEXT);
					else if (s->added != 0) {
						removeRange(s->history, 1, 1, 1);
						s->added = 0;
					}
					i->text = s->title;
					if (i->of.input.history == 0)
						disposeListAndItems(s->history);
					dispose(s->lines);
					dispose(s->text);
					dispose(s);
					break;
				}
				case DI_LIST: {
					itemState *s = STATEOF(i);

					i->text = s->title;
					dispose(s->lines);
					dispose(s);
				}
				break;
				}
				if (i->flags & DF_OWN_TEXT) {
					dispose(i->text);
					i->text = 0;
				}
				if (i->flags & DF_OWN_INITIAL)
					dispose(i->of.input.initial);
				i->flags &= ~DF_OWN_INITIAL;
			}
			disposeWindow(w);
			dialogWindow = before;
			setCursorShown(cursorShown);
			placeCursor(&cursor);
			handler(d, item, DE_CLOSED, context, 0);
			setHints(hints);
			restoreState(&saved);
			dialogState = stateBefore;
			if (menusOpen)
				setItemHint(helpLine);
			return result;
		default:
			if ((n = altCharacter(key)) != 0)
				key = n;
			else if (!HAS_CHARACTER(key))
				continue;
			key &= 0xFF;
#ifdef BC30
			key = upperCase(key);
			if (key == ' ' && i->kind == DI_CHECK) {
#else
			if ((key = upperCase(key)) == ' ' && i->kind == DI_CHECK) {
#endif
				i->flags ^= DF_ON;
				handler(d, item, DE_CHANGED, context, 0);
				continue;
			}
			if (key == 0)
				continue;
			setInputString(d, item, 0, KEEP_TEXT);
			for (n = 0; n < count; n++) {
				dialogItem *c;

				if (upperCase((c = &d->items[n])->key) == key && !(c->flags & DF_HIDDEN)) {
					if (n != item) {
						closeHistory(w, d, item);
						drawItem(i, DS_PLAIN, w);
						previous = item;
						item = n;
						chooseDefault(d, item, w);
						if (c->kind == DI_RADIO) {
							int on = groupStart(d, item);

							while (!((i = &d->items[on])->flags & DF_ON) && isRadioButton(i))
								on++;
							leaveItem(d, on, w);
							enterItem(d, item);
							handler(d, item, DE_CHANGED, context, 0);
						}
					}
					if (c->kind == DI_BUTTON) {
						i = c;
						goto finish;
					}
					if (c->kind == DI_CHECK) {
						c->flags ^= DF_ON;
						handler(d, item, DE_CHANGED, context, 0);
					}
					break;
				}
			}
			if (n == count)
				errorBeep();
#ifdef BC30
			break;
#endif
		}
	}
}

/* ---- for the handlers of dialogs */

void far switchBoxOn(dialog *d, int item, int on)
{
	dialogItem *i = &d->items[item];

	if (on)
		i->flags |= DF_AT_START | DF_ON;
	else
		i->flags &= ~(DF_AT_START | DF_ON);
}

void far selectRadioButton(dialog *d, int first, int which)
{
	int n = first;
	dialogItem *i;

	do {
		i = &d->items[n];
		if (i == 0 || i->kind == DI_END)
			break;
		i->flags &= ~(DF_AT_START | DF_ON);
		i->flags |= DF_CHANGED;
	} while (!beginsGroup(d, ++n));
	d->items[first + which].flags |= DF_AT_START | DF_ON;
}

void far enterNumber(dialog *d, int item, int n)
{
	char text[10];

	sprintf(text, "%d", n);
	setInputString(d, item, text, 0);
}

int far isChecked(dialog *d, int item)
{
	return d->items[item].flags & DF_ON ? 1 : 0;
}

#define MOST_INT	0x7FFF

int far inputNumber(dialog *d, int item)
{
	char *text;
	long number;

	text = itemText(d, item);
	number = atol(text);
	dispose(text);
	return number >= 0 && number <= MOST_INT ? (int)number : -1;
}

int far chosenNumber(dialog *d, int item)
{
	listPane *l = STATEOF(&d->items[item])->lines;

	return getSizeOfList(l) > 0 ? l->line : 0;
}

char * far itemText(dialog *d, int item)
{
	dialogItem *i = &d->items[item];
	itemState *s = STATEOF(i);

	if (i->kind == DI_INPUT)
		return copyText(s->untouched != 0 ? listItem(s->lines->from.items.lines, s->lines->line) : s->text);
#ifdef BC30
	if (i->kind == DI_LIST && getSizeOfList(s->lines) > 0)
#else
	if (i->kind == DI_LIST)
#endif
		return copyText(selectedValue(s->lines));
	return 0;
}

int far whichIsOn(dialog *d, int first)
{
	int n;

	for (n = first; !(d->items[n].flags & DF_ON); n++)
		;
	return n - first;
}

void far setItemString(dialog *d, int item, char *format, ...)
{
	void *arguments = &format + 1;
	char text[120];
	dialogItem *i;

	vsprintf(text, format, arguments);
	if ((i = &d->items[item])->flags & DF_OWN_TEXT)
		dispose(i->text);
	i->text = copyText(text);
	i->flags |= DF_OWN_TEXT;
}

void far changeList(dialog *d, int item)
{
	dialogItem *i = &d->items[item];
	itemState *s = STATEOF(i);

	i->flags |= DF_CHANGED;
	selectFirst(s->lines);
	s->lines->typed = 0;
	s->lines->from.items.lines = *LISTOF(i);
}

static void far changeFlags(dialog *d, int item, int flags)
{
	dialogItem *i = &d->items[item];
#ifdef BC30
	int others = i->flags & (DF_ON | DF_AT_START | DF_STOP | DF_GROUP | DF_DEFAULT | DF_CANCEL);

	i->flags &= ~(DF_HIDDEN | DF_ERASED);
	i->flags |= others | flags | DF_CHANGED;
#else

	i->flags &= ~(DF_HIDDEN | DF_ERASED | DF_FROM_HISTORY);
	i->flags |= flags | DF_CHANGED;
#endif
}

/* the item is drawn again, and can be reached, if there is any use in that */
void far refreshItem(dialog *d, int item)
{
	int kind = d->items[item].kind;

	changeFlags(d, item, kind == DI_TEXT || kind == DI_LINE ? DF_HIDDEN : 0);
}

void far hideTheItem(dialog *d, int item)
{
	changeFlags(d, item, DF_ERASED | DF_HIDDEN);
}

#ifdef BC30
void far setItemOn(dialog *d, int item)
{
	changeFlags(d, item, 0);
}

#endif
void far setItemOff(dialog *d, int item)
{
	changeFlags(d, item, DF_HIDDEN);
}

#ifdef INSTALLER
/* the same for the items FROM to TO */
void far hideItems(dialog *d, int from, int to)
{
	while (from <= to)
		hideTheItem(d, from++);
}

void far refreshItems(dialog *d, int from, int to)
{
	while (from <= to)
		refreshItem(d, from++);
}
#ifdef BC30

void far setItemsOn(dialog *d, int from, int to)
{
	while (from <= to)
		setItemOn(d, from++);
}

void far setItemsOff(dialog *d, int from, int to)
{
	while (from <= to)
		setItemOff(d, from++);
}
#endif
#endif

/* with KEEP_TEXT as FLAGS, TEXT, or without one what is in the line, becomes the newest line of the history, but not if
   that would change nothing and ALWAYS is 0 */
static void far putInput(dialog *d, int item, char *text, int flags, int always)
{
	dialogItem *i = &d->items[item];
	itemState *s = STATEOF(i);

#ifdef BC30
	if (i->kind == DI_INPUT && !(i->flags & DF_FIXED_LINES))
#else
	if (i->kind == DI_INPUT)
#endif
		if (flags != KEEP_TEXT) {
			char *new = text != 0 ? copyText(text) : 0;

			if (d->open) {
				changeFlags(d, item, flags);
				if (text != 0) {
					disposeItems(s->history);
					addItem(s->history, new);
					selectFirst(s->lines);
				}
			} else {
				if (text != 0)
					i->of.input.initial = new;
#ifdef BC30
				i->flags &= ~(DF_HIDDEN | DF_ERASED);
#else
				i->flags &= ~(DF_HIDDEN | DF_ERASED | DF_FROM_HISTORY);
#endif
				i->flags |= flags | DF_OWN_INITIAL;
			}
		} else {
			char *new = text != 0 ? text : itemText(d, item);
			list *history = s->history;
			int line = s->untouched != 0 ? s->lines->line : 0;
			if (always != 0 || line != 1) {
				if (line != 0) {
					removeRange(history, line, 1, 1);
					if (line == 1)
						s->added = 0;
				}
				if (line != 1 && s->added != 0) {
					removeRange(history, 1, 1, 1);
					s->added = 0;
				}
			}
#ifdef BC30
			else if (line == 1)
				s->added = 0;
#endif
			/* bug (read, not run): when the first line is selected and not ALWAYS, the copy that itemText() made is not given back */
			if (new != 0 && (always != 0 || line != 1))
#ifdef BC30
				if (*new != 0) {
					if (s->ownHistory) {		/* one line is enough */
						disposeItems(s->history);
						addItem(s->history, new);
					} else {
						forEach(history, (visitor)removeCopy, new);
						pushAndDispose(history, new, historyLength);
					}
				} else
					dispose(new);
#else
				if (*new != 0) {
					forEach(history, (visitor)removeCopy, new);
					pushAndDispose(history, new, historyLength);
				} else
					dispose(new);
#endif
			s->untouched = 1;
			selectFirst(s->lines);
		}
}

void far setInputString(dialog *d, int item, char *text, int flags)
{
	putInput(d, item, text, flags, 0);
}

/* as setInputString(), but with KEEP_TEXT the text becomes the newest line of the history in any case */
LOCAL void far rememberInput(dialog *d, int item, char *text, int flags)
{
	putInput(d, item, text, flags, 1);
}

#ifdef BC30
/* put TEXT in the place of line LINE of an input line's history */
void far replaceLine(dialog *d, int item, char *text, int line)
{
	dialogItem *i = &d->items[item];
	itemState *s = STATEOF(i);

	if (i->kind == DI_INPUT && text && line) {
		list *history = s->history;

		dispose(listItem(history, line));
		history->items[line - 1] = text;
		s->untouched = 1;
	}
}

void far removeLine(dialog *d, int item, int line)
{
	dialogItem *i = &d->items[item];
	itemState *s = STATEOF(i);

	if (i->kind == DI_INPUT && line) {
		removeRange(s->history, line, 1, 1);
		s->untouched = 1;
		selectFirst(s->lines);
	}
}

#endif
void far resetChoice(dialog *d, int item)
{
	dialogItem *i = &d->items[item];
	itemState *s;

	if (i->kind == DI_LIST) {
		s = STATEOF(i);
		if (s->lines->marked != 0) {
			i->flags |= DF_CHANGED;
			s->lines->marked = 0;
		}
	}
}

#ifdef INSTALLER
void far redrawLetters(int unused)	/* match: nothing calls it, but it had a parameter */
{
#else
void far redrawLetters(void)
{
#endif
	if (!showLetters)
		showLetters = LS_REDRAW;
}

void far paneAreas(window *w, rectangle *vertical, rectangle *horizontal, idleState *s)
{
	dialogItem *i = &s->d->items[s->item];

	barAreas(w, vertical, horizontal);
	if (i->kind == DI_INPUT) {
		int arrow = hasArrow(w);

		activeItem = STATEOF(i);
		if (!activeItem->untouched) {
			/* not a bar, but the ends of the text, which can be clicked */
			FIRST(horizontal) = LAST(horizontal) = FIRST(&w->inside) + (currentRow() << 8);
			horizontal->right += insideWidth(w) - (arrow ? 2 : 1);
		}
		if (arrow) {
			vertical->bottom--;
			vertical->left--;
			vertical->right++;
		}
	}
}
