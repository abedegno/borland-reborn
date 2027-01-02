/* FILES.H: files (DOSFILE.ASM) */
#ifndef FILES_H
#define FILES_H

#define PRINTER	4		/* the file that DOS has open for it */

extern int deleteFile(char far *name);				/* 1 when it fails */
extern int renameFile(char far *to, char far *from);		/* so, too */
extern int fileAttributes(char far *name);			/* 0 when it fails, too */
extern void GET_DTA(void far * far *dta);
extern void SET_DTA(void far *dta);
extern int selectDrive(char drive);				/* 0, or -15 */
extern char currentDrive(void);					/* 'A' or a later letter */
extern int selectDirectory(char far *path);			/* below 0 when it fails */
/* the directory has the drive before it and a slash after it */
#ifdef BC30
extern int currentDirectory(char drive, char far *to);
#else
extern int currentDirectory(char drive, char *to);
#endif
extern int FIND_FILE(char far *pattern, char next, int attributes);	/* 0, or DOS's error made negative */
extern int fileExists(char far *name);				/* leaves its size in sizeOfFile */
extern long sizeOfFile;
extern int isDirectory(char far *name);
#ifdef BC30
#define OPEN_FILE	openDosFile	/* the compiler has a function OPEN_FILE of its own */
#endif
extern int OPEN_FILE(char far *name, int mode);			/* the handle, or DOS's error made negative; so the next two */
#define READ_ONLY	0		/* MODE */
#define NEW_FILE	3		/* makes it, or empties it */
#ifdef BC30
#define READ_AND_WRITE	4		/* fails when it is not there */
#endif
extern int readFile(int file, char far *text, int size);
extern int writeFile(int file, char far *text, int size);
extern void CLOSE_FILE(int file);
extern long seekFile(int file, long place, int from);

#endif
