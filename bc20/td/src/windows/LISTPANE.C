/* target: seg038 */
/* tprof: ovr107 */
/* tdw: seg021_1008 */
/* opts: -mm -O -d -Y -Z */
/* LISTPANE.C: panes that show a list of lines, one of which is selected. The user moves the selection with the arrows and the mouse,
   shifts long lines to the side, uses the scroll bars, and finds a line by typing how it begins. The lists of dialogs and the
   history of an input line are such panes, too */
#include "DIALOG.H"
#include "FILEVIEW.H"

#define abs(x)		__abs__(x)

#define ROOM		82		/* for the text of a line */
#define CASE_BIT	0x20		/* the difference between a capital and its small letter */

/* an attribute of the window's colours by its place in the set, where the place depends on something */
#define C_TEXT		1
#define C_LIST		16		/* text of a list in a dialog */
#define inDialog(w)	(dialogState != 0 && (w)->kind == W_NONE)

static char forInput;			/* keyForHistory() is at work: Home, End, and the like belong to the text */

void far pascal selectFirst(register listPane *l)
{
	l->top = l->line = 1;
	l->marked = 0;
}

listPane * far pascal buildListPane(lineFormatter format, register void *lines, int kind)
{
	register listPane *l;

	if ((l = newZeroed(sizeof(listPane))) != 0) {
		l->top = l->line = 1;
		l->from.items.format = format;
		l->from.items.lines = lines;
		l->kind = kind;
	}
	return l;
}

listPane * far pascal newFunctionPane(lineText text, lineValue value, lineCounter count, void far *context)
{
	register listPane *l;

	if ((l = newZeroed(sizeof(listPane))) != 0) {
		l->top = l->line = 1;
		l->from.functions.text = text;
		l->from.functions.value = value;
		l->from.functions.count = count;
		l->from.functions.context = context;
		l->kind = LP_FUNCTIONS;
	}
	return l;
}

int far pascal getSizeOfList(register listPane *l)
{
	switch (l->kind) {
	case LP_PAIRS:
		return ((pairs *)l->from.items.lines)->count;
	case LP_LIST:
		return listCount(l->from.items.lines);
	default:
		return l->from.functions.count(l->from.functions.context);
	}
}

/* the text of line N, or what the format function makes one of; 0 when there is no such line */
static char * near pascal lineItem(register listPane *l, register int n)
{
	if (getSizeOfList(l) >= n)
		switch (l->kind) {
		case LP_PAIRS:
			return firstOfPair(l->from.items.lines, n);
		case LP_LIST:
			return listItem(l->from.items.lines, n);
		default:
			return l->from.functions.text(n, l->from.functions.context);
		}
	return 0;
}

char * far pascal selectedItem(register listPane *l)
{
	return lineItem(l, l->line);
}

void * far pascal selectedValue(register listPane *l)
{
	switch (l->kind) {
	case LP_PAIRS:
		return secondOf(l->from.items.lines, l->line);
	case LP_LIST:
		return listItem(l->from.items.lines, l->line);
	default:
		return l->from.functions.value(l->from.functions.context, l->line);
	}
}

/* the text of line N as it shows; BUFFER is where a format function may put it */
static char * near pascal textOfLine(register listPane *l, int n, char *buffer)
{
	register char *text;

	text = lineItem(l, n);
	if (l->from.items.format != 0) {
		if (l->kind == LP_PAIRS) {
			l->from.items.format(buffer, text, secondOf(l->from.items.lines, n));
			text = buffer;
		} else if (l->kind == LP_LIST) {
			l->from.items.format(buffer, text, (void far *)(long)n);
			text = buffer;
		}
	}
	return text;
}

static int near pascal colourOfLine(register window *w, register listPane *l, int n, int count)
{
	if (l->kind == LP_FUNCTIONS && l->from.functions.colour != 0 && n <= count)
		return l->from.functions.colour(n, l->from.functions.context);
	return l->marked == n ? w->colours->markedText | w->colours->background
		: COLOUR(w, inDialog(w) ? C_LIST : C_TEXT) | w->colours->background;
}

/* draw a line of the pane, counted from 0, in the window's image; behind the last line of the list it is empty */
static void near pascal drawLine(register window *w, register listPane *l, int row, int count)
{
	place at;
	int line;
	char *text;
	char buffer[ROOM];

	at.column = inDialog(w) ? 1 : 0;
	at.row = row;
	w->attribute = colourOfLine(w, l, line = at.row + l->top, count);
	fillLine(w, at.row, ' ');
	if (count > 0 && line <= count && (text = textOfLine(l, line, buffer)) != 0) {
		if (l->typed)
			text += smaller(strlen(text), l->shift + larger(0, l->typed - (insideWidth(w) - 1)));
		else
			text += smaller(strlen(text), l->shift);
		putText(w, &at, text);
	}
}

