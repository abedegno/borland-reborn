/* _PROCESS.H: how a program ends, and how it runs others */
#ifndef ___PROCESS_H
#define ___PROCESS_H

extern void (*_exitbuf)(void);		/* the closing functions of the streams' buffers, */
extern void (*_exitfopen)(void);	/* of the streams */
extern void (*_exitopen)(void);		/* and of the handles */
#define MAXEXIT 32			/* functions that atexit() can keep */
#ifndef __IN_ATEXIT
extern int _atexitcnt;			/* how many it has (ATEXIT.C) */
extern void (*_atexittbl[])(void);
#endif
typedef int (*loader)(char *path, char *command, char *environment);
int _spawn(char *path, char *command, char *environment);
int _exec(char *path, char *command, char *environment);
int _LoadProg(loader load, char *path, char **argv, char **envp, int usepath);
#define _USEPATH 1			/* __searchpath()'s mode: look in the directories of PATH, too */
#define _PROGRAM 2			/* a program: also with .COM and .EXE, and no directory will do */
char *pascal __searchpath(char *file, int mode);
char *pascal __DOScmd(char **argv);
char *pascal __DOSenv(char **environment, char *program, void **block);

#endif
