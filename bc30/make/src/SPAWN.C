/* target: SPAWN */
/* opts: -mc -O -Z -d -a -y */
/* SPAWN.C: the C half of running commands with -S, and redirection. redirect() opens a
 * file in place of handle 0 or 1 by closing that handle's entry in the PSP's file table
 * (offset 18h) first, so that DOS gives the new file that handle; unredirect() puts the old
 * entry back. swapspawn() runs a command through doswap() (SWAP.ASM) and returns its exit
 * code; setswapdir() keeps -d's directory for it. */
#include <dos.h>
#include <io.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <stdio.h>
#include <string.h>
#include <dir.h>
#include "MAKE.H"

#define FILETAB		0x18		/* in the PSP: a byte for each handle */
#define CLOSED		0xFF		/* such a byte when the handle is free */
#define DOS_INT		0x21
#define DOS_ALLOC	0x48
#define DOS_EXITCODE	0x4D
#define MAXDIRNAME	80

char swapdir[MAXDIRNAME + 2];	/* -d's directory */
int swapdirlen;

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

/* -d: the swap file's directory, with the current drive before it when it names none */
void pascal setswapdir(char *dir)
{
	char *p;

	p = swapdir;
	if (strchr(dir, ':') == NULL) {
		*p++ = getdisk() + 'A';
		*p++ = ':';
	}
	strncpy(p, dir, MAXDIRNAME);
	swapdirlen = strlen(swapdir);
}

/* the exit code of the last child process (DOS function 4Dh) */
int getrc(void)
{
	_AH = DOS_EXITCODE;
	geninterrupt(DOS_INT);
}				/* returns AX, as the original does */

/* the largest free block of memory in bytes (DOS function 48h); never called */
long maxmem(void)
{
	_AH = DOS_ALLOC;
	_BX = 0xFFFF;
	geninterrupt(DOS_INT);
	return (unsigned long)_BX << 4;
}

/* -S: runs prog with MAKE swapped out (doswap()): doswap()'s -1, or the command's exit code */
int pascal swapspawn(char *prog, char *args)
{
	register int rc;

	if (swapdirlen)
		rc = doswap(prog, args, swapdir, swapdirlen);
	else
		rc = doswap(prog, args, NULL, 0);
	if (rc != 0)
		return rc;
	return getrc();
}
