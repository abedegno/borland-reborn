/* target: BUILD */
/* opts: -mc -O -Z -d -a -y */
/* BUILD.C: bringing a target up to date. make() checks the dependency graph for cycles
 * (checkcirc()) and calls update(), which makes each dependency first, takes the newest
 * date among them, and runs the target's commands, or the commands of the first implicit
 * rule whose source file exists, when the target is older or does not exist. With
 * .AUTODEPEND an object file also counts as out of date when a file its dependency records
 * name has changed (depcheck()). docmds() runs the commands: it writes their && in-line
 * files, expands macros, and runs each command or adds it to a { } batch. */
#include <dos.h>
#include <dir.h>
#include <io.h>
#include <ctype.h>
#include <string.h>
#include <stdlib.h>
#include <mem.h>

#include "MAKE.H"

#define MAXARGS		127		/* characters of arguments that DOS passes to a program */
#define ANYCODE		0x7FFF		/* a cutoff that no exit code is above: errors do not count */

/* object records, for depcheck() */
#define MAXREC		128		/* bytes of a record that are kept */
#define THEADR		0x80
#define COMENT		0x88
#define DEPENDENCY	0xE9		/* the class of a COMENT with a source file and its date */

/* a { } batch: commands that share the text around their braces run as one command, with
 * the parts between the braces gathered at batchend */
char batchbuf[MAXARGS + 1] = "";
char *batchend = NULL;
char *lbrace = NULL;
char *rbrace = NULL;
int timeshown = 0;		/* showtime() has shown a file */

int moredeps;			/* docmds(): $** or $? has another file for the & command */
int nomoredeps;			/* docmds(): it had none left, so there is nothing to run */
int byrule;			/* the target's commands are an implicit rule's */
int expanddeps;			/* $** and $? are expanded now, else left in the command */
struct file *wantfile;		/* -q: the target asked for */
int ampersand;			/* & before a command: run it once for each dependent */
int makinginl;			/* writeinline() is at work */
struct file *targetfile;		/* what docmds() makes, for the macros */

void pascal showtime(struct file *f);
void pascal writeinline(struct inl *list, char *path);
void pascal delinline(struct inl *list);
int pascal runcmd(char *cmd, int quiet);
int pascal batch(char *cmd, int *cutoff, int quiet);
char *pascal cmdprefix(char *cmd, int *cutoff, int *quiet, int *foreach);
void pascal docmds(char *src, struct cmd *cmds, char *name, int precious);
char *pascal srcname(struct file *f, char *path, struct rule *r);
unsigned long pascal tryrule(struct file *f, char *path, struct rule *r);
unsigned long pascal depcheck(char *name);
int pascal readrec(int fd, unsigned char *rec);
void pascal findpath(struct file *f);
void pascal checkcirc(struct file *f);

/* brings f up to date; returns its date and time (0 when it does not exist, which is an
 * error at depth 0: nothing says how to make it) */
unsigned long pascal update(struct file *f, int depth)
{
	unsigned long t;
	unsigned long newest;
	unsigned long deptime;
	struct dep *d;
	struct rule *r;

	if (showtimes)
		showtime(f);
	if (f->state == 1)
		return 0;
	if (debug)
		msg("make( %s )\n", f->name);
	if (f->time)
		return f->time;
	if (f->deps) {
		newest = 0;
		f->state = 1;
		for (d = f->deps; d; d = d->next) {
			if (d->file == f)
				break;
#ifdef PROTMODE
			checkbreak();
#endif
			t = update(d->file, 0);
			if (t > newest) {
				if (debug)
					msg("%s is newest\n", d->file->name);
				newest = t;
			}
		}
		f->state = 0;
	} else if (f->cmds)
		newest = now();
	else
		newest = 0;
	if (f->cmds) {
		t = f->time ? f->time : getage(f->name);
		if (autodep && newest <= t && strcmp(f->ext->name, "obj") == 0) {
			deptime = depcheck(f->name);
			if (deptime > newest)
				newest = deptime;
		}
		if (newest > t || t && buildall) {
			if (query)
				quit(1);
			targetfile = f;
			byrule = 0;
			docmds(f->name, f->cmds, f->name, f->precious);
			return f->time = now();
		}
		return f->time = t;
	}
	if (f->ext) {
		f->state = 1;
		for (r = f->ext->rules; r; r = r->next) {
			t = tryrule(f, f->path, r);
			if (t == 0)
				continue;
			if (t > newest)
				newest = t;
			t = f->time ? f->time : getage(f->name);
			if (debug)
				msg("aging %s %lx ? %lx\n", f->name, t, newest);
			if (autodep && newest <= t && strcmp(f->ext->name, "obj") == 0) {
				deptime = depcheck(f->name);
				if (deptime > newest)
					newest = deptime;
			}
			if (newest > t || t && buildall) {
				if (query)
					quit(1);
				if (debug)
					msg("rebuilding %s\n", f->name);
				targetfile = f;
				byrule = 1;
				docmds(srcname(f, f->path, r), r->cmds, f->name, f->precious);
				f->state = 0;
				return f->time = now();
			}
			f->state = 0;
			return f->time = t;
		}
		f->state = 0;
	}
	t = f->time ? f->time : getage(f->name);
	if (t == 0) {
		if (f->deps)
			return now();
		if (depth == 0)
			fatal(nohowmsg, f->name);
		else
			return 0;
	}
	return f->time = t;
}

