/* opts: -ml -O -Z -N -d -v */
/* opts30: -ml -O -Z -d -v -Y */
/*
 * TDUMP.C: the options, the choice of what to show, and the output routines of the other modules.
 */
#include <ctype.h>
#include <io.h>
#include <process.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include "TDUMP.H"

char asciiMode = 0;
char exeMode = 0;
char showRelocations = 1;
char showLines = 1;
char showNewExe = 1;
char hexMode = 0;
char objMode = 0;
char checkCrc = 0;
char debugSelf = 0;
char verbose = 0;
char demangle = 1;
#ifdef BC30
char usage[] =
	"Syntax:   TDUMP [options] InputFile [ListFile] [options]\n"
	"  -a      ASCII file display\n"
	"  -a7     Display file in 7-Bit mode\n"
	"  -b#     Offset into file for display\n"
	"  -e      Force Executable file display\n"
	"  -el     Disable line number display\n"
	"  -er     Disable relocation record display\n"
	"  -ex     Disable New Executable Display\n"
	"  -h      Force hexadecimal file display\n"
	"  -l      Library format file Display\n"
	"  -m      Disable C++ name de-mangling\n"
	"  -o      Force .OBJ format file display\n"
	"  -oc     CRC Check .OBJ file records\n"
	"  -oiID   Include .OBJ file record \"ID\" (i.e. -oiPUBDEF)\n"
	"  -oxID   Exclude .OBJ file record \"ID\"\n"
	"  -v      Verbose display\n"
	"TDUMP will display the following file types & information:\n"
	"DOS Executable files\n"
	"New Executable files & Linear Executable files\n"
	"OMF files (.OBJ & .LIB)\n"
	"Turbo Debugger symbolic debug information\n"
	"Microsoft symbolic debug information";
char title[] = "Turbo Dump  Version 3.0 Copyright (c) 1988, 1991 Borland International\n";
#else
char usage[] =
	"Syntax:   TDUMP [options] InputFile [ListFile] [options]\n\n"
	"TDUMP dumps InputFile (executable or object) file information.\n\n"
	"  -a      ASCII File Display\n"
	"  -a7     Display File in 7-Bit Mode\n"
	"  -b#     Offset into file for Display\n"
	"  -e      DOS Executable File Display\n"
	"  -el     Disable Line Number Display\n"
	"  -er     Disable Relocation Record Display\n"
	"  -ex     Disable New Executable Header Display\n"
	"  -h      Hexadecimal File Display\n"
	"  -l      Library Format File Display\n"
	"  -m      Disable C++ name de-mangling\n"
	"  -o      Object Format File Display\n"
	"  -oc     CRC Check Object File Records\n"
	"  -oiID   Include Object File Record \"ID\"\n"
	"  -oxID   Exclude Object File Record \"ID\"\n"
	"  -v      Verbatim Record Display\n";
char title[] =
	"Turbo Dump  Version 2.51 Copyright (c) 1988, 1991 Borland International\n\n";
#endif
/* a mark and the program's name; what the numbers are is not known. Nothing reads it. */
#ifdef BC30
char idblock[16] = "$*$*$*\0\5\0\3TDUMP";
char outputOn = 1;
#else
char idblock[16] = "$*$*$*\0\7\5\2TDUMP";
int outputOn = 1;
#endif
long fileOffset = 0;
char yes[] = "Yes";
char no[] = "No ";

FILE *inFile;
FILE *outputFile;
char timeBuffer[40];
char nameBuffer[128];

long parseNumber(char *s);

/* the options, and then what fits the option or the extension of the file; anything else is shown in
   hexadecimal */
