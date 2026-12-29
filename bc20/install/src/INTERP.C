/* opts: -ms -O -Z -k- -y -d */
/* INTERP.C: main(), and the interpreter of the script's menus */
#include <string.h>
#include <stdlib.h>
#include <dos.h>
#include <process.h>
#include "INSTALL.H"
#include "MESSAGES.H"
#include "WINMAN.H"
#include "DOSIO.H"

#define CTRL(letter) ((letter) - 'A' + 1)

extern void far *_heaptop;	/* the end of the program and its heap (C0) */

#define SCREENMEMORY 0x4000	/* for the window manager */
#define MAXWINDOWS 11		/* that can be open at once */

/* characters of the screen */
#define CHAR_LINE	0xc4
#define CHAR_SHADE	0xb0
#define ATTR_REVERSE	0x70
#define ATTR_BACKGROUND	3	/* the shade behind everything: the colour of the border of a window without one */

/* a menu that is on the screen; submenus lie on top of it */
struct menuframe {
	int	current;	/* the line that is chosen; -1: the menu ends */
	int	unused;
	int	last;		/* the last line */
	struct item *items;
	int	count;
	int	y;		/* of the window, or 0 */
	int	helpy;		/* where the window with the description goes */
};

/* what a key does in a menu */
struct keyaction {
	struct action *actions;	/* 0: nothing */
	int	unused;
};

/* The functions of the actions, ACT_... in INSTALL.H. key is the key that was pressed, or what the caller wants to
   tell the function; the others are the action's a and b. They return DONE, GO_BACK, FAILED or -1 */
int	change(int key, struct setting *setting, int unused);
int	leave(int key, int unused, int unused2);
int	enter(int key, int unused, int unused2);
int	startinstall(int key, struct rules *rules, int unused);
int	actif(int key, struct condition *condition, struct action *actions);
int	actcall(int key, int (*function)(char *, char *, char *), struct text **args);
int	goback(int key, int unused, int unused2);
int	describe(int key, struct text *text, int unused);
int	up(int key, int unused, int unused2);
int	down(int key, int unused, int unused2);
int	first(int key, int unused, int unused2);
int	last(int key, int unused, int unused2);
int	actquit(int key, int unused, int unused2);
int	doactions(int key, struct action *actions);
int	domenu(struct menu *menu);

unsigned _stklen = 6144;

/* the characters of a border: the corners, the horizontal and the vertical line */
char borders[3][6] = {
	"      ",
	"\xda\xbf\xc0\xd9\xc4\xb3",
	"\xc9\xbb\xc8\xbc\xcd\xba"
};
int palette = 0;
unsigned helpwindow = 0;
unsigned statuswindow = 0;
/* the interpreter's name and version; nothing in the program uses them */
char scriptmark[] = "$*$*$*";
char version[] = { 4, 1, 1 };
char program[] = "INSTALL Interpreter";

struct menuframe activemenus[10];	/* by depth */
struct keyaction keys[256];	/* of the menu that is waiting, by the values of getkey() */
int checkdepth;			/* counts the menus that checkitems() visits; nothing uses it */
char homedrive;		/* where INSTALL was started */
char homedir[90];
void far *entrydta;		/* DOS's at the start */
char windowmemory[SCREENMEMORY];
char *textlines[65];		/* the lines of the window that box() makes */
char trailing[128];		/* the blanks after a text; also for other short texts */

/* lets the user change text until Enter or Esc, and returns that key; max is the size of text's array */
int edittext(char *text, int width, int max)
{
	int position, left;
	int fresh;
	register int key;

	left = position = 0;
	fresh = 1;
	do
		key = editline(text, width, max, &position, &left, &fresh, 1);
	while (key != KEY_ENTER && key != KEY_ESC);
	return key;
}

/* shows a window with the lines of text, up to a null pointer; an empty line is drawn as a rule. x, y and width can be
   0: in the middle, and as wide as the lines. Returns the window */
unsigned box(char **text, int x, int y, int width, int attribute)
{
	int i;
	unsigned window;
	char rule[128];
	register int count;

	if (width == 0)
		for (count = 0; text[count]; count++)
			width = max(width, strlen(text[count]));
	else
		for (count = 0; text[count]; count++)
			;
	if (x == 0)
		x = 40 - (width >> 1);
	if (y == 0)
		y = 12 - (count >> 1);
	window = wopen(x, y, x + width + 1, y + count + 1, BORDER_SINGLE, attribute, attribute, CURSOR_OFF, 1);
	wsetflags(WF_CUT);
	memset(rule, CHAR_LINE, width);
	rule[width] = 0;
	for (i = 0; i < count; i++)
		if (*text[i])
			wputat(1, i + 1, text[i]);
		else
			wputat(1, i + 1, rule);
	wshow(window);
	return window;
}

/* asks for a drive, with drive as the first proposal: its letter, or KEY_ESC */
char askdrive(char *title, int drive)
{
	unsigned window;
	char current = drive;
	char text[2] = " ";
	char key;
	int width;

	free(textlines[0]);
	free(textlines[1]);
	textlines[0] = getmem(width = strlen(title) + 5);
	strcpy(textlines[0], title);
	strcat(textlines[0], "    ");
	textlines[1] = 0;
	window = box(textlines, 0, 0, 0, menucolor[palette]);
	wsetcursor(wcursorshape(CURSOR_LINE));
	if (guarded()) {
		wselect(window);
		wclose();
		rethrow();
	}
	for (;;) {
		text[0] = current;
		wprint(width - 2, 1, text, ATTR_REVERSE);
		wgoto(width - 2, 1);
		if ((key = getkey()) == 0) {
			getkey();
			continue;
		}
		if ((key = toupper(key)) < 'A' || key > 'Z') {
			if (key == KEY_ENTER)
				break;
			if (key == KEY_ESC)
				return KEY_ESC;
		} else
			current = key;
	}
	unguard();
	wclose();
	checkwindow();
	return text[0];
}

