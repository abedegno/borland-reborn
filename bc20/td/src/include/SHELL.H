/* SHELL.H: the DOS shell and the editor (DOSSHELL.C) */
#ifndef SHELL_H
#define SHELL_H

/* DOSSHELL.C. Both answer 0 when it could not be done; a message has been shown then */
int far pascal editFile(char *name);
int far pascal runInShell(char *command, int showHint);	/* COMMAND 0: only the command processor */
extern char runningShell;

#endif
