/* target: ovr159 */
/* tprof: ovr128 */
/* tdw: seg016_0000 */
/* td286: seg046 */
/* td286 bc30: seg048 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr137 */
/* tdw bc30: seg017_0000 */
/* tprofw bc30: seg031_0756 */
/* td bc30: seg041 */
/* ASKFILE.C: the dialog that asks for a file. The user types a name or a mask, or picks from the list of the files that fit the mask and
   the list of the directories. Below them are the directory with the mask, and the size and time of the selected file. The two
   lists are read again when the mask or the directory changes */
#include <dir.h>
#include <dos.h>
#include <errno.h>
#include <fcntl.h>
#include <io.h>
#include <sys\stat.h>
#include "DIALOG.H"
#include "ASK.H"
#include "FILES.H"
#include "TEXTS.H"
#include "HINTTEXT.H"
#ifdef BC30
#include "TOOLS.H"
#endif

typedef struct {
	list **history;
	char *mask;			/* the name or mask at the start, or 0 */
	char *shown;			/* the file that the last line tells about */
	message TEXT_FAR *title;
	char mode;			/* FILE_ */
	char *result;
	char reread;			/* the lists do not belong to directory and fileMask any more */
} request;

/* the time and date of a file as DOS has them */
typedef struct {
	unsigned seconds : 5;		/* halves of them */
	unsigned minute : 6;
	unsigned hour : 5;
	unsigned day : 5;
	unsigned month : 4;
	unsigned year : 7;
} fileStamp;
#define FIRST_YEAR	1980

char *directory = 0;
char *fileMask = 0;			/* what the list of files shows; may have a directory, too */
extern dialog fileDialog;
static list *fileList;
static list *allDirsList;
static char badName;			/* the lists or a name could not be made, for want of memory: the dialog ends */
static int previousItemNumber;			/* the item that was the current one, or -1 */

/* the items of the dialog. Behind them, 4 is Cancel and 5 a button that is as OK here */
#define INPUT_ITEM	0
#define FILES		1
#define DIRECTORIES	2
#define OK_BUTTON	3
#define OTHER_BUTTON	5
#define MASK_TEXT	6		/* directory and mask */
#define FILE_TEXT	7		/* size and time of the file */

#define SHOWN_FILES	(FA_RDONLY | FA_HIDDEN | FA_SYSTEM)
#define ANY_FILES	(SHOWN_FILES | FA_DIREC)
#define MOST_FILES	100

/* put the current drive and directory in *TO */
int far pascal currentPathName(char **to)
{
	char path[128];

	path[0] = currentDriveName();
	path[1] = ':';
	path[2] = '\\';
	if (readDirectory(path + 3, path[0])) {
		assignString(to, path);
		return 1;
	}
	return 0;
}

/* is NAME new, or does the user agree to write over it? */
static int near pascal mayWrite(char *name)
{
	struct ffblk b;

#ifdef BC30
	if (!isRemoteFile(name)) {
		if (findfirst(name, &b, ANY_FILES) != -1)
			return askQuestion(&messages[MAY_OVERWRITE], name) == 1;
		if (errno == EACCES)
			return 0;
	}
	return 1;
#else
	if (findfirst(name, &b, ANY_FILES) != -1)
		return askQuestion(&messages[MAY_OVERWRITE], name) == 1;
	if (errno == EACCES)
		return 0;
	return 1;
#endif
}

/* put fileMask in PATH, behind the directory, unless it has one */
static void near pascal fullName(char *path)
{
	if (*fileMask != '\\' && strchr(fileMask, ':') == 0)
		strcpy(path, directory);
	pathAndName(path, fileMask);
}

static void near pascal appendName(char **to, char *more)
{
	char *s;

	if ((s = newBlock(strlen(*to) + strlen(more) + 1)) != 0) {
		strcpy(s, *to);
		strcat(s, more);
		dispose(*to);
		*to = s;
	} else
		badName = 1;
}

static int near pascal hasWildcard(char *name)
{
	return strchr(name, '*') || strchr(name, '?');
}

#ifdef BC30
static int near pascal isParent(char *name)
{
	return !strcmp(name, "..");
}

