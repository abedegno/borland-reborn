/* target: TABLES */
/* opts: -mc -O -Z -d -a -y */
/* TABLES.C: the tables that the makefile fills. Macros are a hash table of 1000 chains (define(),
 * undefine(), isdef(), findmacro()); targets and dependencies one list of files (definefile()),
 * extensions another, each with the rules that make files of that extension. The -I directories
 * are a list, too. */
#include <string.h>
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>

#include "MAKE.H"

int pascal hash(char *s);
int pascal namecmp(char *a, char *b);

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
