/* target: PARSE */
/* opts: -mc -O -Z -d -a -y */
/* PARSE.C: reading a makefile. process() reads one file a line at a time: a line starting
 * with ! is a directive (!include, !if, !elif, !else, !endif, !undef, !error), one with
 * name = value defines a macro, .from.to: an implicit rule, a line with : a target and its
 * dependencies, a .NAME line a switch such as .AUTODEPEND or .PATH.ext = dir, and the
 * indented lines after a rule or a target its commands, with their && in-line files. The
 * conditional directives keep a stack of open !if blocks (ifstack) and skip what is not
 * taken with skipif(). */
#include <ctype.h>
#include <string.h>
#include <alloc.h>
#include <dir.h>
#include <dos.h>
#include <stdio.h>
#include "MAKE.H"

#define EXTENDER	0xFB42		/* AX for a function of the DOS extender on interrupt 2Fh */

/* an open !if: state 1 while its taken part has not been seen, 2 after (!else) */
struct ifent {
	struct ifent *next;
	int state;
	int line;			/* for "Unexpected end of file in conditional" */
};

/* a makefile that has been read or is being read, so that a cycle of !includes is seen */
struct incname {
	char *name;
	struct incname *next;
};

#define POOLSIZE	0x1000		/* alloc() cuts small blocks out of blocks of this size */

/* directives (dirtype) */
#define D_NONE		0
#define D_INCLUDE	1
#define D_UNDEF		3
#define D_IFDEF		4
#define D_IFNDEF	5
#define D_ENDIF		6
#define D_IF		7
#define D_ELSE		8
#define D_ELIF		10
#define D_ERROR		12

struct ifent *ifstack = NULL;
unsigned char suffixes = 0;		/* the extensions named in .SUFFIXES so far */
char *nullstr = "";
struct incname *incnames = NULL;
char tmpname[] = "MAKE0000.$$$$$$$$$$$$";	/* in-line files, numbered by tmpnum */
int tmpnum = 0;
char *pool = NULL;			/* the free rest of alloc()'s block */
long poolleft = 0;

int dirtype;			/* the directive parsedirective() read */
char *infile;			/* the makefile being read */

void parseline(void);
void parsetarget(void);
struct file *pascal parsedep(char *line, int flags);
int pascal keyword(char *name, char *value);
struct cmd *getcmds(void);
int pascal isblank(int c);
char *tempname(void);
struct inl *pascal getinline(struct inl *list);
struct inl *pascal getnmakeinline(struct inl *list);
char *inlinename(void);
char *puttempname(void);
int moreinline(void);
struct cmd *pascal interpcmd(struct cmd *prev);
void directive(void);
int parsedirective(void);
void pascal doerror(int c);
void pascal doinclude(int c);
char *trimline(void);
void pascal doundef(int c);
void pascal pushif(int state);
void pascal doif(int c, int type);
void pascal doelse(int c);
void pascal doelif(int c);
void pascal doendif(int c);
int pascal getname(int c);
char *pascal alloc(unsigned n);
char *pascal dirpart(char **name, char **searchpath);
void pascal skipif(int mode, int done);
int pascal skipblanks(int c);
void pascal skiprest(int c);

/* reads and acts on a whole makefile, keeping the file, line and !if stack of the one that includes it */
void pascal process(char *name)
{
	char *savefile;
	int saveline;
	struct ifent *saveif;
	register int c;
	register int indent;

	if (debug)
		msg("process( %s )\n", name);
	savefile = errfile;
	saveline = lineno;
	saveif = ifstack;
	ifstack = NULL;
	infile = name;
	errfile = name;
	lineno = 1;
	for (;;) {
#ifdef PROTMODE
		checkbreak();
#endif
		indent = 0;
		for (;;) {
			c = nextch();
			if (!isblank(c))
				break;
			indent = 1;
		}
		outptr = expbuf;
		if (c == '!') {
			directive();
			continue;
		}
		if (c == -1) {
			if (ifstack == NULL)
				goto done;
			error(ifeofmsg, ifstack->line);
			break;
		}
		if (c == '\n')
			continue;
		expandline(c);
		if (indent) {
			error(cmdsyntaxmsg);
			continue;
		}
		parseline();
	}
	while (ifstack)
		ifstack = ifstack->next;
done:
	ifstack = saveif;
	closein();
	lineno = saveline;
	errfile = savefile;
}

