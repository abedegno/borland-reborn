/* target: PARSE */
/* opts: -mc -O -Z -d -a */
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
#include "MAKE.H"

/* an open !if: state 1 while its taken part has not been seen, 2 after (!else) */
struct ifent {
	struct ifent *next;
	int state;
	int line;			/* for "Unexpected end of file in conditional" */
};

/* directives (dirtype) */
#define D_NONE		0
#define D_INCLUDE	1
#define D_UNDEF		3
#define D_DIR4		4		/* 4 and 5 open a block like !if, but nothing sets them */
#define D_DIR5		5
#define D_ENDIF		6
#define D_IF		7
#define D_ELSE		8
#define D_ELIF		10
#define D_ERROR		12

struct ifent *ifstack = NULL;
char tmpname[] = "MAKE0000.$$$";	/* in-line files, numbered by tmpnum */
int tmpnum = 0;

int dirtype;			/* the directive parsedirective() read */
char *infile;			/* the makefile being read */

void parseline(void);
void parsetarget(void);
struct file *pascal parsedep(char *line);
int pascal keyword(char *name, char *value);
struct cmd *getcmds(void);
int pascal isblank(int c);
char *tempname(void);
struct inl *pascal getinline(struct inl *list);
struct cmd *pascal interpcmd(struct cmd *prev);
void directive(void);
int parsedirective(void);
void pascal doerror(int c);
void pascal doinclude(int c);
char *trimline(void);
void pascal doundef(int c);
void pascal pushif(int state);
void pascal doif(int c);
void pascal doelse(int c);
void pascal doelif(int c);
void pascal doendif(int c);
int pascal getname(int c);
char *pascal alloc(unsigned n);
char *pascal dirpart(char *name);
void pascal skipif(int mode, int done);
int pascal skipblanks(int c);
void pascal skiprest(int c);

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
			if (dirtype == D_IF || dirtype == D_DIR4 || dirtype == D_DIR5)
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
					if (ifexpand(c) && ifexpr(expanded))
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

