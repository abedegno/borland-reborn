/* opts: -ms -d */
/* opts101: -ml */
/* UTIL.C: messages, memory and file names. */
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <dir.h>
#include <io.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

int err_count;			/* not 0: cleanup() deletes the makefile */
#ifndef TC101
LINKOPTS linkopts;		/* read_options() sets its defaults */
#endif
int warn_count;

/* prints a message and ends the program with status 1 */
void error(char *fmt, ...)
{
	va_list args;

	va_start(args, fmt);
	printf("Error: ");
	vprintf(fmt, args);
	putchar('\n');
	err_count++;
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
	warn_count++;
}

/* allocates n bytes, or ends the program */
void *xmalloc(unsigned n)
{
	void *p;

	if ((p = malloc(n)) == NULL)
		error(msg_memory);
	return p;
}

/* returns a copy of s in new memory */
char *xstrdup(char *s)
{
	char *p;

	p = xmalloc(strlen(s) + 1);
	strcpy(p, s);
	return p;
}

#ifndef TC101
/* returns s in capitals.
 * bug: buf is gone when the function returns; the callers copy it at once */
char *upper(char *s)
{
	char buf[256];

	strncpy(buf, s, 256);
	strupr(buf);
	return buf;
}
#endif

/* 1 when the file is one that needs no compiler: .obj or .lib, and in 2.0 .def or .res */
int is_linked(char *name)
{
	char *ext;

	ext = strrchr(name, '.');
#ifdef TC101
	if (strcmp(ext, ".obj") && strcmp(ext, ".lib"))
#else
	if (strcmp(ext, ".obj") && strcmp(ext, ".lib") && strcmp(ext, ".def") && strcmp(ext, ".res"))
#endif
		return 0;
	else
		return 1;
}

/* 0 when the file is a source: .c or .cpp, and in 2.0 .asm */
int not_source(char *name)
{
	char *ext;

	ext = strrchr(name, '.');
#ifdef TC101
	if (strcmp(ext, ".c") && strcmp(ext, ".cpp"))
#else
	if (strcmp(ext, ".c") && strcmp(ext, ".cpp") && strcmp(ext, ".asm"))
#endif
		return 1;
	else
		return 0;
}

/* returns, in new memory, name with the extension ext when it has none, or always when force is
 * not 0; without its drive and directory when keepdir is 0
 * (bug in 1.0: only without its drive) */
char *add_ext(char *name, char *ext, int force, int keepdir)
{
	char drive[MAXDRIVE];
	char file[MAXFILE];
	char oldext[MAXEXT];
	char path[MAXPATH];
	char dir[MAXDIR];

	if (!(fnsplit(name, drive, dir, file, oldext) & EXTENSION) || force)
		strcpy(oldext, ext);
	if (keepdir == 0) {
		drive[0] = 0;
#ifndef TC101
		dir[0] = 0;
#endif
	}
	fnmerge(path, drive, dir, file, oldext);
	return xstrdup(path);
}

#ifdef TC101
/* returns the full name of the .exe file of the project name: in the directory dir, which may be
 * relative to the current one.
 * bug: path is gone when the function returns; main() copies it at once */
char *exe_name(char *name, char *dir)
{
	char drive[MAXDRIVE];
	char file[MAXFILE];
	char ext[MAXEXT];
	char *p;
	char *next;
	char *last;
	char path[80];
	char rest[80];
	char outdir[MAXDIR];

	strcpy(rest, dir);
	getcwd(path, 80);
	strcat(path, "\\");
	while ((p = strchr(name, ':')) != NULL)
		strcpy(name, ++p);
	while ((p = strchr(name, '\\')) != NULL)
		strcpy(name, ++p);
	strcat(path, name);
	fnsplit(path, drive, outdir, file, ext);
	/* one part of dir after the other */
	while (rest[0] != 0) {
		if ((p = strchr(rest, '\\')) == NULL) {
			p = rest;
			next = rest + strlen(rest);
		} else {
			next = p + 1;
			*p = 0;
		}
		if (strstr(rest, "..")) {
			if ((last = strrchr(outdir, '\\')) != NULL)
				*++last = 0;
			else
				outdir[0] = 0;
		} else if (strstr(rest, "."))
			rest[0] = 0;
		else
			strcat(outdir, rest);
		strcpy(rest, next);
	}
	sprintf(path, "%s%s\\%s.exe", drive, outdir, file);
	return strlwr(path);
}

/* looks for the file name in the directories of dirs, which are separated by ";". Returns its full
 * name, or name itself, with *missing not 0, when it is in none.
 * bug: path is gone when the function returns; the callers copy it at once.
 * match: the strings of separators have a second NUL in the original */
char *find_file(char *dirs, char *name, char *missing)
{
	char *dir;
	char list[80];		/* bug: the project file has room for 128 */
	char path[80];

	if (strchr(name, '\\')) {
		*missing = 0;
		return name;
	}
	strcpy(list, dirs);
	dir = strtok(list, "; \0");
	do {
		sprintf(path, "%s\\%s", dir, name);
	} while ((*missing = access(path, 0)) != 0 && (dir = strtok(NULL, "; \0")) != NULL);
	if (!*missing)
		return strlwr(path);
	else
		return name;
}
#else
/* returns the name of the .exe or .dll file of the project name, in the directory dir if there is
 * one.
 * bug: path is gone when the function returns; main() copies it at once */
char *exe_name(char *name, char *dir)
{
	char drive[MAXDRIVE];
	char file[MAXFILE];
	char ext[MAXEXT];
	char path[MAXPATH];
	char olddir[MAXDIR];

	strcpy(path, name);
	fnsplit(path, drive, olddir, file, ext);
	if (exetype & EXE_DLL)
		strcpy(ext, ".dll");
	else
		strcpy(ext, ".exe");
	if (dir[0] != 0)
		sprintf(path, "%s\\%s%s", dir, file, ext);
	else
		sprintf(path, "%s%s", file, ext);
	return strlwr(path);
}
#endif
