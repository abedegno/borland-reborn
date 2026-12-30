/* target: IMPDEF */
/* opts: -mc -O -Z -k- */
/* opts30: -mc -O -k- */
/* IMPDEF.CPP: IMPDEF, which writes a module-definition (.DEF) file from a DLL.
 *
 * The names come from the DLL's two name tables (NEWEXE.H). The first entry of the nonresident
 * table gives the DESCRIPTION line and the first of the resident table the LIBRARY line; every
 * other entry with an ordinal becomes a line under EXPORTS. C++ names are explained in a comment
 * at the end of their line.
 *
 * match: 3.0's IMPDEF was compiled by a version of Borland C++ that was never sold. It has two peculiarities, and the
 * BC30 parts below write them out for the compiler that was sold:
 *   an argument of an inline function is used where it is, and not copied to a variable first. Those parts call what
 *   the inline functions of FSTREAM.H call; one of those members, outstr(), is private.
 *   out.good() reads the state through ES, but nothing puts out's segment there (see main()). */
#include <stdio.h>
#include <string.h>
#ifdef BC30
#define private public
#endif
#include <fstream.h>
#ifdef BC30
#undef private
#endif
#include <iomanip.h>
#include "NEWEXE.H"
#include "IMPDEF.H"

/* what a name is in the .DEF file, for readnames() and writename() */
#define DESCRIPTION	0
#define LIBRARY		1
#define EXPORT		2

#ifdef BC30
/* out << text, for a text that is a variable */
#define PUTTEXT(text)	out.outstr((const signed char *)(text), 0)
/* the offset of out's ios, whose address is the first word of out, and of ios::state in it */
#define OUTIOS		(*(unsigned *)&out)
#define IOSTATE		8
#endif

ofstream out;				/* the .DEF file */
#ifdef BC30
char libpath[1];			/* for ERRORS.C: IMPLIB's library */
#endif
int libfile = -1;			/* for ERRORS.C: IMPLIB's library file, never open here */
#ifdef BC30
char srcname[80];			/* the DLL */
char destname[80];			/* the .DEF file */
#endif
char nowarningsflag = 0;		/* for ERRORS.C: IMPLIB's option /w */
char *headings[] = {
	"DESCRIPTION ",
	"LIBRARY     ",
	"            "
};
char banner[] = "Turbo ImpDef  Version 1.0  Copyright (c) 1991 Borland International\n"
	"All rights reserved.  \n\n";
char usage[] = "Syntax:  IMPDEF destname[.def] srcname[.dll]\n";

#ifndef BC30
char libpath[1];			/* for ERRORS.C: IMPLIB's library */
char srcname[80];			/* the DLL */
char destname[80];			/* the .DEF file */
#endif

/* writes one line of the .DEF file */
void writename(int kind, char *name, unsigned ordinal)
{
	char cppname[128];

#ifdef BC30
	PUTTEXT(headings[kind]);
#else
	out << headings[kind];
#endif
	if (kind == DESCRIPTION)
		out << "'";
	if (kind == DESCRIPTION)
		out << setw(28);
	else
		out << setw(30);
#ifdef BC30
	out << setiosflags(ios::left);
	PUTTEXT(name);
#else
	out << setiosflags(ios::left) << name;
#endif
	if (kind == DESCRIPTION)
		out << "'";
	if (kind != EXPORT)
		out << endl << endl;
	else {
#ifdef BC30
		out << " @" << setw(4);
		out << (unsigned long)ordinal;
#else					/* bug: nothing between a name of 30 characters or more and the @ */
		out << "@" << setw(4) << ordinal;
#endif
		if (unmangle(name, cppname, sizeof(cppname), NULL, NULL, 1))
			out << "; " << cppname;
		out << endl;
	}
}