int main(int argc, char **argv)
{
#ifdef BC30
	char needInput;
#else
	int needInput;
#endif
	char *p;
	int margin;
	int handle;
	int found;			/* bug: not set for -o alone, or for -o and another letter */
	unsigned magic;
	char inName[80];
	char outName[80];

	needInput = 1;
	p = &idblock[6];
	fprintf(stderr, title);
	if (!isatty(1))
		fprintf(stdout, title);
	if (argc < 2) {
		puts(usage);
		exit(0);
	}
	argc--;
	argv++;
	inName[0] = outName[0] = 0;
	while (argc--) {
		if (**argv != '-' && **argv != '/') {
			strcpy(needInput ? inName : outName, *argv);
			needInput = 0;
		} else {
			p = strupr(*argv + 1);
			switch (*p) {
			case 'A':
				asciiMode = 1;
				if (p[1] == '7')
					asciiMode++;
				break;
			case 'B':
				fileOffset = parseNumber(++p);
				break;
			case 'E':
				exeMode = 1;
				while (*p) {
					if (*p == 'L')
						showLines = 0;
					if (*p == 'R')
						showRelocations = 0;
					if (*p == 'X')
						showNewExe = 0;
					p++;
				}
				break;
			case 'H':
				hexMode = 1;
				break;
			case 'V':
				verbose = 1;
				break;
			case 'L':
				objMode = 1;
				break;
			case 'O':		/* bug: C, for checkCrc, is forgotten in both versions */
				p++;
				if (*p == 'I') {
					if (!objMode)
						setAllRecords(0);
					found = setRecordFilter(p + 1, 1);
				}
				if (*p == 'X') {
					if (!objMode)
						setAllRecords(1);
					found = setRecordFilter(p + 1, 0);
				}
				if (!found)
					fatal("Undefined record name in switch: %s", p + 1);
				objMode = 1;
				break;
			case '=':
				debugSelf = 1;
				break;
			case 'M':
				demangle = 0;
				break;
			default:
				fatal("Invalid Command Switch %s.", p);
			}
		}
		argv++;
	}
	if (needInput)
		fatal("No file name given on command line.");
	strupr(inName);
	if (!strchr(inName, '.'))
		if (objMode)
			strcat(inName, ".OBJ");
		else
			strcat(inName, ".EXE");
	strupr(outName);
	if ((inFile = fopen(inName, "rb")) == NULL)
		fatal("Can not open input file %s.", inName);
	handle = fileno(inFile);
	if (isatty(handle))
		fatal("Can not read input from a device.");
	if (outName[0]) {
		if ((outputFile = fopen(outName, "w")) == NULL)
			fatal("Can not open output file %s.\n", outName);
		p = &idblock[6];
		fprintf(outputFile, title);
	} else
		outputFile = stdout;
	if (!isatty(fileno(outputFile)))
		setvbuf(outputFile, NULL, _IOFBF, 0x4000);
	margin = 25 - strlen(inName) / 2;
	fprintf(outputFile, "%*sDisplay of File %s\n", margin, " ", inName);
	p = strrchr(inName, '.');
	fseek(inFile, fileOffset, SEEK_SET);
	if (hexMode)
		dumpHex(inFile, outputFile);
	else if (asciiMode)
		dumpAscii(inFile);
	else if (exeMode || !strcmp(".EXE", p) || !strcmp(".DLL", p)
#ifdef BC30
			|| !strcmp(".386", p)
#endif
			)
		dumpExe(inFile);
	else if (objMode || !strcmp(".OBJ", p) || !strcmp(".LIB", p))
		dumpObj(inFile);
#ifndef BC30
	else if (!strcmp(".YO", p) || !strcmp(".OVY", p))
		dumpYalta(inFile);
#endif
	else if (!strcmp(".TDS", p)) {
		fread(&magic, 1, sizeof magic, inFile);
		fseek(inFile, 0, SEEK_SET);
		if (magic == DEBUG_MAGIC)
			outDebugInfo(inFile, 0);
		else {
			dumpHex(inFile, outputFile);
		}
	}
#ifdef BC30
	else if (!strcmp(".SYM", p))
		dumpMapSym(inFile);
#endif
	else
		dumpHex(inFile, outputFile);
	outputOn = 1;
	outChar('\n');
	out("");
	return 0;
}

/* as printf(); ends the program */
void fatal(char *format, ...)
{
	va_list args;

	va_start(args, format);
	fprintf(stderr, "ERROR: ");
	vfprintf(stderr, format, args);
	fprintf(stderr, "\n");
	exit(100);
}

/* ends the program when p is NULL. what is the thing that was loaded */
void checkMemory(void *p, char *what)
{
	if (p == NULL)
		fatal("Out of memory loading %s.", what);
}

