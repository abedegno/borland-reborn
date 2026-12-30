/* target: IMPLIB */
/* opts: -mc -O -Z -k- -B */
/* opts30: -mc -O -k- -B */
/* IMPLIB.C: IMPLIB, which makes an import library from Windows DLLs and .DEF files.
 *
 * The library has one small module for each function that a DLL exports. The module holds no
 * code, only a record that tells the linker which DLL has the function and under which
 * ordinal or name (OMF.H). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <dir.h>
#include <io.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "OMF.H"
#include "IMPLIB.H"
#include "PSTRING.H"

#define OUTSIZE		8192		/* the size of the output buffer */
#ifndef BC30
#define MAXSYMBOLS	4000
#endif

extern unsigned _stklen = 0x4000;

int libfile = -1;			/* the library, or -1 before it is open */
static char banner[] = "Turbo ImpLib  Version 1.0  Copyright (c) 1991 Borland International\n"
	"All rights reserved.  \n\n";
static char usage[] = "Syntax:  IMPLIB [options] libname[.lib] [srcname[.def|.dll|.exe]...]\n"
	"Options:\n"
	"    /i    Ignore WEP\n"
	"    /t    Terse output\n"
	"    /v    Verbose output\n"
	"    /w    No warnings\n";
static int bufleft = OUTSIZE;		/* the free bytes of writebuf */

long code_attributes;			/* of the .DEF file's CODE and DATA statements */
long dataattrs;
long lib_size;				/* the size of the records written so far */
char libpath[80];			/* the library's name */
char *defpath;				/* the .DEF file being read, for messages */
char dllmodule[80];			/* the DLL's module name, length first */
char terseflag;				/* /t */
char verboseflag;			/* /v */
char nowarningsflag;			/* /w */
char dropwep;				/* /i */
struct {				/* the record being made */
	char type;
	unsigned length;
	char data[520];
} objrec;
char zeros[PAGESIZE];			/* fills up a library page */
char *bufp;				/* the next free byte of writebuf */
char writebuf[OUTSIZE];

/* reports an error at the current line of the .DEF file and ends IMPLIB */
void yyerror(char *format, ...)
{
	va_list args;
	char text[200];

	va_start(args, format);
	vsprintf(text, format, args);
	error(defpath, text, yylineno);
	exit(1);
}

/* reports a warning at the current line of the .DEF file */
void yywarning(char *format, ...)
{
	va_list args;
	char text[200];

	va_start(args, format);
	vsprintf(text, format, args);
	warning(defpath, text, yylineno);
}

/* sets the options in one command-line argument, given without its first character; an
 * argument may hold several, such as /tw */
static void setoptions(char *s)
{
	char text[100];

	while (*s) {
		switch (*s++) {
		case 't':
			terseflag = 1;
			break;
		case 'v':
			verboseflag = 1;
			break;
		case 'w':
			nowarningsflag = 1;
			break;
		case 'i':
			dropwep = 1;
			break;
		default:
			sprintf(text, "Unknown option: '%c' ignored\n", s[-1]);
			warning("", text, 0);
		}
	}
}

/* reads one .DEF file. Nothing calls it: ARGS.C's readdefs() took its place. */
void readdef(char *name)
{
	defpath = name;
	yyin = fopen(defpath, "ra");
	if (yyin == NULL) {
		close(libfile);
		ioerror(name);
	}
	code_attributes = dataattrs = 0;
	yyparse();
	fclose(yyin);
}

/* sets the DLL's module name; name has its length first */
void setmodule(char *name)
{
	int n;
	char *p;

	n = *name + 2;
	p = dllmodule;
	while (n-- > 0)
		*p++ = *name++;
}

/* sets the DLL's module name to the file name in path, without directory and extension */
void setmodulepath(char *path)
{
	fnsplit(path, NULL, NULL, dllmodule + 1, NULL);
	dllmodule[0] = strlen(dllmodule + 1);
}

static void writeheader(void);
static void writeend(void);