/* breaks text into lines of width characters, with a blank at the start of each and more at its end. The lines get new
   memory, and a null pointer follows the last */
void wrap(char *text, char **line, int width)
{
	char *end;
	int length;
	int atblank;
	register int i;

	for (i = 0; text; i++) {
		free(line[i]);
		memset(trailing, ' ', 127);
		if ((end = strchr(text, '\n')) != 0 && (length = end - text) < width - 2) {
			line[i] = getmem(width + 1);
			*line[i] = ' ';
			strncpy(line[i] + 1, text, length);
			line[i][length + 1] = 0;
			trailing[width - strlen(line[i])] = 0;
			strcat(line[i], trailing);
			text = end + 1;
		} else if ((length = strlen(text)) < width - 2) {
			line[i] = getmem(width + 1);
			*line[i] = ' ';
			strncpy(line[i] + 1, text, length);
			line[i][length + 1] = 0;
			trailing[width - strlen(line[i])] = 0;
			strcat(line[i], trailing);
			text = 0;
		} else {
			end = (char *)(width + (unsigned)text) - 2;
			while (*end != ' ')
				end--;
			if (end - text < 20) {	/* the last blank is too far back: break the word */
				atblank = 0;
				end = (char *)(width + (unsigned)text) - 2;
			} else
				atblank = 1;
			length = end - text;
			line[i] = getmem(width + 1);
			*line[i] = ' ';
			strncpy(line[i] + 1, text, length);
			line[i][length + 1] = 0;
			trailing[width - strlen(line[i])] = 0;
			strcat(line[i], trailing);
			text = atblank ? end + 1 : end;
		}
	}
	free(line[i]);
	line[i] = 0;
}

/* gives the current window another colour, border and text */
void setcolor(char attribute)
{
	wborder(BORDER_SINGLE, attribute);
	wsetattr(attribute, 1);
}

int notewidth = 77;
unsigned notewindow = 0;
int depth = 0;			/* of the menus */

/* the functions of the actions ACT_... */
int (*actions[])() = {
	change, leave, enter, message, startinstall, submenu, hidemenu, actif, actcall, goback, describe,
	up, down, first, last, actquit, assign
};
struct action key_up[] = { { ACT_UP, 0, 0 }, { ACT_END, 0, 0 } };
struct action key_down[] = { { ACT_DOWN, 0, 0 }, { ACT_END, 0, 0 } };
struct action key_first[] = { { ACT_FIRST, 0, 0 }, { ACT_END, 0, 0 } };
struct action key_last[] = { { ACT_LAST, 0, 0 }, { ACT_END, 0, 0 } };
struct action key_enter_item[] = { { ACT_ENTER, 0, 0 }, { ACT_END, 0, 0 } };

/* writes text, which can have line ends, into the current window */
void wputlines(char *text)
{
	char c;
	register char *end;

	checkwindow();
	while ((end = strchr(text, '\n')) != 0) {
		c = *end;
		*end = 0;
		wputflags(0, 0, text, WF_NEWLINE);
		*end = c;
		text = end + 1;
	}
	wputflags(0, 0, text, 0);
	checkwindow();
}

/* makes the window with the notes, which says what the installation is doing */
unsigned opennote(void)
{
	register unsigned window;

	wselect(statuswindow);
	wclear();
	wputs(" ");
	wprint(0, 0, status_esc, hotcolor[palette]);
	wputs("-");
	wputs(status_cancel);
	window = wopen(1, 14, 80, 24, BORDER_SINGLE, textcolor[palette], textcolor[palette], CURSOR_OFF, 1);
	wsetflags(WF_CUT);
	wshow(window);
	checkwindow();
	return window;
}

/* adds text to the notes. After note_read() the next file that is written begins a new list, and the other way
   round */
void note_read(char *text)
{
	if (!notewindow)
		notewindow = opennote();
	wselect(notewindow);
	wputlines(text);
	newwritelist = 1;
}

void note_write(char *text)
{
	if (!notewindow)
		notewindow = opennote();
	wselect(notewindow);
	wputlines(text);
	newreadlist = 1;
}

/* the same function as closenote() */
void note_close(void)
{
	if (notewindow) {
		wselect(notewindow);
		wclose();
		notewindow = 0;
	}
}

/* a copy of text with blanks before it, so that it is in the middle of width characters */
char *center(char *text, int width)
{
	int length;
	register char *line;
	register int end;

	length = strlen(text);
	end = (width >> 1) + ((length + 1) >> 1);
	line = getmem(end + 1);
	memset(line, ' ', end);
	line[end] = 0;
	strcpy(line + (end - length), text);
	return line;
}