/* puts c in front of the text at p, within expbuf */
void pascal insertch(int c, char *p)
{
	char *start;

	start = p;
	for (; *p; p++)
		;
	for (; p >= start; p--)
		if ((int)(p - expbuf) < MAXLINE)
			memmove(p + 1, p, 1);
		else
			fatal(rulelongmsg);
	p[1] = c;
}

/* a target with * or ?: returns the first file that matches and puts the others in front of rest,
 * as more targets (sic: the last one twice), with the : when it is cut off */
char *pascal expandwild(char *rest, char *name, char *path, int colon)
{
	char drive[MAXDRIVE];
	char ext[MAXEXT];
	char file[MAXFILE];
	char first[80];
	struct ffblk ff;
	char next[80];
	char dir[MAXDIR];
	register int i;
	register int rc;

	sprintf(first, "%s%s", name, path);	/* sic: the <dir> of name<dir> stands after the name */
	fnsplit(first, drive, dir, file, ext);
	rc = findfirst(first, &ff, 0);
	if (rc == 0) {
		sprintf(first, "%s%s%s", drive, dir, ff.ff_name);
		while (rc == 0) {
			rc = findnext(&ff);
			sprintf(next, "%s%s%s", drive, dir, ff.ff_name);
			for (i = 0; next[i]; i++, rest++)
				insertch(next[i], rest);
			insertch(' ', rest++);
		}
	} else
		error(nomatchmsg, first);
	if (colon)
		insertch(':', rest);
	return first;		/* sic: a local; the caller copies it at once */
}

/* one expanded line: an implicit rule {dir}.from{dir}.to:, a .NAME switch, or (parsetarget()) a
 * macro or a target */
void parseline(void)
{
	char *p;
	char *frompath;
	char *topath;
	char *to;
	char *from;
	struct rule *r;

	p = expbuf;
	frompath = NULL;
	topath = NULL;
	if (expbuf[0] == ' ') {
		interpcmd(NULL);
		return;
	}
	if (debug)
		msg("interprule: %s\n", expbuf);
	if (*p == '{') {
		frompath = p + 1;
		for (; *p != '}' && *p; p++)
			if (*p == ';')
				error(rulepathsmsg);
		if (*p == 0) {
			error(cmdsyntaxmsg);
			return;
		}
		p++;
	}
	if (*p == '.' && p[1] != '.' && p[1] != '/' && p[1] != '\\') {
		from = p + 1;
		if (frompath) {
			p[-1] = 0;
			frompath = strsave(frompath);
		}
		for (p = from; *p != '{' && *p != '=' && *p != '.' && *p != ':' && *p; p++)
			;
		if (*p == 0) {
			if (keyword(from, p))
				return;
			error(cmdsyntaxmsg);
			return;
		}
		if (*p == '{') {
			*p++ = 0;
			topath = p;
			for (; *p != '}' && *p; p++)
				if (*p == ';')
					error(rulepathsmsg);
			if (*p == 0) {
				error(cmdsyntaxmsg);
				return;
			}
		}
		*p++ = 0;
		if (keyword(from, p))
			return;
		if (topath) {
			topath = strsave(topath);
			p++;
		}
		to = p;
		for (; *p != ':' && *p; p++)
			;
		if (*p == 0) {
			error(nocolonmsg);
			return;
		}
		*p = 0;
		p++;
		while (*p == ' ')
			p++;
		if (*p) {
			error(cmdsyntaxmsg);
			return;
		}
		for (p = from; *p != ' ' && *p; p++)
			;
		*p = 0;
		for (p = to; *p != ' ' && *p; p++)
			;
		*p = 0;
		if (frompath == NULL)
			frompath = strsave("");
		if (topath == NULL)
			topath = strsave("");
		r = definerule(defineext(strsave(to)), defineext(strsave(from)), frompath, topath);
		r->cmds = getcmds();
		return;
	}
	parsetarget();
}

#ifdef PROTMODE
/* whether MAKE runs under the DOS extender (its function 1 on interrupt 2Fh), where it cannot be swapped out */
int extender(void)
{
	asm push cx;
	asm push dx;
	asm push es;
	asm push si;
	_AX = EXTENDER;
	_BX = 1;
	geninterrupt(0x2F);
	asm pop si;
	asm pop es;
	asm pop dx;
	asm pop cx;
}				/* returns AX, as the original does */
#endif