/* as printf() to the output file. Control characters below a line end, at the start, are so many spaces each */
void out(char *format, ...)
{
	va_list args;
#ifdef BC30
	int n;
	int written;

	if (outputOn) {
		va_start(args, format);
		while (*(unsigned char *)format < '\n' && *format) {
			n = *(unsigned char *)format++;
			while (n--)
				putc(' ', outputFile);
		}
		written = vfprintf(outputFile, format, args);
		if (written == EOF) {
			fatal("Can not write to output file.");
			exit(200);	/* bug: fatal() has ended the program, with 100 */
		}
	}
#else
	int n;

	if (outputOn) {
		va_start(args, format);
		while (*format < '\n' && *format) {
			n = *format++;
			while (n--)
				putc(' ', outputFile);
		}
		n = vfprintf(outputFile, format, args);
		if (n < 0)
			fatal("Can not write to output file.");
	}
#endif
}

void outChar(char c)
{
	if (outputOn)
		putc(c, outputFile);
}

/* for the list */
char *yesNo(int flag)
{
	return flag ? yes : no;
}

#ifdef BC30
/* the same for a bit of a long */
char *longYesNo(long flag)
{
	return flag ? yes : no;
}
#endif

/* a string with its length in the first byte, with C++ names as they were written */
char *pascalString(unsigned char *p)
{
	char *to;
	unsigned char *from;
#ifdef BC30
	unsigned n;
#else
	int n;
#endif
	char mangled[128];

	to = nameBuffer;
	from = p;
	if ((n = *from++, n) > 127)	/* match: tests n again, not the byte just read */
		n = 127;
	while (n--)
		*to++ = *from++;
	*to = 0;
	if (demangle) {
		strcpy(mangled, nameBuffer);
		unmangle(mangled, nameBuffer, 128, NULL, NULL, 1);
	}
	return nameBuffer;
}

/* the time of a file. It changes the hour in *t to that of a clock with 12 */
char *timeText(struct ftime *t)
{
	struct ftime *f;
	char suffix;

	f = t;
	suffix = f->ft_hour >= 12 ? 'p' : 'a';
	if (f->ft_hour > 12)
		f->ft_hour -= 12;
	sprintf(timeBuffer, "%02d/%02d/%2d  %02d:%02d %cm", f->ft_month, f->ft_day,
		f->ft_year + 80, f->ft_hour, f->ft_min, suffix);
	return timeBuffer;
}

/* 16 bytes a line, and the characters behind them */
void dumpBytes(unsigned char *p, int count)
{
#ifdef BC30
	unsigned offset;
	unsigned column;
	char text[17];

	column = 0;
#else
	int offset;
	int column;
	char text[17];

#endif
	offset = 0;
	if (outputOn) {
		text[0] = text[16] = 0;
		while (count--) {
			column = offset % 16;
			if (column == 0)
				if (offset)
					out("  %s\n    %04X: ", text, offset);
				else
					out("    %04X: ", offset);
			if (column == 8)
				outChar(' ');
			text[column] = *p >= ' ' && *p <= '~' ? *p : '.';
			out("%02X ", *p++);
			offset++;
		}
		text[column + 1] = 0;
		column = 45 - column * 3 + (column > 7 ? 0 : 1);
		out("  %*s%s\n", column, " ", text);
	}
}

/* a line with a label and a number, in hexadecimal and decimal */
void outWord(char *label, unsigned value)
{
	out("%-50s  %04Xh  (%6u. )\n", label, value, value);
}

/* the same for a long */
void outLong(char *label, unsigned long value)
{
	out("%-48s  %06lXh  (%6lu. )\n", label, value, value);
}

/* the number of -b: decimal, 0x hexadecimal or 0 octal */
long parseNumber(char *s)
{
	long n;

	n = 0;
	strupr(s);
	while (*s == ' ' || *s == '\t' || *s == '\n')
		s++;
	if (*s == '0') {
		s++;
		if (*s == 'X') {
			while (isxdigit(*++s)) {
				n *= 16;
				n += *s > '9' ? *s - 'A' + 10 : *s - '0';
			}
		} else
			while (*s >= '0' && *s <= '7') {
				n *= 8;
				n += *s - '0';
				s++;
			}
	} else
		while (isdigit(*s)) {
			n *= 10;
			n += *s - '0';
			s++;
		}
	return n;
}
