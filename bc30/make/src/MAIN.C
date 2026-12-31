/* target: MAIN */
/* opts: -mc -O -Z -d -a -y */
/* MAIN.C: main(), and the tables the makefile builds. main() reads the options (CONFIG.C),
 * BUILTINS.MAK from the current directory or MAKE's own, and the makefile (MAKEFILE or
 * MAKEFILE.MAK, or -f's), then makes the targets named on the command line, or the first
 * one in the makefile. Macros are a hash table of 1000 chains (define(), undefine(),
 * isdef(), findmacro()); targets and dependencies one list of files (definefile()),
 * extensions another, each with the rules that make files of that extension. */
#include <dos.h>
#include <dir.h>
#include <string.h>
#include <alloc.h>
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>

#include "MAKE.H"

#define CHAINS		1000		/* in the hash table of the macros */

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
void showmacros(void);
char *pascal pathdup(char *s);
struct macro *pascal define(char *name, char *value);
void pascal undefine(char *name);
void revpaths(void);
void pascal inclib(char *dir);
int pascal isdef(char *name);
struct macro *findmacro(void);
int pascal hash(char *s);
int pascal namecmp(char *a, char *b);
void pascal adddep(struct file *t, struct file *f);
struct ext *pascal defineext(char *name);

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

/* a copy of a directory name, with a / added when it does not end in / \ or : */
char *pascal pathdup(char *s)
{
	char *p;
	register int slash;

	p = s + strlen(s);
	if (p == s || p[-1] == '/' || p[-1] == '\\' || p[-1] == ':')
		slash = 0;
	else
		slash = 1;
	p = alloc(strlen(s) + slash + 1);
	strcpy(p, s);
	if (slash)
		strcat(p, "/");
	return p;
}

/* a new macro, in place of an older one with this name */
struct macro *pascal define(char *name, char *value)
{
	struct macro *m;
	register int h;

	h = hash(name);
	if (debug)
		msg("define( %s, %s )\n", name, value);
	if (envwins && getenv(name))
		return macros[h];
	for (m = macros[h]; m; m = m->next)
		if (namecmp(m->name, name)) {
			undefine(name);
			break;
		}
	m = (struct macro *)alloc(strlen(name) + strlen(value) + 12);
	strcpy(m->name, name);
	m->other = NULL;
	m->next = macros[h];
	m->flags = 0;
	macros[h] = m;
	strcpy(m->name + strlen(m->name) + 1, value);
	return m;
}

void pascal undefine(char *name)	/* takes a macro out of the table (its memory is not freed) */
{
	struct macro *m;
	struct macro *prev;
	register int h;

	if (debug)
		msg("undefine( %s )\n", name);
	h = hash(name);
	prev = NULL;
	for (m = macros[h]; m; m = m->next) {
		if (namecmp(name, m->name)) {
			if (prev)
				prev->next = m->next;
			else
				macros[h] = m->next;
			return;
		}
		prev = m;
	}
}

/* reverses the -I list, which inclib() builds backwards, so that the directories are searched in the
 * order given */
void revpaths(void)
{
	struct incdir *d;
	struct incdir *next;

	next = NULL;
	d = incdirs;
	incdirs = NULL;
	while (d) {
		next = d->next;
		d->next = incdirs;
		incdirs = d;
		d = next;
	}
}

void pascal inclib(char *dir)	/* adds an -I directory to the front of incdirs */
{
	struct incdir *d;

	d = (struct incdir *)alloc(sizeof *d);
	if (debug)
		msg("inclib( %s )\n", dir);
	d->dir = pathdup(dir);
	d->next = incdirs;
	incdirs = d;
}

int pascal isdef(char *name)	/* 1 when name is a macro */
{
	struct macro *m;

	if (debug)
		msg("isdef( %s )\n", name);
	for (m = macros[hash(name)]; m; m = m->next)
		if (namecmp(m->name, name))
			return 1;
	return 0;
}

/* the macro with the name in macname; NULL also when it is being expanded */
struct macro *findmacro(void)
{
	struct macro *m;

	for (m = macros[hash(macname)]; m; m = m->next)
		if (namecmp(m->name, macname)) {
			if (m->flags & MAC_BUSY)
				return NULL;
			break;
		}
	return m;
}

/* a macro name's chain in macros, 0 to 999: only the first maxname characters count */
int pascal hash(char *s)
{
	char *p;
	int shift;
	register int h;
	register int n;

	n = 0;
	p = s;
	h = 0;
	shift = 0;
	for (; *p && n < maxname; p++, shift++, n++) {
		if (shift > 8)
			shift = 0;
		h += *p << shift;
	}
	h = h * 0x643A71E3L >> 16;
	h %= CHAINS;
	if (h < 0)
		h = -h;
	return h;
}

/* 1 when two macro names are the same in their first maxname characters */
int pascal namecmp(char *a, char *b)
{
	register int i;

	for (i = 0; i < maxname; i++, a++, b++) {
		if (*a != *b)
			return 0;
		if (*a == 0)
			break;
	}
	return 1;
}

/* the target or dependency with this name and path, a new one when there is none yet; a target of
 * "::" gets another each time, with the dependents of all of them */
struct file *pascal definefile(char *name, char *path, char *searchpath, int flags)
{
	struct file *f;
	struct file *same;
	char *p;
	char *q;

