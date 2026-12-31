/* target: MACRO */
/* opts: -mc -O -Z -d -a -y */
/* MACRO.C: expanding macros into expbuf: $(name) and $(name:old=new) everywhere, $d(name)
 * in !if lines, and in commands the parts of a file name ($* without the extension, $< whole,
 * $: the directory, $. the name and extension, $& the name, $@ the target, $** every dependent,
 * $? the dependents newer than the target). For an implicit rule the file is the source, else
 * the target. $(*D), $(@B) and the like give the drive and directory (D), the base name (B),
 * the file name (F) or all but the extension (R) of these. With -N $x is a macro with a name of
 * one letter. A macro's value is read through pullptr and may hold more macros. The entries are
 * ifexpand(), ifdefexpand() and ifndefexpand() for directives, expandline() for rules,
 * getinlname() for <<name and expandcmd() for commands. */
#include <dir.h>
#include <string.h>
#include <alloc.h>
#include <ctype.h>
#include "MAKE.H"

/* the parts of a file name (putdeps(), mergeparts()) */
#define PART_DRIVE	1
#define PART_DIR	2
#define PART_NAME	4
#define PART_EXT	8
#define PART_ALL	15

char *fnameptr;			/* the parts of the name for $* ... (expandcmd()) */
char expbuf[MAXLINE];
char tgtpathbuf[MAXDIR];		/* the target's name in parts */
char tgtnamebuf[MAXFILE];
char oldpart[512];		/* :old=new */
char fdirbuf[MAXDIR];		/* the source's name in parts */
char tgtextension[MAXEXT];
char repl[512];
char tgtdrivepart[MAXDRIVE];
char sparebuf[512];		/* never used */
char fdrivebuf[MAXDRIVE];
char *dirptr;
char *outptr;
char macname[512];
char *pullptr;
char typebuf[MAXEXT];
char *drivep;
struct macro *macroptr;
char *suffixpos;
char nametext[MAXFILE];
char *ovfmsg;			/* the message when expbuf is full */
char *origcmd;			/* the command expandcmd() works on, for a message */

char *oldp = oldpart;
char *replend = repl;
struct dep *nextdep = NULL;	/* the dependent whose turn it is in a command with & */
char *matchp = oldpart;		/* expand(): how much of old the last characters match */
char *replp = repl;

int pascal special(int c);
int pascal nmakemacro(int c, int incmd);
int pascal getmacro(register int (*next)(void), int *subst);
int pascal defined(register int (*next)(void));
void pascal expand(register int dflag, int incmd, int subst);
void pascal putname(int subst);
int pull(void);
void pascal unpull(int c);
int unput(void);
void pascal letter(int c);

