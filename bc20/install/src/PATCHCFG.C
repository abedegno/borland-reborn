/* opts: -ms -O -Z -G */
/* PATCHCFG.C: writes the directories into the configuration in an installed BC.EXE or BCX.OVY. In both
   the compiler's settings are in tables that begin with a mark, "Turbo C Configuration File". Turbo C++ 1.01 has only
   TC.EXE, without an overlay file */
#include <string.h>
#include <io.h>
#include "DOSIO.H"
#include "EXEFILE.H"

/* a pointer as it is in the file, and the same as one number */
union filepointer {
	struct segoff p;
	long	linear;
};

#ifndef TC101
/* the header of the .OVY file */
struct ovyheader {
	int	signature[2];
	long	blocks;		/* where the table of blocks is */
	long	unused;
	long	base;		/* added to a block's address */
	int	unused2[4];
};

/* one block of the overlay file */
struct ovyblock {
	int	kind;
	unsigned addrlow;	/* 24-bit address */
	unsigned char addrhigh;
	char	unused[3];
};
#endif

/* a table of configuration values */
struct cfgblock {
	int	id;
	int	size;
	union filepointer values;
};

/* one value of such a table */
struct cfgvalue {
	int	id;
	int	size;
	unsigned value;		/* its offset in the data segment */
};

#define CFG_DIRECTORIES 50	/* cfgblock.id */
#define CFG_INCLUDEDIR	302	/* cfgvalue.id */
#define CFG_LIBDIR	303

unsigned char cfgmark[] = "Turbo C Configuration File \x1a";
char filebuf[1000];

/* change segment and offset to one number */
static void makelinear(union filepointer *fp)
{
	fp->linear = ((long)fp->p.seg << 4) + fp->p.off;
}

#ifndef TC101
/* read the .OVY file's header, seek the start of its blocks, and return that place; *base gets its base */
static long readovyheader(int handle, long *base, struct ovyheader *hdr)
{
	long pos;

	dosread(handle, hdr, sizeof *hdr);
	*base = hdr->base;
	pos = dosseek(handle, *base, 1);
	return pos;
}

/* find the start of the .OVY file's block that has the place pos */
static void findovyblock(int handle, long *start, unsigned long pos, struct ovyheader *hdr, struct ovyblock *block)
{
	unsigned long next = 0;
	unsigned long previous;

	dosseek(handle, hdr->blocks, 0);
	do {
		previous = next;
		dosread(handle, block, sizeof *block);
		next = ((long)block->addrhigh << 16) + block->addrlow + hdr->base - 0x100UL;
	} while (next <= pos);
	*start = previous;
}
#endif

/* seeks an .EXE file's data segment; the program's first relocation is its number */
static long seekdata(int handle)
{
	struct exeheader hdr;
	unsigned dataseg;
	long pos;
	struct segoff reloc;

	dosread(handle, &hdr, sizeof hdr);
	dosseek(handle, ((long)hdr.overlay << 4) + hdr.relocoffset, 0);
	dosread(handle, &reloc, sizeof reloc);
	dosseek(handle, ((long)hdr.headerparas << 4) + ((long)reloc.seg << 4) + reloc.off, 0);
	dosread(handle, &dataseg, sizeof dataseg);
	pos = dosseek(handle, ((long)dataseg << 4) + ((long)hdr.headerparas << 4), 0);
	return pos;
}

/* write includedir and libdir into the configuration of file; its time stays the same. Always returns 0, also
   when the mark is not in the file */
int patchcfg(char *file, char *includedir, char *libdir)
{
	int found = 0;
	long pos;
	struct cfgblock block;
	struct cfgvalue value;
	union filepointer data;
	struct ftime time;
	unsigned valuesoff;
	long valuespos;
	long libpos;
	long includepos;
#ifndef TC101
	struct ovyblock ovyblock;
#endif
	unsigned blockoff;
	unsigned dataoff;
#ifndef TC101
	long blockbase;
	int overlay;
	struct ovyheader ovyhdr;
#endif
	register char *p;
	register int handle;

	handle = dosopen(file, OPEN_READWRITE);
#ifdef TC101
	pos = seekdata(handle);
#else
	if (strstr(file, ".OVY")) {
		overlay = 1;
		pos = readovyheader(handle, &blockbase, &ovyhdr);
	} else {
		overlay = 0;
		pos = seekdata(handle);
	}
#endif
	getftime(handle, &time);
	/* find the mark; the last 100 bytes of a buffer are read again, as it can lie across the end */
	p = filebuf;
	while (!found) {
		if (dosread(handle, filebuf, sizeof filebuf) > 100) {
			while ((p = memchr(p, cfgmark[0], sizeof filebuf - (p - filebuf))) != 0) {
				if (p - filebuf > 900)
					break;
				if (strcmp(p, cfgmark) == 0) {
					found = 1;
					pos = dosseek(handle, (long)(p + sizeof cfgmark + 2 - (filebuf + sizeof filebuf)), 1);
#ifndef TC101
					if (overlay) {
						findovyblock(handle, &blockbase, pos - 2, &ovyhdr, &ovyblock);
						dosseek(handle, pos, 0);
					}
#endif
					break;
				}
				p++;
			}
			if (found)
				break;
		} else
			return 0;
		p = filebuf;
		pos = dosseek(handle, -100L, 1);
	}
	/* behind the mark: where the data segment thinks this place is, and the offset of the table of tables */
	dosread(handle, &data, sizeof data);
	dataoff = data.p.off;
	makelinear(&data);
	dosread(handle, &blockoff, sizeof blockoff);
	dataoff = blockoff - dataoff;
	dosseek(handle, pos + dataoff, 0);
	do
		dosread(handle, &block, sizeof block);
	while (block.id != CFG_DIRECTORIES);
	valuesoff = block.values.p.off;
	makelinear(&block.values);
	valuespos = pos + (block.values.linear - data.linear);
	dosseek(handle, valuespos, 0);
	do {
		dosread(handle, &value, sizeof value);
		if (value.id == CFG_LIBDIR) {
#ifdef TC101
			libpos = valuespos + (value.value - valuesoff);
#else
			if (!overlay)
				libpos = valuespos + (value.value - valuesoff);
			else
				libpos = blockbase + value.value;
#endif
		} else if (value.id == CFG_INCLUDEDIR) {
#ifdef TC101
			includepos = valuespos + (value.value - valuesoff);
#else
			if (!overlay)
				includepos = valuespos + (value.value - valuesoff);
			else
				includepos = blockbase + value.value;
#endif
		}
	} while (value.id != -1);
	dosseek(handle, libpos, 0);
	doswrite(handle, libdir, strlen(libdir) + 1);
	dosseek(handle, includepos, 0);
	doswrite(handle, includedir, strlen(includedir) + 1);
	setftime(handle, &time);
	close(handle);
	return 0;
}