/* asks for the source disk with this name, and waits for a key. Esc asks whether to stop */
void insertsource(char *disk)
{
	register int i;
	register int width;

	strcpy(diskline, insert_into_drive);
	checkwindow();
	wselect(statuswindow);
	wclear();
	wputs(" ");
	wprint(0, 0, status_esc, hotcolor[palette]);
	wputs("-");
	wputs(status_cancel);
	width = max(strlen(disk) + 2, insert_width);
	for (i = 0; i < 5; i++)
		free(textlines[i]);
	for (i = 0; diskline[i]; i++)
		if (diskline[i] == '@') {
			diskline[i] = diskdrive;
			break;
		}
	textlines[0] = center(insert_please, width);
	textlines[1] = center(disk, width);
	textlines[2] = center(diskline, width);
	textlines[3] = center(insert_presskey, width);
	textlines[4] = 0;
	box(textlines, 0, 0, width, menucolor[palette]);
	setcolor(errorcolor[palette]);
	while (keywaiting(KEYBOARD_STATUS))
		nextkey();
	if (getkey() == KEY_ESC) {
		wclose();
		ask(ask_abort_restart, 0, key_restart, key_esc, key_abort);
	} else
		wclose();
	checkwindow();
}

/* the same for a disk to install on */
void insertdest(char *disk)
{
	register int i;
	register int width;

	strcpy(diskline, insert_into_drive);
	checkwindow();
	wselect(statuswindow);
	wclear();
	wputs(" ");
	wprint(0, 0, status_esc, hotcolor[palette]);
	wputs("-");
	wputs(status_cancel);
	width = max(strlen(disk) + 2, insert_width);
	for (i = 0; i < 5; i++)
		free(textlines[i]);
	for (i = 0; diskline[i]; i++)
		if (diskline[i] == '@') {
			diskline[i] = destdrive;
			break;
		}
	textlines[0] = center(insert_please, width);
	textlines[1] = center(disk, width);
	textlines[2] = center(diskline, width);
	textlines[3] = center(insert_presskey, width);
	textlines[4] = 0;
	box(textlines, 0, 0, width, menucolor[palette]);
	while (keywaiting(KEYBOARD_STATUS))
		nextkey();
	if (getkey() == KEY_ESC) {
		wclose();
		ask(ask_abort_restart, 0, key_restart, key_esc, key_abort);
	} else
		wclose();
	checkwindow();
}

/* takes the window with the notes away */
void closenote(void)
{
	if (notewindow) {
		wselect(notewindow);
		wclose();
		notewindow = 0;
	}
}

/* is the setting's value good? When it is not, says why */
int checksetting(struct setting *setting)
{
	register char *text;

	if (!checked(setting->check)) {
		text = gettext(setting->error);
		if ((text = realloc(text, strlen(text) + strlen(ask_edit_abort) + 1)) == 0)
			fatal(FATAL_MEMORY);
		strcat(text, presskey_esc);
		ask(text, 0, 0, key_esc, 0);
		return 0;
	}
	return 1;
}

/* the drive in the setting's path, or 0 */
char driveof(struct setting *setting)
{
	return setting->value[1] == ':' ? setting->value[0] : 0;
}

/* shows lines[i] as the current one, or as one of the others */
#define showchoice(attribute) ( \
	memset(trailing, ' ', 128), \
	wprint(1, i + 1, textlines[i], attribute), \
	trailing[width - strlen(textlines[i])] = 0, \
	wprint(0, 0, trailing, attribute))

/* lets the user pick one of textlines[0] to textlines[last], which are width wide; i is the first proposal. Returns the
   choice; *keyp gets the key that ended it, Enter or Esc */
int pick(int last, register int width, register int i, int *keyp)
{
	int key;

	box(textlines, 0, 0, 0, menucolor[palette]);
	wborder(BORDER_DOUBLE, menucolor[palette]);
	showchoice(barcolor[palette]);
	while ((key = getkey()) != KEY_ENTER && key != KEY_ESC) {
		showchoice(menucolor[palette]);
		switch (key) {
		case CTRL('D'):
		case CTRL('E'):
		case KEY_UP:
		case KEY_RIGHT:
			if (i > 0)
				i--;
			else
				i = last;
			break;
		case CTRL('S'):
		case CTRL('X'):
		case KEY_LEFT:
		case KEY_DOWN:
			if (i < last)
				i++;
			else
				i = 0;
			break;
		}
		showchoice(barcolor[palette]);
	}
	*keyp = key;
	return i;
}

int difference;		/* pickwide(): columns minus rows, for the number of columns that it tries */

/* the same as showchoice() for pickwide() */
#define showcell(attribute) ( \
	strncpy(trailing, textlines[row] + width * column, width), \
	trailing[width] = 0, \
	wprint(width * column + 1, row + 1, trailing, attribute))
/* match: do and while make BCC keep a second jump before pickwide()'s loop */
#define showcurrent() do { \
	row = current / columns; \
	column = current % columns; \
	showcell(barcolor[palette]); \
} while (0)

