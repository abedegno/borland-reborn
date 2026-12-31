/* target: ovr075 */
/* tprof: ovr110 */
/* tdw: seg023_032A */
/* td286: seg079 */
/* td286 bc30: seg083 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr118 */
/* tdw bc30: seg028_0328 */
/* tprofw bc30: seg023_0000 */
/* td bc30: ovr076 */
/* FILENAME.C: names of files and their parts, and the directories where a file may be */
#include <dir.h>
#include <dos.h>
#include <fcntl.h>
#include <io.h>
#include <sys\stat.h>
#include "FILES.H"
#ifdef TDW
#include "WINSELF.H"
#endif

#define PATH_SIZE	80
#define ENVIRONMENT	0x2C		/* in a PSP: the segment of the environment */
#define DOS_VERSION	0x30		/* functions of DOS */
#define DOS_DRIVE	0x19

/* make a full name of it, with drive and directory and without "." and ".."; 0 when the drive does not exist or there are
   too many ".." */
int far pascal absolutePath(char *name)
{
	char *to;
	char *start;
	char full[130];
	char *p;

	toCapitals(name);
	if (name[1] == ':')
		strcpy(full, name);
	else {
		full[0] = currentDriveName();
		full[1] = ':';
		strcpy(full + 2, name);
	}
	strcpy(name, full);
	if (full[2] != '\\') {
		char drive;

		drive = full[0];
		name[2] = '\\';
		if (!readDirectory(name + 3, drive))
			return 0;
		pathAndName(name, full + 2);
	}
	p = name;
	while ((p = strchr(p, '\\')) != 0) {
		if (p[1] == '.') {
			if (p[2] == '.') {
				if (name + 2 == p)
					return 0;
				to = p;
				do
					to--;
				while ((*to != '\\') != 0);
				start = to;
				p += 3;
				while ((*to++ = *p++) != 0)
					;
				p = start;
			} else {
				to = p;
				p += 2;
				start = to;
				while ((*to++ = *p++) != 0)
					;
				p = start;
			}
		} else
			p++;
	}
	name[PATH_SIZE] = 0;
	return 1;
}

/* open a file in the current directory, in searchDirectory or, since DOS 3, where the debugger's own program is; -1 when it is
   in none. HERELAST tries the current directory last and not first. FOUND gets the name */
int far pascal searchDirectories(char *name, char *found, int mode, int hereLast)
{
	char *slash;
#ifndef TDW
	char far *p;
	int n;
#endif
	int file = -1;

	if (hereLast == 0) {
		strcpy(found, name);
		file = open(name, mode);
	}
	if (file < 0 && searchDirectory[0]) {
		strcpy(found, searchDirectory);
		pathAndName(found, name);
		file = open(found, mode);
	}
	if (file < 0 && (char)bdos(DOS_VERSION, 0, 0) >= 3) {
#ifdef TDW
		ownFileName(found);
#else
		p = MK_FP(*(unsigned far *)MK_FP(_psp, ENVIRONMENT), 0);
		while ((n = farStrlen(p)) != 0)
			p += n + 1;
		p += 3;							/* the program's name is after it */
		farMemmove(found, p, farStrlen(p) + 1);
#endif
		if ((slash = strrchr(found, '\\')) != 0) {
			strcpy(slash + 1, name);
			absolutePath(found);
			file = open(found, mode);
		}
	}
	if (hereLast && file < 0) {
		strcpy(found, name);
		file = open(name, mode);
	}
	return file;
}

/* the current directory of a drive, without the first backslash */
int far pascal readDirectory(char *to, char drive)
{
	int error;

	error = getcurdir(drive - '@', to);
	toCapitals(to);
	return !error;
}

/* the letter of the current drive */
char far currentDriveName(void)
{
	union REGS r;

	r.h.ah = DOS_DRIVE;
	intdos(&r, &r);
	return r.h.al + 'A';
}

/* add a name to a directory, with one backslash between them */
char * far pascal pathAndName(char *directory, char *name)
{
	int n;

	n = strlen(directory);
	directory[n] = '\\';
	if (n == 0 || directory[n - 1] == '\\')
		n--;
	strcpy(directory + n + 1, name);
	return directory;
}

/* the extension may begin with its dot or not */
char * far pascal addExt(char *name, char *extension)
{
	int n;

	n = strlen(name);
	if (n > 0) {
		if (*extension != '.')
			name[n++] = '.';
		strcpy(name + n, extension);
	}
	return name;
}

void far pascal cutExt(char *name)
{
	if (extensionIn(name))
		*strrchr(name, '.') = 0;
}

void far pascal changeExt(char *name, char *extension)
{
	cutExt(name);
	addExt(name, extension);
}

/* is there an extension in the name? */
int far pascal extensionIn(char *name)
{
	char *dot;
	char *slash;

	dot = strrchr(name, '.');
	if (dot) {
		slash = strrchr(name, '\\');
		return dot > slash;
	}
	return 0;
}

int far pascal fileFound(char *name)
{
	int file;

	if ((file = open(name, O_RDONLY)) >= 0) {
		close(file);
		return 1;
	}
	return 0;
}

/* a pointer into PATH: the name without drive and directory */
char * far pascal nameIn(char *path)
{
	char *name;
	char *slash;

	name = (name = strchr(path, ':')) == 0 ? path : name + 1;
	name = (slash = strrchr(name, '\\')) == 0 ? name : slash + 1;
	return name;
}

/* the size; leaves the file at its start */
long far pascal bytesOfOpenFile(int file)
{
	long size;

	size = lseek(file, 0L, SEEK_END);
	lseek(file, 0L, SEEK_SET);
	return size;
}

/* is it "\" or like "C:\"? */
int far pascal isRoot(char *path)
{
	int n;

	return ((n = strlen(path)) == 3 && path[1] == ':' || n == 1) && *(path + n - 1) == '\\';
}

/* cut the last backslash off, but not from a root */
void far pascal dropBackslash(char *path)
{
	int last;

	if (path[last = strlen(path) - 1] == '\\' && !isRoot(path))
		path[last] = 0;
}

/* make an empty file, also of one that is there; 1 when that was possible */
int far pascal canCreate(char *name)
{
	int file;

	if ((file = creat(name, S_IREAD | S_IWRITE)) >= 0) {
		close(file);
		return 1;
	}
	return 0;
}

#ifdef BC30
#define IOCTL_INFO	0		/* function of ioctl(): what DOS knows about the handle */
#define IS_REMOTE	0x8000		/* in its result: the file is on another computer */

/* is the open file on a network drive? */
int far pascal isRemoteHandle(int file)
{
	return ioctl(file, IOCTL_INFO) & IS_REMOTE ? 1 : 0;
}

/* the same for a file that is not open; 0 when it cannot be opened */
int far pascal isRemoteFile(char *name)
{
	int file;
	int remote;

	if ((file = open(name, O_RDONLY | O_BINARY)) >= 0) {
		remote = isRemoteHandle(file);
		close(file);
		return remote;
	}
	return 0;
}
#endif
