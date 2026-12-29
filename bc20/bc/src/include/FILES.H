/* FILES.H: files (03A0) */
#ifndef FILES_H
#define FILES_H

#define PRINTER	4		/* the file that DOS has open for it */
extern int writeFile(int file, char far *text, int size);	/* 03A0:058B */

#endif
