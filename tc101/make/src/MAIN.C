/* target: MAIN */
/* opts: -mc -O -Z -d -a */
/* MAIN.C: main(). It reads the options (CONFIG.C), BUILTINS.MAK from the current directory or
 * MAKE's own, and the makefile (MAKEFILE or MAKEFILE.MAK, or -f's), then makes the targets named
 * on the command line, or the first one in the makefile. */
#include <dos.h>
#include <dir.h>
#include <string.h>
#include <alloc.h>
#include <ctype.h>

#include "MAKE.H"

void _exit(int status);
extern char *_heaptop;

/* never read by MAKE itself; TC100 is the file of Turbo C++ 1.00, which differs only here */
#ifdef TC100
char idblock[22] = "$*$*$*\4\0\0\3Turbo Make";
#else
char idblock[22] = "$*$*$*\12\0\0\3Turbo Make";
#endif
char makever[] = "0x0300";		/* the value of __MAKE__ */
char makename[] = "makefile";
int maxname = 32;			/* the significant length of a macro's name */
char *makefile = makename;
unsigned _heaplen = 0x2000;		/* not used in the compact model */
unsigned _stklen = 0x2400;		/* the stack size, read by the startup code */
int gotbuiltins = 0;			/* BUILTINS.MAK was read: no makefile is no error */
char usagemsg[] =		/* "dependancy" is the original's spelling */
	"Syntax: MAKE [options ...] target[s]\n"
	"\n"
	"    -B%c              Builds all targets regardless of dependency dates\n"
	"    -Dsymbol         defines symbol\n"
	"    -Dsymbol=string  defines symbol to string\n"
	"    -Idirectory      names an include directory\n"
	"    -K%c              keeps (does not erase) temporary files created by MAKE\n"
	"    -S%c              swaps MAKE out of memory to execute commands.\n"
	"    -W               write all non-string options back to the .EXE file\n"
	"    -Usymbol         undefine symbol\n"
	"    -ffilename       uses filename as the MAKEFILE\n"
	"    -a%c              performs auto-dependancy checks for include files\n"
	"    -i%c              ignores errors returned by commands\n"
	"    -n%c              prints commands but does not do them\n"
	"    -s%c              silent, does not print commands before doing them\n"
	"    -? or -h         prints this message\n"
	"\n"
	"      Options marked with '+' are on by default.\n"
	"      To turn off a default option follow it by a '-',\n"
	"         for example: -a-\n";

char **myenv;

void pascal readbuiltins(char *prog);
void pascal strarg(char *opt);
void pascal defstring(char *text);
void usage(void);

/* reads the options, BUILTINS.MAK and the makefile, then makes the targets */
int main(register int argc, char **argv, char **envp)
{
	register int i;

	msg("MAKE  Version 3.0  Copyright (c) 1987, 1990 Borland International\n");
	myenv = envp;
	importenv();
	define("__MAKE__", makever);
	define("__MSDOS__", "1");
	getoptions(argc, argv);
	if (help)
		usage();
	while (argc > 1 && argv[1][0] == '-') {
		argc--;
		argv++;
	}
	revpaths();
	readbuiltins(argv[0]);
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
			avail = coreleft();
		msg("\nAvailable memory %ld bytes\n\n", avail);
	}
	if (errcount) {
		msg(errsmsg, errcount);
		_exit(1);
	} else if (argc == 1) {
		make(filechain, 0);	/* the first target in the makefile, and its dependencies */
		_exit(0);
	} else {
		i = 1;
		while (i < argc)
			make(definefile(argv[i++], ""), 0);
		_exit(0);
	}
	return 0;
}

/* reads BUILTINS.MAK from the current directory, or else (DOS 3 up) from MAKE.EXE's directory */
void pascal readbuiltins(char *prog)
{
	char path[MAXPATH];
	char drive[MAXDRIVE];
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

void pascal strarg(char *opt)	/* the string options -I, -D, -U and -f */
{
	switch (*opt++) {
	case 'I':
		inclib(strsave(opt));
		break;
	case 'D':
		defstring(opt);
		break;
	case 'U':
		undefine(opt);
		break;
	case 'f':
		makefile = strsave(opt);
		break;
	}
}

/* -D: defines name=value, or name as 1 */
void pascal defstring(char *text)
{
	char *p;

	for (p = text; *p; p++)
		if (*p == '=') {
			*p = 0;
			define(text, p + 1);
			*p = '=';
			return;
		}
	define(text, "1");
}

void usage(void)	/* prints the help, with + after the flag options that are on, and ends MAKE */
{
	msg(usagemsg, buildall ? '+' : ' ', keeptemp ? '+' : ' ', swap ? '+' : ' ',
	    autodep ? '+' : ' ', ignore ? '+' : ' ', noexec ? '+' : ' ', silent ? '+' : ' ');
	_exit(0);
}