/* the same as pick(), but with the choices side by side in columns, for a long list */
int pickwide(int count, register int width, register int current, int *keyp)
{
	int columns;
	int rows;
	int n;

	width++;
	count++;
	{
		int most = 78 / width;
		int maxrows = 23;
		int leastdiff;
		int diff;
		register int empty;
		register int least;

		/* the number of columns that leaves the fewest cells empty, then the most square one */
		least = leastdiff = 32767;
		for (n = most; n > 1 && count / n < maxrows; n--) {
			if (count % n)
				empty = n - count % n;
			else
				empty = 0;
			if (least == empty) {
				difference = n - count / n;
				diff = difference < 0 ? -difference : difference;
				if (leastdiff > diff) {
					leastdiff = diff;
					columns = n;
				}
			} else if (empty < least) {
				least = empty;
				columns = n;
				difference = n - count / n;
				leastdiff = difference < 0 ? -difference : difference;
			}
		}
	}
	rows = count / columns + !!(count % columns);
	{
		int row;
		char *line = 0;
		int length;
		char blanks[82];

		for (n = 0, row = 0; n < count; n++) {
			if (n % columns == 0) {
				if (n > 0) {
					free(textlines[row]);
					textlines[row] = line;
					row++;
				}
				line = getmem(width * columns + 1);
				*line = 0;
			}
			strcat(line, textlines[n]);
			if ((length = strlen(textlines[n])) < width) {
				length = width - length;
				memset(blanks, ' ', length);
				blanks[length] = 0;
				strcat(line, blanks);
			}
		}
		free(textlines[row]);
		textlines[row] = line;
		row++;
		free(textlines[row]);
		textlines[row] = 0;
	}
	{
		int key;
		int row;
		int column;

		box(textlines, 0, 0, 0, menucolor[palette]);
		wborder(BORDER_DOUBLE, menucolor[palette]);
		showcurrent();
		while ((key = getkey()) != KEY_ENTER && key != KEY_ESC) {
			showcell(menucolor[palette]);
			switch (key) {
			case CTRL('S'):
			case KEY_LEFT:
				if (current > 0)
					current--;
				else
					current = count - 1;
				break;
			case CTRL('E'):
			case KEY_UP:
				current -= columns;
				if (current < 0) {
					current = (rows - 1) * columns + (column + columns - 1) % columns;
					if (current >= count)
						current -= columns;
				}
				break;
			case CTRL('D'):
			case KEY_RIGHT:
				if (count - 1 > current)
					current++;
				else
					current = 0;
				break;
			case CTRL('X'):
			case KEY_DOWN:
				current += columns;
				if (current >= count)
					current = (column + 1) % columns;
				break;
			}
			showcurrent();
		}
		*keyp = key;
	}
	return current;
}

/* ACT_SET: lets the user change a setting */
int change(int key, struct setting *setting, int unused)
{
	void *new;
	int choice;
	int last;
	int width;
	register struct setting *s = setting;
	register int i;

	switch (setting->kind) {
	case SET_TOGGLE:
		if ((new = ((struct text **)s->choices)[s->index + 1]) != 0) {
			free(s->value);
			s->value = gettext(new);
			s->index++;
		} else {
			free(s->value);
			s->value = gettext(*(struct text **)s->choices);
			s->index = 0;
		}
		break;
	case SET_PICK:
		choice = s->index;
		last = 0;
		width = 0;
		for (i = 0; ((struct text **)s->choices)[i]; i++) {
			free(textlines[i]);
			textlines[i] = gettext(((struct text **)s->choices)[i]);
			width = max(width, strlen(textlines[i]));
		}
		free(textlines[i]);
		textlines[i] = 0;
		i--;
		wborder(BORDER_SINGLE, menucolor[palette]);
		wselect(statuswindow);
		wclear();
		wputs(" ");
		wprint(0, 0, status_enter, hotcolor[palette]);
		wputs("-");
		wputs(status_select);
		wputs("  ");
		wprint(0, 0, status_esc, hotcolor[palette]);
		wputs("-");
		wputs(status_cancel);
		if (i > 10)
			choice = pickwide(i, width, choice, &last);
		else
			choice = pick(i, width, choice, &last);
		if (last == KEY_ENTER) {
			free(s->value);
			s->value = gettext(((struct text **)s->choices)[choice]);
			s->index = choice;
		}
		wclose();
		break;
	case SET_TEXT:
	case SET_PATH:
		wborder(BORDER_SINGLE, menucolor[palette]);
		wselect(statuswindow);
		wclear();
		wputs(" ");
		wprint(0, 0, status_esc, hotcolor[palette]);
		wputs("-");
		wputs(status_cancel);
		free(textlines[0]);
		textlines[0] = " ";
		if (textlines[1]) {
			free(textlines[1]);
			textlines[1] = 0;
		}
		i = activemenus[depth].y ? activemenus[depth].y + activemenus[depth].current + 2 : 0;
		box(textlines, 0, i, 42, menucolor[palette]);
		wborder(BORDER_DOUBLE, menucolor[palette]);
		textlines[0] = 0;
		if (!s->value) {
			if (setting->kind == SET_PATH) {
				choice = (int)maketext(s->choices, 1);
				last = (int)fullpath((char *)choice);
				free((void *)choice);
				strcpy(trailing, (char *)last);
				free((void *)last);
			}
		} else
			strcpy(trailing, s->value);
		while (guarded())
			ask(err_badpath, 0, 0, key_esc, 0);
		if (edittext(trailing, 40, 40) != KEY_ESC) {
			if (setting->kind == SET_PATH) {
				strupr(trailing);
				choice = (int)fullpath(trailing);
			} else {
				choice = (int)getmem(strlen(trailing) + 1);
				strcpy((char *)choice, trailing);
			}
			free(s->value);
			s->value = (char *)choice;
		}
		unguard();
		wclose();
		break;
	}
	return 0;
}

/* ACT_LEAVE: ends the menu */
int leave(int key, int unused, int unused2)
{
	activemenus[depth].current = -1;
	return -1;
}

/* ACT_ENTER: does what the menu's current item says */
int enter(int key, int unused, int unused2)
{
	register int i, n;

	/* the menu's items of other kinds have no line */
	i = -1;
	n = -1;
	while (activemenus[depth].current != n) {
		i++;
		if (activemenus[depth].items[i].kind == ITEM_CHOICE || activemenus[depth].items[i].kind == ITEM_BLANK)
			n++;
	}
	return doactions(-n, activemenus[depth].items[i].enter);
}

