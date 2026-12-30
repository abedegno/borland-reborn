/* opts: -mm -O -d */
/* opts30: -mm -O -Z -d */
/* TDSTRIP.C: takes Turbo Debugger's symbols out of an EXE or OBJ file, and with -s puts those of an EXE
   in a file of their own. With -c the stripped EXE becomes a COM file. */
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <alloc.h>
#include <fcntl.h>
#include <io.h>
#include <dir.h>
#include <dos.h>
#include <sys\stat.h>
#include "DEBUGEXE.H"

unsigned _stklen = 0xF000;

char symFlag = 0;		/* -s: save the symbols */
char comFlag = 0;		/* -c: make a COM file */
char overlays = 0;		/* findTable: how many FBOV and FBRS blocks the file has */
char nbWrapped = 0;		/* findTable: the symbols are between NB blocks */
char exeTemp[] = "A:XXXXXX";	/* the temporary file, on the drive of the file it replaces */
char objTemp[] = "A:XXXXXX";

/* match: 2.0's compiler puts these in the order of a sum over their names, 3.0's in the reverse of this order */
struct exeheader header;	/* findTable: of the file it looked at */
struct block ovrHeader;
long bssSize;			/* zeros in the file after the image */
unsigned char objRecord[3];	/* the start of an object record: its type, and the length of the rest */

void far pascal fullPath(char far *name, char far *path);	/* FULLPATH.ASM */

/* prints a message and ends the program */
static void near fatal(char *fmt, ...)
{
	va_list args;

	args = _va_ptr;
	vprintf(fmt, args);
	printf("\n");
	exit(1);
}

static void near usage(void)
{
	printf("Syntax: TDSTRIP [options] exefile|objfile [outfile]\n"
		"\n"
		"  -s    Symbol table is put in a file with the same name as\n"
		"        exefile but with an extension of .tds.  If you specify an\n"
		"        outfile, a symbol table will be put in outfile.\n"
		"\n"
		"        If you don't specify the -s option, the symbol table is\n"
		"        removed from the exefile.  If you specify an outfile, the\n"
		"        original exefile is left unchanged and a version with no\n"
		"        symbol table is put in outfile.  Ignored on .OBJ's\n"
		"\n"
		"  -c    COM file is generated from the EXE file. Ignored on .OBJ's\n"
		"\n"
		"If you don't supply an extension with exefile, .exe is presumed.\n"
		"If you don't supply an extension with outfile, .exe is added when\n"
		"you don't use -s, .obj is added if an .obj name is provided,\n"
		"and .tds is added when you do use -s.\n"
		"\n"
		"Turbo Debugger will look for the symbol file when it loads an\n"
		"exefile that does not have a symbol table.\n");
	exit(1);
}

/* takes one switch */
static void near pascal option(char *arg)
{
	switch (arg[1]) {
	case '?':
	case 'h':
	case 'H':
		usage();
	case 'c':		/* usage() does not return */
	case 'C':
		comFlag++;
		break;
	case 's':
	case 'S':
		symFlag++;
		break;
	default:
		fatal("Invalid command line option: %s\n", arg);
	}
}

/* adds an extension, given with or without its dot */
static void near pascal addExt(char *name, char *ext)
{
	int len;

	len = strlen(name);
	if (*ext != '.')
		name[len++] = '.';
	strcpy(name + len, ext);
}

/* takes the extension off a name */
static void near pascal dropExt(char *name)
{
	char *dot;
	char *slash;

	dot = strrchr(name, '.');
	if (dot != NULL) {
		slash = strrchr(name, '\\');
		if (dot > slash)
			*dot = 0;
	}
}

static int near pascal hasExt(char *name)
{
	char *dot;
	char *slash;

	dot = strrchr(name, '.');
	if (dot != NULL) {
		slash = strrchr(name, '\\');
		return dot > slash;
	}
	return 0;
}

static int near pascal isExt(char *name, char *ext)
{
	char *dot;
	char *slash;

	dot = strrchr(name, '.');
	if (dot != NULL) {
		slash = strrchr(name, '\\');
		if (dot > slash)
			return !stricmp(dot + 1, ext);
	}
	return 0;
}

/* adds the extension to a name that has none */
static void near pascal defaultExt(register char *name, char *ext)
{
	if (!hasExt(name))
		addExt(name, ext);
}

/* Finds the symbols of an EXE file, and gives their position. With split it gives the position where the
   stripped program ends instead, and sets bssSize when that is earlier.
   bug: when a Windows program's last block is good but no block NB is at the start it points to, the
   position given is still 16 bytes after that start. */