/* the switch .NAME or .NONAME: .PATH.ext = dir, .PRECIOUS: and .SUFFIXES: with a list, .AUTODEPEND,
 * .SILENT, .SWAP (which does nothing now), .IGNORE and .KEEP; 0 when name is none of them */
int pascal keyword(char *name, char *value)
{
	char *p;
	char *dir;
	char *mac;
	char *end;
	struct ext *e;
	struct file *f;
	register int on;

	on = 1;
	if (strnicmp(name, "NO", 2) == 0) {
		on = 0;
		name += 2;
	}
	end = name + strlen(name) - 1;
	if (*end == ' ') {
		for (; *end == ' '; end--)
			;
		*++end = 0;
	}
	if (stricmp(name, "PATH") == 0) {
		if (!on)
			return 0;
		p = value;
		for (; *value != '=' && *value; value++)
			;
		if (*value == 0) {
			error(cmdsyntaxmsg);
			return 1;
		}
		*value = 0;
		value++;
		while (*value == ' ' && *value)
			value++;
		if (*value == 0) {
			error(cmdsyntaxmsg);
			return 1;
		}
		dir = value;
		for (; *value != ' ' && *value; value++)
			;
		*value = 0;
		value = p;
		for (; *value != ' ' && *value; value++)
			;
		*value = 0;
		setpath(defineext(strsave(p)), dir = strsave(dir));
		mac = alloc(strlen(p) + 7);
		sprintf(mac, ".%s.", name);
		strcat(mac, p);
		define(mac, dir);
		return 1;
	}
	if (strnicmp(name, "PRECIOUS", 8) == 0) {
		for (; *value == ' ' && *value; value++)
			;
		if (*value == 0) {
			error(cmdsyntaxmsg);
			return 1;
		}
		while (*value) {
			for (; *value == ' ' && *value; value++)
				;
			if (*value == 0)
				break;
			p = value;
			for (; *value != ' ' && *value; value++)
				;
			if (*value)
				*value++ = 0;
			f = definefile(strsave(p), "", "", 0);
			f->precious = 1;
		}
		return 1;
	}
	if (strnicmp(name, "SUFFIXES", 8) == 0) {
		for (; *value == ' ' && *value; value++)
			;
		if (*value == 0) {
			for (e = extensions; e; e = e->next)
				e->order = 0xFF;
			suffixes = 0;
		} else
			while (*value) {
				if (*value == '.')
					value++;
				p = value;
				for (; *value != ' ' && *value; value++)
					;
				if (*value)
					*value++ = 0;
				e = defineext(strsave(p));
				e->order = suffixes++;
				if (suffixes == 0xFF) {
					error(suffixesmsg);
					break;
				}
				for (; *value == ' ' && *value; value++)
					;
			}
		return 1;
	}
	if (stricmp(name, "AUTODEPEND") == 0) {
		autodep = on;
		return 1;
	}
	if (stricmp(name, "SILENT") == 0) {
		silent = on;
		return 1;
	}
	if (stricmp(name, "SWAP") == 0) {
#ifdef PROTMODE
		if (!extender())
			swap = on;
#endif
		return 1;
	}
	if (stricmp(name, "IGNORE") == 0) {
		ignore = on;
		return 1;
	}
	if (stricmp(name, "KEEP") == 0) {
		keeptemp = on;
		return 1;
	}
	return 0;
}

void parsetarget(void)	/* a line name = value, which defines a macro, or a target line (parsedep()) */
{
	char *p;
	char *name;
	register int flags;

	flags = DEF_TARGET;
	for (p = expbuf; *p; p++) {
		if (*p == '=')
			break;
		if (*p == ':') {
			if (p[1] == ':' && p[2] == ' ') {
				p[1] = ' ';
				flags |= DEF_DOUBLE;
				break;
			}
			if (p[1] == ' ' || p[1] == 0)
				break;
		}
	}
	if (p - expbuf == 0) {
		error(cmdsyntaxmsg);
		return;
	}
	for (; *p == ' '; p++)
		;
	if (*p == '=') {
		name = expbuf;
		*p = 0;
		if (p[-1] == ' ')
			p[-1] = 0;
		if (p[1] == ' ')
			p++;
		define(name, p + 1);
	} else
		parsedep(expbuf, flags);
}

