/* _HELP.H: functions the far string functions, the start-up and the C++ support use that no Borland
   header declares. */
int far _ftoupper(int ch);                      /* FTOUPPER.C */
int far _ftolower(int ch);                      /* FTOLOWER.C */
void far * far _ffarmalloc(unsigned long size); /* farmalloc, far in every model */
