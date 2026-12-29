/* WINHEAP.H: what Windows has in memory, as lines of text for the Log window. The DOS debugger asks its kernel for them (REMOTE.H,
   getLines()); here the debugger is a program of Windows and asks Windows itself. The names are ours */
void far globalHeapLines(int start, void (far *visit)(char *line));	/* START: a handle, or START_ of LOGWIN.C */
void far localHeapLines(void (far *visit)(char *line));			/* of the debugged program, when it has one */
void far moduleLines(void (far *visit)(char *line));