#endif
/* FA_DIREC, or 0; -1 when there is no such file */
static int near pascal directoryAttribute(char *name)
{
	int attribute = 0;

	if (!hasWildcard(name)) {
#if defined(BC30) && (defined(TD286) || defined(INSTALLER))
		if (!isParent(name)) {
			attribute = _chmod(name, 0);
			if (attribute == -1)
				return attribute;
		}
		attribute &= FA_DIREC;	/* 0 for "..": takeName() asks for that itself */
#elif defined(BC30)
		if (isParent(name))
			attribute &= FA_DIREC;	/* stays 0: takeName() asks for ".." itself */
		else {
			attribute = _chmod(name, 0);
			if (attribute != -1)
				attribute &= FA_DIREC;
		}
#else
		attribute = _chmod(name, 0);
		if (attribute != -1)
			attribute &= FA_DIREC;
#endif
	}
	return attribute;
}

static int near pascal isDrive(char *name)
{
	return strlen(name) == 2 && name[1] == ':';
}

/* move the directory in fileMask to `directory' */
static void near splitMask(void)
{
	char path[128];
	char *last;

	if (fileMask[1] == ':')
		strcpy(path, fileMask);
	else if (*fileMask == '\\') {
		path[0] = *directory;
		path[1] = ':';
		strcpy(path + 2, fileMask);
	} else {
		strcpy(path, directory);
		pathAndName(path, fileMask);
	}
	if (absolutePath(path)) {
		last = strrchr(path, '\\');
		if (last) {
			*last = 0;
			assignString(&directory, path);
			assignString(&fileMask, last + 1);
		}
	}
}

/* for quickSort() */
int far compareNames(char **a, char **b)
{
#ifdef BC30
	return compareTexts(*a, *b);
#else
	return strcmp(*a, *b);
#endif
}

/* make a mask of *NAME when it is a directory. 0 when there is such a file, else a message was shown.
   bug (read, not run): `attribute' has no value when *NAME is a drive or a root */
static int near pascal checkPath(char **name)
{
	struct ffblk b;
	int attribute;
	int bad = 0;

	dropBackslash(*name);
	if (isDrive(*name) || isRoot(*name))
		appendName(name, anyFile);
	else if ((attribute = directoryAttribute(*name)) == FA_DIREC)
		appendName(name, "\\*.*");
	if (attribute == -1)
		bad = 1;
	else
		bad = findfirst(*name, &b, ANY_FILES);
	if (bad)
		showMessage(&messages[FILE_NOT_FOUND]);
	return bad;
}

#ifdef BC30
/* for forEach() */
int far lineToAnsi(char *line)
{
	oemToAnsi(line, line);
	return 1;
}

#endif
/* read the two lists again, when R says so */
static void near pascal readFiles(dialog *d, request *r)
{
	char path[90];
	char tooMany;
	struct ffblk b;
	list *l;

	if (r->reread) {
		tooMany = 0;
		l = fileList;
		path[0] = 0;
		if ((badName = !enoughMemory(256)) == 0) {
			splitMask();
			disposeListAndItems(l);
			disposeListAndItems(allDirsList);
			l = fileList = newList(0);
			allDirsList = newList(0);
			strcpy(path, directory);
			pathAndName(path, fileMask);
			if (findfirst(path, &b, SHOWN_FILES) == 0) {
				while (!badName) {
#ifdef BC30
					ansiToOem(b.ff_name, b.ff_name);
					ansiLower(b.ff_name);
#else
					lowerCase(b.ff_name);
#endif
					badName = !addString(l, b.ff_name);
					if (findnext(&b))
						break;
					if (l->count == MOST_FILES) {
						tooMany = 1;
						break;
					}
				}
				if (badName)
					disposeItems(l);
			}
			if (!badName) {
				quickSort(l->items, l->count, sizeof(char *), (int (far *)(void *, void *))compareNames);
#ifdef BC30
				forEach(l, (visitor)lineToAnsi, 0);
#endif
				strcpy(path, directory);
				pathAndName(path, anyFile);
				l = allDirsList;
				if (findfirst(path, &b, FA_DIREC) == 0) {
					char name[80];

					while (!badName) {
#ifdef BC30
						ansiToOem(b.ff_name, b.ff_name);
#endif
						if (strcmp(b.ff_name, noText) && strcmp(b.ff_name, dotText)
							&& b.ff_attrib & FA_DIREC) {
#ifdef BC30
							ansiLower(b.ff_name);
#else
							lowerCase(b.ff_name);
#endif
							strcpy(name, b.ff_name);
							badName = !addString(l, name);
						}
						if (findnext(&b))
							break;
					}
					if (badName) {
						disposeItems(fileList);
						disposeItems(l);
					}
				}
				if (!badName && l->count) {
					quickSort(l->items, l->count, sizeof(char *), (int (far *)(void *, void *))compareNames);
#ifdef BC30
					forEach(l, (visitor)lineToAnsi, 0);
#endif
				}
				fullName(path);
			}
			if (tooMany && !badName)
				showMessage(&messages[TOO_MANY_FILES]);
		}
		assignString(&d->items[MASK_TEXT].text, path);
		d->items[FILES].flags &= ~DF_NO_LINE;
		if (d->open) {
			refreshItem(d, MASK_TEXT);
			changeList(d, FILES);
			changeList(d, DIRECTORIES);
		}
		r->reread = 0;
	}
}

