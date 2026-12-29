/* target: TABLES */
/* opts: -mc -O -Z -d -a */
/* TABLES.C: the tables the makefile builds. Macros are a hash table of 1000 chains (define(),
 * undefine(), isdef(), findmacro()); targets and dependencies one list of files (definefile());
 * allexts another, each with the rules that make files of that extension.
 *
 * MAKE 3.5 has these functions in MAIN.C. That 3.0 had them in a file of their own shows in the
 * order of MAKE.EXE's relocations: the call of long multiplication in hash() comes before the
 * pointer in MAIN.C's data, and Turbo C 2.01 writes a file's data before its code. */
#include <dos.h>
#include <dir.h>
#include <string.h>
#include <alloc.h>
#include <ctype.h>

#include "MAKE.H"

#define CHAINS		1000		/* in the hash table of the macros */

struct ext *allexts;		/* every extension, with its rules */
struct macro *macros[CHAINS];	/* the macro table, by hash() */
struct ext *lastext;
struct file *filechain;		/* every target and dependency, in the order first named */
struct file *endfile;
struct incdir *incdirs;

char *pascal pathdup(char *s);
int pascal hash(char *s);
int pascal namecmp(char *a, char *b);

/* a new macro, in place of an older one with this name */
struct macro *pascal define(char *name, char *value)
{
	struct macro *m;
	register int h;

	h = hash(name);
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
	d->dir = pathdup(dir);
	d->next = incdirs;
	incdirs = d;
}

int pascal isdef(char *name)	/* 1 when name is a macro */
{
	struct macro *m;

	for (m = macros[hash(name)]; m; m = m->next)
		if (namecmp(m->name, name))
			return 1;
	return 0;
}

/* the macro with the name in macroname; NULL also when it is being expanded */
struct macro *findmacro(void)
{
	struct macro *m;

	for (m = macros[hash(macroname)]; m; m = m->next)
		if (namecmp(m->name, macroname)) {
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

/* the target or dependency with this name and path, a new one when there is none yet */
struct file *pascal definefile(char *name, char *path)
{
	struct file *f;
	char *p;

	lower(name);
	lower(path);
	for (f = filechain; f; f = f->next)
		if (strcmp(f->name, name) == 0 && (*path == 0 || *f->path == 0 || strcmp(f->path, path) == 0)) {
			if (*f->path == 0)
				f->path = path;
			return f;
		}
	f = (struct file *)alloc(sizeof *f);
	f->name = name;
	f->path = path;
	f->cmds = NULL;
	f->deps = NULL;
	f->next = NULL;
	f->made = 0;
	f->time = 0;
	f->state = 0;
	for (p = name + strlen(name) - 1; p >= name; p--) {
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
		endfile->next = f;
	else
		filechain = f;
	endfile = f;
	return f;
}

/* the rule that makes a file of extension to from one of extension from, a new one if need be */
struct rule *pascal definerule(struct ext *to, struct ext *from)
{
	struct rule *r;
	struct rule *prev;

	prev = NULL;
	for (r = to->rules; r; r = r->next) {
		if (r->from == from)
			return r;
		prev = r;
	}
	r = (struct rule *)alloc(sizeof *r);
	r->cmds = NULL;
	r->from = from;
	r->next = NULL;
	if (prev)
		prev->next = r;
	else
		to->rules = r;
	return r;
}

/* the extension with this name, a new one if need be */
struct ext *pascal defineext(char *name)
{
	struct ext *e;

	lower(name);
	for (e = allexts; e; e = e->next)
		if (strcmp(e->name, name) == 0)
			return e;
	if (e == NULL) {
		e = (struct ext *)alloc(sizeof *e);
		e->name = name;
		e->next = NULL;
		e->rules = NULL;
		e->path = NULL;
		if (allexts)
			lastext->next = e;
		else
			allexts = e;
		lastext = e;
	}
	return e;
}

/* adds a dependency on name to target t, once */
void pascal adddep(struct file *t, char *name, char *path)
{
	struct dep *d;
	struct dep *prev;
	struct file *f;

	f = definefile(name, path);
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

void pascal lower(char *s)	/* a name to lower case, in place */
{
	for (; *s; s++)
		*s = tolower(*s);
}

/* .PATH.ext: gives extension e its directory, in lower case */
void pascal setpath(struct ext *e, char *path)
{
	lower(path);
	e->path = path;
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
