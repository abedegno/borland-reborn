/* target: EXEC */
/* opts: -mc -O -Z -d -a */
/* EXEC.C: running one command. pathfind() looks for the program as DOS would, in the
 * current directory and then the PATH, as .COM, .EXE or .BAT; DOS's own commands
 * (dosnames) and batch files go through COMMAND.COM /c, the rest straight to spawnve() or,
 * with -S, swapspawn() (SPAWN.C), after execute() has taken out < and > redirections. Also
 * getage() and now(), the file times that BUILD.C compares, and importenv(), which makes
 * every environment variable a macro. */
#include <stdio.h>
#include <dos.h>
#include <dir.h>
#include <io.h>
#include <fcntl.h>
#include <stdlib.h>
#include <string.h>
#include <process.h>
#include <mem.h>
#include "MAKE.H"

char cmdbuf[128];		/* /c and the command, for COMMAND.COM */
int isshell;			/* findexec(): run it through COMMAND.COM */
char pathname[80];		/* the program found */

int pascal findexec(char *name);
void pascal catarg(int max, char *dst, char *src);

/* a file's date and time as one number to compare (date high, time low), 0 if absent */
unsigned long pascal getage(char *name)
{
	struct ffblk ff;

	if (findfirst(name, &ff, 0) < 0)
		return 0;
	return ((long)ff.ff_fdate << 16) + ff.ff_ftime;
}

/* the date and time now, as getage() gives them */
unsigned long now(void)
{
	struct ftime ft;
	struct date d;
	struct time t;

	getdate(&d);
	gettime(&t);
	ft.ft_tsec = t.ti_sec >> 1;
	ft.ft_min = t.ti_min;
	ft.ft_hour = t.ti_hour;
	ft.ft_day = d.da_day;
	ft.ft_month = d.da_mon;
	ft.ft_year = d.da_year - 1980;
	return *(unsigned long *)&ft;
}

/* runs one command with its arguments, through COMMAND.COM when it must, with < > >> redirections: its
 * exit code (ends MAKE when the high byte is 1 or 2, probably ^C or a critical error) */
int pascal execute(char *cmd, char *args)
{
	char *prog;
	char *argv[3];
	char *p;
	int infd;
	int outfd;
	register int status;
	register int quote;

	infd = -1;
	outfd = -1;
	isshell = 0;
	prog = pathfind(cmd);
	if (isshell) {
		prog = getenv("COMSPEC");
		cmdbuf[0] = getswitchar();
		cmdbuf[1] = 'c';
		cmdbuf[2] = ' ';
		cmdbuf[3] = 0;
		catarg(sizeof cmdbuf, cmdbuf, cmd);
		catarg(sizeof cmdbuf, cmdbuf, " ");
		catarg(sizeof cmdbuf, cmdbuf, args);
		args = cmdbuf;
	} else {
		p = args;
		while (*p && prog) {
			for (quote = 0; ((*p != '<' && *p != '>') || quote) && *p; p++)
				if (*p == '"')
					quote = !quote;
			if (*p == '<') {
				char save;
				char *fname;

				*p = 0;
				while (*++p == ' ' || *p == '\t')
					;
				fname = p;
				while (*++p && *p != '\n' && *p != ' ' && *p != '>')
					;
				save = *p;
				*p = 0;
				if ((infd = redirect(fname, 0, O_RDONLY)) < 0)
					fatal(redirmsg);
				*p = save;
			} else if (*p == '>') {
				char save;
				int mode;
				char *fname;

				/* bug: >> has no O_CREAT, so it fails when the file does not exist, except
				 * for a command that COMMAND.COM runs and redirects itself */
				mode = O_WRONLY | O_CREAT | O_TRUNC;
				*p = 0;
				if (p[1] == '>') {
					mode = O_WRONLY | O_APPEND;
					p++;
				}
				while (*++p == ' ' || *p == '\t')
					;
				fname = p;
				while (*++p && *p != '\n' && *p != ' ' && *p != '>')
					;
				save = *p;
				*p = 0;
				if ((outfd = redirect(fname, 1, mode)) < 0)
					fatal(redirmsg);
				*p = save;
			}
		}
	}
	if (prog == NULL)
		fatal(execmsg, cmd);
	argv[0] = prog;
	argv[1] = args;
	argv[2] = NULL;
	if (swap)
		status = swapspawn(prog, args);
	else
		status = spawnve(P_WAIT, prog, argv, myenv);
	unredirect(outfd, 1);
	unredirect(infd, 0);
	if (status == -1)
		fatal(execmsg, cmd);
	/* Ctrl-Break or a critical error ended the command: end MAKE too */
	if ((status & 0xFF00) == 0x100 || (status & 0xFF00) == 0x200)
		_exit(1);
	return status;
}

/* finds the program name as DOS would (see findexec()), here and then in each PATH directory: the path
 * in pathname, or NULL */
char *pascal pathfind(char *name)
{
	register char *p;	/* match: a far pointer gets no register, but the code differs */
	register char *env;

	strcpy(pathname, name);
	if (findexec(pathname))
		goto found;
	env = getenv("PATH");
	if (env == NULL)
		return NULL;
	do {
		for (p = env; *p && *p != ';'; p++)
			;
		movmem(env, pathname, p - env);
		pathname[p - env] = 0;
		env = p + 1;
		p = pathname + strlen(pathname) - 1;
		if (p > pathname && *p != ':' && *p != '/' && *p != '\\')
			catarg(64, pathname, "\\");
		catarg(79, pathname, name);
		if (findexec(pathname))
			goto found;
	} while (*env);
	return NULL;
found:
	return pathname;
}

char *dosnames[28] = {
	"break", "cd", "chdir", "cls", "copy", "ctty", "date", "del",
	"dir", "echo", "erase", "for", "if", "md", "mkdir", "path",
	"prompt", "rd", "rem", "ren", "rename", "rmdir", "set", "time",
	"type", "ver", "verify", "vol"
};

/* compares a name with a dosnames entry for bsearch(), ignoring case */
int cmpname(const void *key, const void *elem)
{
	return stricmp((char *)key, *(char **)elem);
}

/* 1 when name exists as given (with an extension), is a DOS command, or exists as .COM, .EXE or .BAT
 * (the extension is left on for .COM and .EXE): sets isshell for DOS commands and batch files */
int pascal findexec(char *name)
{
	char *p;

	for (p = name + strlen(name) - 1; p + 1 >= name + 1 && *p != '.'; p--)
		if (*p == '\\' || *p == '/')
			break;
	if (*p == '.')
		return _chmod(name, 0, 0) != -1;
	if (bsearch(name, dosnames, 28, sizeof(char *), cmpname)) {
		isshell = 1;
		return 1;
	}
	p = name + strlen(name);
	strcpy(p, ".com");
	if (_chmod(name, 0, 0) != -1)
		return 1;
	strcpy(p, ".exe");
	if (_chmod(name, 0, 0) != -1)
		return 1;
	strcpy(p, ".bat");
	if (_chmod(name, 0, 0) != -1) {
		isshell = 1;
		*p = 0;
		return 1;
	}
	*p = 0;
	return 0;
}

void importenv(void)	/* defines every environment variable (NAME=value) as a macro */
{
	char **e;

	for (e = myenv; *e; e++)
		defstring(*e);
}

/* appends src to dst, a buffer of max bytes: too long a command is fatal */
void pascal catarg(int max, char *dst, char *src)
{
	if (strlen(dst) + strlen(src) >= max)
		fatal(toolongmsg);
	strcat(dst, src);
}
