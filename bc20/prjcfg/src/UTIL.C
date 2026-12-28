/* UTIL.C: messages, memory and file names, and the setting of an option that is on or off. */
/* opts: -ml -d */
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <dir.h>
#include "PRJCFG.H"

int errCount;
int warnCount;

/* Prints an error message, and ends the program (cleanup() then deletes the files). */
void error(char *format, ...)
{
	va_list ap;

	va_start(ap, format);
	printf("Error: ");
	vprintf(format, ap);
	putchar('\n');
	errCount++;
	exit(1);
}

/* For an option that is on or off. When reading a configuration file: arg is the option as
 * given; returns where the setting's new value is. When writing one: arg is the setting;
 * returns the option, or "" if it is not to be written.
 * bug: for an option given the other way round from the table ("-a-" for "-a"), it returns
 * the value itself, 0 or 1, as the pointer. The setting then gets the byte at 0000:0000 or
 * 0000:0001, of the interrupt vector for division by zero. That points to the start-up code
 * at 0139h, so that a 1 comes out right, but a 0 comes out as 39h. */
char *flagArg(OPTION *o, char *arg)
{
	if (!fromProject) {
		if (strcmp(o->opt, arg))
			return (char *)(o->value ^ 1);
		return (char *)&o->value;
	} else {
		if ((char)o->value == *arg)
			return o->opt;
		else
			return "";
	}
}

/* Prints a warning and counts it. Nothing calls this. */
void warning(char *format, ...)
{
	va_list ap;

	va_start(ap, format);
	printf("Warning: ");
	vprintf(format, ap);
	putchar('\n');
	warnCount++;
}

/* malloc(), but ends the program when there is no memory. */
void *allocate(unsigned size)
{
	void *p;

	if ((p = malloc(size)) == NULL)
		error(msgNoMemory);
	return p;
}

/* A copy of s in new memory. */
char *newString(char *s)
{
	char *p;

	p = allocate(strlen(s) + 1);
	strcpy(p, s);
	return p;
}

/* Makes a file name from path, in new memory: with the extension ext if path has none or
 * if force is 1, and without its drive and directory unless keepPath is 1. */
char *makeName(char *path, char *ext, int force, int keepPath)
{
	char drive[MAXDRIVE];
	char name[MAXFILE];
	char itsExt[MAXEXT];
	char full[MAXPATH];
	char dir[MAXDIR];

	if (!(fnsplit(path, drive, dir, name, itsExt) & EXTENSION) || force)
		strcpy(itsExt, ext);
	if (!keepPath) {
		drive[0] = 0;
		dir[0] = 0;
	}
	fnmerge(full, drive, dir, name, itsExt);
	return newString(full);
}