	same = NULL;
	if (debug)
		msg("definefile( %s )\n", name);
	for (q = name; *q; q++)
		*q = tolower(*q);
	for (q = path; *q; q++)
		*q = tolower(*q);
	for (f = filechain; f; f = f->next)
		if (strcmp(f->name, name) == 0 && (*path == 0 || *f->path == 0 || strcmp(f->path, path) == 0)
		    && (*searchpath == 0 || *f->searchpath == 0 || strcmp(f->searchpath, searchpath) == 0)) {
			if (*f->path == 0)
				f->path = path;
			if (*f->searchpath == 0)
				f->searchpath = searchpath;
			if (firsttarget == NULL && flags & DEF_TARGET)
				firsttarget = f;
			if (flags & DEF_DOUBLE) {
				if (!f->doublecolon)
					if (f->cmds || f->deps)
						error(bothcolonsmsg, f->name);
					else
						f->doublecolon = 2;
				same = f;
				flags &= ~DEF_DOUBLE;
				break;
			}
			return f;
		}
	f = (struct file *)alloc(sizeof *f);
	f->name = name;
	f->path = path;
	f->searchpath = searchpath;
	f->cmds = NULL;
	f->deps = NULL;
	f->next = NULL;
	f->made = 0;
	f->time = 0;
	f->state = 0;
	f->pathed = 1;
	f->precious = 0;
	f->doublecolon = flags & DEF_DOUBLE;
	for (p = name + strlen(name) - 1; p > name; p--) {
		if (*p == '.')
			break;
		if (*p == '\\') {
			p = name;	/* sic: dir\name gets the extension "ir\name" below */
			break;
		}
	}
	if (p >= name)
		f->ext = defineext(p + 1);
	else
		f->ext = NULL;
	if (filechain)
		filelast->next = f;
	else
		filechain = f;
	filelast = f;
	if (same) {
		f->searchpath = same->searchpath;
		f->path = same->path;
		f->precious = same->precious;
		f->pathed = f->pathed;	/* sic: meant same->pathed */
		adddep(same, f);
	}
	if (firsttarget == NULL && flags & DEF_TARGET)
		firsttarget = f;
	if (f->doublecolon)
		f = definefile(f->name, f->path, f->searchpath, flags);
	return f;
}

/* the rule that makes a file of extension to from one of extension from, for these directories; a
 * new one if need be, placed by the order of the extensions in .SUFFIXES, or first with -N */
struct rule *pascal definerule(struct ext *to, struct ext *from, char *frompath, char *topath)
{
	struct rule *r;
	struct rule *prev;

	if (debug)
		msg("defineedepend( %s, %s )\n", to->name, from->name);
	prev = NULL;
	for (r = to->rules; r; r = r->next) {
		if (r->from == from && strcmp(r->frompath, frompath) == 0 && strcmp(r->topath, topath) == 0)
			return r;
		if (from->order >= r->from->order && !nmake || from->order > r->from->order && nmake)
			prev = r;
	}
	r = (struct rule *)alloc(sizeof *r);
	r->cmds = NULL;
	r->from = from;
	r->next = NULL;
	r->frompath = frompath;
	r->topath = topath;
	if (prev) {
		r->next = prev->next;
		prev->next = r;
	} else {
		if (to->rules)
			r->next = to->rules;
		to->rules = r;
	}
	return r;
}

/* the extension with this name, a new one if need be */
struct ext *pascal defineext(char *name)
{
	struct ext *e;
	char *p;

	if (debug)
		msg("defineextension( %s )\n", name);
	for (p = name; *p; p++)
		*p = tolower(*p);
	for (e = extensions; e; e = e->next)
		if (strcmp(e->name, name) == 0)
			return e;
	if (e == NULL) {
		e = (struct ext *)alloc(sizeof *e);
		e->name = name;
		e->next = NULL;
		e->rules = NULL;
		e->path = NULL;
		e->order = 0xFF;
		if (extensions)
			lastext->next = e;
		else
			extensions = e;
		lastext = e;
	}
	return e;
}

/* makes target t depend on f, once */
void pascal adddep(struct file *t, struct file *f)
{
	struct dep *d;
	struct dep *prev;

	prev = NULL;
	for (d = t->deps; d; d = d->next) {
		if (d->file == f)
			return;
		prev = d;
	}
	d = (struct dep *)alloc(sizeof *d);
	d->file = f;
	d->next = NULL;
	if (prev)
		prev->next = d;
	else
		t->deps = d;
}

/* a command, after prev when there is one */
struct cmd *pascal newcmd(struct cmd *prev, char *text, char *extra)
{
	struct cmd *c;

	c = (struct cmd *)alloc(sizeof *c);
	c->text = text;
	c->extra = extra;
	c->next = NULL;
	if (prev)
		prev->next = c;
	return c;
}

void pascal setpath(struct ext *e, char *path)	/* .PATH.ext: gives extension e its directory, in lower case */
{
	char *p;

	for (p = path; *p; p++)
		*p = tolower(*p);
	e->path = path;
}

void showmacros(void)		/* -p: every macro with its value */
{
	register int h;
	struct macro *m;
	char *name;
	char *value;

	fprintf(stdout, "\nMacros:\n");
	for (h = 0; h < CHAINS; h++)
		for (m = macros[h]; m; m = m->next) {
			name = m->name;
			value = name + strlen(name) + 1;
			fprintf(stdout, "%15s = %s\n", name, value);
		}
}