static long near pascal findTable(register int file, int split)
{
	long pos;
	struct block tail;
	struct debugheader debug;

	lseek(file, 0L, SEEK_SET);
	read(file, &header, sizeof header);
	if (header.signature != EXE_SIGNATURE)
		fatal("Input file is not an .exe file\n");
	if (header.relocs == NEW_EXE) {
		pos = filelength(file);
		lseek(file, pos - 8, SEEK_SET);
		read(file, &tail, sizeof tail);
		if (tail.signature[0] == 'N' && tail.signature[1] == 'B') {
			lseek(file, pos - tail.size, SEEK_SET);
			read(file, &tail, 4);
			if (tail.signature[0] == 'N' && tail.signature[1] == 'B')
				nbWrapped++;
			tail.size -= 16;	/* the first block has 16 bytes */
			return pos - tail.size;
		}
	}
	if (header.lastPage)
		header.pages--;
	if ((pos = lseek(file, ((unsigned long)header.pages << 9) + header.lastPage, SEEK_SET)) == -1L)
		fatal("Invalid exe file format");
	else if (filelength(file) == pos)
		fatal("Program does not have a symbol table");
	ovrHeader.size = -16;		/* so that the first round adds nothing */
	overlays = -1;
next:
	overlays++;
	tail.size = pos + (ovrHeader.size + (16 - ovrHeader.size % 16));
	if ((pos = lseek(file, tail.size, SEEK_SET)) == -1L)
		fatal("Invalid exe file format");
	if (read(file, &ovrHeader, sizeof ovrHeader) != sizeof ovrHeader)
		fatal("Program does not have a valid symbol table\n");
	if (strnicmp(ovrHeader.signature, "FBOV", 4) == 0)
		goto next;
	if (strnicmp(ovrHeader.signature, "FBRS", 4) == 0)
		goto next;
	pos += 15;
	pos &= ~15L;
	lseek(file, pos, SEEK_SET);
	if (read(file, &debug, sizeof debug) != sizeof debug || debug.magic != DEBUG_MAGIC)
		fatal("Program does not have a valid symbol table\n");
	if (overlays)			/* everything before the symbols has to stay */
		return pos;
	if (split && debug.imageSize > 0) {
		bssSize = pos - debug.imageSize;
		if (bssSize < 0)
			fatal("Invalid format in symbol table\n");
		return debug.imageSize;
	}
	return pos;
}

/* gives the size of the COM file an EXE file makes, or -1 if it cannot be one.
   bug: takes the header for 512 bytes long, whatever header.headerSize says, and does not look at cs or
   ask that ip is 100h. */
static long near pascal comSize(int file)
{
	long size;

	size = findTable(file, 1);
	size -= header.ip + 0x200;
	if (header.relocCount != 0)
		return -1;
	if (size > 0x10000L)
		return -1;
	if (overlays)
		return -1;
	return size;
}

/* opens a file to read it; name gets the extension ext if it has none */
static int near pascal openFile(char *name, char *ext)
{
	int file;

	defaultExt(name, ext);
	if ((file = open(name, O_RDONLY | O_BINARY)) < 0)
		fatal("Can't open file: %s\n", name);
	return file;
}

static int near pascal createFile(char *name)
{
	int file;

	if ((file = open(name, O_RDWR | O_CREAT | O_TRUNC | O_BINARY, S_IWRITE)) < 0)
		fatal("Can't create file: %s\n", name);
	return file;
}

/* copies size bytes of in from start to a new file, and closes both. The header of an EXE file without
   overlays gets the new size, and has the memory for the uninitialized data asked for. */
static void near pascal copyFile(int in, long start, long size, char *name, char isExe)
{
	unsigned long total;
	char *buffer;
	unsigned count;
	unsigned word;
	unsigned bufSize;
	int out;

	bufSize = coreleft() - 256;
	total = size;
	if (bufSize > 0x7E00)
		bufSize = 0x7E00;
	buffer = (char *)malloc(bufSize);
	if (buffer == NULL || bufSize < 512)
		fatal("Not enough memory");
	out = createFile(name);
	lseek(in, start, SEEK_SET);
	while (size > 0) {
		count = bufSize > size ? size : bufSize;
		if (read(in, buffer, count) != count) {
			close(out);
			unlink(name);
			fatal("Error reading from input exe file");
		}
		if (write(out, buffer, count) != count) {
			close(out);
			unlink(name);
			fatal("Error writing to output file: %s, disk may be full\n", name);
		}
		size -= count;
	}
	if (isExe && !overlays) {
		count = (bssSize + 15) >> 4;
		word = total & 511;
		lseek(out, 2L, SEEK_SET);	/* lastPage and pages */
		write(out, &word, 2);
		word = (total >> 9) + (word > 0 ? 1 : 0);
		write(out, &word, 2);
		lseek(out, 10L, SEEK_SET);	/* minAlloc */
		write(out, &count, 2);
	}
	close(in);
	close(out);
}