/* ACT_MESSAGE: shows a text and waits for a key. When key is KEY_ESC, Esc goes back to the last guarded() */
int message(register int key, struct text *text, int unused)
{
	register char *line;

	wselect(statuswindow);
	wclear();
	wputs(" ");
	wprint(0, 0, status_anykey, hotcolor[palette]);
	wputs("-");
	wputs(status_continue);
	if (key == KEY_ESC) {
		wputs("  ");
		wprint(0, 0, status_esc, hotcolor[palette]);
		wputs("-");
		wputs(status_previous);
	}
	line = gettext(text);
	wrap(line, textlines, 50);
	free(line);
	box(textlines, 0, 0, 0, menucolor[palette]);
	wsetattr(errorcolor[palette], 1);
	wborder(BORDER_SINGLE, errorcolor[palette]);
	checkwindow();
	if (getkey() == KEY_ESC && key == KEY_ESC) {
		wclose();
		rethrow();
	}
	wclose();
	return 0;
}

/* checks the paths that the actions change: 0 when one is wrong, after the user could correct it. *drive gets the
   drive of the first path, if it is still 0 */
int checkactions(struct action *action, char *drive)
{
	if (!action)
		return 1;
	for (; action->kind != ACT_END; action++)
		if (action->kind == ACT_SET && ((struct setting *)action->a)->kind == SET_PATH) {
			if (*drive == 0)
				*drive = driveof(action->a);
			while (!checksetting(action->a)) {	/* match: if would do */
				change(0, action->a, 0);
				return 0;
			}
		} else if (action->kind == ACT_IF)
			if (!checkactions(action->b, drive))
				return 0;
	return 1;
}

/* checks the paths that the items of a menu and its submenus change: FAILED when one is wrong */
int checkitems(struct item *items, int count, char *drive)
{
	struct item *subitems;
	int subcount;
	register int i;

	checkdepth++;
	for (i = 0; i < count; i++)
		if (items[i].kind == ITEM_CHOICE) {
			if (items[i].enter->kind == ACT_MENU) {
				subitems = ((struct menu *)items[i].enter->a)->items;
				subcount = ((struct menu *)items[i].enter->a)->count;
				if (checkitems(subitems, subcount, drive) == FAILED)
					return FAILED;
			} else if (items[i].enter->kind == ACT_SET)
				if (!checkactions(items[i].enter, drive))
					return FAILED;
		}
	return 0;
}

/* ACT_INSTALL: checks the settings and the free space on the disk, and installs. FAILED: a setting is wrong; 0: the
   installation was stopped; GO_BACK: it is done */
int startinstall(int key, struct rules *rules, int unused)
{
	struct item *items = activemenus[depth].items;
	int count = activemenus[depth].count;
	char drive = 0;
	int current = activemenus[depth].current;
	register int i;

	checkdepth = depth;
	if (checkitems(activemenus[0].items, activemenus[0].count, &drive) == FAILED)
		return FAILED;
	activemenus[depth].current = current;
	if (drive == 0)
		drive = destdrive;
	if (guarded())
		if (aborting)
			rethrow();
		else
			return 0;
	if (rules->pass == 0)
		for (i = 0; needs[i].kind; i++)
			if (needs[i].kind == NEED_DISK && diskfree(drive) < (long)needs[i].kilobytes << 10)
				message(KEY_ESC, needs[i].error, 0);
	install(rules);
	return GO_BACK;
}

/* ACT_MENU: shows a menu on top of the current one */
int submenu(int key, struct menu *menu, int unused)
{
	int result;

	if (helpwindow) {
		wselect(helpwindow);
		wclose();
		helpwindow = 0;
	}
	depth++;
	wborder(BORDER_SINGLE, menucolor[palette]);
	result = domenu(menu);
	depth--;
	return result;
}

/* ACT_UP: the line above; from the first line to the last. A line without a text is passed over */
int up(int key, int unused, int unused2)
{
	if (activemenus[depth].current > 0)
		activemenus[depth].current--;
	else
		activemenus[depth].current = activemenus[depth].last;
	if (activemenus[depth].items[activemenus[depth].current].kind == ITEM_BLANK)
		up(key, unused, unused2);
	return 0;
}

/* ACT_DOWN: the line below; from the last line to the first */
int down(int key, int unused, int unused2)
{
	if (activemenus[depth].current < activemenus[depth].last)
		activemenus[depth].current++;
	else
		activemenus[depth].current = 0;
	if (activemenus[depth].items[activemenus[depth].current].kind == ITEM_BLANK)
		down(key, unused, unused2);
	return 0;
}

/* ACT_FIRST */
int first(int key, int unused, int unused2)
{
	activemenus[depth].current = 0;
	return 0;
}

/* ACT_LAST */
int last(int key, int unused, int unused2)
{
	activemenus[depth].current = activemenus[depth].last;
	return 0;
}

/* ACT_HIDE: hides the menu, or the description when menu is 0 */
int hidemenu(int key, struct menu *menu, int unused)
{
	unsigned window;

	window = wcurrent();
	if (menu)
		wselect(menu->window);
	else
		wselect(helpwindow);
	whide(-1);
	wselect(window);
	return 0;
}

/* ACT_IF: does the actions when the condition holds */
int actif(int key, struct condition *condition, struct action *action)
{
	if (istrue(condition))
		return doactions(key, action);
	return 0;
}

