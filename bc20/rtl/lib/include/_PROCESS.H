/* _PROCESS.H: starting programs, the environment, and the end of the program */
#ifndef ___PROCESS_H
#define ___PROCESS_H

#include <stdlib.h>

/* Starting programs. A loader runs one: _spawn as a child, _exec in place of this program. */
typedef int (near *loader)(char *path, char *command, char *environment);
int near _spawn(char *path, char *command, char *environment);
int near _exec(char *path, char *command, char *environment);

/* finds path (in PATH too if usepath is 1), makes its command tail and environment and gives
   them to load. A NULL envp stands for this program's environment. */
int near _LoadProg(loader load, char *path, char **argv, char **envp, int usepath);

/* the full path of a file, or NULL. mode bit 0: look in the directories of PATH; bit 1: try
   .COM and .EXE. */
char *pascal near __searchpath(char *file, int mode);
char *pascal near __DOScmd(char **argv);        /* makes a DOS command tail, malloc'ed */
char *pascal near __DOSenv(char **envp, char *path, void **block);      /* makes a DOS environment; *block gets what to free */

extern unsigned _envSize;               /* the size in bytes of the array environ points to */

/* The end of the program. exit calls the functions of atexit, last one first, and then
   _exitclean, which runs the functions of #pragma exit, calls the three hooks, restores the
   interrupt vectors and leaves. */
#define MAXEXIT 32                      /* entries in _atexittbl */
/* match: in the huge model, where each module has a data segment of its own, a variable that was
   declared extern is reached through its segment even in the module that defines it. The
   library's ATEXIT does not do that, so it defines __IN_ATEXIT. */
#ifndef __IN_ATEXIT
extern int _atexitcnt;
extern atexit_t _atexittbl[];
#endif

extern void (*_exitbuf)(void);          /* flushes the streams, once one has a buffer */
extern void (*_exitfopen)(void);        /* closes the streams, once fopen is used */
extern void (*_exitopen)(void);         /* closes the handles, once creat or dup is used */

void near _exitclean(int status);
void _restorezero(void);                /* puts back the interrupt vectors the startup code took */

/* Signals */
extern void (*__SignalPtr)();           /* signal's address, once it has been called */

#endif
