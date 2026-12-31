/* target: CONFIG */
/* opts: -mc -O -Z -d -a -y */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <mem.h>
#include <io.h>
#include <fcntl.h>
#include <dos.h>
#include <dir.h>
#include <assert.h>
#include <limits.h>
#include "MAKE.H"

#define MAXPATHLINE	0x50		/* of the path that -W asks for */
#define DOS_INT		0x21
#define DOS_GETLINE	0x0A

/* config.c: the command line options, and -W, which writes the yes/no options into
 * MAKE.EXE itself. The original's name: its assertion says "config.c", line 750. The
 * options from autodep on sit right after the signature in MAKE.EXE's data, so -W finds the
 * signature in the file and writes the 26 bytes after it. */

/* An option letter (opttab is sorted for bsearch()): type 0 is a flag, on unless the
 * letter is followed by '-'; 1 takes a string (strarg() in MAIN.C); 3 is -W. */
#define OPTIONS	22

struct option {
	int letter;
	int type;
	int *flag;
};

extern char **_argv;

int stringopt;
int debug = 0;
int help = 0;
char signature[12] = "!@#$%^&*()";
int autodep = 0;
int silent = 0;
int showtimes = 0;
int noexec = 0;
int buildall = 0;
int keeptemp = 0;
int nmake = 0;
int ignore = 0;
int envwins = 0;
int printall = 0;
int query = 0;
int nobuiltins = 0;
int swap = 0;

int optcmp(const void *key, const void *entry);

struct option opttab[OPTIONS] = {
	{'=', 0, &debug},
	{'?', 0, &help},
	{'B', 0, &buildall},
	{'D', 1, 0},
	{'I', 1, 0},
	{'K', 0, &keeptemp},
	{'N', 0, &nmake},
	{'S', 0, &swap},
	{'U', 1, 0},
	{'W', 3, 0},
	{'a', 0, &autodep},
	{'d', 1, 0},
	{'e', 0, &envwins},
	{'f', 1, 0},
	{'h', 0, &help},
	{'i', 0, &ignore},
	{'m', 0, &showtimes},
	{'n', 0, &noexec},
	{'p', 0, &printall},
	{'q', 0, &query},
	{'r', 0, &nobuiltins},
	{'s', 0, &silent},
};

void writeopts(void);

/* carries out the options and defines the macros at the start of the command line, -e before the
 * others because it decides about macros; returns the first target, or NULL */
char *pascal getoptions(register int argc, char **argv)
{
	int skip;
	int argcount;
	char **args;

	argc--;
	argv++;
	argcount = argc;
	args = argv;
	while (argc > 0) {
		if ((**argv == '-' || **argv == '/') && (*argv)[1] == 'e')
			setoption(*argv + 1, argv[1], &skip);
		argv++;
		argc--;
	}
	argv = args;
	argc = argcount;
	while (argc > 0 && !istarget(*argv)) {
		skip = 0;
		if (**argv == '-' || **argv == '/') {
			setoption(*argv + 1, argv[1], &skip);
			if (skip) {
				argv++;
				argc--;
			}
			argv++;
			argc--;
		} else {
			macroarg(*argv);
			**argv = '-';		/* main() takes it for an option */
			argv++;
			argc--;
		}
	}
	return *argv;
}

/* 0 when a command line argument is an option or a macro (NAME=value), 1 when it is a target */
int pascal istarget(char *arg)
{
	if (*arg == '-' || *arg == '/')
		return 0;
	while (*arg)
		if (*arg++ == '=')
			return 0;
	return 1;
}

/* defines the macro of the argument NAME=value; without a value it is "1" */
void pascal macroarg(char *arg)
{
	char *name;
	char *p;
	char *value;

	name = arg;
	while (*name == ' ' && *name)
		name++;
	if (*name == '=') {
		error(nomacromsg);
		return;
	}
	p = name;
	while (*p != '=')
		p++;
	value = p + 1;
	p--;
	while (*p == ' ')
		p--;
	*++p = 0;
	if (*value == 0)
		define(name, "1");
	else
		define(name, value);
}

/* compares an option letter with an opttab entry for bsearch(): only the first character counts */
int optcmp(const void *key, const void *entry)
{
	if (*(char *)key < *(char *)entry)
		return -1;
	if (*(char *)key > *(char *)entry)
		return 1;
	return 0;
}

/* one -option: a flag (with - after it turns it off), a string option (-D -I -U -f, through strarg())
 * or -W */