/* NAME is a new block, and is disposed of. Without FULL, the answer is the full name. Else it is a line about the file, or 0
   when *FULL is this file already; and the full name goes to *FULL */
static char * near pascal describeFile(char *name, char **full)
{
	char path[128];
	char *oldMask;
	char *line;

	oldMask = fileMask;
	line = 0;
	fileMask = name;
	fullName(path);
	if (full == 0)
		line = copyText(path);
	else {
		*scratch = 0;
		if (strcmp(*full, path)) {
			struct ffblk b;
			fileStamp t;

			if (findfirst(path, &b, SHOWN_FILES) == 0) {
				int half;
				static char *months[12] = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov",
					"Dec" };
				static char halfDays[2] = { 'a', 'p' };

				movmem(&b.ff_ftime, &t, sizeof(t));
#ifdef BC30
				ansiUpper(fileMask);
#else
				toCapitals(fileMask);
#endif
				dispose(*full);
				*full = copyText(path);
				if ((half = t.hour / 12) != 0)
					t.hour -= 12;
				if (t.hour == 0)
					t.hour = 12;
#ifdef BC30
				switch (dateOrder()) {
				case 0:
					sprintf(scratch, "%-12s%2c%s %2d, %4d%2c%2d:%02d%cm%2c%ld bytes", fileMask, ' ', months[t.month - 1],
						t.day, t.year + FIRST_YEAR, ' ', t.hour, t.minute, halfDays[half], ' ', b.ff_fsize);
					break;
				case 1:
					sprintf(scratch, "%-12s%2c%2d %s, %4d%2c%2d:%02d%cm%2c%ld bytes", fileMask, ' ', t.day,
						months[t.month - 1], t.year + FIRST_YEAR, ' ', t.hour, t.minute, halfDays[half], ' ', b.ff_fsize);
					break;
				case 2:
					sprintf(scratch, "%-12s%2c%4d  %s %2d%2c%2d:%02d%cm%2c%ld bytes", fileMask, ' ', t.year + FIRST_YEAR,
						months[t.month - 1], t.day, ' ', t.hour, t.minute, halfDays[half], ' ', b.ff_fsize);
					break;
				}
#else
				sprintf(scratch, "%-12s%2c%s %2d, %4d%2c%2d:%02d%cm%2c%ld bytes", fileMask, ' ', months[t.month - 1],
					t.day, t.year + FIRST_YEAR, ' ', t.hour, t.minute, halfDays[half], ' ', b.ff_fsize);
#endif
				line = copyText(scratch);
			} else if (*full == 0 || **full) {
				dispose(*full);
				*full = copyText(noText);
				line = copyText(scratch);
			}
		}
	}
	dispose(fileMask);
	fileMask = oldMask;
	return line;
}

static void near forgetLists(void)
{
	disposeListAndItems(fileList);
	disposeListAndItems(allDirsList);
	fileList = allDirsList = 0;
}

/* OK, with what is in the input line. The answer is the handler's: 0 when it is a file, and else the item to go to, plus 1;
   that is the list of files when it was a mask */
