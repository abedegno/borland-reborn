/* FILES.H: files (03A0, DOSFILE.ASM) */
#ifndef FILES_H
#define FILES_H

#define PRINTER	4		/* the file that DOS has open for it */

extern int deleteFile(char far *name);				/* 03A0:018E: 1 when it fails */
extern int renameFile(char far *to, char far *from);		/* 03A0:01B8: so, too */
extern int fileAttributes(char far *name);			/* 03A0:01E4: 0 when it fails, too */
extern void GET_DTA(void far * far *dta);			/* 03A0:020E */
extern void SET_DTA(void far *dta);				/* 03A0:022C */
extern int selectDrive(char drive);				/* 03A0:023F: 0, or -15 */
extern char currentDrive(void);					/* 03A0:0286: 'A' or a later letter */
extern int selectDirectory(char far *path);			/* 03A0:02AD: below 0 when it fails */
extern int currentDirectory(char drive, char *to);		/* 03A0:032E: with the drive before it and a slash after it */
extern int FIND_FILE(char far *pattern, char next, int attributes);	/* 03A0:03B9: 0, or DOS's error made negative */
extern int fileExists(char far *name);				/* 03A0:03F2: leaves its size in sizeOfFile */
extern long sizeOfFile;						/* DS:9424 */
extern int isDirectory(char far *name);				/* 03A0:045A */
extern int OPEN_FILE(char far *name, int mode);			/* 03A0:04F0: the handle, or DOS's error made negative; so the next two */
#define READ_ONLY	0		/* MODE */
#define NEW_FILE	3		/* makes it, or empties it */
extern int readFile(int file, char far *text, int size);	/* 03A0:0550 */
extern int writeFile(int file, char far *text, int size);	/* 03A0:058B */
extern void CLOSE_FILE(int file);				/* 03A0:0535 */
extern long seekFile(int file, long place, int from);		/* 03A0:05C6 */

#endif
