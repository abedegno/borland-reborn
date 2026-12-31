/* target: REDIRECT */
/* opts: -mc -O -Z -d -a -y */
/* REDIRECT.C: redirect() opens a file in place of handle 0 or 1 by closing that handle's entry in
 * the PSP's file table (offset 18h) first, so that DOS gives the new file that handle;
 * unredirect() puts the old entry back. The protected-mode MAKE.EXE has these two apart from
 * SPAWN.C's functions, which shows that they were a file of their own. */
#include <dos.h>
#include <io.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <stdio.h>
#include "MAKE.H"

#define FILETAB		0x18		/* in the PSP: a byte for each handle */
#define CLOSED		0xFF		/* such a byte when the handle is free */

/* puts back the PSP entry redirect() saved for fd, closing the file in its place */
void pascal unredirect(int saved, register int fd)
{
	if (saved >= 0) {
		_close(fd);
		_ES = _psp;
		_BX = fd + FILETAB;
		*(char _es *)_BX = saved;
	}
}

/* opens name as handle fd (0 or 1) for < or >: the old PSP entry, -1 when there is no name, -2 when it
 * cannot be opened */
int pascal redirect(char *name, int fd, register int mode)
{
	int newfd;
	int perm;
	int saved;

	saved = -1;
	perm = (mode & O_RDONLY) ? S_IREAD : S_IWRITE;
	if (name == NULL || *name == 0)
		return saved;
	_ES = _psp;
	_BX = fd + FILETAB;
	saved = *(unsigned char _es *)_BX;
	*(unsigned char _es *)_BX = CLOSED;
	newfd = open(name, mode, perm);
	if (newfd == -1) {
		if (mode == O_RDONLY)
			puts("File not found");
		else
			puts("File creation error");
		unredirect(saved, fd);
		saved = -2;
		return saved;
	}
	if (mode & O_TRUNC)
		chsize(newfd, 0L);
	if (mode & O_APPEND)
		lseek(newfd, 0L, SEEK_END);
	return saved;
}