/* ACT_CALL: calls a function with up to three texts; args ends with 0. FAILED when it returns 0 */
int actcall(int key, int (*function)(char *, char *, char *), struct text **args)
{
	int result;
	char *arg2;
	char *arg3;
	register struct text **arg;
	register char *arg1;

	arg1 = 0;
	arg2 = 0;
	arg3 = 0;
	arg = args;
	if (arg[0]) {
		arg1 = gettext(arg[0]);
		if (arg[1]) {
			arg2 = gettext(arg[1]);
			if (arg[2])
				arg3 = gettext(arg[2]);
		}
	}
	result = (*function)(arg1, arg2, arg3);
	if (arg1)
		free(arg1);
	if (arg2)
		free(arg2);
	if (arg3)
		free(arg3);
	return result ? 0 : FAILED;
}

/* ACT_BACK: stops the actions of a key; the menu stays */
int goback(int key, int unused, int unused2)
{
	return FAILED;
}

/* ACT_DESCRIBE: shows a text in the window with the description */
int describe(int key, struct text *text, int unused)
{
	unsigned window;
	register char *line;

	window = wcurrent();
	if (helpwindow) {
		wselect(helpwindow);
		wclose();
	}
	line = gettext(text);
	wrap(line, textlines, 78);
	free(line);
	helpwindow = box(textlines, 0, activemenus[depth].helpy, 0, textcolor[palette]);
	wtitle(title_description, textcolor[palette]);
	wborder(BORDER_SINGLE, textcolor[palette]);
	wselect(window);
	return 0;
}

/* ACT_QUIT: ends the program */
int actquit(int key, int unused, int unused2)
{
	longjmp(quit, 1);
	return GO_BACK;
}

/* ACT_ASSIGN, and CMD_ASSIGN: gives the setting the text as its value */
int assign(int key, struct setting *setting, struct text *text)
{
	char *old;

	old = setting->value;
	setting->value = gettext(text);
	free(old);
	return 0;
}

/* does actions up to ACT_END, or up to the first one that returns GO_BACK or FAILED */
int doactions(int key, register struct action *action)
{
	register int result;

	for (; action->kind != ACT_END; action++) {
		result = (*actions[action->kind])(key, action->a, action->b);
		if (result == GO_BACK)
			return GO_BACK;
		if (result == FAILED)
			return FAILED;
	}
	return 0;
}

/* shows a menu and does what its keys say, until an action ends it. Returns GO_BACK when an action did, else a
   number without meaning */
int domenu(register struct menu *menu)
{
	int n;
	int width;
	char drive = destdrive;
	char *line;
	char *help;
	register int i;

	if (!statuswindow) {
		statuswindow = wopen(1, 25, 80, 25, BORDER_NONE, statuscolor[palette], statuscolor[palette], CURSOR_OFF, 1);
		wclear();
		wshow(statuswindow);
	}
	if (helpwindow) {
		wselect(helpwindow);
		wclose();
		helpwindow = 0;
	}
	activemenus[depth].current = 0;
	activemenus[depth].items = menu->items;
	activemenus[depth].count = menu->count;
	activemenus[depth].y = menu->y;
	activemenus[depth].helpy = menu->helpy;
	/* the drive to install on: the other floppy drive, or the hard disk that INSTALL was started from */
	for (i = 0; menu->count > i; i++)
		if (menu->items[i].kind == ITEM_DRIVE) {
			if (homedrive == 'A' || homedrive == 'B')
				destdrive = menu->items[i].key;
			else
				destdrive = homedrive;
			break;
		}
	width = menu->width;
	for (i = 0, n = 0; menu->count > i; i++)
		if (menu->items[i].kind == ITEM_CHOICE) {
			free(textlines[n]);
			textlines[n] = gettext(menu->items[i].text);
			width = max(width, strlen(textlines[n]));
			n++;
		} else if (menu->items[i].kind == ITEM_BLANK) {
			free(textlines[n]);
			textlines[n] = getmem(1);
			*textlines[n] = 0;
			n++;
		}
	free(textlines[n]);
	textlines[n] = 0;
	activemenus[depth].last = n - 1;
	menu->window = box(textlines, menu->x, menu->y, menu->width, menucolor[palette]);
	wborder(BORDER_DOUBLE, menucolor[palette]);
	if (guarded()) {
		wselect(menu->window);
		wclose();
		destdrive = drive;
		rethrow();
	}
	while (activemenus[depth].current >= 0) {
		checkwindow();
		i = activemenus[depth].current;
		if (doactions(0, menu->items[i].describe) == GO_BACK) {
			wselect(menu->window);
			wclose();
			return GO_BACK;
		}
		if (activemenus[depth].current != i)
			continue;
		line = gettext(menu->items[i].text);
		memset(trailing, ' ', n = width - strlen(line));
		trailing[n] = 0;
		wprint(1, i + 1, line, barcolor[palette]);
		wprint(0, 0, trailing, barcolor[palette]);
		free(line);
		memset(keys, 0, sizeof keys);
		keys[KEY_ENTER].actions = key_enter_item;
		/* bug: Left and Right (and Ctrl-S, Ctrl-D, 4 and 6) are the wrong way round: Right goes up */
		keys[KEY_LEFT].actions = key_down;
		keys[KEY_RIGHT].actions = key_up;
		keys[KEY_DOWN].actions = key_down;
		keys[KEY_UP].actions = key_up;
		keys[CTRL('S')].actions = key_down;
		keys[CTRL('D')].actions = key_up;
		keys[CTRL('X')].actions = key_down;
		keys[CTRL('E')].actions = key_up;
		keys[KEY_HOME].actions = key_first;
		keys[KEY_END].actions = key_last;
		keys[CTRL('R')].actions = key_first;
		keys[CTRL('C')].actions = key_last;
		keys['8'].actions = key_up;
		keys['6'].actions = key_up;
		keys['2'].actions = key_down;
		keys['4'].actions = key_down;
		wselect(statuswindow);
		wclear();
		wputs(" ");
		for (i = 0; menu->count > i; i++) {
			if (menu->items[i].kind != ITEM_KEY)
				continue;
			keys[menu->items[i].key].actions = menu->items[i].enter;
			help = gettext(menu->items[i].text);
			wprint(0, 0, help, hotcolor[palette]);
			free(help);
			wputs("-");
			help = gettext(menu->items[i].help);
			wputs(help);
			free(help);
			wputs("  ");
		}
		wselect(menu->window);
		do
			;
		while (!keys[i = getkey()].actions);
		if (doactions(i, keys[i].actions) == GO_BACK) {
			wselect(menu->window);
			wclose();
			return GO_BACK;
		}
		wselect(menu->window);
		wborder(BORDER_DOUBLE, menucolor[palette]);
		wshow(-1);
		for (i = 0, n = 0; menu->count > i; i++)
			if (menu->items[i].kind == ITEM_CHOICE) {
				free(textlines[n]);
				textlines[n] = gettext(menu->items[i].text);
				width = max(width, strlen(textlines[n]));
				n++;
			} else if (menu->items[i].kind == ITEM_BLANK) {
				free(textlines[n]);
				textlines[n] = getmem(1);
				*textlines[n] = 0;
				n++;
			}
		free(textlines[n]);
		textlines[n] = 0;
		for (i = 0; textlines[i]; i++)
			if (*textlines[i]) {
				wputat(1, i + 1, textlines[i]);
				memset(trailing, ' ', n = width - strlen(textlines[i]));
				trailing[n] = 0;
				wputs(trailing);
			}
	}
	wclose();
	destdrive = drive;
	unguard();
	return i;
}

