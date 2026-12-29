/* opts: -ms -O -Z -k- -y -d */
/* SEARCH.C: finds the files on a source disk, one after the other, in all directories */
#include <string.h>
#include <stdlib.h>
#include <ctype.h>
#include <dos.h>
#include <dir.h>
#include "INSTALL.H"
#include "DOSIO.H"

/* what nextfile() does next */
#define NEXT_BEFORE	1
#define NEXT_FILE	2
#define NEXT_AFTER	3
#define NEXT_START	4
#define NEXT_DIR	5
int searchstate = NEXT_BEFORE;

/* what DOS finds */
#define DTASIZE		512	/* 43 would do */
#define DTA_ATTRIBUTE	21
#define DTA_NAME	30
char *filedta = 0;
char *savedfiledta = 0;		/* its contents, between the calls of nextfile() */

#define MAXDIRS 10
#define DIRSIZE 80
char lastdir = 0;		/* the last directory that is not done */

int notfirst;			/* the search in the directory is under way */
char foundpath[81];		/* the file nextfile() found */
char dirlist[MAXDIRS][DIRSIZE];	/* the directories, each with a \ at its end */
char namefound[15];		/* the name of the file found, 8 and 3 characters with blanks */

/* get the memory for what DOS finds */
void getfiledta(void)
{
	filedta = malloc(DTASIZE);
	savedfiledta = malloc(DTASIZE);
	dossetdta(filedta);
}

/* put the directories in directory level, and in those after it, on the list. 0: there are too many */
int finddirs(register int level)
{
	int next;
	char pattern[DIRSIZE];

	next = 0;
	dossetdta(filedta);
	strcpy(pattern, dirlist[level]);
	strcat(pattern, "*.*");
	while (dosfind(pattern, next, FA_DIREC) == 0) {
		if ((filedta[DTA_ATTRIBUTE] & FA_DIREC) && filedta[DTA_NAME] != '.')
			/* bug: the list has room for lastdir 9, so the eleventh directory (the tenth
			   subdirectory) is written over namefound. After its first file the name of that file
			   stands where the directory was, and INSTALL cannot find the others */
			/* match: BCC makes other code for ++lastdir */
			if (lastdir < MAXDIRS) {
				strcpy(dirlist[(lastdir++, lastdir)], dirlist[level]);
				strcat(dirlist[lastdir], filedta + DTA_NAME);
				strcat(dirlist[lastdir], "\\");
			} else
				return 0;
		next = 1;
	}
	if (dirlist[level + 1][0])
		return finddirs(level + 1);
	return 1;
}

/* list the directories, from the current one down */
int startsearch(void)
{
	char path[DIRSIZE];
	register int i;

	if (!filedta)
		getfiledta();
	for (i = 0; i < MAXDIRS; i++)
		dirlist[i][0] = 0;
	getdir(0, path);
	strcpy(dirlist[0], path);
	return finddirs(0);
}

/* put a file's name in namefound, as a rule's pattern wants it: "A.C" is "A       .C  " */
void padname(register char *name)
{
	register int i;

	for (i = 0; i < 8 && *name != '.' && *name; i++, name++)
		namefound[i] = *name;
	for (; i < 8; i++)
		namefound[i] = ' ';
	namefound[i] = '.';
	if (*name == '.')
		name++;
	i++;
	for (; i < 12 && *name; i++, name++)
		namefound[i] = *name;
	for (; i < 12; i++)
		namefound[i] = ' ';
}

/* the next file: "BEFORE", the files of all directories, "AFTER". foundpath gets its path.
   0: there are too many directories */
char *nextfile(void)
{
	char pattern[DIRSIZE];
	register int found;

	found = 0;
	dossetdta(filedta);
	memcpy(filedta, savedfiledta, DTASIZE);
	while (!found)
		switch (searchstate) {
		case NEXT_BEFORE:
			strcpy(namefound, "BEFORE");
			searchstate = NEXT_START;
			foundpath[0] = 0;
			found = 1;
			break;
		case NEXT_START:
			if (startsearch() == 0)
				return 0;
			searchstate = NEXT_FILE;
			notfirst = 0;
		case NEXT_FILE:
			if (!filedta)
				getfiledta();
			else
				dossetdta(filedta);
			strcpy(pattern, dirlist[lastdir]);
			strcat(pattern, "*.*");
			if (dosfind(pattern, notfirst, 0) == 0) {
				notfirst = 1;
				strcpy(foundpath, dirlist[lastdir]);
				strcat(foundpath, filedta + DTA_NAME);
				padname(filedta + DTA_NAME);
				found = 1;
				break;
			}
			searchstate = NEXT_DIR;
		case NEXT_DIR:
			if (lastdir > 0) {
				lastdir--;
				notfirst = 0;
				searchstate = NEXT_FILE;
				break;
			}
			searchstate = NEXT_AFTER;
		case NEXT_AFTER:
			strcpy(namefound, "AFTER");
			foundpath[0] = 0;
			found = 1;
			searchstate = NEXT_BEFORE;
		}
	memcpy(savedfiledta, filedta, DTASIZE);
	return namefound;
}

/* the next nextfile() begins again */
void restartfiles(void)
{
	searchstate = NEXT_BEFORE;
}

/* does the disk in the current drive have this label? */
int haslabel(char *label)
{
	struct {
		unsigned char flag;	/* 0xff: the block has attributes */
		char	unused[5];
		char	attribute;
		char	drive;
		char	name[8];
		char	extension[3];
		char	rest[23];
	} fcb;
	register int i, j;

	if (!filedta)
		getfiledta();
	else
		dossetdta(filedta);
	fcb.flag = 0xff;
	fcb.attribute = FA_LABEL;
	fcb.drive = 0;
	j = 0;
	for (i = 0; i < 8; i++)
		if (!label[j])
			fcb.name[i] = ' ';
		else
			fcb.name[i] = toupper(label[j++]);
	for (i = 0; i < 3; i++)
		if (!label[j])
			fcb.extension[i] = ' ';
		else
			fcb.extension[i] = toupper(label[j++]);
	dosfind("*.*", 0, FA_LABEL);
	/* bug: the next line changes AH, so that DOS is not asked to find the label */
	_AH = 0x11;		/* DOS: find a file by its FCB */
	_DX = (unsigned)&fcb;
	geninterrupt(0x21);
	_AH = 0;
	return !_AX;
}

/* does a name as padname() makes it match the pattern of a rule? ? is any character */
int matches(register char *pattern, char *name)
{
	register int i;

	for (i = 0; pattern[i] && name[i]; i++)
		if (pattern[i] != name[i] && pattern[i] != '?')
			return 0;
	return pattern[i] == name[i] ? 1 : 0;
}