/* makes t depend on every file that matches name, which has * or ? */
void pascal wilddeps(struct file *t, char *name)
{
	char *path;
	char *searchpath;
	char drive[MAXDRIVE];
	char ext[MAXEXT];
	struct ffblk ff;
	char found[80];
	char dir[MAXDIR];
	char file[80];
	register int rc;

	rc = findfirst(name, &ff, 0);
	if (rc) {
		error(nomatchmsg, name);
		path = dirpart(&name, &searchpath);
		adddep(t, definefile(strsave(name), strsave(path), strsave(""), DEF_TARGET));
	} else {
		fnsplit(name, drive, dir, file, ext);
		while (rc == 0) {
			path = dirpart(&name, &searchpath);
			sprintf(found, "%s%s%s", drive, dir, ff.ff_name);
			adddep(t, definefile(strsave(found), strsave(path), strsave(""), DEF_TARGET));
			rc = findnext(&ff);
		}
	}
}

/* a line with a target. "a b : c" goes through this once for each target; they share its dependencies and
   commands. Returns the last target */
struct file *pascal parsedep(char *line, register int flags)
{
	char *dep;
	struct file *t;
	struct file *sub;
	char *path;
	char *searchpath;
	char *p;
	char *q;
	int wild;
	char first[80];
	register int colon;

	searchpath = "";
	for (p = line; *p; p++) {
		if (*p == ' ')
			break;
		if (*p == ':' && (p[1] == ' ' || p[1] == 0))
			break;
	}
	if (p - line == 0) {
		error(cmdsyntaxmsg);
		return NULL;
	}
	for (; *p == ' '; p++)
		*p = 0;
	wild = 0;
	colon = 0;
	for (q = line; q <= p; q++)
		if (*q == '*' || *q == '?') {
			wild = 1;
			if (*p == ':')
				colon = 1;
			break;
		}
	if (*p != ':' || colon) {
		if (colon)
			*p++ = 0;
		path = dirpart(&line, &searchpath);
		if (*searchpath)
			error(pathlistmsg);
		if (wild) {
			strcpy(first, expandwild(p, line, path, colon));
			t = definefile(strsave(first), strsave(path), strsave(""), flags);
		} else
			t = definefile(strsave(line), strsave(path), strsave(""), flags);
		if ((t->cmds || t->deps) && !(t->doublecolon & DEF_DOUBLE))
			error(redefmsg, line);
		sub = parsedep(p, flags);
		if (sub == NULL)
			return NULL;
		t->cmds = sub->cmds;
		t->deps = sub->deps;
		t->doublecolon = sub->doublecolon;
		return sub;
	}
	*p++ = 0;
	if (debug)
		msg("target = '%s'\n", line);
	path = dirpart(&line, &searchpath);
	if (*searchpath)
		error(pathlistmsg);
	t = definefile(strsave(line), strsave(path), strsave(""), flags);
	if ((t->cmds || t->deps) && !(flags & DEF_DOUBLE))
		if (t->doublecolon)
			error(bothcolonsmsg, line);
		else
			error(redefmsg, line);
	for (; *p == ' '; p++)
		;
	if (*p)
		do {
			dep = p;
			for (; *p && *p != ' '; p++)
				;
			for (; *p == ' '; p++)
				*p = 0;
			path = dirpart(&dep, &searchpath);
			if (strchr(dep, '*') || strchr(dep, '?'))
				wilddeps(t, dep);
			else if (strstr(dep, "$@"))
				adddep(t, definefile(expandtarget(t, dep), strsave(path), strsave(searchpath), DEF_TARGET));
			else
				adddep(t, definefile(strsave(dep), strsave(path), strsave(searchpath), DEF_TARGET));
		} while (*p);
	t->cmds = getcmds();
	return t;
}

/* the indented lines after a target or a rule, and the directives between them */
struct cmd *getcmds(void)
{
	struct cmd *head;
	struct cmd *tail;
	struct inl *inl;
	register int c;