/* WHAT is SL_. With CURSOR the cursor shows at the selected line, behind the characters that were typed */
static void near pascal showSome(register window *w, register listPane *l, int what, char cursor)
{
	int count = getSizeOfList(l);
	int height = insideHeight(w);
	place at;

	if (l != 0) {
		if (l->marked > count)
			l->marked = 0;
		if (l->line >= l->top + height)
			l->top = l->line - height + 1;
		clamp(&l->top, 1, count - height + 1);
		clamp(&l->line, 1, count);
		if (what == SL_ALL) {
			int row;

			for (row = 0; row < height; row++)
				drawLine(w, l, row, count);
			showLines(w);
		} else {
			char colour;
			char row;

			colour = what == SL_SELECTED ? w->colours->selectedText | w->colours->background2 : colourOfLine(w, l, l->line, count);
			WHOLE(at) = FIRST(&w->inside);
			at.row += row = l->line - l->top;
			at.column += (inDialog(w) ? 1 : 0) + larger(0, smaller(l->typed - l->shift, insideWidth(w) - 1));
			placeCursor(&at);
			if (cursor == 0)
				hideCursor();
			else
				showCursor();
			if (dialogState == DIALOG_HISTORY) {
				char *text;
				rectangle r;

				/* the history of an input line: only the text is coloured, as in the line itself */
				if ((text = textOfLine(l, l->line, scratch)) != 0) {
					colourLine(w, row, w->colours->selectedText | w->colours->background);
					FIRST(&r) = FIRST(&w->inside);
					r.top += row;
					r.bottom = r.top;
					r.right = r.left + smaller(insideWidth(w) - 1, strlen(text));
					r.left++;
					colourPart(areaAt(w->image), &w->frame, &r, colour);
				}
			} else
				colourLine(w, row, colour);
			showLine(w, row);
		}
	}
}

void far pascal showListAndCursor(window *w, register listPane *l, register int what)
{
	showSome(w, l, what, 1);
}

void far pascal showList(window *w, register listPane *l, register int what)
{
	showSome(w, l, what, 0);
}

/* after a change of the first line, which was OLDTOP, or of the columns out of sight, which are to be SHIFT:
   draw what is new */
static void near pascal scrollList(register window *w, register listPane *l, int oldTop, int shift, int count, int cursor)
{
	char *text;
	int moved;
	int redrawn = 0;
	char buffer[ROOM];

	if ((moved = l->top - oldTop) != 0 && shift != 0 && (text = textOfLine(l, l->line, buffer)) != 0)
		shift = smaller(shift, larger(0, strlen(text) - insideWidth(w)));
	if (abs(moved) > 1 || l->shift != shift) {
		redrawn = 1;
		l->shift = shift;
		if (drawPane(w, w->pane) == 0)
			showSome(w, l, SL_ALL, cursor);
	} else if (abs(moved) == 1) {
		scrollLines(w, moved);
		drawLine(w, l, moved < 0 ? 0 : insideHeight(w) - 1, count);
		showLines(w);
	}
	if ((moved != 0 || redrawn != 0) && (dialogState == 0 || w->kind != W_NONE))
		markLine(w, PM_SHOW);
}

/* does what KEY says; gives back 0 when it is no key for a list. FIND is FIND_. With it the line goes to the first one that begins with
   what was typed and KEY, as a letter of either case; "typed" counts how much that is, until another key makes it 0.
   bug (read, not run): without memory for the copy of the selected line, the letters are written into the line itself, which is then
   given back as if it were the copy */
