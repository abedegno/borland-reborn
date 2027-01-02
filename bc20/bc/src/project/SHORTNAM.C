/* target: ovr140 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 19 at 0000 */
/* SHORTNAM.C: names of files made shorter, for the project and for the screen. Most of them leave their work in the parts that splitName()
   has set: pathDrive, pathDirectory, pathName and pathSuffix */
#include <dos.h>
#include "RTL.H"
#include "FILENAME.H"
#include "FILES.H"
#include "HELPFILE.H"
#include "IDEWIN.H"
#include "SHORTNAM.H"

#define EQUIPMENT	0x11		/* interrupt of the BIOS: AL bit 0: there are diskette drives, bits 6-7: their number - 1 */
#define FRAME_ROOM	14		/* what the frame of a window needs beside the title */

static char dots[] = "...";

/* takes the drive and the directory out of the parts of the last name, as far as they are the current ones. A current directory on a diskette
   is not asked for */
void removeCurrentParts(void)
{
	char drive;
	char current[DIRECTORY_SIZE];
	int length;

	drive = currentDrive();
	if (*pathDrive != 0)
		if (*pathDrive == drive) *pathDrive = 0;
		else drive = *pathDrive;
	current[0] = '.';
	current[1] = slash;
	if (*(int *)current == *(int *)pathDirectory) copyText(pathDirectory, pathDirectory + 2);
	else {
		geninterrupt(EQUIPMENT);
		if ((unsigned char)(((_AL & 1) ? ((_AL >> 6) & 3) + 1 : 0) + 'A') <= (unsigned char)drive) {
			currentDirectory(*pathDrive, current);
			length = textLength(current) - 2;
			if (compareLetters(current + 2, pathDirectory, length) == 0) copyText(pathDirectory, pathDirectory + length);
		}
	}
}

/* makes the directory shorter when the parts are wider than width: puts "\...\" for its first directories */
void shortenDirectory(int width)
{
	char *p;
	int others = textLength(pathDrive) + textLength(pathName) + textLength(pathSuffix);
	int length = textLength(pathDirectory);

	if (others + length > width)
		if (length <= 5) *pathDirectory = 0;
		else {
			p = pathDirectory + (length - (width - others)) + 4;
			while (*p != 0)
				if (isSlash(*p++)) break;
			p -= 5;
			copyText(p + 1, dots);
			*p = p[4] = slash;
			copyText(pathDirectory, p);
		}
}

/* joins the parts to a name that is not wider than width: without drive and directory, or cut off */
static void joinToWidth(char *to, int width)
{
	int length, front, over;

	length = textLength(to);
	if ((over = length - width) > 0) {
		front = textLength(pathDrive) + textLength(pathDirectory);
		if (front > 0) {
			*pathDrive = *pathDirectory = 0;
			if (front - sizeof(dots) >= over) copyText(pathDirectory, dots);
		}
		joinName(to);
		length = textLength(to);
		if (length > width) {
			copyText(to + (width < 0 ? 0 : width), "");
			to[width] = 0;
		}
	}
}

/* a name in at most width letters, for the screen */
void shortPath(char *path, char *to, int width)
{
	if (width <= 0) *to = 0;
	else {
		splitName(path);
		removeCurrentParts();
		shortenDirectory(width);
		joinName(to);
		joinToWidth(to, width);
	}
}

/* takes the directories out of path that it has in common with current, and puts a "..\" for each of the others in current.
   Returns what is left of current, or 0 */
char *relativeTo(char *path, char *current)
{
	char *p;
	int count;

	p = findCharacter(path, slash);
	if (p != 0) {
		p++;
		count = (unsigned)p - (unsigned)path;
		if (compareLetters(path, current, count) == 0) {
			STRING_COPY(path, p);
			if ((p = relativeTo(path, current + count)) != 0)
				while ((p = findCharacter(p, slash)) != 0) {
					p++;
					RTL_MEMMOVE(path + 3, path, STRING_LENGTH(path) + 1);
					STRING_COPY(path, "..");
					path[2] = slash;
				}
			return p;
		}
	}
	return current;
}

/* the name as the project keeps it: from the current directory when it is on the same drive, else complete */
void makeRelative(char *name)
{
	char drive;
	char current[DIRECTORY_SIZE];

	fullPath(name, name);
	capitals(name);
	if ((drive = currentDrive()) != *name) return;
	currentDirectory(drive, current);
	relativeTo(name, current);
}

/* a title with a space on both sides, not wider than its window has room for */
void padTitle(struct window near *window, char far *title)
{
	int width = windowWidth(window) - FRAME_ROOM;
	int length = STRING_LENGTH(title);

	if (width <= 2 || length == 0) *title = 0;
	else {
		if (length == 1) {
			STRING_APPEND(title, " ");
			length++;
		}
		if (*title != ' ') {
			RTL_MEMMOVE(title + 1, title, ++length);
			*title = ' ';
		}
		if (title[length - 1] != ' ') STRING_APPEND(title + length++, " ");
		if (length > width) STRING_COPY(title + width - 1, " ");
	}
}