	head = NULL;
	inl = NULL;
	tail = NULL;
	for (;;) {
		c = nextch();
		if (c == '\n')
			continue;
		if (c == '!') {
			directive();
			continue;
		}
		if (!isblank(c))
			break;
		c = nextch();
		outptr = expbuf;
		if (c == '!') {
			directive();
			continue;
		}
		if (c == -1)
			break;
		if (c == '\n')
			continue;
		outptr = expbuf;
		expbuf[0] = 0;
		inl = NULL;
		while (c != -1 && c != '\n') {
			put(c);
			c = nextch();
			if (c == '<') {
				int next;

				if ((next = nextch()) == '<') {
					if (nmake)
						inl = getnmakeinline(inl);
					else {
						put('<');
						inl = getinline(inl);
					}
					c = nextch();
				} else
					unget(next);
			} else if (c == '&') {
				char next;

				if ((next = nextch()) == '&') {
					inl = getinline(inl);
					c = nextch();
				} else
					unget(next);
			}
		}
		tail = interpcmd(tail);
		tail->inl = inl;
		if (head == NULL)
			head = tail;
	}
	unget(c);
	return head;
}

int pascal isblank(register int c)	/* 1 for a space or a tab */
{
	return c == ' ' || c == '\t';
}

/* the next in-line file name, MAKE0000.$$$ and up; with -N it has $ signs for two expansions */
char *tempname(void)
{
	char *name;

	tmpname[4] = tmpnum / 1000 % 10 + '0';
	tmpname[5] = tmpnum / 100 % 10 + '0';
	tmpname[6] = tmpnum / 10 % 10 + '0';
	tmpname[7] = tmpnum % 10 + '0';
	tmpnum++;
	name = strsave(tmpname);
	if (!nmake)
		name[12] = 0;
	return name;
}

int inlineend(void)		/* reads << when it comes next: 1 */
{
	register int c;

	c = nextch();
	if (c == -1)
		fatal(eofmsg);
	if (c == '<') {
		c = nextch();
		if (c == -1)
			fatal(eofmsg);
		if (c == '<')
			return 1;
		unget(c);
		unget('<');
	} else
		unget(c);
	return 0;
}

/* NMAKE's in-line file n: its lines, up to one that starts with <<, and the KEEP or NOKEEP there */
struct inl *pascal readinline(struct inl *n)
{
	struct line *last;
	int c;
	int blank;
	int save;
	int newline;
	char word[8];
	char *start;
	struct line *ln;
	register int i;
	register int extra;

	last = NULL;
	start = outptr;
	n->lines = NULL;
	n->named = 1;
	if (inlineend()) {
		n = (struct inl *)alloc(sizeof *n);	/* sic: the caller keeps the old one */
		n->lines = NULL;
		n->next = NULL;
	} else
		do {
			newline = 0;
			do {
				c = nextch();
				if (c == -1)
					fatal(eofmsg);
				put(c);
				if (c == '\n')
					newline = 1;
			} while (!newline);
			ln = (struct line *)alloc(sizeof *ln);
			ln->text = strsave(start);
			ln->next = NULL;
			if (n->lines == NULL)
				n->lines = ln;
			else
				last->next = ln;
			last = ln;
			outptr = start;
			*start = 0;
		} while (!inlineend());
	for (i = 0; i < 8; i++)
		word[0] = 0;		/* sic: meant word[i] */
	i = 0;
	c = nextch();
	extra = 0;
	while (c != -1 && c != '\n') {
		if (i < 8)
			word[i++] = c;
		else if (c != ' ')
			extra = 1;
		c = nextch();
	}
	save = word[6];
	word[6] = 0;
	if (strcmp("NOKEEP", word) == 0)
		n->keep = 0;
	else {
		word[6] = save;
		save = word[4];
		word[4] = 0;
		if (strcmp("KEEP", word) == 0)
			n->keep = 1;
		else {
			blank = 1;
			i = 0;
			while (word[i] && i < 8)
				if (word[i++] != ' ')
					blank = 0;
			if (!blank || extra)
				error(keepmsg);
			n->keep = keeptemp;
		}
	}
	return n;
}

/* an in-line file, up to the line that starts with its delimiter; puts its name in the command and it in front
   of list */
struct inl *pascal getinline(struct inl *list)
{
	struct inl *n;
	struct line *last;
	char *save;
	char term;
	char c;
	struct line *ln;

	last = NULL;
	save = outptr;
	c = 0;
	n = (struct inl *)alloc(sizeof *n);
	n->name = tempname();
	if (nmake)
		n->name[12] = 0;
	n->named = 0;
	n->lines = NULL;
	if ((term = nextch()) == '\n')
		fatal(notermmsg);
	while (c != '\n')
		c = nextch();
	c = nextch();
	while (c != term) {
		while (c != '\n') {
			put(c);
			if ((c = nextch()) == -1)
				fatal(notermmsg);
		}
		put(c);
		ln = (struct line *)alloc(sizeof *ln);
		ln->text = strsave(save);
		ln->next = NULL;
		if (n->lines == NULL)
			n->lines = ln;
		else
			last->next = ln;
		last = ln;
		outptr = save;
		*outptr = 0;		c = nextch();
	}