static int near pascal useKey(register window *w, register listPane *l, int key, char find)
{
	int height;
	int page;
	int count;
	int result = 1;
	int top;
	int direction = 1;
	int shift = l->shift;
	char *wanted;
	char twice = 0;
	char forget = 1;		/* the characters that were typed */
	char clicked = 0;
	char *text;

	count = getSizeOfList(l);
	height = page = insideHeight(w) - 1;
	if (page == 0)
		page++;
	top = l->top;
	if (key & K_MOUSE) {
		register int line;

		line = (key & 0xFF) + l->top;
		if (line > count)
			line = count;
		if (l->line == line)
			return 1;
		showListAndCursor(w, l, SL_PLAIN);
		l->line = line;
	} else {
		showSome(w, l, SL_PLAIN, find);
		switch (key) {
			char buffer[ROOM];

		case K_CTRL_PGUP:
			l->top = l->line = 1;
			break;
		case K_CTRL_PGDN:
			l->top = l->line = count;
			break;
		case K_PGUP:
		case K_CTRL_R:
			direction = -1;
		case K_PGDN:
		case K_CTRL_C:
			page *= direction;
			l->top += page;
			l->line += page;
			break;
		case K_CTRL_HOME:
			l->line = l->top;
			break;
		case K_CTRL_END:
			l->line = l->top + height;
			break;
		case K_UP:
		case K_CTRL_E:
			if (l->line <= l->top)
				l->top--;
			l->line--;
			break;
		case K_DOWN:
		case K_CTRL_X:
			if (l->line < count) {
				if (l->line >= l->top + height)
					l->top++;
				l->line++;
			}
			break;
		case K_RIGHT:
		case K_CTRL_D:
			text = textOfLine(l, l->line, buffer);
			if (!forInput) {
				if (text != 0 && (int)(strlen(text) - insideWidth(w)) > shift)
					shift++;
				if (text != 0 && find) {
					if (strlen(text) - 1 > l->typed)
						l->typed++;
					forget = 0;
				}
			} else
				result = 0;
			break;
		case K_HOME:
			if (!forInput)
				shift = 0;
			else
				result = 0;
			break;
		case K_END:
			if (forInput)
				result = 0;
			else {
				if ((text = textOfLine(l, l->line, buffer)) != 0)
					shift = larger(0, strlen(text) - insideWidth(w));
				if (find) {
					forget = 0;
					l->typed = larger(shift, l->typed);
				}
			}
			break;
		case K_ENTER:
		case K_RIGHT_CLICK:
			twice++;
			if (takesClick(w))
				clicked++;
			break;
		case K_LEFT:
		case K_CTRL_S:
			if (forInput)
				result = 0;
			else {
				if (shift)
					shift--;
				if (find && l->typed) {
					forget = 0;
					l->typed--;
				}
			}
			break;
		case K_BACKSPACE:
		case K_CTRL_H:
			if (find && l->typed) {
				if (--l->typed == 0) {
					l->line = l->top = 1;
					break;
				}
				key = selectedItem(l)[--l->typed];
			} else {
				forget = 0;
				result = 0;
				break;
			}
		default:
			forget = 0;
			result = 0;
			if (HAS_CHARACTER(key)) {
				key &= 0xFF;
				if (find && key > ' ' && key <= '~' && (wanted = selectedItem(l)) != 0) {
					char *copy;
					char tries;
					int first;
					int middle;
					int half;
					int order;
					int n;
					register int found;

					if ((copy = newBlock(strlen(wanted) + 2)) != 0) {
						strcpy(copy, wanted);
						wanted = copy;
					}
					for (tries = 0; tries <= 1; tries++) {
						n = getSizeOfList(l);
						wanted[l->typed] = key;
						wanted[l->typed + 1] = 0;
						if (memcmp(wanted, lineItem(l, l->line), l->typed + 1) == 0)
							found = l->line;
						else if (find == FIND_ANY) {
							for (found = l->line; found <= n && memcmp(wanted, lineItem(l, found), l->typed + 1) != 0; found++)
								;
							if (found > n)
								found = 0;
						} else {
							first = l->line;
							n = n - first + 1;
							while (n > 0) {
								half = n >> 1;
								found = middle = first + half;
								order = memcmp(wanted, lineItem(l, middle), l->typed + 2);
								if (order == 0)
									break;
								if (order < 0)
									n = half;
								else {
									found = first = middle + 1;
									n = n - half - 1;
								}
							}
							if (memcmp(wanted, lineItem(l, found), l->typed + 1) != 0)
								found = 0;
						}
						if (found) {
							l->typed++;
							l->line = l->top = found;
							result = 1;
							break;
						}
						if ((key & ~CASE_BIT) >= 'A' && (key & ~CASE_BIT) <= 'Z')
							key ^= CASE_BIT;
					}
					dispose(wanted);
				}
			}
			break;
		case K_ESC:
		case K_MENU:
		case K_CLICK:
			break;
		}
	}
	if (find && forget && !(key & K_MOUSE))
		l->typed = 0;
	if (clicked) {
		char row = l->marked-- - l->top;

		l->marked = l->line;
		if (row >= 0 && row <= height) {
			drawLine(w, l, row, count);
			showLine(w, row);
		}
	}
	clamp(&l->top, 1, count - height);
	clamp(&l->line, 1, count);
	if (result)
		scrollList(w, l, top, shift, count, find);
	showSome(w, l, SL_SELECTED, find);
	if (clicked)
		clickPane(w, l->marked, twice);
	return result;
}