/* writes a command's in-line files, expanding macros, with \r\n line ends */
void pascal writeinline(struct inl *list, char *path)
{
	struct line *l;
	register int n;
	register int fd;

	makinginl = 1;
	for (; list; list = list->next) {
		if ((fd = _creat(list->name, 0)) == -1) {
			msg("Fatal:  Could not create temporary file '%s'\n", list->name);
			quit(1);
		}
		for (l = list->lines, expanddeps = 1; l; l = l->next) {
			expandcmd(l->text, path);
			n = strlen(expbuf);
			if (expbuf[n - 1] == '\n') {
				expbuf[n - 1] = '\r';
				expbuf[n] = '\n';
				n++;
				expbuf[n] = 0;
			}
			_write(fd, expbuf, n);
		}
		_close(fd);
	}
	makinginl = 0;
}

/* deletes the in-line files of a command, but not the named ones to keep */
void pascal delinline(struct inl *list)
{
	while (list) {
		if (list->named) {
			if (!list->keep) {
				unlink(list->name);
				list = list->next;
			} else
				list = list->next;
		} else {
			unlink(list->name);
			list = list->next;
		}
	}
}

/* runs one command, showing it unless quiet; its exit code */
int pascal runcmd(char *cmd, int quiet)
{
	char *p;
	char *end;
	char *name;

	if (noexec) {
		msg("\t%s\r\n", cmd);
		return 0;
	}
	p = cmd;
	name = p;
	for (p = name; *p && *p != ' '; p++)
		;
	end = p;
	for (; *p == ' '; p++)
		;
	if (!quiet)
		msg("\t%s\r\n", cmd);
	*end = 0;
	if (strlen(p) > MAXARGS)
		fatal(toolongmsg);
	return execute(name, p);
}

/* adds cmd to the { } batch, running the batch first when cmd does not belong to it;
 * -1 when cmd has no braces, or is too long, and must run by itself */
int pascal batch(char *cmd, int *cutoff, register int quiet)
{
	register int rc;

	if ((lbrace = strchr(cmd, '{')) == NULL || (rbrace = strchr(cmd, '}')) == NULL || rbrace <= lbrace
	    || strlen(cmd) > MAXARGS + 1) {
		if (strlen(cmd) > MAXARGS + 1 && lbrace && rbrace) {
			*lbrace = ' ';
			*rbrace = ' ';
		}
		if (batchbuf[0]) {
			rc = runcmd(batchbuf, quiet);
			batchbuf[0] = 0;
			batchend = NULL;
			if (rc < 0 || *cutoff < rc)
				return rc;
			return -1;
		}
		return -1;
	}
	*lbrace++ = 0;
	*rbrace++ = 0;
	if (strlen(lbrace) + strlen(batchbuf) + 1 > MAXARGS + 1) {
		rc = runcmd(batchbuf, quiet);
		batchbuf[0] = 0;
		batchend = NULL;
		if (rc < 0 || *cutoff < rc)
			return rc;
	}
	if (batchbuf[0] == 0) {
		strcpy(batchbuf, cmd);
		batchend = batchbuf + strlen(batchbuf);
		strcat(batchbuf, rbrace);
	} else if ((strncmp(batchbuf, cmd, strlen(cmd)) || strncmp(batchend, rbrace, strlen(batchend))) && batchbuf[0]) {
		rc = runcmd(batchbuf, quiet);
		if (rc < 0 || *cutoff < rc)
			return rc;
		strcpy(batchbuf, cmd);
		strcat(batchbuf, lbrace);
		strcat(batchbuf, rbrace);
		rc = runcmd(batchbuf, quiet);
		batchbuf[0] = 0;
		batchend = NULL;
		return rc;
	}
	rc = strlen(lbrace);
	memmove(batchend + rc, batchend, strlen(batchend) + 1);
	strncpy(batchend, lbrace, rc);
	batchend = batchend + rc;
	return 0;
}