	for (save = n->name; *save; save++)
		put(*save);
	n->next = list;
	return n;
}

/* the line in expbuf as a command, after prev */
struct cmd *pascal interpcmd(struct cmd *prev)
{
	char *p;
	char *cmd;

	if (debug)
		msg("interpcmd: %s\n", expbuf);
	for (p = expbuf; *p == ' '; p++)
		;
	cmd = p;
	if (debug)
		msg("xcmd = '%s'\n", cmd);
	cmd = strsave(cmd);
	return newcmd(prev, cmd, NULL);
}

void directive(void)	/* reads a ! line's directive and carries it out */
{
	register int c;

	if (debug)
		msg("control()\n");
	c = parsedirective();
	switch (dirtype) {
	case D_NONE:
		skiprest(c);
		break;
	case D_INCLUDE:
		doinclude(c);
		break;
	case D_IF:
		doif(c, dirtype);
		break;
	case D_IFDEF:
		doif(c, dirtype);
		break;
	case D_IFNDEF:
		doif(c, dirtype);
		break;
	case D_UNDEF:
		doundef(c);
		break;
	case D_ELSE:
		doelse(c);
		break;
	case D_ERROR:
		doerror(c);
		break;
	case D_ENDIF:
		doendif(c);
		break;
	case D_ELIF:
		doelif(c);
		break;
	}
}

/* reads a directive's name into dirtype: the first character after it and the blanks, or -1 after an
 * unknown directive */
int parsedirective(void)
{
	char *p;
	int c;

	if (debug)
		msg("parsecntrl()\n");
	c = skipblanks(' ');
	if (c == '\n') {
		dirtype = D_NONE;
		return c;
	}
	for (p = macname; isalpha(c); c = nextch())
		*p++ = c;
	*p = 0;
	c = skipblanks(c);
	strlwr(macname);
	if (strcmp("include", macname) == 0)
		dirtype = D_INCLUDE;
	else if (strcmp("undef", macname) == 0)
		dirtype = D_UNDEF;
	else if (strcmp("elif", macname) == 0)
		dirtype = D_ELIF;
	else if (strcmp("if", macname) == 0)
		dirtype = D_IF;
	else if (strcmp("ifdef", macname) == 0)
		dirtype = D_IFDEF;
	else if (strcmp("ifndef", macname) == 0)
		dirtype = D_IFNDEF;
	else if (strcmp("endif", macname) == 0)
		dirtype = D_ENDIF;
	else if (strcmp("else", macname) == 0)
		dirtype = D_ELSE;
	else if (strcmp("error", macname) == 0)
		dirtype = D_ERROR;
	else if (strcmp("ifdef", macname) == 0)
		dirtype = D_IFDEF;
	else if (strcmp("ifndef", macname) == 0)
		dirtype = D_IFNDEF;
	else {
		dirtype = D_NONE;
		error(baddirmsg);
		skiprest(c);
		c = -1;
	}
	return c;
}

void pascal doerror(int c)	/* !error: ends MAKE with the rest of the line as the message */
{
	char *p;

	for (p = expbuf; c != -1 && c != '\n'; c = nextch())
		*p++ = c;
	*p = 0;
	fatal(errdirmsg, expbuf);
}

/* ends MAKE when name has been included before, and else notes it */
void pascal checkcycle(char *name)
{
	struct incname *i;
	struct incname *last;

	strlwr(name);
	if (incnames == NULL) {
		strlwr(makefile);
		incnames = (struct incname *)alloc(sizeof *incnames);
		incnames->name = makefile;
		incnames->next = NULL;
	}
	last = incnames;
	for (i = incnames; i; i = i->next) {
		last = i;
		if (strcmp(i->name, name) == 0)
			fatal(inccyclemsg, name);
	}
	i = (struct incname *)alloc(sizeof *i);
	i->name = name;
	i->next = NULL;
	last->next = i;
}

/* !include "file", <file> or file: looks in the current directory and then the -I directories, reads it with
 * process() and goes back to this makefile where it was */
