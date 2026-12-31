/* target: MAIN */
/* opts: -mc -O -Z -d -a -y */
/* MAIN.C: main() reads the options (CONFIG.C), BUILTINS.MAK from the current directory or MAKE's
 * own, and the makefile (MAKEFILE or MAKEFILE.MAK, or -f's), then makes the targets named on the
 * command line, or the first one in the makefile. The tables that the makefile fills are defined
 * here; TABLES.C has the functions for them. */
#include <dos.h>
#include <dir.h>
#include <string.h>
#include <alloc.h>
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>

#include "MAKE.H"

extern char *_heaptop;

char idblock[22] = "$*$*$*\0\177\0\3Turbo Make";	/* never read by MAKE itself */
char makever[] = "0x0360";		/* the value of __MAKE__ */
char makename[] = "makefile";
int maxname = 32;			/* the significant length of a macro's name */
char *makefile = makename;
int gotbuiltins = 0;			/* BUILTINS.MAK was read: no makefile is no error */
char usagemsg[] =
	"Syntax: MAKE [options ...] target[s]\n"
	"    -B%c              Builds all targets regardless of dependency dates\n"
	"    -Dsymbol         Defines symbol\n"
	"    -Dsymbol=string  Defines symbol to string\n"
	"    -Idirectory      Names an include directory\n"
	"    -K%c              Keeps (does not erase) temporary files created by MAKE\n"
	"    -N%c              Increases MAKE's compatibility with NMAKE\n"
#ifndef PROTMODE
	"    -S%c              Swaps MAKE out of memory to execute commands.\n"
#endif
	"    -W               Writes all non-string options back to the .EXE file\n"
	"    -Usymbol         Undefine symbol\n"
	"    -ffilename       Uses filename as the MAKEFILE\n"
#ifndef PROTMODE
	"    -dswapdir        Writes MAKE's swap file to swapdir\n"
#endif
	"    -a%c              Performs auto-dependency checks for include files\n"
	"    -e%c              Ignores redefinition of environment variable macros\n"
	"    -i%c              Ignores errors returned by commands\n"
	"    -m%c              Displays the date and time stamp of each file\n"
	"    -n%c              Prints commands but does not do them\n"
	"    -p%c              Displays all macro definitions and implicit rules\n"
	"    -q%c              Returns zero if target is up-to-date and nonzero\n"
	"                     if it is not (for use in batch files)\n"
	"    -r%c              Ignores rules and macros defined in BUILTINS.MAK\n"
	"    -s%c              Silent, does not print commands before doing them\n"
	"    -? or -h         Prints this message\n"
	"      Options marked with '+' are on by default. To turn off a default\n"
	"      option follow it by a '-', for example: -a-";
unsigned _heaplen = 0x2000;		/* not used in the compact model */
unsigned _stklen = 0x2400;		/* the stack size, read by the startup code */

char **myenv;
struct ext *extensions;		/* every extension, with its rules */
struct macro *macros[CHAINS];	/* the macro table, by hash() */
struct ext *lastext;
struct file *filechain;		/* every target and dependency, in the order first named */
struct file *filelast;
struct file *firsttarget;	/* made when the command line names none */
struct incdir *incdirs;

void pascal readbuiltins(char *prog);
void pascal strarg(char *opt, char *next, int *skip);
void pascal defstring(char *text, char *next, int *skip);
void usage(void);
void showtargets(void);

#ifdef PROTMODE
/* catches Ctrl-Break (BREAK.ASM) and protection faults (FAULT.ASM) */
void hookbreak(void)
{
	hook_ctrl_break(NULL);
	hook_fault();
}

void unhookbreak(void)
{
	restore_ctrl_break(NULL);
	restore_fault();
}

/* ends MAKE at once, with exit code 0 (sic) */
void breakexit(void)
{
	restore_ctrl_break(NULL);
	restore_fault();
	_AX = 0x4C00;
	geninterrupt(0x21);
}

/* where FAULT.ASM comes after a protection fault */
void gpfault(void)
{
	msg("\nFATAL ERROR: GP FAULT\n");
	breakexit();
}

/* ends MAKE when Ctrl-Break was pressed */
void checkbreak(void)
{
	if (break_pressed)
		breakexit();
}
#endif

