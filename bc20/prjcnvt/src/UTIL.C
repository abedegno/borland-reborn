/* opts: -ms */
/* opts101: -ml */
/* UTIL.C: messages, memory and file names. */
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <dir.h>
#include "PRJFILE.H"
#include "PRJCNVT.H"

int error_count;			/* not 0: cleanup() deletes the output file */
int warncount;

/* prints msg and ends the program with status 1 */
void error(char *msg)
{
	fprintf(stderr, "\nError: %s\n", msg);
	error_count++;
	exit(1);
}

/* prints a warning. Never called. */
void warning(char *fmt, ...)
{
	va_list args;

	va_start(args, fmt);
	printf("Warning: ");
	vprintf(fmt, args);
	putchar('\n');
	warncount++;
}

/* allocates n bytes, or ends the program */
void *xmalloc(unsigned n)
{
	void *p;

	if ((p = malloc(n)) == NULL)
		error(msg_memory);
	return p;
}

/* returns name with the extension ext when it has none, or always when force is not 0. The
 * result is name itself, or new memory. */
char *add_ext(char *name, char *ext, int force)
{
	char drive[MAXDRIVE];
	char file[MAXFILE];
	char path[MAXPATH];
	char dir[MAXDIR];
	char *p;

	if (!(fnsplit(name, drive, dir, file, NULL) & EXTENSION) || force) {
		fnmerge(path, drive, dir, file, ext);
		p = xmalloc(strlen(path) + 1);
		strcpy(p, path);
		return p;
	}
	return name;
}