void pascal setoption(char *opt, char *next, int *skip)
{
	struct option *o;

	o = bsearch(opt, opttab, OPTIONS, sizeof(struct option), optcmp);
	if (o == NULL) {
		msg(badarg, opt - 1);
		msg("\n\n");
		help = 1;
	} else
		switch (o->type) {
		case 0:
#ifdef PROTMODE
			if (*(char *)o == 'S') {
				if (!extender())
					*o->flag = opt[1] != '-';
			} else
#endif
				*o->flag = opt[1] != '-';
			break;
		case 1:
			stringopt = 1;
			strarg(opt, next, skip);
			break;
		case 3:
			writeopts();
			quit(0);
		}
}

char *pascal strsave(char *s)	/* a copy of s in memory from alloc() */
{
	char *p;

	p = alloc(strlen(s) + 1);
	strcpy(p, s);
	return p;
}

/* moves fd's position to just after the signature sig; 0 when found. A read that fails or
 * reaches the end of the file is not caught: the test is == 1 where -1 was meant, and
 * without the signature the loop goes on reading nothing. */
int pascal findsig(register int fd, char *sig)
{
	unsigned long bytesread;
	char *p;
	int len;
	register unsigned i;

	len = strlen(sig) + 1;
	for (;;) {
		i = 0;
		memset(expbuf, 0, MAXLINE);
		if ((bytesread = read(fd, expbuf, MAXLINE)) == 1)
			return -1;
#line 750			/* the original's line, which the assertion message names */
		assert(bytesread < UINT_MAX);
		do {
			p = memchr(expbuf + i, *sig, (unsigned)bytesread - i);
			if (p != NULL) {
				if ((i = p - expbuf) > (unsigned)bytesread - len) {
					lseek(fd, (long)(len + 1), 1);
					break;
				}
				if (strncmp(sig, expbuf + i, len) == 0) {
					lseek(fd, lseek(fd, 0L, 1) - (unsigned)bytesread + i + len + 1, 0);
					return 0;
				}
				i++;
			}
		} while (p != NULL);
	}
}

/* a key, with echo (DOS function 1) */
int getkey(void)
{
	_AH = 1;
	geninterrupt(DOS_INT);
	return _AL;
}

/* a line from the keyboard (DOS function 0Ah): line needs max + 3 bytes */
char *pascal getline(char *line, int max)
{
	line[0] = max;
	_ES = _DS;
	_DS = FP_SEG(line);
	_DX = FP_OFF(line);
	_AH = DOS_GETLINE;
	geninterrupt(DOS_INT);
	_DS = _ES;
	max = line[1];
	memmove(line, line + 2, max);
	line[max] = 0;
	return line;
}

/* -W: writes the flag options into MAKE.EXE (this program, or the one the user names) */
void writeopts(void)
{
	char *path;
	char c;
	register int fd;

	if (stringopt)
		fatal("Cannot write a string option.\n");
	if (_osmajor < 3) {
		if ((path = pathfind("MAKE.EXE")) == NULL)
			fatal("Cannot find MAKE.EXE\n");
	} else
		path = *_argv;
	msg("\nWrite options to %s? ( Y/N ) [N]:", path);
	if ((c = getkey()) != 'Y' && c != 'y') {
		msg("\nEnter full path of MAKE.EXE to modify: ");
		path = alloc(MAXPATHLINE + 3);
		getline(path, MAXPATHLINE);
		msg("\n");
		if (*path == 0)
			quit(2);
	} else
		msg("\n");
	if ((fd = open(path, O_RDWR | O_BINARY)) == -1)
		fatal("Unable to open file %s.\n", path);
	if (findsig(fd, signature))
		fatal("%s not a MAKE.\n", path);
	if (write(fd, &autodep, 26) != 26)
		fatal("Write error on file %s.\n", path);
	quit(0);
}

/* defines MAKEFLAGS (the letters of the flags that are on), MAKE (the program's name) and MAKEDIR
 * (its directory) */
void pascal setmakeflags(char **argv)
{
	char name[MAXFILE];
	char ext[MAXEXT];
	char *makedir;
	char *flags;
	char drive[80];
	char dir[MAXDIR];
	register int i;
	register int n;

	flags = alloc(OPTIONS);
	for (i = 0, n = 0; i < OPTIONS; i++)
		if (opttab[i].type == 0 && *opttab[i].flag)
			flags[n++] = opttab[i].letter;
	flags[n] = 0;
	define("MAKEFLAGS", flags);
	makedir = alloc(strlen(*argv) + 1);
	*makedir = 0;
	fnsplit(*argv, drive, dir, name, ext);
	define("MAKE", name);
	name[0] = 0;
	ext[0] = 0;
	fnmerge(makedir, drive, dir, name, ext);
	if (makedir[strlen(makedir) - 1] == '\\')
		makedir[strlen(makedir) - 1] = 0;
	define("MAKEDIR", strupr(makedir));
}
