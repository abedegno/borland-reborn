/* target: SPAWN */
/* opts: -mc -O -Z -d -a -y */
/* SPAWN.C: the C half of running commands with -S: swapspawn() runs a command through doswap()
 * (SWAP.ASM) and returns its exit code; setswapdir() keeps -d's directory for it. */
#include <dos.h>
#include <string.h>
#include <dir.h>
#include "MAKE.H"

#define DOS_INT		0x21
#define DOS_ALLOC	0x48
#define DOS_EXITCODE	0x4D
#define MAXDIRNAME	80

char swapdir[MAXDIRNAME + 2];	/* -d's directory */
int swapdirlen;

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