static int far takeName(dialog *d, request *r)
{
	int attribute = 0;
	char *name;
	char *old;

	name = itemText(d, INPUT_ITEM);
	setInputString(d, INPUT_ITEM, 0, KEEP_TEXT);
	old = name;
	name = copyText(passBlanks(old));
	dispose(old);
	if (r->mode == FILE_EXISTS && checkPath(&name)
		|| r->mode == FILE_EXISTS && (attribute = directoryAttribute(name)) == -1) {
		dispose(name);
		r->result = 0;
		return GO_TO(INPUT_ITEM);
	}
#ifdef BC30
	if (!hasWildcard(name) && attribute == 0 && !isDrive(name) && !isParent(name) && *(name + strlen(name) - 1) != '\\') {
#else
	if (!hasWildcard(name) && attribute == 0 && !isDrive(name) && *(name + strlen(name) - 1) != '\\') {
#endif
		if (r->mode != FILE_NEW || mayWrite(name)) {
			if (r->mode == FILE_NEW) {
				int handle;

				if ((handle = open(name, O_RDONLY | O_CREAT, S_IREAD | S_IWRITE)) < 0) {
					showMessage(&messages[FILE_NOT_FOUND]);
					dispose(name);
					return GO_TO(INPUT_ITEM);
				}
				close(handle);
			}
			r->result = name;
#ifdef BC30
			return 0;
		}
		dispose(name);
		return GO_TO(INPUT_ITEM);
#else
		} else {
			dispose(name);
			return GO_TO(INPUT_ITEM);
		}
#endif
	} else if (directory || currentPathName(&directory)) {
#ifdef BC30
		if (isParent(name))
			appendName(&name, "\\*.*");
		ansiUpper(name);
#else
		toCapitals(name);
#endif
		if (strcmp(name, fileMask)) {
			struct ffblk b;

			if (findfirst(name, &b, ANY_FILES) && errno == EINVAL) {
				dispose(name);
				return GO_TO(INPUT_ITEM);
			}
			r->reread = 1;
			assignString(&fileMask, name);
		}
		dispose(name);
		readFiles(d, r);
		return GO_TO(FILES);
	}
	return 0;
}

