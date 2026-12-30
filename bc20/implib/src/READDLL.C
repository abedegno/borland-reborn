/* target: READDLL */
/* opts: -mc -O -Z -k- */
/* opts30: -mc -O -k- */
/* READDLL.C: the exported functions of a DLL.
 *
 * A DLL's exports are in the two name tables of its New Executable header (NEWEXE.H). Each
 * name becomes an import by ordinal in the library. */
#include <stdio.h>
#include "NEWEXE.H"
#include "IMPLIB.H"

#ifdef BC30				/* match: with values, which puts them in _DATA */
char *dllname = NULL;			/* the DLL being read, for messages */
char dllentry[80] = { 0 };		/* the last entry read: length, characters, ordinal */
#else
char *dllname;
char dllentry[80];
#endif

/* reads the next entry of a name table into dllentry and returns the length of its name.
 * bug: at the end of a table it reads the two bytes after the zero length byte as an ordinal.
 * So a table at the very end of the file is reported as an error. Reading too little sets no
 * error of its own, so the text is that of whatever error came last ("No such file or
 * directory").
 * bug: a name longer than 77 characters runs past dllentry. */
static int readentry(FILE *f)
{
	int length;

	length = fgetc(f);
	dllentry[0] = length;
	if (fread(dllentry + 1, 1, length + 2, f) != length + 2)
		ioerror(dllname);
	return length;
}

/* adds every remaining entry of a name table to the library */
static void readtable(FILE *f)
{
	int length;

	while ((length = readentry(f)) != 0)
		addimport(dllentry, *(int *)(dllentry + 1 + length), NOWORD);
}

/* adds the DLL's exports to the library, and takes the module name from it */
void readdll(char *name)
{
	FILE *f;
	long start;
	long names;
	long nonresident;
	union {
		struct doshdr dos;
		struct newhdr win;
	} hdr;

	dllname = name;
	f = fopen(name, "rb");
	if (f == NULL)
		ioerror(name);
	if (fread(&hdr, 1, sizeof(hdr), f) != sizeof(hdr))
		ioerror(name);
	if (hdr.dos.magic[0] != 'M' || hdr.dos.magic[1] != 'Z' ||
	    hdr.dos.reloc[0] != 0x40 || hdr.dos.reloc[1] != 0)
		error(name, "Not a valid DLL file", 0);
	start = hdr.dos.newhdr;
	if (fseek(f, start, SEEK_SET))
		ioerror(name);
	if (fread(&hdr, 1, sizeof(hdr), f) != sizeof(hdr))
		ioerror(name);
	if (hdr.win.magic[0] != 'N' || hdr.win.magic[1] != 'E')
		error(name, "Not a valid DLL file", 0);
	names = start + hdr.win.resnames;
	if (fseek(f, names, SEEK_SET))
		ioerror(dllname);
	if (readentry(f)) {
		setmodule(dllentry);
		readtable(f);
		nonresident = hdr.win.nonresnames;
		if (fseek(f, nonresident, SEEK_SET))
			ioerror(dllname);
		if (readentry(f)) {
			readtable(f);
			fclose(f);
		}
	}
}