void pascal doinclude(int c)
{
	char *savefile;
	char *name;
	char *end;
	struct incdir *dir;
	long pos;
	register int found;

	if (!ifexpand(c))
		return;
	name = trimline();
	if (debug)
		msg("Expanded to: '%s'\n", name);
	end = name + strlen(name) - 1;
	if (*name == '"' && *end == '"' || *name == '<' && *end == '>') {
		name++;
		*end = 0;
	} else if (*name == '"' || *name == '<' || *end == '"' || *end == '>') {
		error(badincmsg);
		return;
	}
	if (strlen(name) >= 512) {
		error(longnamemsg);
		return;
	}
	strcpy(macname, name);
	checkcycle(strsave(macname));
	if (debug)
		msg("opening %s\n", macname);
	savefile = infile;
	pos = tellin();
	closein();
	found = openfile(macname);
	for (dir = incdirs; dir && !found; dir = dir->next) {
		strcpy(expbuf, dir->dir);
		strcat(expbuf, macname);
		found = openfile(expbuf);
		if (debug)
			msg("opening %s\n", expbuf);
	}
	if (!found)
		error(noincmsg, macname);
	else {
		name = alloc(strlen(macname) + 1);
		strcpy(name, macname);
		process(name);
	}
	infile = savefile;
	openat(infile, pos);
}

char *trimline(void)	/* expbuf without its leading and trailing blanks */
{
	char *p;

	for (p = expbuf + strlen(expbuf) - 1; p > expbuf && *p == ' '; p--)
		;
	if (p > expbuf || *p != ' ')
		p[1] = 0;
	else
		*p = 0;
	for (p = expbuf; *p == ' '; p++)
		;
	return p;
}

void pascal doundef(register int c)	/* !undef name */
{
	if (!isalpha(c) && c != '_') {
		error(badundefmsg);
		skiprest(c);
		return;
	}
	skiprest(getname(c));
	undefine(macname);
}

void pascal pushif(int state)	/* opens an !if block with the given state, for the line before lineno */
{
	struct ifent *e;

	e = (struct ifent *)alloc(sizeof *e);
	e->next = ifstack;
	e->state = state;
	e->line = lineno - 1;
	ifstack = e;
}

/* !if, !ifdef and !ifndef: when false, skips to the !else, the first true !elif or the !endif */
void pascal doif(register int c, int type)
{
	register int ok;

	switch (type) {
	case D_IF:
		ok = ifexpand(c);
		break;
	case D_IFDEF:
		ok = ifdefexpand(c);
		break;
	case D_IFNDEF:
		ok = ifndefexpand(c);
		break;
	}
	if (ok && ifexpr(expbuf))
		pushif(1);
	else {
		skipif(2, 0);
		if (dirtype == D_ELSE)
			pushif(2);
		else if (dirtype == D_ELIF)
			pushif(1);
	}
}

void pascal doelse(int c)	/* !else after a taken part: skips to the !endif */
{
	skiprest(c);
	if (ifstack && ifstack->state == 1) {
		skipif(0, 0);
		ifstack = ifstack->next;
	} else
		error(elsemsg);
}

void pascal doelif(int c)	/* !elif after a taken part: skips the rest of the block to the !endif */
{
	skiprest(c);
	if (ifstack && ifstack->state == 1) {
		while (dirtype == D_ELIF || dirtype == D_ELSE)
			skipif(2, 1);
		ifstack = ifstack->next;
	} else
		error(elifmsg);
}

void pascal doendif(int c)	/* !endif: closes the innermost !if block */
{
	skiprest(c);
	if (ifstack)
		ifstack = ifstack->next;
	else
		error(endifmsg);
}

/* reads a name into macname, keeping maxname characters: the character after it */
int pascal getname(int c)
{
	char *p;

	for (p = macname; isalpha(c) || isdigit(c) || c == '_' || c == '$'; c = nextch())
		if (macname + maxname > p)
			*p++ = c;
	*p = 0;
	return c;
}

/* memory that is never freed, small blocks out of a shared one; ends MAKE when it runs out */
char *pascal alloc(unsigned n)
{
	char *p;
	register unsigned size;

	size = n + 3 & ~3;
	if (size >= POOLSIZE) {
		p = malloc(size);
		if (p == NULL)
			fatal(nomemmsg);
	} else {
		if (pool == NULL || size > poolleft) {
			pool = malloc(POOLSIZE);
			if (pool == NULL)
				fatal(nomemmsg);
			poolleft = POOLSIZE;
		}
		poolleft -= size;
		p = pool;
		pool += size;
	}
	return p;
}

