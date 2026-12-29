/* opts: -ms -O -Z -k- -y -d */
/* TEXT.C: the script's texts, paths, and some questions to the BIOS and DOS */
#include <string.h>
#include <stdlib.h>
#include <ctype.h>
#include <dos.h>
#include <dir.h>
#include "INSTALL.H"
#include "DOSIO.H"

/* the complete path of a file or directory, in new memory. rethrow()s when a part of it is too long */
char *fullpath(char *path)
{
	int n;
	int length;
	char drive[MAXDRIVE];
	char name[MAXFILE];
	char extension[MAXEXT];
	char *p;	/* match: also a length, as the two have the same place on the stack */
	char *part;
	char *dot, *backslash;
	char dir[MAXDIR];
	char current[MAXDIR];
	register char *full;
	register int i;

	length = strlen(path);
	full = getmem(82);
	strcpy(full, path);
	for (i = 0, n = 0; i <= length; i++)
		if (!isspace(full[i]))
			full[n++] = full[i];
	length = strlen(full);
	for (i = 0, n = 0; i <= length; i++)
		if (full[i] != '\\' || full[i + 1] != '\\')
			full[n++] = full[i];
	if (full[n - 2] == '\\' && n != 2 && full[n - 3] != ':')
		full[n - 2] = 0;
	fnsplit(full, drive, dir, name, extension);
	if (!drive[0]) {
		drive[0] = destdrive;
		drive[1] = ':';
		drive[2] = 0;
	}
	if (dir[0] != '\\') {
		if (guarded()) {
			free(full);
			rethrow();
		}
		getdir(drive[0], current);
		unguard();
		p = (char *)(strlen(current) - 2);
		memmove(dir + (int)p, dir, strlen(dir) + 1);
		memmove(dir, current + 2, (int)p);
	}
	fnmerge(full, drive, dir, name, extension);
	if (full[length = strlen(full) - 1] == '\\' && full[length - 1] != ':')
		full[length] = 0;
	full = realloc(full, strlen(full) + 1);
	/* no name may have more than 8 characters, no extension more than 3 */
	part = strchr(full, '\\') + 1;
	while (part) {
		dot = strchr(part, '.');
		backslash = strchr(part, '\\');
		if (dot < backslash && dot) {
			p = dot;
			if (p - part > 9) {
				free(full);
				rethrow();
			}
			part = p;
			if ((p = strchr(part, '\\')) != 0)
				if (p - part > 4) {
					free(full);
					rethrow();
				} else
					part = p + 1;
			else
				part = 0;
		} else if ((p = backslash) != 0)
			if (p - part > 9) {
				free(full);
				rethrow();
			} else
				part = p + 1;
		else
			part = 0;
	}
	return full;
}

/* the last part of the path, in new memory, with a \ before it */
char *filepart(char *path)
{
	register char *last;
	register char *part;

	if ((last = strrchr(path, '\\')) == 0)
		if ((last = strrchr(path, ':')) == 0)
			last = path;
		else
			last++;
	part = getmem(strlen(last) + 2);
	if (*last == '\\')
		strcpy(part, last);
	else {
		strcpy(part + 1, last);
		*part = '\\';
	}
	return part;
}

/* put the parts of a text together, in new memory; aspath: with \ between them */
char *maketext(register struct text *text, char aspath)
{
	char *s;
	register char *result;

	if (!text)
		return 0;
	switch (text->kind) {
	case TEXT_LITERAL:
		result = getmem(strlen(text->value) + 1);
		strcpy(result, text->value);
		break;
	case TEXT_SETTING:
		if (((struct setting *)text->value)->value) {
			result = getmem(strlen(((struct setting *)text->value)->value) + 1);
			strcpy(result, ((struct setting *)text->value)->value);
		} else {
			s = maketext(((struct setting *)text->value)->choices, 1);
			result = fullpath(s);
			free(s);
		}
		break;
	case TEXT_FILE:
		result = getmem(strlen(foundpath) + 1);
		strcpy(result, foundpath);
		break;
	case TEXT_PATH: {
		char *p;
		char *copy;

		result = maketext(text->value, 1);
		/* only one drive: "A:B:\C" is "B:\C" */
		if ((p = strrchr(result, ':')) != 0 && *p == ':') {
			p--;
			copy = getmem(strlen(p) + 1);
			strcpy(copy, p);
			free(result);
			result = copy;
		}
		s = fullpath(result);
		free(result);
		result = s;
		break;
	}
	case TEXT_NAME:
		result = maketext(text->value, aspath);
		s = filepart(result);
		free(result);
		result = s;
		break;
	case TEXT_DESTDRIVE:
	case TEXT_SOURCEDRIVE:
		result = getmem(4);
		result[0] = text->kind == TEXT_DESTDRIVE ? destdrive : diskdrive;
		result[1] = ':';
		result[2] = '\\';
		result[3] = 0;
		break;
	default:
		fatal(FATAL_INTERNAL);
	}
	if (text->next) {
		int i, n;
		int length;

		s = maketext(text->next, aspath);
		result = realloc(result, strlen(result) + strlen(s) + 2);
		if (aspath)
			strcat(result, "\\");
		strcat(result, s);
		length = strlen(result);
		for (i = 0, n = 0; i <= length; i++)
			if (result[i] != '\\' || result[i + 1] != '\\')
				result[n++] = result[i];
		free(s);
	}
	return result;
}

/* the text, in new memory; 0 when there is none */
char *gettext(struct text *text)
{
	return maketext(text, 0);
}

/* malloc(), but without memory the program ends */
void *getmem(unsigned size)
{
	register void *memory;

	if ((memory = malloc(size)) == 0)
		fatal(FATAL_MEMORY);
	return memory;
}

/* the BIOS's keyboard functions: 0 waits for a key, KEYBOARD_STATUS gives 0 when there is none */
int keywaiting(int function)
{
	_DX = function;
	_AH = _DL;
	geninterrupt(0x16);
	if ((_FLAGS & 0x40) && _DX == KEYBOARD_STATUS)	/* the zero flag */
		return 0;
	return _AX;
}

/* how many clusters the disk has; tells the kinds of floppy disks apart */
unsigned diskclusters(char drive)
{
	struct dfree space;

	getdfree((drive & 0xdf) - '@', &space);
	return space.df_total;
}

/* the free bytes on a disk */
long diskfree(char drive)
{
	struct dfree space;

	getdfree((drive & 0xdf) - '@', &space);
	return (unsigned long)space.df_avail * space.df_bsec * space.df_sclus;
}
