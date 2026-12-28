/* opts: -ms -d */
/* UTIL.C: messages, memory and file names. */
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <dir.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

int errcount;			/* not 0: cleanup() deletes the makefile */
LINKOPTS linkopts;		/* read_options() sets its defaults */
int warncount;

char msg_memory[] = "Out of memory";
char msg_nofile[] = "Input file not found";		/* never used */
char msg_badprj[] = "Invalid project file";
char msg_empty[] = "Project file is empty";		/* never used */
char msg_diskfull[] = "Disk is full";
/* the next six are never used: a warning section for the makefile that no code writes */
char msg_missing[] = "File \"%s\" does not exist";
char msg_warning[] = "Warning:";
char msg_notfound[] = "Not found in the library path : %s\n";
char rule_warning[] = "  @echo WARNING - prj2mak\n";
char rule_correct[] =
	"  @echo Please correct the path of these elements in the makefile,\n"
	"  @echo and delete this warning section\n";
char head_nodebug[] =
	"#\tProject file specifies \"Exclude Debug Information\" on specific\n"
	"#\tfiles.  This is not supported by prj2mak. The makefile will include\n"
	"#\tdebug info for all files.\n\n";
char head_translators[] = "#\t\t*Translator Definitions*\n";
char head_implicit[] = "#\t\t*Implicit Rules*\n";
char head_files[] = "#\t\t*Individual File Dependencies*\n";
char head_path[] = ".PATH.obj =";
char implicit_rules[] =
	".c.obj:\n"
	"  $(CC) -c {$< }\n\n"
	".cpp.obj:\n"
	"  $(CC) -c {$< }\n\n";
char head_lists[] = "#\t\t*List Macros*\n";
char head_explicit[] = "#\t\t*Explicit Rules*\n";
char head_config[] = "#\t\t*Compiler Configuration File*\n";

/* prints a message and ends the program with status 1 */
void error(char *fmt, ...)
{
	va_list args;

	va_start(args, fmt);
	printf("Error: ");
	vprintf(fmt, args);
	putchar('\n');
	errcount++;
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

/* returns a copy of s in new memory */
char *xstrdup(char *s)
{
	char *p;

	p = xmalloc(strlen(s) + 1);
	strcpy(p, s);
	return p;
}

/* returns s in capitals.
 * bug: buf is gone when the function returns; the callers copy it at once */
char *upper(char *s)
{
	char buf[256];

	strncpy(buf, s, 256);
	strupr(buf);
	return buf;
}

/* 1 when the file is one that needs no compiler: .obj, .lib, .def or .res */
int is_linked(char *name)
{
	char *ext;

	ext = strrchr(name, '.');
	if (strcmp(ext, ".obj") && strcmp(ext, ".lib") && strcmp(ext, ".def") && strcmp(ext, ".res"))
		return 0;
	else
		return 1;
}

/* 0 when the file is a source: .c, .cpp or .asm */
int not_source(char *name)
{
	char *ext;

	ext = strrchr(name, '.');
	if (strcmp(ext, ".c") && strcmp(ext, ".cpp") && strcmp(ext, ".asm"))
		return 1;
	else
		return 0;
}

/* returns, in new memory, name with the extension ext when it has none, or always when force is
 * not 0; without its drive and directory when keepdir is 0 */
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
		dir[0] = 0;
	}
	fnmerge(path, drive, dir, file, oldext);
	return xstrdup(path);
}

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