/* writes the symbols of the EXE file name to the file outName */
static void near pascal saveTable(char *name, char *outName)
{
	long pos;
	char path[80];
	int file;

	strcpy(path, name);
	file = openFile(path, "exe");
	pos = findTable(file, 0);
	strcpy(path, outName);
	defaultExt(path, "tds");
	copyFile(file, pos, filelength(file) - pos - (nbWrapped ? 8 : 0), path, 0);
}

/* writes the EXE file name without symbols to outName, or over itself when that is NULL.
   bug: only a file written over itself keeps its date. */
static void near pascal stripExe(char *name, char *outName)
{
	char *temp;
	unsigned start;
	long size;
	struct ftime time;
	char path[80], outPath[80];
	int file;

	strcpy(path, name);
	if (outName)
		strcpy(outPath, outName);
	file = openFile(path, "exe");
	getftime(file, &time);
	if (comFlag) {
		size = comSize(file);
		start = header.ip + 0x200;
		if (size < 0)
			fatal("Can't convert %s to COM file format", path);
	} else {
		size = findTable(file, 1);
		start = 0;
	}
	if (!outName) {
		exeTemp[0] = name[1] == ':' ? name[0] : getdisk() + 'A';
		copyFile(file, start, size, temp = mktemp(exeTemp), !comFlag);
		unlink(path);
		if (comFlag) {
			dropExt(path);
			defaultExt(path, "com");
		}
		unlink(path);
		rename(temp, path);
		file = openFile(path, "exe");
		setftime(file, &time);
		close(file);
	} else {
		defaultExt(outPath, comFlag ? "com" : "exe");
		copyFile(file, start, size, outPath, !comFlag);
	}
}

/* copies an object file without its line numbers, and of its comments only those of the classes 9Eh to
   A1h, which are not for the debugger; closes both files.
   bug: does not see that malloc failed or that a record is cut short. */
void copyObj(int in, char *name)
{
	register unsigned char *buffer;
	int out;

	out = createFile(name);
	buffer = (unsigned char *)malloc(coreleft() - 256);
	while (read(in, objRecord, 3) == 3) {
		read(in, buffer, *(unsigned *)(objRecord + 1));
		if (objRecord[0] == COMENT) {
			if (buffer[1] < 0x9E || buffer[1] > 0xA1)
				continue;
		} else if (objRecord[0] == LINNUM)
			continue;
		if (write(out, objRecord, 3) != 3)
			fatal("Disk full");
		if (write(out, buffer, *(unsigned *)(objRecord + 1)) != *(unsigned *)(objRecord + 1))
			fatal("Disk full");
	}
	close(in);
	close(out);
}

/* does the same for an object file as stripExe for an EXE file */
void stripObj(register char *name, char *outName)
{
	char *temp;
	int file;
	char path[80], outPath[80];

	strcpy(path, name);
	if (outName)
		strcpy(outPath, outName);
	file = openFile(path, "obj");
	if (!outName) {
		objTemp[0] = name[1] == ':' ? name[0] : getdisk() + 'A';
		copyObj(file, temp = mktemp(objTemp));
		unlink(path);
		rename(temp, path);
#ifndef BC30
		(void)0;	/* match: keeps this end apart from the other branch's */
#endif
	} else {
		defaultExt(outPath, "obj");
		copyObj(file, outPath);
	}
}

int main(int argc, char **argv)
{
	char path[82], outPath[82], symPath[80];

#ifdef BC30
	printf("Turbo Debugger Symbol Table Stripper Version 3.00 (c) 1988-91 Borland Intl\n\n");
#else
	printf("Turbo Debugger Symbol Table Stripper Version 2.51 (c) 1988-91 Borland Intl\n\n");
#endif
	if (argc == 1)
		usage();
	while (--argc && (**++argv == '-' || **argv == '/'))
		option(*argv);
	if (argc > 2)
		fatal("Too many arguments");
	if (!argc)
		fatal("You must supply an exe or obj file name");
	fullPath(argv[0], path);
	argv[0] = path;
	if (argv[1]) {
		fullPath(argv[1], outPath);
		if (strcmp(outPath, path))
			argv[1] = outPath;
		else
			argv[1] = NULL;	/* bug: argc stays 2, so with -s saveTable gets this
					   NULL as its name, and writes .TDS */
	}
	if (isExt(argv[0], "obj"))
		stripObj(argv[0], argv[1]);
	else if (symFlag) {
		strcpy(symPath, argv[0]);
		dropExt(symPath);
		saveTable(argv[0], argc == 2 ? argv[1] : symPath);
		stripExe(argv[0], NULL);
#ifndef BC30
		(void)0;	/* match: as in stripObj */
#endif
	} else
		stripExe(argv[0], argc == 2 ? argv[1] : NULL);
	return 0;
}
