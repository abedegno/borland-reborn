/* in 3.0: 76 at 28DE */
/* cc in 3.0: BC30 */
/* opts in 3.0: -mm -2 -p -Y- -O -Z */
/* LIBVARS.C: the librarian's variables that several files use; TLIB's GLOBALS.C. That it is a file of its own is a conclusion: the two with
   a value are between LIBCMD.C's data and LIBMEM.C's, and the order of the others in _BSS does not fit LIBCMD.C. BCC 3.0 puts variables
   in _BSS from the last to the first, so the list runs backwards. */
#include "LIBRARY.H"

/* Options|Librarian sets these two, as libraryPageSize and libraryPageShift (ENVIROPT.C) */
word pagesize = 16;
int pageshift = 4;

int pageset;
struct table far *publics_table;
char failed[20];
farText listname;
int outfile;
byte edict;
struct cmd far *commandlist;
char casesens;			/* /C. It stays for the next run, as zeroflag and pageset do */
int in_file;
char zeroflag;
byte new_library;
char makeListing;		/* makes a listing with the name of the library; nothing in the code sets it */
char echoon;			/* of TLIB, only cleared here */