/* the handler */
int far fileDialogEvent(dialog *d, int item, int event, request *r, int key)
{
	char *text;
	int stay = 0;

	switch (event) {
	case DE_PREPARE: {
		dialogItem *i;

		i = &d->items[INPUT_ITEM];
		i->help = r->title->help;
		i->of.input.history = r->history;
		i->of.input.initial = r->mask;
		d->title = r->title->text;
		r->reread = 1;
		i = &d->items[DIRECTORIES];
		i->flags |= DF_NO_LINE;
		fileList = newList(0);
		allDirsList = newList(0);
		previousItemNumber = NO_ITEM;
		break;
	}
	case DE_OPENED:
		d->first = INPUT_ITEM;
		d->items[MASK_TEXT].text = 0;
		d->items[FILE_TEXT].text = 0;
		if (currentPathName(&directory) && r->mask) {
			text = copyText(r->mask);
			toCapitals(text);
			assignString(&fileMask, text);
			dispose(text);
		}
		readFiles(d, r);
		break;
	case DE_IDLE:
		if (badName)
			waitingKey = K_ESC;
		if ((text = describeFile(itemText(d, FILES), &r->shown)) != 0) {
			dispose(d->items[FILE_TEXT].text);
			d->items[FILE_TEXT].text = text;
			refreshItem(d, FILE_TEXT);
			stay = 1;
		}
		if (previousItemNumber == INPUT_ITEM && item != INPUT_ITEM) {	/* the input line was left: its text is the new mask */
			char *name;

			name = itemText(d, INPUT_ITEM);
			toCapitals(name);
			if (strcmp(name, fileMask) || d->items[FILES].flags & DF_NO_LINE) {
				r->reread = 1;
				assignString(&fileMask, name);
			}
			stay = r->reread;
			readFiles(d, r);
			dispose(name);
		}
		previousItemNumber = item;
		if (stay)
			return GO_TO(item);
		break;
	case DE_KEY:
		if (item == INPUT_ITEM && key != K_TAB && key != K_SHIFT_TAB && key != K_ALT_D && key != K_ALT_F && key != K_ALT_O
			&& key != K_ALT_H && !(key & K_MOUSE)) {
			itemState *s;

			s = STATEOF(&d->items[INPUT_ITEM]);
			if (s->untouched) {
				resetChoice(d, FILES);
				d->items[FILES].flags |= DF_NO_LINE;
			}
		}
		break;
	case DE_PRESSED:
		if (item != OK_BUTTON)
			break;
	case DE_DONE:
		if (item == NO_ITEM) {
			r->result = 0;
			break;
		}
		switch (key) {			/* the item that was the current one */
		case INPUT_ITEM:
		case OK_BUTTON:
		case OTHER_BUTTON:
			return previousItemNumber = takeName(d, r);
		case FILES: {
#ifdef BC30
			char *name;

			name = itemText(d, FILES);
			if (!name)
				return GO_TO(INPUT_ITEM);
			r->result = describeFile(name, 0);
#else
			r->result = describeFile(itemText(d, FILES), 0);
#endif
			setInputString(d, INPUT_ITEM, copyText(r->result), KEEP_TEXT);
			dispose(fileMask);
			fileMask = 0;
			break;
		}
		case DIRECTORIES: {
			char path[128];
			char *name;

			name = itemText(d, DIRECTORIES);
			strcpy(path, directory);
			pathAndName(path, name);
			assignString(&directory, path);
			dispose(name);
			r->reread = 1;
			readFiles(d, r);
			return GO_TO(DIRECTORIES);
		}
		}
		break;
	case DE_CLOSED:
		dispose(d->items[MASK_TEXT].text);
		d->items[MASK_TEXT].text = 0;
		dispose(d->items[FILE_TEXT].text);
		d->items[FILE_TEXT].text = 0;
		dispose(fileMask);
		dispose(r->shown);
		fileMask = 0;
		forgetLists();
		if (badName) {
			outOfMemory();
			badName = 0;
		}
		break;
	}
	return 0;
}

/* the name with its directory, a new block; or 0. MASK is what the input line has at the start; MODE is FILE_ */
char * far pascal askFile(message TEXT_FAR *title, char *mask, char mode, list **history)
{
	request r;

	r.title = title;
	r.mask = mask;
	r.mode = mode;
	r.history = history;
	r.result = 0;
	r.shown = 0;
	runDialogBox(&fileDialog, (dialogHandler)fileDialogEvent, &r);
	return r.result;
}

char * far pascal chooseFileName(message TEXT_FAR *title, char *mask, char mode, list **history)
{
	return askFile(title, mask, mode, history);
}

/* match: the dialog is the last thing in the file, as the order of the texts in DGROUP shows */
extern dialogItem fileDialogItems[];
dialog fileDialog = { { 0, 0 }, { 52, 20 }, 1, 0, 1, 0, noText, fileDialogItems };
dialogItem fileDialogItems[] = {
	{ DI_INPUT, { 1, 1 }, { 34, 1 }, DF_STOP | DF_GROUP, "File name", 'n',
#ifdef BC30
		{ 0, 0, PASTE_ANY },
#else
		{ 0 },
#endif
		21, HT_ENTER_FILE },
	{ DI_LIST, { 1, 4 }, { 15, 12 }, DF_STOP | DF_GROUP, "Files", 'F', { (list **)(DC_LIST | FIND_SORTED), (char *)&fileList }, 22, HT_PICK_FILE },
	{ DI_LIST, { 20, 4 }, { 15, 12 }, DF_STOP | DF_GROUP, "Directories", 'D', { (list **)(DC_LIST | FIND_SORTED), (char *)&allDirsList }, 20, HT_PICK_DIRECTORY },
	{ DI_BUTTON, { 40, 2 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, BY_VERSION('k', 'K'), { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 40, 5 }, { 6, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 40, 8 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 19, HT_HELP },
	{ DI_LINE, { 0, 18 }, { 52, 1 }, DF_HIDDEN | DF_STOP | DF_GROUP },
	{ DI_LINE, { 0, 19 }, { 52, 1 }, DF_HIDDEN | DF_STOP | DF_GROUP },
	{ DI_END }
};