/* reads and acts on a whole makefile, keeping the file, line and !if stack of the one that includes it */
void pascal process(char *name)
{
	char *savefile;
	int saveline;
	struct ifent *saveif;
	register int c;
	register int indent;

	savefile = errfname;
	saveline = lineno;
	saveif = ifstack;
	ifstack = NULL;
	infile = name;
	errfname = name;
	lineno = 1;
	for (;;) {
		indent = 0;
		for (;;) {
			c = nextch();
			if (!isblank(c))
				break;
			indent = 1;
		}
		outputp = expanded;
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
	errfname = savefile;
}

/* one expanded line: an implicit rule .from.to:, a .NAME switch, or (parsetarget()) a macro or a
 * target */
void parseline(void)
{
	char *to;
	char *from;
	struct rule *r;
	char *p;

	if (expanded[0] == ' ') {
		interpcmd(NULL);
		return;
	}
	if (expanded[0] == '.' && expanded[1] != '.' && expanded[1] != '/' && expanded[1] != '\\') {
		from = expanded + 1;
		for (p = from; *p != '.' && *p; p++)
			;
		if (*p == 0) {
			if (keyword(from, p))
				return;
			goto bad;
		}
		*p++ = 0;
		if (keyword(from, p))
			return;
		to = p;
		for (; *p != ':' && *p; p++)
			;
		if (*p == 0)
			goto bad;
		*p++ = 0;
		for (; *p == ' '; p++)
			;
		if (*p) {
		bad:
			error(cmdsyntaxmsg);
			return;
		}
		for (p = from; *p != ' ' && *p; p++)
			;
		*p = 0;
		for (p = to; *p != ' ' && *p; p++)
			;
		*p = 0;
		r = definerule(defineext(strsave(to)), defineext(strsave(from)));
		r->cmds = getcmds();
		return;
	}
	parsetarget();
}

/* the switch .NAME or .NONAME (.PATH.ext = dir, .AUTODEPEND, .SILENT, .SWAP, .IGNORE, .KEEP): 0 when
 * name is none of them. The names must be in capitals */
int pascal keyword(char *name, char *value)
{
	char *p;
	char *dir;
	char *mac;
	register int on;

	on = 1;
	if (strncmp(name, "NO", 2) == 0) {
		on = 0;
		name += 2;
	}
	if (strcmp(name, "PATH") == 0) {
		if (!on)
			return 0;
		p = value;
		for (; *value != '=' && *value; value++)
			;
		if (*value == 0)
			goto bad;
		*value++ = 0;
		for (; *value == ' ' && *value; value++)
			;
		if (*value == 0) {
		bad:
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
		strcpy(mac, ".PATH.");
		strcat(mac, p);
		define(mac, dir);
		return 1;
	}
	if (strcmp(name, "AUTODEPEND") == 0) {
		autodep = on;
		return 1;
	}
	if (strcmp(name, "SILENT") == 0) {
		silent = on;
		return 1;
	}
	if (strcmp(name, "SWAP") == 0) {
		swap = on;
		return 1;
	}
	if (strcmp(name, "IGNORE") == 0) {
		noexec = on;	/* bug: .IGNORE sets the -n flag, not -i's */
		return 1;
	}
	if (strcmp(name, "KEEP") == 0) {
		keeptemp = on;
		return 1;
	}
	return 0;
}

void parsetarget(void)	/* a line name = value, which defines a macro, or a target line (parsedep()) */
{
	char *name;
	char *p;

	for (p = expanded; *p; p++) {
		if (*p == '=' || *p == ' ')
			break;
		if (*p == ':' && (p[1] == ' ' || p[1] == 0))
			break;
	}
	if (p - expanded == 0) {
		error(cmdsyntaxmsg);
		return;
	}
	for (; *p == ' '; p++)
		;
	if (*p == '=') {
		name = expanded;
		*p = 0;
		if (p[-1] == ' ')
			p[-1] = 0;
		if (p[1] == ' ')
			p++;
		define(name, p + 1);
	} else
		parsedep(expanded);
}

/* a line with a target. "a b : c" goes through this once for each target; they share its dependencies and
   commands */
struct file *pascal parsedep(char *line)
{
	char *dep;
	struct file *t;
	struct file *sub;
	char *path;
	char *p;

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
	if (*p != ':') {
		path = dirpart(line);
		t = definefile(strsave(line), strsave(path));
		if (t->cmds || t->deps)
			error(redefmsg, line);
		sub = parsedep(p);
		if (sub == NULL)
			return NULL;
		t->cmds = sub->cmds;
		t->deps = sub->deps;
		return sub;
	}
	*p++ = 0;
	path = dirpart(line);
	t = definefile(strsave(line), strsave(path));
	if (t->cmds || t->deps)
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
			path = dirpart(dep);
			adddep(t, strsave(dep), strsave(path));
		} while (*p);
	t->cmds = getcmds();
	return t;
}

/* the indented lines after a target or a rule, and the directives between them */
struct cmd *getcmds(void)
{
	char ch;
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
		if (c == '!')
			goto bang;
		if (!isblank(c))
			break;
		c = nextch();
		outputp = expanded;
		if (c == '!') {
		bang:
			directive();
			continue;
		}
		if (c == -1)
			break;
		if (c == '\n')
			continue;
		outputp = expanded;
		expanded[0] = 0;
		inl = NULL;
		while (c != -1 && c != '\n') {
			put(c);
			c = nextch();
			if (c == '<') {
				if ((ch = nextch()) == '<') {
					put('<');
					goto inline;
				}
				unget(ch);
				(void)0;	/* match: keeps this unget() call apart from the one below */
			} else if (c == '&') {
				if ((ch = nextch()) == '&') {
				inline:
					inl = getinline(inl);
					c = nextch();
				} else
					unget(ch);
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

int pascal isblank(int c)	/* 1 for a space or a tab */
{
	if (c == ' ' || c == '\t')
		return 1;
	return 0;
}

char *tempname(void)	/* the next in-line file name, MAKE0000.$$$ and up */
{
	tmpname[4] = tmpnum / 1000 % 10 + '0';
	tmpname[5] = tmpnum / 100 % 10 + '0';
	tmpname[6] = tmpnum / 10 % 10 + '0';
	tmpname[7] = tmpnum % 10 + '0';
	tmpnum++;
	return strsave(tmpname);
}

/* an in-line file, up to the line that starts with its delimiter; puts its name in the command and it in front
   of list */
struct inl *pascal getinline(struct inl *list)
{
	struct line *ln;
	struct inl *n;
	struct line *last;
	char *save;
	char term;
	char c;

	last = NULL;
	save = outputp;
	c = 0;
	n = (struct inl *)alloc(sizeof *n);
	n->name = tempname();
	n->lines = NULL;
	if ((term = nextch()) == '\n')
		fatal(notermmsg);
	while (c != '\n')
		c = nextch();
	for (c = nextch(); c != term; c = nextch()) {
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
		outputp = save;
		*outputp = 0;
	}
	for (save = n->name; *save; save++)
		put(*save);
	n->next = list;
	return n;
}

/* the line in expanded as a command, after prev */
struct cmd *pascal interpcmd(struct cmd *prev)
{
	char *p;
	char *cmd;

	for (p = expanded; *p == ' '; p++)
		;
	cmd = p;
	cmd = strsave(cmd);
	return newcmd(prev, cmd, NULL);
}

void directive(void)	/* reads a ! line's directive and carries it out */
{
	register int c;

	c = parsedirective();
	switch (dirtype) {
	case D_NONE:
		skiprest(c);
		break;
	case D_INCLUDE:
		doinclude(c);
		break;
	case D_IF:
		doif(c);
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
	register int c;

	c = skipblanks(' ');
	if (c == '\n') {
		dirtype = D_NONE;
		return c;
	}
	for (p = macroname; isalpha(c); c = nextch())
		*p++ = c;
	*p = 0;
	c = skipblanks(c);
	if (strcmp("include", macroname) == 0)
		dirtype = D_INCLUDE;
	else if (strcmp("undef", macroname) == 0)
		dirtype = D_UNDEF;
	else if (strcmp("elif", macroname) == 0)
		dirtype = D_ELIF;
	else if (strcmp("if", macroname) == 0)
		dirtype = D_IF;
	else if (strcmp("endif", macroname) == 0)
		dirtype = D_ENDIF;
	else if (strcmp("else", macroname) == 0)
		dirtype = D_ELSE;
	else if (strcmp("error", macroname) == 0)
		dirtype = D_ERROR;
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

	for (p = expanded; c != -1 && c != '\n'; c = nextch())
		*p++ = c;
	*p = 0;
	fatal(errdirmsg, expanded);
}

/* !include "file" or <file>: looks in the current directory and then the -I directories, reads it with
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
	end = name + strlen(name) - 1;
	if (*name != '"' && *name != '<') {
		error(badincmsg);
		return;
	}
	if (*name == '"' && *end != '"' || *name == '<' && *end != '>') {
		error(noendmsg);
		return;
	}
	*end = 0;
	name++;
	if (strlen(name) >= 512) {
		error(longnamemsg);
		return;
	}
	strcpy(macroname, name);
	savefile = infile;
	pos = tellin();
	closein();
	found = openfile(macroname);
	for (dir = incdirs; dir && !found; dir = dir->next) {
		strcpy(expanded, dir->dir);
		strcat(expanded, macroname);
		found = openfile(expanded);
	}
	if (!found)
		error(noincmsg, macroname);
	else {
		name = alloc(strlen(macroname) + 1);
		strcpy(name, macroname);
		process(name);
	}
	infile = savefile;
	openat(infile, pos);
}

char *trimline(void)	/* expanded without its leading and trailing blanks */
{
	char *p;

	for (p = expanded + strlen(expanded) - 1; p > expanded && *p == ' '; p--)
		;
	if (p > expanded || *p != ' ')
		p[1] = 0;
	else
		*p = 0;
	for (p = expanded; *p == ' '; p++)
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
	undefine(macroname);
}

/* opens an !if block with the given state, for the line before lineno */
void pascal pushif(int state)
{
	struct ifent *e;

	e = (struct ifent *)alloc(sizeof *e);
	e->next = ifstack;
	e->state = state;
	e->line = lineno - 1;
	ifstack = e;
}

void pascal doif(int c)	/* !if: when false, skips to the !else, the first true !elif or the !endif */
{
	if (ifexpand(c) && ifexpr(expanded))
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

/* !elif after a taken part: skips the rest of the block to the !endif */
void pascal doelif(int c)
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

/* reads a name into macroname, keeping maxname characters: the character after it */
int pascal getname(int c)
{
	register char *p;	/* match: register makes the test below load p before comparing */

	for (p = macroname; isalpha(c) || isdigit(c) || c == '_' || c == '$'; c = nextch())
		if (p < macroname + maxname)
			*p++ = c;
	*p = 0;
	return c;
}

char *pascal alloc(unsigned n)	/* memory, never freed; ends MAKE when it runs out */
{
	char *p;

	p = sbrk(n);
	if ((int)p == -1)	/* the offset of sbrk()'s (void *)-1 */
		fatal(nomemmsg);
	return p;
}

/* for name<dir>: cuts name at the <: the directory with a \ at its end, or "" when there is none */
char *pascal dirpart(char *name)
{
	char *end;
	char *p;

	if (*name == 0)
		return "";
	end = name + strlen(name) - 1;
	if (*end != '>')
		return "";
	for (p = end - 1; p + 1 >= name + 1; p--)
		if (*p == '<') {
			if (end[-1] == ':' || end[-1] == '\\' || end[-1] == '/')
				*end = 0;
			else
				*end = '\\';
			*p = 0;
			return p + 1;
		}
	return "";
}
