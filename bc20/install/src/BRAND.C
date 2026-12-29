/* opts: -ms -O -Z -G */
/* BRAND.C: writes the user's name and serial number into an installed program. The script does not
   use it */
#include <string.h>
#include <io.h>
#include "DOSIO.H"
#include "EXEFILE.H"

#pragma inline

/* what is written behind the first mark */
struct owner {
	char	name[26];
	char	serial[7];
};

char ownermark[] = "TESTERNAME";
struct owner owner = { "Frank Borland & Lotus", "TC1234" };
char numbermark[] = "%_%_%_";
int number = 2468;

char window[100];	/* the last characters read */

/* change segment and offset to one number, in place */
static void makelinear(struct segoff *p)
{
	*(long *)p = ((long)p->seg << 4) + p->off;
}

/* seeks an .EXE file's data segment; the program's first relocation is its number */
static void seekdata(int handle)
{
	unsigned dataseg;
	struct segoff reloc;
	struct exeheader hdr;

	dosread(handle, &hdr, sizeof hdr);
	dosseek(handle, ((long)hdr.overlay << 4) + hdr.relocoffset, 0);
	dosread(handle, &reloc, sizeof reloc);
	dosseek(handle, ((long)hdr.headerparas << 4) + ((long)reloc.seg << 4) + reloc.off, 0);
	dosread(handle, &dataseg, sizeof dataseg);
	dosseek(handle, ((long)dataseg << 4) + ((long)hdr.headerparas << 4), 0);
}

/* seeks the place behind the string mark. bug: it never ends when the file does not have the string */
static void findmark(int handle, char *mark)
{
	int length;

	length = strlen(mark);
	dosread(handle, window, length + 1);
	for (;;) {
		if (strcmp(mark, window) == 0) {
			dosseek(handle, 0L, 1);
			break;
		}
		/* move the window on by one character */
		asm {
			cld
			push	ds
			pop	es
			mov	cx, length
			mov	di, offset DGROUP:window
			mov	si, offset DGROUP:window+1
			rep	movsb
		}
		dosread(handle, window + length, 1);
	}
}

/* write owner behind the mark "TESTERNAME" and number behind "%_%_%_" in the data of file. Always returns 0 */
int brand(char *file)
{
	struct ftime time;
	int handle;

	handle = dosopen(file, OPEN_READWRITE);
	seekdata(handle);
	getftime(handle, &time);
	findmark(handle, "TESTERNAME");
	doswrite(handle, &owner, sizeof owner);
	findmark(handle, "%_%_%_");
	doswrite(handle, &number, sizeof number);
	setftime(handle, &time);
	close(handle);
	return 0;
}
