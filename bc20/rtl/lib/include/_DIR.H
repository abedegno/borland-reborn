/* _DIR.H: finding files */
#ifndef ___DIR_H
#define ___DIR_H

/* the full path of a file, or NULL. mode bit 0: look in the directories of PATH; bit 1: try
   .COM and .EXE. */
char *pascal near __searchpath(char *file, int mode);

#endif