/* what stands before a command: @ keeps it from being shown, & runs it for each dependent, -n lets
 * exit codes up to n pass, and - alone or -i any exit code; returns the command after them */
char *pascal cmdprefix(char *cmd, int *cutoff, int *quiet, int *foreach)
{
	char *p;
	register int done;

	p = cmd;
	done = 0;
	*quiet = silent;
	*cutoff = 0;
	*foreach = 0;
	while (!done) {
		while (*p == ' ')
			p++;
		switch (*p) {
		case '@':
			p++;
			*quiet = 1;
			break;
		case '&':
			p++;
			*foreach = 1;
			break;
		case '-':
			p++;
			if (isdigit(*p))
				while (isdigit(*p)) {
					*cutoff = *cutoff * 10 + *p - '0';
					p++;
				}
			else
				*cutoff = ANYCODE;
			break;
		default:
			done = 1;
		}
	}
	if (ignore)
		*cutoff = ANYCODE;
	while (*p == ' ')
		p++;
	return p;
}

/* runs a target's commands, with src for $* and the like; a failing command deletes the
 * target, unless it is precious, and ends MAKE */
void pascal docmds(char *src, struct cmd *cmds, char *name, int precious)
{
	char *p;
	int quiet;
	int cutoff;
	char *copy;
	char path[80];
	register int rc;
	register int direct;

	p = expbuf;
	strcpy(path, src);
	do {
		cutoff = 0;
		direct = 0;
		copy = NULL;
		if (!noexec || keeptemp)
			writeinline(cmds->inl, path);
		ampersand = 0;
		expanddeps = 0;
		expandcmd(cmds->text, path);
		p = cmdprefix(expbuf, &cutoff, &quiet, &ampersand);
		copy = malloc(MAXLINE);
		strcpy(copy, expbuf);
		p = copy + (p - expbuf);
		expanddeps = 1;
		nomoredeps = 0;
		do {
			moredeps = 0;
			nomoredeps = 0;
			expandcmd(p, path);
			if (!nomoredeps) {
				if ((rc = batch(expbuf, &cutoff, quiet)) == -1) {
					rc = runcmd(expbuf, quiet);
					direct = 1;
				}
				if (!keeptemp)
					delinline(cmds->inl);
				if (debug)
					msg("exit code = %d cutoff = %d\n", rc, cutoff);
				if (rc < 0 || rc > cutoff) {
					if (direct && !precious) {
						unlink(name);
						msg("\n** error %d ** deleting %s\n", rc, name);
					}
					quit(1);
				}
			}
		} while (ampersand && moredeps);
		if (copy)
			free(copy);
	} while ((cmds = cmds->next) != NULL);
}

/* the source of target f for the rule r, in macname */
char *pascal srcname(struct file *f, char *path, struct rule *r)
{
	char name[MAXFILE];
	char drive[MAXDRIVE];
	char dir[MAXDIR];

	fnsplit(f->name, drive, dir, name, NULL);
	if (*path)
		fnmerge(macname, "", path, name, ".");
	else if (*r->frompath)
		fnmerge(macname, "", r->frompath, name, ".");
	else if (r->from->path)
		fnmerge(macname, "", r->from->path, name, ".");
	else if (f->pathed)
		fnmerge(macname, drive, NULL, name, ".");
	else
		fnmerge(macname, drive, dir, name, ".");
	strcat(macname, r->from->name);
	return macname;
}

/* makes the source of f for the rule r: its date, 0 when it cannot be had or when the rule is for
 * targets of another directory */
unsigned long pascal tryrule(struct file *f, char *path, struct rule *r)
{
	unsigned long t;

	if (*r->topath && strncmp(r->topath, f->name, strlen(r->topath)))
		return 0;
	t = update(definefile(strsave(srcname(f, path, r)), nullstr, nullstr, 0), 1);
	return t;
}

/* .AUTODEPEND: -1 when a file named in the object file's dependency records (OMF comment
 * class E9h) has another date than the one recorded, else 0 */