/* sets palette for the display. A Compaq's CGA has a screen without colours, so it gets the black and white ones; which
   computer 0x20 is, is not known: VIDEO.ASM never gives this number */
void detectcolors(void)
{
	struct videoinfo info;

	videoinfo(&info);
	palette = info.colour;
	if (info.kind == VIDEO_CGA && (info.equipment == MACHINE_COMPAQ || info.equipment == 0x20))
		palette = 2;
}

/* goes back to the drive and directory INSTALL was started in */
void restoredir(void)
{
	if (!guarded()) {
		setdrive(homedrive);
		setdir(homedir);
	}
}

/* asks which drive has the disks, and for a hard disk the directory. KEY_ESC for Esc, else 0 */
int asksource(void)
{
	char drive;
	char path[80] = "";
	static int asking = 0;	/* the question for the drive is on the screen: an error then is not the drive's */
	register int i;

	for (;;) {
		wselect(statuswindow);
		wclear();
		wputs(" ");
		wprint(0, 0, status_enter, hotcolor[palette]);
		wputs("-");
		wputs(status_select);
		wputs("  ");
		wprint(0, 0, status_esc, hotcolor[palette]);
		wputs("-");
		wputs(status_cancel);
		while (guarded())
			if (!asking)
				ask(err_baddrive, 0, 0, key_esc, 0);
			else
				rethrow();
		asking = 0;
		if (helpwindow) {
			wselect(helpwindow);
			wclose();
		}
		wrap(help_sourcedrive, textlines, 78);
		helpwindow = box(textlines, 0, 18, 0, textcolor[palette]);
		wtitle(title_description, textcolor[palette]);
		asking = 1;
		if (homedrive == 'A' || homedrive == 'B')
			drive = homedrive;
		else
			drive = 'A';
		if ((drive = askdrive(title_sourcedrive, drive)) == KEY_ESC)
			return KEY_ESC;
		asking = 0;
		setdrive(drive);
		unguard();
		/* a hard disk has another number of clusters, and counts as a set of 1.2 MB disks */
		if (diskclusters(diskdrive = drive) == CLUSTERS_720 || diskclusters(diskdrive) == CLUSTERS_1440)
			if (diskclusters(diskdrive) == CLUSTERS_720) {
				disks = disks_720;
				diskcount = ndisks_720;
			} else {
				disks = disks_1440;
				diskcount = ndisks_1440;
			}
		else if (diskclusters(diskdrive) == CLUSTERS_360) {
			disks = disks_360;
			diskcount = ndisks_360;
		} else {
			disks = disks_1200;
			diskcount = ndisks_1200;
		}
		if (drive == 'A' || drive == 'B')
			destdrive = 'B' - (drive - 'A');
		else {
			wselect(statuswindow);
			wclear();
			wputs(" ");
			wprint(0, 0, status_enter, hotcolor[palette]);
			wputs("-");
			wputs(status_select);
			wputs("  ");
			wprint(0, 0, status_esc, hotcolor[palette]);
			wputs("-");
			wputs(status_cancel);
			if (helpwindow) {
				wselect(helpwindow);
				wclose();
			}
			wrap(help_sourcepath, textlines, 78);
			helpwindow = box(textlines, 0, 18, 0, textcolor[palette]);
			wtitle(title_description, textcolor[palette]);
			destdrive = 'A';
			free(textlines[0]);
			free(textlines[1]);
			while (guarded()) {
				wclose();
				ask(err_nopath, 0, 0, key_esc, 0);
			}
			textlines[0] = " ";
			textlines[1] = 0;
			box(textlines, 0, 0, 68, menucolor[palette]);
			textlines[0] = 0;
			wtitle(title_sourcepath, menucolor[palette]);
			getdir(drive, path);
			if (path[i = strlen(path) - 1] == '\\' && path[i - 1] != ':' && i > 1)
				path[i] = 0;
			if (edittext(path + 2, 66, 66) == KEY_ESC) {
				wclose();
				unguard();
				continue;
			}
			setdir(path);
			unguard();
			wclose();
		}
		if (werror())
			fatal(FATAL_MEMORY);
		return 0;
	}
}