/* the command line: options, the library, and its sources. Without a source the library's own
 * name is the source too, so `IMPLIB X' makes X.LIB from X.DEF.
 * bug: `IMPLIB X.LIB' looks for a DLL in the library it has just made, fails and deletes it.
 * bug: the first dot anywhere in the path counts as the start of the extension, so ..\X gets no
 * ".lib" and the test for .DEF, .EXE and .DLL does not work for it. ARGS.C has the same. */
int main(int argc, char **argv)
{
	int i;
	char *ext;
	char text[30];

	for (i = 1; i < argc; i++) {
#ifdef BC30
		if (argv[i][0] == '/' || argv[i][0] == '-')
			setoptions(argv[i] + 1);
		else
			break;
#else
		if (argv[i][0] != '/' && argv[i][0] != '-')
			break;
		setoptions(argv[i] + 1);
#endif
	}
	if (!terseflag)
		fputs(banner, stdout);
	if (argc - i < 1) {
		if (terseflag)
			fputs(banner, stderr);
		fputs(usage, stderr);
		return 1;
	}
#ifdef BC30
	freesymbols();
#else
	if (initsymbols(MAXSYMBOLS))
		error("", "Insufficient memory", 0);
#endif

	strcpy(libpath, argv[i]);
	if (strchr(libpath, '.') == NULL)
		strcat(libpath, ".lib");
	ext = strchr(libpath, '.') + 1;
	if (stricmp(ext, "DEF") == 0 || stricmp(ext, "EXE") == 0 || stricmp(ext, "DLL") == 0) {
		strcpy(text, "Illegal to write to .");
		strcat(text, ext);
		strcat(text, " file");
		error(libpath, text, 0);
	}
	libfile = open(libpath, O_WRONLY | O_CREAT | O_TRUNC | O_BINARY, S_IREAD | S_IWRITE);
	if (libfile == -1) {
		ioerror(libpath);
		return 1;
	}
	writeheader();
	if (i + 1 < argc)
		i++;
	readdefs(i, argv);
	readdlls(i, argv);
	writeend();
	close(libfile);
	return 0;
}

/* writes n bytes at data to file through writebuf; n of 0 writes what the buffer holds. Gives
 * n.
 * bug: before 3.0 the results of write() are not looked at, so a full disk goes unnoticed. */
static int putbytes(int file, char *data, int n)
{
	int count = n;
#ifdef BC30
	int size;
#endif

	if (bufp == NULL)
		bufp = writebuf;
	if (n == 0) {
#ifdef BC30
		size = bufp - writebuf;
		if (write(file, writebuf, bufp - writebuf) != size)
			error("", "Disk Full", 0);
#else
		write(file, writebuf, bufp - writebuf);
#endif
		bufp = writebuf;
		bufleft = OUTSIZE;
		return 0;
	}
	while (n >= bufleft) {
		memcpy(bufp, data, bufleft);
		data = data + bufleft;
		n -= bufleft;
#ifdef BC30
		size = OUTSIZE;
		if (write(file, writebuf, OUTSIZE) != size)
			error("", "Disk Full", 0);
#else
		write(file, writebuf, OUTSIZE);
#endif
		bufleft = OUTSIZE;
		bufp = writebuf;
	}
	memcpy(bufp, data, n);
	bufp += n;
	bufleft -= n;
	return count;
}

/* adds the checksum to objrec and writes it */
static void writerecord(void)
{
	int sum = 0;
	char *p;
	int n;

	n = objrec.length + 2;
	p = (char *)&objrec;
	_BX = (unsigned)p;
	_CX = n;
	_AX = 0;
next:
	_AL += *(char near *)_BX;
	asm inc bx
	asm loop next
	sum = _AX;
	n = objrec.length - 1;
	objrec.data[n] = 0 - (char)sum;
	n = objrec.length + 3;
	if (putbytes(libfile, (char *)&objrec, n) != n)
		ioerror(libpath);
	lib_size += objrec.length + 3;
}

/* copies a string that has its length first */
void pstrcpy(char *dest, char *src)
{
	asm push ds
	asm lds si, src
	asm les di, dest
	asm cld
	asm mov cl, [si]
	asm xor ch, ch
	asm inc cx
	asm rep movsb
	asm pop ds
}

/* compares two strings that have their length first: 0 when they are equal, else the
 * difference of the first characters that differ, or of the lengths */