/* expands an !if line from c on into expbuf: $(name) (0 when not defined) and $d(name): always 1 */
int pascal ifexpand(register int c)
{
	int subst;

	ovfmsg = iflongmsg;
	outptr = expbuf;
	*outptr = 0;
	while (c != -1 && c != '\n') {
		if (c == '$') {
			c = nextch();
			if (c == '(') {
				c = getmacro(nextch, &subst);
				if (c == -1)
					break;
				if (macroptr)
					expand(1, 0, subst);
				else
					put('0');
			} else if (nmake)
				nmakemacro(c, 0);
			else if (c == 'd') {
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

int pascal ifdefexpand(register int c)	/* expands an !ifdef line into expbuf: 1 or 0 for its name */
{
	ovfmsg = ifdeflongmsg;
	outptr = expbuf;
	*outptr = 0;
	while (c != -1 && c != '\n') {
		if (!isspace(c)) {
			unget(c);
			if (defined(nextch) != -1)
				return 1;
		} else {
			put(c);
			c = nextch();
		}
	}
	return 1;
}

int pascal ifndefexpand(register int c)	/* expands an !ifndef line into expbuf: !1 or !0 */
{
	ovfmsg = ifndeflongmsg;
	outptr = expbuf;
	*outptr = 0;
	put('!');
	while (c != -1 && c != '\n') {
		if (!isspace(c)) {
			unget(c);
			if (defined(nextch) != -1)
				return 1;
		} else {
			put(c);
			c = nextch();
		}
	}
	return 1;
}

/* puts the given parts of the target's dependents, or only of those newer than it; in a command with
 * & one at a time, setting nomoredeps when there is no newer one */
void pascal putdeps(register int parts, int subst, int newer)
{
	struct dep *d;
	struct dep *deps;
	unsigned long t;
	char *p;
	register int one;

	one = ampersand && !moredeps;
	deps = targetfile->deps;
	if (newer)
		t = targetfile->time ? targetfile->time : getage(targetfile->name);
	if (!one)
		d = deps;
	else {
		if (nextdep == NULL)
			nextdep = deps;
		d = nextdep;
	}
	while (d) {
		if (!newer || d->file->time > t) {
			fnsplit(d->file->name, fdrivebuf, fdirbuf, nametext, typebuf);
			macname[0] = 0;
			if (parts & PART_DRIVE)
				strcat(macname, fdrivebuf);
			if (parts & PART_DIR)
				strcat(macname, fdirbuf);
			if (parts & PART_NAME)
				strcat(macname, nametext);
			if (parts & PART_EXT)
				strcat(macname, typebuf);
			if (nmake) {
				p = &macname[strlen(macname) - 1];
				if (*p == '\\')
					*p = 0;
			}
			if (!one)
				strcat(macname, " ");
			putname(subst);
		} else
			nomoredeps = ampersand;
		d = d->next;
		if (one) {
			if (d == NULL)
				ampersand = 0;
			else
				nextdep = d;
			break;
		}
	}
}

/* -N: the character c after a $: $$, a part of a file name (in a command) or a macro */
int pascal nmakemacro(register int c, int incmd)
{
	if (c == '$') {
		put(c);
		return c;
	}
	if (incmd == 1) {
		if (special(c)) {
			if (c == '*' || c == '?') {
				put('$');
				put(c);
			} else
				letter(c);
			return c;
		}
	} else {
		letter(c);
		return c;
	}
	return c;
}

/* puts the file name, or the part of it, for $* $** $< $? $@ $: $. or $&: 1 when c is none of them, or when
 * the dependents are not to be put yet */
int pascal special(register int c)
{
	char *p;

	if (c == ':') {
		fnmerge(macname, drivep, dirptr, NULL, NULL);
		if (nmake) {
			p = &macname[strlen(macname) - 1];
			if (*p == '\\')
				*p = 0;
		}
	} else if (c == '.')
		fnmerge(macname, NULL, NULL, fnameptr, suffixpos);
	else if (c == '@')
		strcpy(macname, targetfile->name);
	else if (c == '&')
		strcpy(macname, fnameptr);
	else if (c == '<' || c == '?') {
		if (byrule == 1)
			fnmerge(macname, drivep, dirptr, fnameptr, suffixpos);
		else if (c == '<')
			strcpy(macname, targetfile->name);
		else if (expanddeps) {
			putdeps(PART_ALL, 0, 1);
			moredeps = 1;
			return 0;
		} else
			return 1;
	} else if (c == '*') {
		c = pull();
		if (c != '*') {
			unpull(c);
			if (nmake)
				fnmerge(macname, tgtdrivepart, tgtpathbuf, tgtnamebuf, NULL);
			else
				fnmerge(macname, drivep, dirptr, fnameptr, NULL);
		} else if (byrule != 1) {
			if (expanddeps) {
				putdeps(PART_ALL, 0, 0);
				moredeps = 1;
				return 0;
			} else {
				unpull(c);
				return 1;
			}
		} else
			fnmerge(macname, drivep, dirptr, fnameptr, suffixpos);
	} else
		return 1;
	putname(0);
	return 0;
}

int pascal partsof(char c)	/* the parts of a name that the letter in $(@D) and the like stands for */
{
	switch (c) {
	case 'B':
		return PART_NAME;
	case 'D':
		return PART_DRIVE | PART_DIR;
	case 'F':
		return PART_NAME | PART_EXT;
	case 'R':
		return PART_DRIVE | PART_DIR | PART_NAME;
	}
	return PART_ALL;
}

/* these parts of the target's name, or in an implicit rule of the source's unless oftarget, in macname */
void pascal mergeparts(int oftarget, register int parts)
{
	if (oftarget || !byrule)
		fnmerge(macname, parts & PART_DRIVE ? tgtdrivepart : NULL, parts & PART_DIR ? tgtpathbuf : NULL,
		    parts & PART_NAME ? tgtnamebuf : NULL, parts & PART_EXT ? tgtextension : NULL);
	else
		fnmerge(macname, parts & PART_DRIVE ? drivep : NULL, parts & PART_DIR ? dirptr : NULL,
		    parts & PART_NAME ? fnameptr : NULL, parts & PART_EXT ? suffixpos : NULL);
}

/* puts the value of $(@), $(*D), $(**F) and the like, with macname as the name: 1 when it is none of
 * them, or put back as it was because the dependents are not to be put yet */
int pascal partmacro(int subst)
{
	register int parts;
	register int oftarget;

	parts = PART_ALL;
	oftarget = 0;
	if (strncmp(macname, "**", 2) == 0) {
		if (!byrule) {
			if (expanddeps) {
				putdeps(partsof(macname[2]), subst, 0);
				moredeps = 1;
				return 0;
			} else {
				char back[7];

				strcpy(back, "$(");
				strcat(back, macname);
				strcat(back, ")");
				strcpy(macname, back);
				putname(0);
				return 1;
			}
		} else {
			mergeparts(0, partsof(macname[2]));
			if (nmake) {
				char *p;

				p = &macname[strlen(macname) - 1];
				if (*p == '\\')
					*p = 0;
			}
		}
	} else if (macname[2] == 0 || macname[1] == 0) {
		if (macname[0] == '@')
			oftarget = 1;
		else if (macname[0] == ':')
			parts &= ~(PART_NAME | PART_EXT);
		else if (macname[0] == '*') {
			parts &= ~PART_EXT;
			oftarget = nmake;
		} else if (macname[0] == '<')
			oftarget = 0;
		else if (macname[0] == '.')
			parts &= ~(PART_DRIVE | PART_DIR);
		else if (macname[0] == '&')
			parts &= ~(PART_DRIVE | PART_DIR | PART_EXT);
		else if (macname[0] == '?') {
			if (byrule == 1)
				oftarget = 0;
			else if (expanddeps) {
				putdeps(partsof(macname[1]), subst, 1);
				moredeps = 1;
				return 0;
			} else {
				char back[6];

				strcpy(back, "$(");
				strncat(back, macname, 2);
				strcat(back, ")");
				strcpy(macname, back);
				putname(0);
				return 1;
			}
		} else
			return 1;
		if (macname[1])
			parts &= partsof(macname[1]);
		mergeparts(oftarget, parts);
		if (nmake) {
			char *p;

			p = &macname[strlen(macname) - 1];
			if (*p == '\\')
				*p = 0;
		}
	} else
		return 1;
	putname(subst);
	return 0;
}

/* puts the value of macroptr, with the macros in it expanded and, with subst, :old=new done */
void pascal expand(register int dflag, int incmd, int subst)
{
	struct macro *m;
	char *savepull;
	int inner;
	register int c;

	inner = 0;
	if (macroptr == NULL)
		return;
	m = macroptr;
	savepull = pullptr;
	pullptr = m->name + strlen(m->name) + 1;
	if (debug) {
		msg("Pullp = %s", pullptr);
		if (subst) {
			msg("Search string = %s\n", oldpart);
			msg("Replace string = %s\n", repl);
		}
	}
	m->flags |= MAC_BUSY;
	c = pull();
	while (c != -1) {
		if (c == '$') {
			c = pull();
			if (c == '(') {
				c = getmacro(pull, &inner);
				if (c == -1)
					break;
				expand(dflag, 0, inner);
			} else if (dflag && c == 'd') {
				c = pull();
				if (c != '(') {
					put('$');
					put('d');
					continue;
				}
				if (defined(pull) == -1)
					break;
			} else if (incmd) {
				if (special(c)) {
					put('$');
					continue;
				}
			} else {
				put('$');
				continue;
			}
		} else if (subst) {
			if (*matchp++ != c)
				matchp = oldpart;
			if (*matchp == 0) {
				for (; matchp != oldpart + 1; matchp--)
					unput();
				for (replp = repl; *replp; replp++)
					put(*replp);
				matchp = oldpart;
			} else
				put(c);
		} else
			put(c);
		c = pull();
	}
	m->flags &= ~MAC_BUSY;
	pullptr = savepull;
}

void pascal letter(int c)	/* -N: puts the value of the macro whose name is the letter c */
{
	char *p;

	p = macname;
	*p = 0;
	*p++ = c;
	*p = 0;
	macroptr = findmacro();
	expand(0, 0, 0);
}

void pascal expandline(register int c)	/* expands a makefile line from c on into expbuf: $(name) only */
{
	int subst;

	ovfmsg = rulelongmsg;
	outptr = expbuf;
	expbuf[0] = 0;
	while (c != -1 && c != '\n') {
		if (c == '$') {
			c = nextch();
			if (c == '(') {
				c = getmacro(nextch, &subst);
				if (c == -1)
					break;
				expand(0, 0, subst);
			} else if (nmake)
				nmakemacro(c, 0);
			else {
				put('$');
				continue;
			}
		} else
			put(c);
		c = nextch();
	}
}

/* expands a command into expbuf; path is the source, for a command of an implicit rule */
void pascal expandcmd(char *cmd, char *path)
{
	int subst;
	register int c;

	drivep = byrule == 1 ? fdrivebuf : tgtdrivepart;
	dirptr = byrule == 1 ? fdirbuf : tgtpathbuf;
	fnameptr = byrule == 1 ? nametext : tgtnamebuf;
	suffixpos = byrule == 1 ? typebuf : tgtextension;
	origcmd = cmd;
	ovfmsg = cmdlongmsg;
	fnsplit(path, fdrivebuf, fdirbuf, nametext, typebuf);
	fnsplit(targetfile->name, tgtdrivepart, tgtpathbuf, tgtnamebuf, tgtextension);
	pullptr = cmd;
	outptr = expbuf;
	expbuf[0] = 0;
	c = pull();
	while (c != -1) {
		if (c == '$') {
			c = pull();
			if (c == '(') {
				c = getmacro(pull, &subst);
				if (c == -1)
					break;
				expand(0, 1, subst);
				if (macroptr == NULL)
					partmacro(subst);
			} else if (nmake)
				nmakemacro(c, 1);
			else if (special(c)) {
				put('$');
				continue;
			}
		} else
			put(c);
		c = pull();
	}
}

void pascal skipline(register int c)	/* reads to the end of the line (the same as skiprest() in PARSE.C) */
{
	while (c != -1 && c != '\n')
		c = nextch();
}

/* reads name or name:old=new up to the ), from next: sets macroptr (NULL when not defined) and *subst,
 * or puts what it read and returns -1 at the end of the line. $(**:old=new) and $(?:old=new) are put
 * back while the dependents are not to be put yet */
int pascal getmacro(register int (*next)(void), int *subst)
{
	char *p;
	int c;
	char *q;

	*subst = 0;
	p = macname;
	do
		c = (*next)();
	while (c == ' ');
	for (;;) {
		if (c == -1 || c == '\n') {
			*p = 0;
			putname(0);
			fatal(noparenmsg, origcmd);
		}
		if (c == ')' || c == ':')
			break;
		*p++ = c;
		c = (*next)();
	}
	if (c == ':') {
		int whole;

		whole = 0;
		for (q = macname; (*q == ' ' || *q == '\t') && q != p; q++)
			;
		c = (*next)();
		if (q == p) {				/* $(:...): the : is the name */
			*p++ = ':';
			for (;;) {
				if (c == -1 || c == '\n') {
					*p = 0;
					putname(0);
					return -1;
				}
				if (c == ')' || c == ':')
					break;
				*p++ = c;
				c = (*next)();
			}
			if (c != ':')
				whole = 1;
			else
				c = (*next)();
		}
		if ((macname[0] == '?' || strncmp(macname, "**", 2) == 0) && !expanddeps) {
			char *from;
			char *to;
			char back[20];

			strcpy(back, "$(");
			for (to = back + 2, from = macname; from < p && from < macname + 20; to++, from++)
				*to = *from;
			*to++ = ':';
			*to = 0;
			strcpy(macname, back);
			p = macname + (to - back);
			for (;;) {
				if (c == -1 || c == '\n') {
					*p = 0;
					putname(0);
					return -1;
				}
				if (c == ')') {
					*p++ = c;
					*p = 0;
					putname(0);
					break;
				}
				*p++ = c;
				c = (*next)();
			}
		} else if (!whole) {
			if (c == -1 || c == '\n') {
				*p = 0;
				putname(0);
				return -1;
			}
			*subst = 1;
			if (c == ')' || c == '=')
				error(badtransmsg);
			oldp = oldpart;
			replend = repl;
			while (c != ')' && c != '=') {
				if (c == -1 || c == '\n') {
					*p = 0;
					putname(0);
					return -1;
				}
				if ((int)(oldp - oldpart) < 512)
					*oldp++ = c;
				else {
					*oldp = 0;
					fatal(subsmsg, oldpart);
				}
				c = (*next)();
			}
			if (c == ')')
				error(badtransmsg);
			*oldp = 0;
			while ((c = (*next)(), c) != ')') {
				if (c == -1 || c == '\n') {
					*p = 0;
					putname(0);
					return -1;
				}
				if ((int)(replend - repl) < 512)
					*replend++ = c;
				else {
					*replend = 0;
					fatal(replmsg, repl);
				}
			}
			*replend = 0;
		}
	}
	p--;
	while (p >= macname && *p == ' ')
		p--;
	p++;
	*p = 0;
	macroptr = findmacro();
	return c;
}

void pascal putname(int subst)	/* puts macname, with :old=new done when subst */
{
	char *p;

	if (subst) {
		char *m;
		char *r;
		char *end;

		m = oldpart;
		end = oldpart + strlen(oldpart);
		for (p = macname; *p; p++) {
			put(*p);
			if (*m++ != *p)
				m = oldpart;
			if (m == end) {
				for (; m != oldpart; m--)
					unput();
				for (r = repl; *r; r++)
					put(*r);
			}
		}
	} else
		for (p = macname; *p; p++)
			put(*p);
}

/* reads the name of $d(name), or of !ifdef up to the line's end, and puts 1 when it is a macro, else 0: -1
 * at the end of the makefile */
int pascal defined(register int (*next)(void))
{
	char *p;
	int c;

	p = macname;
	do
		c = (*next)();
	while (c == ' ');
	for (;;) {
		if (c == -1) {
			*p = 0;
			putname(0);
			return -1;
		}
		if (c == ')' || c == '\n')
			break;
		*p++ = c;
		c = (*next)();
	}
	p--;
	while (p >= macname && *p == ' ')
		p--;
	p++;
	*p = 0;
	if (isdef(macname))
		put('1');
	else
		put('0');
	return ')';
}

void pascal put(int c)		/* adds c to expbuf; ends MAKE when it is full */
{
	if (outptr < expbuf + sizeof expbuf)
		*outptr++ = c;
	else if (outptr == expbuf + sizeof expbuf)
		fatal(ovfmsg);
	*outptr = 0;
}

int unput(void)			/* takes the last character out of expbuf again */
{
	char c;

	if (outptr > expbuf) {
		outptr--;
		c = *outptr;
		*outptr = 0;
		return c;
	}
	error(ovfmsg);
	return 0;
}

int pull(void)	/* the next character of a macro's value or a command (pullptr), -1 at its end */
{
	register char c;

	c = *pullptr;
	if (c) {
		pullptr++;
		return c;
	}
	return -1;
}

void pascal unpull(int c)	/* gives pull()'s last character c back */
{
	if (*pullptr || c != -1)
		pullptr--;
}

/* reads the name after <<, with the macros in it, puts it in the command and returns it; a new name when
 * the macros give nothing */
char *getinlname(void)
{
	char *rest;
	char *p;
	int save;
	char *start;
	int subst;
	register int c;

	start = outptr;
	ovfmsg = rulelongmsg;
	c = nextch();
	while (c != '<' && c != ' ' && c != -1 && c != '\n') {
		if (c == '$') {
			c = nextch();
			if (c == '(') {
				c = getmacro(nextch, &subst);
				if (c == -1)
					break;
				expand(0, 0, subst);
			} else if (nmake)
				nmakemacro(c, 0);
			else {
				put('$');
				continue;
			}
		} else
			put(c);
		c = nextch();
	}
	unget(c);
	if (*start == ' ' || *start == '\t' || *start == '\n' || *start == 0) {
		rest = malloc(strlen(start) + 1);
		if (rest == NULL)
			fatal(nomemmsg);
		strcpy(rest, start);
		p = rest;
		outptr = start;
		start = puttempname();
		while (*p)
			put(*p++);
		free(rest);
	} else {
		for (p = start; *p != ' ' && *p != '\t' && *p != '\n' && *p; p++)
			;
		save = *p;
		*p = 0;
		start = strsave(start);
		*p = save;
	}
	return start;
}

/* a dependent's name s with $$@ (or $@) in it replaced by the name of the target t */
char *pascal expandtarget(struct file *t, char *s)
{
	int n;
	char *buf;
	char *saveout;
	register int c;
	register int i;

	pullptr = s;
	buf = malloc(MAXLINE);
	if (buf == NULL)
		fatal(nomemmsg);
	n = strlen(t->name);
	saveout = outptr;
	outptr = buf;
	c = pull();
	while (c != -1) {
		if (c == '$') {
			c = pull();
			if (c == '$') {
				c = pull();
				if (c == '@') {
					if (nmake)
						put('$');
					for (i = 0; i < n; i++)
						put(t->name[i]);
				} else {
					put('$');
					unpull('$');
					unpull(c);
				}
			} else if (c == '@') {
				if (nmake)
					for (i = 0; i < n; i++)
						put(t->name[i]);
				else {
					put('$');
					put(c);
				}
			} else {
				put('$');
				put(c);
			}
		} else
			put(c);
		c = pull();
	}
	put(0);
	s = strsave(buf);
	if (buf)
		free(buf);
	outptr = saveout;
	return s;
}
