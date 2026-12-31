/* FILES.H: names of files (FILENAME.C) and files that are read through a buffer (READFILE.C) */
#ifndef FILES_H
#define FILES_H

#include "TD.H"

/* ---- parts of names of files (FILENAME.C) */
int far pascal readDirectory(char *to, char drive);	/* the current one of that drive */
char far currentDriveName(void);
char * far pascal pathAndName(char *directory, char *name);	/* adds NAME to DIRECTORY */
int far pascal extensionIn(char *name);	/* is there one? */
void far pascal changeExt(char *name, char *extension);
int far pascal fileFound(char *name);
int far pascal canCreate(char *name);	/* makes an empty file; 0 when that cannot be */
int far pascal searchDirectories(char *name, char *found, int mode, int hereLast);	/* opens it, and FOUND gets its full name; the handle, or -1 */
int far pascal absolutePath(char *name);	/* makes it a full name with drive and directory; 0 when that cannot be */
char * far pascal addExt(char *name, char *extension);
void far pascal cutExt(char *name);
char * far pascal nameIn(char *path);	/* a pointer to the name in it, behind drive and directory */
long far pascal bytesOfOpenFile(int file);
void far pascal dropBackslash(char *path);
int far pascal isRoot(char *path);	/* it is the root directory */
#ifdef BC30
int far pascal isRemoteFile(char *name);	/* the same for a name; 0 when there is no such file */
int far pascal isRemoteHandle(int file);	/* an open file: it is on a network drive */
#endif
extern char searchDirectory[];		/* where searchDirectories() looks after the current directory */
long far pascal fileTime(char *name);	/* date and time, as DOS has them (TOOLS.C) */

/* ---- READFILE.C: files that are read through a buffer. Up to 4 that nobody uses stay open, in case that they are
   wanted again. All of them can be closed for a while, when the program that is debugged ends and DOS closes them */
typedef struct {
	int handle;
	long line;			/* VIEWFILE.C keeps the number of the line at the position here */
	char *name;
	char flags;			/* RF_ */
	int access;			/* for open() */
	char *buffer;
	int got;			/* bytes in the buffer */
	char *next;			/* the next one of them */
	char suspended;			/* not 0: DOS has closed it, or will */
} readFile;
#define RF_IDLE		1		/* nobody uses it */
#define RF_KEEP		2		/* never give it up */
#define END_OF_TEXT	(-1)

readFile * far pascal openBufferedFile(char *name, int access);
readFile * far pascal openAnywhere(char *name, int access);	/* also looks in the program's directories */
readFile * far pascal fileOfHandle(int *handle);	/* or 0. It opens a suspended file, and puts its new handle in *HANDLE */
void far pascal releaseFileHandle(int handle);
void far pascal closeFile(int handle);
long far pascal seekPosition(readFile *f, long to, int from);	/* the place before the move, when FROM is SEEK_CUR */
int far pascal nextByteFromFile(readFile *f);		/* or END_OF_TEXT */
int far pascal readIntegerFromFile(readFile *f);
int far pascal readLineFromFile(char *to, int room, readFile *f);	/* 0 at the end of the file, else the length + 1 */
int far pascal previousByteFrom(readFile *f);		/* backwards; or END_OF_TEXT */
int far pascal readFileBlock(char *to, int n, readFile *f);	/* how many there were */
void far suspendFiles(void);
int far openIfClosed(readFile *f);
void far reopenFiles(void);
void far closeFiles(void);

#endif