int pstrcmp(char *a, char *b)
{
	asm push ds
	asm lds si, a
	asm les di, b
	asm cld
	asm lodsb
	asm xor ah, ah
	asm mov dx, ax
	asm mov cx, ax
	asm mov al, es:[di]
	asm inc di
	asm sub dx, ax
	asm jb compare
	asm mov cx, ax
compare:
	asm repe cmpsb
	asm je done
	asm mov al, [si - 1]
	asm cbw
	asm mov dx, ax
	asm mov al, es:[di - 1]
	asm cbw
	asm sub dx, ax
done:
	asm mov ax, dx
	asm pop ds
}

/* starts a module */
static void writetheadr(char *name)
{
	int length;

	length = *name;
	objrec.type = THEADR;
	objrec.length = length + 2;
	pstrcpy(objrec.data, name);
	writerecord();
}

/* ends a module and fills up its last library page */
static void writemodend(void)
{
	int n;

	objrec.type = MODEND;
	objrec.length = 2;
	objrec.data[0] = 0;
	writerecord();
	n = (int)lib_size & PAGESIZE - 1;
	if (n) {
		putbytes(libfile, zeros, PAGESIZE - n);
		lib_size += PAGESIZE - n;
	}
}

/* starts the library with a header record; writedict() writes the final one over it. The two
 * bytes set here say that the dictionary is at 200h and has one block (LIBDICT.C's header). */
static void writeheader(void)
{
	objrec.type = LIBHDR;
	objrec.length = PAGESIZE - 3;
	objrec.data[1] = 2;
	objrec.data[4] = 1;
	writerecord();
}

/* ends the library: the padding, so that the dictionary starts at a multiple of 512 bytes, and
 * the dictionary */
static void writeend(void)
{
	int n;

	n = BLOCKSIZE - ((int)lib_size + 4 & BLOCKSIZE - 1);
	objrec.type = LIBEND;
	objrec.length = n + 1;
	memset(objrec.data, 0, objrec.length);
	writerecord();
	putbytes(libfile, 0L, 0);
	if (writedict(libfile))
		error(libpath, "Error writing lib file", 0);
}

/* adds the module for one function to the library. name has its length first; ordinal is
 * NOWORD to import the function by name, and words is the size of its parameters, only shown,
 * or NOWORD.
 * In 3.0 the name gets a zero byte behind it for the messages. With a name from a DLL that byte is the
 * low one of its ordinal, which the caller has read already.
 * bug: before 3.0, when the table of symbols is full, the message is "Duplicate symbol 'NAME' -1". For a
 * name from a DLL there is no .DEF file, so the message says "(null)" for the file.
 * bug: before 3.0 /v prints the name up to the next zero byte, but after a name from a DLL come its
 * ordinal's bytes. */
void addimport(char *name, int ordinal, int words)
{
	char *p;
	int result;

	if (dropwep && pstrcmp("\3WEP", name) == 0)
		return;
	result = addsymbol(name, (int)(lib_size >> 4));
#ifdef BC30
	if (result < 0)
		yyerror("Out of memory");
	else if (result > 0) {
		name[*name + 1] = 0;
		yyerror("Duplicate symbol '%s'", name + 1);
	}
#else
	if (result)
		yyerror("Duplicate symbol '%s' %d", name + 1, result);
#endif
	writetheadr(name);
	objrec.type = COMENT;
	p = objrec.data;
	*p++ = 0;
	*p++ = CC_OMFEXT;
	*p++ = IMPDEF;
	*p++ = ordinal != NOWORD;
	pstrcpy(p, name);
	p += *name + 1;
	pstrcpy(p, dllmodule);
	p += dllmodule[0] + 1;
	if (ordinal != NOWORD)
		*(int *)p = ordinal;
	else
		*(int *)p = 0;
	p += 2;
	objrec.length = p - objrec.data + 1;
	writerecord();
	if (verboseflag) {
#ifdef BC30
		name[*name + 1] = 0;
#endif
		printf("    %s", name + 1);
		if (ordinal != NOWORD)
			printf("@%d", ordinal);
		if (words != NOWORD)
			printf(" %d", words);
		printf("\n");
	}
	writemodend();
}