/* reads the options, BUILTINS.MAK and the makefile, then makes the targets */
int main(register int argc, char **argv, char **envp)
{
	char *prog;
	register int i;

	prog = argv[0];
#ifdef PROTMODE
	hookbreak();
#endif
	myenv = envp;
	importenv();
	define("__MAKE__", makever);
	define("__MSDOS__", "1");
	if (!query)
		msg("MAKE Version 3.6  Copyright (c) 1991 Borland International\n");
	getoptions(argc, argv);
	setmakeflags(argv);
	if (help)
		usage();
	while (argc > 1 && (argv[1][0] == '-' || argv[1][0] == '/')) {
		if (argv[1][strlen(argv[1]) - 1] == '=') {	/* -Dname= value */
			if (argv[2] && argv[2][0] != '-') {
				argc--;
				argv++;
			}
		} else if (argv[1][1] == 'f' && argv[1][2] == 0 && argv[2]) {	/* -f name */
			argc--;
			argv++;
		}
		argc--;
		argv++;
	}
	revpaths();
	if (!nobuiltins)
		readbuiltins(prog);
	if (!openfile(makefile)) {
		char *mf;

		mf = malloc(strlen(makefile) + 5);
		strcat(strcpy(mf, makefile), ".mak");
		if (!openfile(mf)) {
			if (makefile != makename || !gotbuiltins)
				fatal(nomakemsg);
			else
				makefile = NULL;
		} else
			makefile = mf;
	}
	if (makefile)
		process(makefile);
	{
		long avail;

		if (swap)
			avail = ((unsigned long)(FP_SEG(_heaptop) - _psp) << 4) - swapsize;
		else
			avail = farcoreleft();
		if (!query)
			msg("\nAvailable memory %ld bytes\n\n", avail);
	}
	if (errcount) {
		msg(errsmsg, errcount);
#ifdef PROTMODE
		unhookbreak();
#endif
		return 1;
	} else if (argc == 1) {
		if (printall)
			showtargets();
		make(firsttarget, 0);
	} else
		for (i = 1; i < argc;) {
			make(definefile(argv[i++], "", "", DEF_TARGET), 0);
#ifdef PROTMODE
			checkbreak();
#endif
		}
#ifdef PROTMODE
	unhookbreak();
#endif
	return 0;
}

/* reads BUILTINS.MAK from the current directory, or else (DOS 3 up) from MAKE.EXE's directory */
void pascal readbuiltins(char *prog)
{
	char drive[MAXDRIVE];
	char path[MAXPATH];
	char dir[MAXDIR];

	if (openfile("builtins.mak")) {
		process("builtins.mak");
		gotbuiltins = 1;
	} else if (_osmajor >= 3) {
		fnsplit(prog, drive, dir, NULL, NULL);
		fnmerge(path, drive, dir, "builtins.mak", NULL);
		if (openfile(path)) {
			process(path);
			gotbuiltins = 1;
		}
	}
}

void pascal strarg(char *opt, char *next, int *skip)	/* the string options -I, -d, -D, -U and -f */
{
	switch (*opt++) {
	case 'I':
		inclib(strsave(opt));
		break;
	case 'd':
		setswapdir(opt);
		break;
	case 'D':
		defstring(opt, next, skip);
		break;
	case 'U':
		undefine(opt);
		break;
	case 'f':
		if (*opt == 0 && next) {
			opt = next;
			*skip = 1;
		}
		makefile = strsave(opt);
		break;
	}
}

/* -D: defines name=value, name= with the next argument (setting *skip), or name as 1 */
void pascal defstring(char *text, char *next, int *skip)
{
	char *p;

	for (p = text; *p; p++)
		if (*p == '=') {
			*p = 0;
			if (p[1] == 0) {
				if (next) {
					define(text, next);
					*skip = 1;
				}
			} else
				define(text, p + 1);
			*p = '=';
			return;
		}
	define(text, "1");
}

void usage(void)	/* prints the help, with + after the flag options that are on, and ends MAKE */
{
	msg(usagemsg, buildall ? '+' : ' ', keeptemp ? '+' : ' ', nmake ? '+' : ' ',
#ifndef PROTMODE
	    swap ? '+' : ' ',
#endif
	    autodep ? '+' : ' ', envwins ? '+' : ' ', ignore ? '+' : ' ', showtimes ? '+' : ' ', noexec ? '+' : ' ',
	    printall ? '+' : ' ', query ? '+' : ' ', nobuiltins ? '+' : ' ', silent ? '+' : ' ');
	quit(0);
}

void showtargets(void)		/* -p: the macros, the implicit rules and the targets, on the standard output */
{
	struct ext *e;
	struct file *f;

	showmacros();
	fprintf(stdout, "Implicit Rules:\n");
	for (e = extensions; e; e = e->next)
		if (e->rules) {
			struct rule *r;
			struct cmd *c;

			for (r = e->rules; r; r = r->next) {
				fprintf(stdout, "    .%s.%s:\n        commands:    ", r->from->name, e->name);
				if (r->cmds) {
					fprintf(stdout, "%s\n", r->cmds->text);
					for (c = r->cmds->next; c; c = c->next)
						fprintf(stdout, "                     %s\n", c->text);
				}
			}
		}
	fprintf(stdout, "\nTargets:\n");
	for (f = filechain; f; f = f->next)
		if (f->deps && !f->doublecolon) {
			struct dep *d;
			struct cmd *c;
			register int n;

			n = 0;
			fprintf(stdout, "    %s:\n        flags:       %s\n        dependants:  ", f->name, f->precious ? "(PRECIOUS)" : "");
			for (d = f->deps; d; d = d->next) {
				if (*d->file->searchpath)
					fprintf(stdout, "%c%s%c", '{', d->file->searchpath, '}');
				fprintf(stdout, "%s%s", d->file->name, ++n % 4 ? " " : "\n                     ");
			}
			fprintf(stdout, "\n        commands:   %c", f->cmds ? ' ' : '\n');
			if (f->cmds) {
				fprintf(stdout, "%s\n", f->cmds->text);
				for (c = f->cmds->next; c; c = c->next)
					fprintf(stdout, "                     %s\n", c->text);
			}
		}
	fprintf(stdout, "\n\n");
}