/* sets a mode with 80 columns */
void textmode80(void)
{
	register int mode;

	_AX = 0x0f00;			/* the BIOS: which mode is it? */
	geninterrupt(0x10);
	mode = _AL;
	if (mode < 2) {			/* 0 and 1 have 40 columns, 2 and 3 are the same with 80 */
		mode += 2;
		_AX = mode;		/* set it */
		geninterrupt(0x10);
	}
}

/* writes text to the standard output, before the window manager runs */
void print(char *text)
{
	_CX = strlen(text);
	_DX = (unsigned)text;
	_BX = 1;
	_AX = 0x4000;			/* DOS: write to a handle */
	geninterrupt(0x21);
}

/* the program. Its options are /? and /H for help, and /B for black and white */
int main(int argc, char *argv[])
{
	unsigned window;
	unsigned box1, box2;
	char key;
	unsigned kilobytes;
	register int i;

	entrydta = getdta();
	textmode80();
	detectcolors();
	if (argc > 3 || argc == 2 && (argv[1][1] == '?' || argv[1][1] == 'h' || argv[1][1] == 'H')) {
		print(usage);
		exit(0);
	} else if (argc == 2 && (argv[1][1] == 'b' || argv[1][1] == 'B') && palette == 1)
		palette = 2;
	winit(windowmemory, SCREENMEMORY, MAXWINDOWS, borders, sizeof borders[0]);
	checkwindow();
	catchbreak();
	if (guarded())
		return 0;
	homedrive = getdrive();
	getdir(0, homedir);
	unguard();
	if (guarded() || setjmp(quit)) {
		wend(0);
		restoredir();
		resethard();
		releasebreak();
		return 2;
	}
	for (i = 0; settings[i]; i++)
		switch (settings[i]->kind) {
		case SET_TEXT:
			settings[i]->value = gettext(settings[i]->choices);
			break;
		case SET_TOGGLE:
		case SET_PICK:
			do	/* match: keeps BCC from sharing the end of this statement with the one above */
				settings[i]->value = gettext(*(struct text **)settings[i]->choices);
			while (0);
			break;
		case SET_PATH:
			break;
		default:
			fatal(FATAL_INTERNAL);
		}
	window = wopen(1, 1, 80, 25, BORDER_NONE, ATTR_BACKGROUND, background[palette], CURSOR_OFF, 1);
	checkwindow();
	memset(trailing, CHAR_SHADE, 80);
	trailing[80] = 0;
	for (i = 1; i < 26; i++)
		wputat(1, i, trailing);
	checkwindow();
	wshow(window);
	checkwindow();
	textlines[0] = title.text;
	textlines[1] = 0;
	box(textlines, title.x, title.y, 0, menucolor[palette]);
	textlines[0] = copyright.text;
	box1 = box(textlines, copyright.x, copyright.y, 0, menucolor[palette]);
	textlines[0] = 0;
	wrap(welcome.text, textlines, 60);
	box2 = box(textlines, welcome.x, welcome.y, 0, menucolor[palette]);
	wtitle(title_install, 255);
	statuswindow = wopen(1, 25, 80, 25, BORDER_NONE, statuscolor[palette], statuscolor[palette], CURSOR_OFF, 1);
	wputs(" ");
	wprint(0, 0, status_enter, hotcolor[palette]);
	wputs("-");
	wputs(status_continue);
	wputs("  ");
	wprint(0, 0, status_esc, hotcolor[palette]);
	wputs("-");
	wputs(status_cancel);
	wshow(statuswindow);
	do
		;
	while ((key = getkey()) != KEY_ESC && key != KEY_ENTER);
	wselect(box1);
	wclose();
	wselect(box2);
	wclose();
	if (key == KEY_ESC)
		rethrow();
	sethard();
	for (i = 0; needs[i].kind; i++)
		switch (needs[i].kind) {
		case NEED_MEMORY:
			geninterrupt(0x12);	/* the BIOS: how much memory? */
			kilobytes = _AX;
			if (needs[i].kilobytes > kilobytes) {
				message(0, needs[i].error, 0);
				rethrow();
			}
			break;
		case NEED_FREE:
			/* from the start of the program to the end of its heap */
			kilobytes = ((long)(FP_SEG(_heaptop) - _psp) << 4) / 1024;
			if (needs[i].kilobytes > kilobytes) {
				message(0, needs[i].error, 0);
				rethrow();
			}
			break;
		}
	while (guarded()) {
		if (helpwindow) {
			wselect(helpwindow);
			wclose();
			helpwindow = 0;
		}
		if (aborting)
			rethrow();
	}
	while (asksource() != KEY_ESC && domenu(&mainmenu) != GO_BACK)
		;
	wend(0);
	unguard();
	unguard();
	restoredir();
	resethard();
	releasebreak();
	return 0;
	/* match: INSTALL.EXE has the library's setdta() and execv(), but nothing calls them. BCC leaves out a call
	   that is never reached, but still asks the linker for the function. That there were such calls is an
	   inference, and that they stood here is a guess: entrydta is saved above and used nowhere else */
	setdta(entrydta);
	execv(argv[0], argv);
}