/* for {dir;dir}name and name<dir>: leaves the name in *name and the list in *searchpath, and returns
 * dir with a \ at its end, or "" when there is none */
char *pascal dirpart(char **name, char **searchpath)
{
	char *end;
	char *p;
	char *none;

	none = "";
	end = *name;
	if (*end == 0)
		return "";
	if (*end == '{')
		for (p = end + 1; *p; p++)
			if (*p == '}') {
				*p++ = 0;
				*name = p;
				*searchpath = end + 1;
				break;
			}
	end = *name + strlen(*name) - 1;
	if (*end != '>')
		return none;
	for (p = end - 1; p + 1 >= *name + 1; p--)
		if (*p == '<') {
			if (end[-1] == ':' || end[-1] == '\\' || end[-1] == '/')
				*end = 0;
			else
				*end = '\\';
			*p = 0;
			return p + 1;
		}
	return none;
}

/* NMAKE's << in a command: the names on this line, each put in the command, and then the text of each
 * file from the lines after it; added to list */
struct inl *pascal getnmakeinline(struct inl *list)
{
	struct inl *n;
	struct inl *last;

	do {
		n = (struct inl *)alloc(sizeof *n);
		n->next = NULL;
		n->lines = NULL;
		n->name = NULL;
		n->named = 1;
		n->name = inlinename();
		if (nmake)
			n->name[12] = 0;
		if (list == NULL)
			list = n;
		else
			last->next = n;
		last = n;
	} while (moreinline());
	for (n = list; n; n = n->next)
		readinline(n);
	return list;
}

char *inlinename(void)		/* the name after <<, or a new one when there is none */
{
	char *name;
	register int c;

	name = NULL;
	c = nextch();
	if (c == -1)
		fatal(eofmsg);
	if (c == ' ' || c == '\n' || c == '<') {
		name = puttempname();
		unget(c);
	} else {
		unget(c);
		name = getinlname();
	}
	return name;
}

char *puttempname(void)		/* a new in-line file name, also put in the command */
{
	char *name;
	char *p;

	name = tempname();
	for (p = name; *p;)
		put(*p++);
	return name;
}

int moreinline(void)		/* copies the command up to the next <<: 1, or to the line's end: 0 */
{
	register int c;
	register int less;

	less = 0;
	c = nextch();
	for (;;) {
		if (c == -1)
			fatal(eofmsg);
		else if (c == '\n')
			return 0;
		else if (c == '<') {
			if (less == 0)
				less = 1;
			else
				return 1;
		} else {
			if (less == 1) {
				less = 0;
				put('<');
			}
			put(c);
		}
		c = nextch();
	}
}

/* skips lines up to the end of an !if part: mode 2 stops at !else or a true !elif (done 0) at depth 0,
 * 1 at !else, 0 only at !endif */
void pascal skipif(int mode, int done)
{
	int line;
	register int depth;
	register int c;

	line = lineno - 1;
	depth = 0;
	do {
		do
			c = nextch();
		while (c == ' ');
		if (c == -1) {
			error(ifeofmsg, line);
			return;
		}
		if (c == '!') {
			c = parsedirective();
			if (dirtype == D_IF || dirtype == D_IFDEF || dirtype == D_IFNDEF)
				depth++;
			else if (dirtype == D_ENDIF)
				depth--;
			else if (dirtype == D_ELSE && depth == 0) {
				if (mode == 1)
					depth--;
				else if (mode == 2) {
					if (done == 0)
						depth--;
					else
						mode = 0;
				} else
					error(elsemsg);
			} else if (dirtype == D_ELIF && depth == 0) {
				if (mode != 2)
					error(elifmsg);
				else if (done == 0) {
					if (ifexpand(c) && ifexpr(expbuf))
						return;
					continue;
				}
			}
		}
		skipline(c);
	} while (depth >= 0);
}

int pascal skipblanks(register int c)	/* skips spaces from c on: the first other character */
{
	while (c == ' ')
		c = nextch();
	return c;
}

void pascal skiprest(register int c)	/* reads to the end of the line */
{
	while (c != -1 && c != '\n')
		c = nextch();
}