unsigned long pascal depcheck(char *name)
{
	int type;
	unsigned long t;
	unsigned char rec[MAXREC];
	char fname[80];
	int state;
	register int fd;

	state = -1;
	fd = _open(name, 0);
	if (fd < 0)
		return 0;
	type = readrec(fd, rec);
	if (type != THEADR)
		goto done;
	while ((type = readrec(fd, rec)) == COMENT || state == 1) {
		if (type == COMENT && rec[4] == DEPENDENCY) {
			if (rec[1] == 3) {
				if (state != -1)
					break;
				state = 1;
			} else {
				if (state == -1)
					state = 0;
				memmove(fname, rec + 10, rec[9]);
				fname[rec[9]] = 0;
				t = getage(fname);
				if (t != *(unsigned long *)(rec + 5)) {
					_close(fd);
					return -1;
				}
			}
		}
	}
done:
	_close(fd);
	return 0;
}

/* the next OMF record of fd into rec (at most 128 bytes are kept); its type, or 0 */
int pascal readrec(register int fd, unsigned char *rec)
{
	register int len;

	if (_read(fd, rec, 3) != 3)
		return 0;
	len = *(int *)(rec + 1);
	if (len > MAXREC - 3) {
		if (_read(fd, rec + 3, MAXREC - 3) != MAXREC - 3)
			return 0;
		if (lseek(fd, (long)(len - (MAXREC - 3)), SEEK_CUR) < 0)
			return 0;
		return rec[0];
	}
	if (_read(fd, rec + 3, len) != len)
		return 0;
	return rec[0];
}

/* finds a file without a directory: in its extension's .path. directory, or in the first
 * directory of its own list that has it */
void pascal findpath(struct file *f)
{
	char drive[MAXDRIVE];
	char name[MAXFILE];
	char ext[MAXEXT];
	char *oldname;
	char *end;
	char *start;
	unsigned long t;
	char dir[MAXDIR];
	char path[MAXPATH];

	oldname = f->name;
	fnsplit(f->name, drive, dir, name, ext);
	if (!dir[0]) {
		if (f->ext && f->ext->path) {
			fnmerge(path, drive, f->ext->path, name, ext);
			f->name = strsave(path);
			f->pathed = 1;
			return;
		}
		f->pathed = 0;
		if (*f->searchpath)
			for (start = f->searchpath;; start = end) {
				for (end = start; *end != ';' && *end; end++)
					;
				if (*end)
					*end++ = 0;
				fnmerge(path, drive, start, name, ext);
				f->name = path;
				t = f->time ? f->time : getage(f->name);
				if (t) {
					f->name = strsave(path);
					break;
				}
				if (*end == 0) {
					f->name = oldname;
					break;
				}
			}
	}
	f->pathed = 0;
}

/* reports a cycle in the dependencies below f, printing the chain */
void pascal checkcirc(struct file *f)
{
	struct dep *d;

	if (f->state != 0) {
		if (f->state != 3) {
			error(circmsg);
			msg("  %s", f->name);
			f->state = 3;
			d = f->deps;
			for (;;) {
				for (; d && !d->file->state; d = d->next)
					;
				if (d == NULL)
					return;
				msg(" -> %s", d->file->name);
				if (d->file->state == 3)
					break;
				d = d->file->deps;
				(void)0;	/* match: keeps this assignment apart from the ones above */
			}
			msg("\n");
		}
	} else {
		f->state = 1;
		findpath(f);
		for (d = f->deps; d; d = d->next)
			checkcirc(d->file);
		if (f->state != 3)
			f->state = 0;
	}
}

/* makes f: checks for cycles, brings it up to date and runs what is left of a { } batch */
unsigned long pascal make(struct file *f, int depth)
{
	int cutoff;
	unsigned long t;

	cutoff = 0;
	if (f == NULL)
		return 0;
	checkcirc(f);
	if (query)
		wantfile = f;
	t = update(f, depth);
	batch(" ", &cutoff, silent);
	return t;
}

/* -m: a file's name and date, in columns; dependents are indented */
void pascal showtime(struct file *f)
{
	register int n;
	register int i;

	if (!timeshown)
		n = 25 - strlen(f->name);
	else
		n = 23 - strlen(f->name);
	if (f->deps == NULL) {
		msg("  ");
		n -= 2;
	}
	strcpy(macname, filetime(f->name));
	if (!timeshown) {
		msg("  %s", f->name);
		timeshown = 1;
	} else
		msg("    %s", f->name);
	for (i = 0; i < n; i++)
		msg(" ");
	msg("%s\n", macname[0] ? macname : "does not exist");
}
