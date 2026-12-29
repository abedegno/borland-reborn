/* target: MACRO */
/* opts: -mc -O -Z -d -a */
/* MACRO.C: expanding macros into expanded: $(name) everywhere, $d(name) in !if lines, and
 * in commands the parts of the target's file name ($* without the extension, $< whole, $: the
 * directory, $. the name and extension, $& the name). A macro's value is read through srcptr
 * and may hold more macros; MAC_BUSY stops a macro that holds itself. The three entries are
 * ifexpand() for !if, expandline() for rules and expandcmd() for commands. */
#include <stdio.h>
#include <dir.h>
#include <string.h>
#include "MAKE.H"

char *dirp;			/* the parts of the target's name for $* ... (expandcmd()) */
char *extp;
char *namep;
char *drivep;
char expanded[MAXLINE];
char *srcptr;
char *outputp;
char macroname[512];
struct macro *macroptr;
char *overflowmsg;			/* the message when expanded is full */

int pascal getmacro(register int (*next)(void));
int pascal defined(register int (*next)(void));
void pascal expand(int dflag, int specials);
void pascal put(int c);
int pull(void);
void putname(void);

/* expands an !if line from c on into expanded: $(name) (0 when not defined) and $d(name): always 1 */
int pascal ifexpand(register int c)
{
	overflowmsg = iflongmsg;
	outputp = expanded;
	*outputp = 0;
	while (c != -1 && c != '\n') {
		if (c == '$') {
			c = nextch();
			if (c == '(') {
				c = getmacro(nextch);
				if (c == -1)
					break;
				if (macroptr)
					expand(1, 0);
				else
					put('0');
			} else if (c == 'd') {
				c = nextch();
				if (c != '(') {
					put('$');
					put('d');
					continue;
				}
				if (defined(nextch) == -1)
					break;
			} else {
				put('$');
				continue;
			}
		} else
			put(c);
		c = nextch();
	}
	return 1;
}

/* puts the part of the target's name for $* $< $: $. or $&: 1 when c is none of them */
int pascal special(register int c)
{
	if (c == '*')
		fnmerge(macroname, drivep, dirp, namep, NULL);
	else if (c == '<')
		fnmerge(macroname, drivep, dirp, namep, extp);
	else if (c == ':')
		fnmerge(macroname, drivep, dirp, NULL, NULL);
	else if (c == '.')
		fnmerge(macroname, NULL, NULL, namep, extp);
	else if (c == '&')
		strcpy(macroname, namep);
	else
		return 1;
	putname();
	return 0;
}

/* puts the value of macroptr, with the macros in it expanded */
void pascal expand(int dflag, int specials)
{
	struct macro *m;
	char *savepull;
	register int c;

	if (macroptr == NULL)
		return;
	m = macroptr;
	savepull = srcptr;
	srcptr = m->name + strlen(m->name) + 1;
	m->flags |= MAC_BUSY;
	c = pull();
	while (c != -1) {
		if (c == '$') {
			c = pull();
			if (c == '(') {
				c = getmacro(pull);
				if (c == -1)
					break;
				expand(dflag, 0);
			} else if (dflag && c == 'd') {
				c = pull();
				if (c != '(') {
					put('$');
					put('d');
					continue;
				}
				if (defined(pull) == -1)
					break;
			} else if (specials) {
				if (special(c)) {
					put('$');
					continue;
				}
			} else {
				put('$');
				continue;
			}
		} else
			put(c);
		c = pull();
	}
	m->flags &= ~MAC_BUSY;
	srcptr = savepull;
}

/* expands a makefile line from c on into expanded: $(name) only */
void pascal expandline(register int c)
{
	overflowmsg = rulelongmsg;
	outputp = expanded;
	expanded[0] = 0;
	while (c != -1 && c != '\n') {
		if (c == '$') {
			c = nextch();
			if (c == '(') {
				c = getmacro(nextch);
				if (c == -1)
					break;
				expand(0, 0);
			} else {
				put('$');
				continue;
			}
		} else
			put(c);
		c = nextch();
	}
}

/* expands a command into expanded, with path as the file name for $* $< $: $. and $& */
void pascal expandcmd(char *cmd, char *path)
{
	char drive[MAXDRIVE];
	char dir[MAXDIR];
	char name[MAXFILE];
	char type[MAXEXT];
	register int c;

	drivep = drive;
	dirp = dir;
	namep = name;
	extp = type;
	overflowmsg = cmdlongmsg;
	fnsplit(path, drive, dir, name, type);
	srcptr = cmd;
	outputp = expanded;
	expanded[0] = 0;
	c = pull();
	while (c != -1) {
		if (c == '$') {
			c = pull();
			if (c == '(') {
				c = getmacro(pull);
				if (c == -1)
					break;
				expand(0, 1);
			} else if (special(c)) {
				put('$');
				continue;
			}
		} else
			put(c);
		c = pull();
	}
}

/* reads to the end of the line (the same as skiprest() in PARSE.C) */
void pascal skipline(register int c)
{
	while (c != -1 && c != '\n')
		c = nextch();
}

/* reads the name up to the ), from next: sets macroptr (NULL when not defined), or puts
 * what it read and returns -1 at the end of the line */
int pascal getmacro(register int (*next)(void))
{
	char *p;
	int c;

	p = macroname;
	do
		c = (*next)();
	while (c == ' ');
	for (;;) {
		if (c == -1 || c == '\n') {
			*p = 0;
			putname();
			return -1;
		}
		if (c == ')')
			break;
		*p++ = c;
		c = (*next)();
	}
	for (p--; p >= macroname && *p == ' '; )	/* bug: p does not move, so $(name ) never ends */
		;
	p++;
	*p = 0;
	macroptr = findmacro();
	return ')';
}

void putname(void)	/* puts macroname */
{
	char *p;

	for (p = macroname; *p; p++)
		put(*p);
}

/* reads the name of $d(name) and puts 1 when it is a macro, else 0: -1 at the end of the line */
int pascal defined(register int (*next)(void))
{
	char *p;
	int c;

	p = macroname;
	do
		c = (*next)();
	while (c == ' ');
	for (;;) {
		if (c == -1 || c == '\n') {
			*p = 0;
			putname();
			return -1;
		}
		if (c == ')')
			break;
		*p++ = c;
		c = (*next)();
	}
	for (p--; p >= macroname && *p == ' '; p--)
		;
	p++;
	*p = 0;
	if (isdef(macroname))
		put('1');
	else
		put('0');
	return ')';
}

/* adds c to expanded: when full, an error once (the 0 after it is then stored one byte past the end) */
void pascal put(int c)
{
	if (outputp < expanded + sizeof expanded)
		*outputp++ = c;
	else if (outputp == expanded + sizeof expanded)
		error(overflowmsg);
	*outputp = 0;
}

int pull(void)	/* the next character of a macro's value or a command (srcptr), -1 at its end */
{
	char c;

	c = *srcptr;
	if (c) {
		srcptr++;
		return c;
	}
	return -1;
}

int retzero(void)	/* never called */
{
	return 0;
}
