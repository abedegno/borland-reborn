/* opts: -ms -O -Z -k- -y -d */
/* FILEIO.C: the file functions of the installer. An error goes back to the last guarded() */
#include <ctype.h>
#include "INSTALL.H"
#include "MESSAGES.H"
#include "DOSIO.H"
#include "DOSCALLS.H"

int doserror = 0;		/* which function failed; nothing looks at it */
#define ERR_DELETE	1
#define ERR_RENAME	2
#define ERR_OPEN	3
#define ERR_READ	4
#define ERR_WRITE	5
#define ERR_DRIVE	6

char slash = '\\';
char cwd[80];		/* DOSCALLS.ASM: the current directory of the drive currentdrive */
int currentdrive;

/* make text upper case. Not used */
void far pascal uppercase(char *text)
{
	register char *p;

	for (p = text; *p; p++)
		*p = toupper(*p);
}

int dosdelete(char far *name)
{
	if (diskdelete(name)) {
		doserror = ERR_DELETE;
		rethrow();
	}
	return 0;
}

int dosrename(char far *to, char far *from)
{
	if (diskrename(to, from)) {
		doserror = ERR_RENAME;
		rethrow();
	}
	return 0;
}

/* find a file; when next is not 0, the next one that matches. 0: found; what DOS says about it is where dossetdta() told */
int dosfind(char far *pattern, char next, int attributes)
{
	return diskfind(pattern, next, attributes);
}

/* is there a file with this name? A device does not count */
int isfile(char far *name)
{
	return diskisfile(name);
}

int dosopen(char far *name, int mode)
{
	int handle;

	if ((handle = diskopen(name, mode)) < 0) {
		doserror = ERR_OPEN;
		rethrow();
	}
	return handle;
}

/* read up to count bytes; returns how many there were */
int dosread(int handle, void far *buffer, unsigned count)
{
	int got;

	if ((got = diskread(handle, buffer, count)) < 0) {
		doserror = ERR_READ;
		rethrow();
	}
	return got;
}

/* write count bytes; returns how many the disk had room for */
int doswrite(int handle, void far *buffer, unsigned count)
{
	int written;

	if ((written = diskwrite(handle, buffer, count)) < 0) {
		doserror = ERR_WRITE;
		rethrow();
	}
	return written;
}

void dosgetdta(void far * far *dta)
{
	diskgetdta(dta);
}

void dossetdta(void far *dta)
{
	disksetdta(dta);
}

/* change the current drive, a letter */
int setdrive(char drive)
{
	int result;

	if ((result = disksetdrive(drive)) < 0) {
		doserror = ERR_DRIVE;
		rethrow();
	}
	return result;
}

char getdrive(void)
{
	return diskgetdrive();
}

void dosclose(int handle)
{
	diskclose(handle);
}

/* from is FROM_START, FROM_HERE or FROM_END; returns the place in the file */
long dosseek(int handle, long offset, int from)
{
	return diskseek(handle, offset, from);
}

int setdir(char far *path)
{
	if (disksetdir(path))
		rethrow();
	currentdrive = 0xff;	/* no drive: cwd must be read again */
	return 0;
}

/* path gets the drive and the current directory; drive 0 is the current one */
int getdir(char drive, char far *path)
{
	if (diskgetdir(drive, path) < 0)
		rethrow();
	return 0;
}

int makedir(char far *path)
{
	if (diskmakedir(path))
		rethrow();
	return 0;
}

/* does the drive have a disk? Not used */
int checkmedia(char drive)
{
	if (diskmedia(drive) < 0)
		rethrow();
	return 0;
}

/* DOSCALLS.ASM calls this when the only floppy drive must get its other disk; drive 0 is A: */
int far pascal changedisk(int drive)
{
	drive = (drive & 0xff) + 'A';
	if (destdrive == drive)
		ask(insert_dest, (char *)&drive, key_esc, key_enter, 0);
	else
		ask(insert_source, (char *)&drive, key_esc, key_enter, 0);
	return 1;
}