/* ---- the key functions of panes */
int far pascal findSortedLine(window *w, register listPane *l, register int key)
{
	return useKey(w, l, key, FIND_SORTED);
}

int far pascal listKey(window *w, register listPane *l, register int key)
{
	return useKey(w, l, key, FIND_NOTHING);
}

int far pascal findAnyLine(window *w, register listPane *l, register int key)
{
	return useKey(w, l, key, FIND_ANY);
}

/* the keys that belong to the text of the input line give back 0 */
int far pascal keyForHistory(window *w, listPane *l, register int key)
{
	register int result;

	forInput++;
	result = useKey(w, l, key, FIND_NOTHING);
	forInput--;
	return result;
}

void far pascal highlightALine(register listPane *l, register int line)
{
	l->marked = l->line = line;
	l->top = 0;
}

/* the mark function of these panes: draws the scroll bars, or does what the mouse wants of them, again and again while its button is
   down. WHAT is BA_, or PM_LINE and more to go to a place. The answer is not 0 when it was for this pane. CURSOR is as in showSome() */
int far pascal markCurrentItem(window *w, register listPane *l, register int what, int cursor)
{
	if (l != 0) {
		int count = getSizeOfList(l);
		int key;
		int barHeight;
		int barWidth;
		int vertical;			/* places of the thumbs */
		int horizontal;
		int shift = l->shift;
		int top = l->top;
		int done = 0;
		int first = 0;			/* the key that the bars gave for the first time */
		int result = 1;
		int action;
		int width = insideWidth(w);
		rectangle verticalBar;
		rectangle horizontalBar;
		place at;

		barAreas(w, &verticalBar, &horizontalBar);
		if (count == 0)
			horizontal = vertical = -1;
		else {
			barHeight = heightOf(&verticalBar) - 2;
			if (barHeight + (insideHeight(w) == 1 ? 1 : 2) >= count)
				vertical = -1;
			else if (barHeight > 1)
				vertical = (l->top - 1) * (barHeight - 1) / (count - barHeight - 2) + 1;
			else
				vertical = 0;
			if ((barWidth = widthOf(&horizontalBar) - 2) > 1)
				horizontal = barWidth * l->shift / (LONGEST_LINE - width) + 1;
			else
				horizontal = 0;
			clamp(&horizontal, 1, barWidth);
		}
		if ((what & PM_VALUE_U) > PM_LINE) {
			showSome(w, l, SL_PLAIN, cursor);
			if (!(what & PM_SIDEWAYS))
				l->line = l->top = (count - barHeight) * (what - PM_LINE - 1) / barHeight;
			else {
				int column = (what & PM_VALUE_U) - PM_LINE;

				shift = (column - 1) * (LONGEST_LINE - width) / barWidth;
			}
		} else {
			if (!(what & PM_SIDEWAYS) && what != BA_DRAW && what != BA_BRING && vertical == -1)
				return 0;
again:
			action = what & PM_VALUE;
			done = 0;
			result = key = useBars(w, what, &at, &verticalBar, &horizontalBar, vertical, horizontal);
			if (action != BA_DRAW && action != BA_BRING)
				showSome(w, l, SL_PLAIN, cursor);
			if (first == 0 || key == first)
				switch (key) {
				case K_UP:
					l->top--;
					l->line--;
					break;
				case K_DOWN:
					l->top++;
					l->line++;
					break;
				case K_LEFT:
					shift--;
					break;
				case K_RIGHT:
					shift++;
					break;
				case K_PAGE_RIGHT:
					shift += tabSize;
					break;
				case K_PAGE_LEFT:
					shift -= tabSize;
					break;
				default:
					if (key != 0)
						keyToPane(w, key);
					done = 1;
					break;
				}
			else
				done = 1;
		}
		if (done == 0) {
			clamp(&l->top, 1, count - insideHeight(w) + 1);
			clamp(&l->line, 1, count);
			clamp(&shift, 0, LONGEST_LINE - width);
			scrollList(w, l, top, shift, count, cursor);
			result = 1;
		}
		if ((key != 0 || first != 0) && stillPressed(what, first)) {
			if (first == 0)
				first = key;
			shift = l->shift;
			top = l->top;
			goto again;
		}
		if ((action = what & PM_VALUE) != BA_DRAW && action != BA_BRING)
			showSome(w, l, SL_SELECTED, cursor);
		return vertical == 0 && !(what & PM_SIDEWAYS) ? 1 : result;
	}
	return 0;
}