/* writes the names of the table at pos: all of them as exports, or the first one only as the
 * DESCRIPTION or LIBRARY line.
 * bug: an apostrophe in the DLL's description ends the quoted text early, and IMPLIB can't read
 * the .DEF file.
 * bug: a name longer than 77 characters runs past entry, over the variables of this function's
 * callers. */
void readnames(FILE *f, long pos, int kind)
{
	int length;
	char *dot;
	char entry[80];			/* length, characters, ordinal */
	unsigned ordinal;

	if (fseek(f, pos, SEEK_SET))
		ioerror(srcname);
	while ((length = fgetc(f)) != 0) {
		if (fread(entry + 1, 1, length + 2, f) != length + 2)
			ioerror(srcname);
		ordinal = *(int *)(entry + length + 1);
		if (kind == LIBRARY) {
			dot = strchr(entry + 1, '.');
			if (dot != NULL)
				length = dot - (entry + 1);
		}
		entry[0] = length;
		*(entry + length + 1) = 0;
		if (kind != EXPORT || ordinal != 0)
			writename(kind, entry + 1, ordinal);
		if (kind != EXPORT)
			break;
	}
}

/* writes the .DEF file for the DLL srcname.
 * bug: error() takes the file's name first and then the text. Every call in this file has them the
 * wrong way round, so the message is "Error: Not a valid DLL file - NAME". */
void readdll(void)
{
	FILE *f;
	long start;
	union {
		struct doshdr dos;
		struct newhdr win;
	} hdr;

	f = fopen(srcname, "rb");
	if (f == NULL)
		ioerror(srcname);
	if (fread(&hdr, 1, sizeof(hdr), f) != sizeof(hdr))
		ioerror(srcname);
	if (hdr.dos.magic[0] != 'M' || hdr.dos.magic[1] != 'Z' ||
	    hdr.dos.reloc[0] != 0x40 || hdr.dos.reloc[1] != 0)
		error("Not a valid DLL file", srcname, 0);
	start = hdr.dos.newhdr;
	if (fseek(f, start, SEEK_SET))
		ioerror(srcname);
	if (fread(&hdr, 1, sizeof(hdr), f) != sizeof(hdr))
		ioerror(srcname);
	if (hdr.win.magic[0] != 'N' || hdr.win.magic[1] != 'E')
		error("Not a valid DLL file", srcname, 0);
	readnames(f, start + hdr.win.resnames, LIBRARY);
	readnames(f, hdr.win.nonresnames, DESCRIPTION);
	out << "EXPORTS" << endl;
	readnames(f, start + hdr.win.resnames, EXPORT);
	readnames(f, hdr.win.nonresnames, EXPORT);
	fclose(f);
}

/* bug: the first dot anywhere in a path counts as the start of the extension, so ..\X gets no
 * ".DEF" or ".DLL", and the test for .EXE and .DLL does not work for it.
 * bug: when the DLL can't be read, an empty or unfinished .DEF file stays behind. */
int main(int argc, char **argv)
{
	char *ext;

	if (argc != 3) {
		cerr << banner;
		cerr << usage;
		return 1;
	}
	cout << banner;

	strcpy(destname, argv[1]);
	if (strchr(destname, '.') == NULL)
		strcat(destname, ".DEF");
	ext = strchr(destname, '.') + 1;
	if (stricmp(ext, "EXE") == 0 || stricmp(ext, "DLL") == 0) {
		char text[100];

		strcpy(text, "Illegal to write to .");
		strcat(text, ext);
		strcat(text, " file");
		error(text, destname, 0);
	}
#ifdef BC30
	out.fstreambase::open(destname, ios::out, filebuf::openprot);
	if (*(int _es *)(OUTIOS + IOSTATE) != 0) {	/* bug: ES is what open() left in it */
#else
	out.open(destname);
	if (!out.good()) {
#endif
		ioerror(destname);
		return 1;
	}

	strcpy(srcname, argv[2]);
	if (strchr(srcname, '.') == NULL)
		strcat(srcname, ".DLL");
	readdll();
	return 0;
}
