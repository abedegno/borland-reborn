/* FILES.H: files (03A0) */
#ifndef FILES_H
#define FILES_H

#define PRINTER	4		/* the file that DOS has open for it */

extern int deleteFile(char far *name);				/* 03A0:018E: 1 when it fails */
extern char currentDrive(void);					/* 03A0:0286: 'A' or a later letter */
extern int currentDirectory(char drive, char *to);		/* 03A0:032E: with the drive before it and a slash after it */
extern int fileExists(char far *name);				/* 03A0:03F2 */
extern int isDirectory(char far *name);				/* 03A0:045A */
extern int OPEN_FILE(char far *name, int mode);			/* 03A0:04F0: the handle, or DOS's error made negative; so the next two */
extern int readFile(int file, char far *text, int size);	/* 03A0:0550 */
extern int writeFile(int file, char far *text, int size);	/* 03A0:058B */
extern void CLOSE_FILE(int file);				/* 03A0:0535 */
extern long seekFile(int file, long place, int from);		/* 03A0:05C6 */

#endif
