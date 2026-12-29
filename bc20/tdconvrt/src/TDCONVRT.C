/* opts: -mm -O -d */
/*
 * TDCONVRT: turns the CodeView symbols of a program into Turbo Debugger's.
 *
 * This file has the command line, the names of the files, and the messages.
 */
#include <fcntl.h>
#include <io.h>
#include <process.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include <dir.h>
#include <sys\stat.h>
#include "TDCONVRT.H"

#define MOST_ERRORS	10

char untranslatable[] = "Symbol table contains untranslatable fields";
char badSymbols[] = "Symbol table has invalid format";
char silent = 0;			/* -s */
char separate = 0;			/* -c: the symbols go to a .TDS file */
char fromDbg = 0;			/* the input is a .DBG file: it has only symbols */
char tempName[] = "XXXXXX";
char bySegment = 0;			/* never set: how to sort the symbols */
char banner[] = "\nTDCONVRT Version 2.5 Copyright (c) 1988, 1991 Borland International\n\n";
char usage[] = "Syntax: TDCONVRT [options] InFile [OutFile]\n\n"
	"  -c   Create separate .tds file containing symbols\n"
	"  -s   Silent operation, no messages to console\n\n"
	"TDCONVRT converts Codeview executable file InFile to Turbo Debugger format";
int warnings = 0;

/* match: the compiler puts these in the order of a sum over their names */
int inFile, tmpFile, outFile;
char *inName;
char *outName;
char outIsTemporary;			/* it gets the input's name in the end */

char *defaultExtension(char *name, char *extension);
char *replaceExtension(char *name, char *extension);

void showBanner(void)
{
	message(banner);
}

/* one switch; letter is what follows the - */
void option(register char *letter)
{
	switch (*letter) {
	case 'C':
	case 'c':
		separate++;
		break;
	case '?':
	case 'H':
	case 'h':
		fatal(usage);
		break;
	case 'S':
	case 's':
		silent = 1;
		break;
	default:
		showBanner();
		fatal("Invalid switch: %s", letter);
	}
}

/* closes all, and deletes the temporary file */
void closeFiles(void)
{
	if (inFile)
		close(inFile);
	if (tmpFile)
		close(tmpFile);
	if (outFile)
		close(outFile);
	unlink(tempName);
}

/* the output has a temporary name until it is complete, unless there is an OutFile */
int main(int argc, register char **argv)
{
	register char *name;
	char *slash;

	while (--argc && **++argv == '-')
		option(++*argv);
	showBanner();
	if (argc < 1 || argc > 2)
		fatal(usage);
	if ((inFile = open(inName = defaultExtension(*argv++, "exe"), O_RDONLY | O_BINARY)) == -1) {
		if ((inFile = open(inName = defaultExtension(*--argv, "dbg"), O_RDONLY | O_BINARY)) != -1) {
			fromDbg = 1;
			separate = 1;
			argv++;
		} else
			fatal("File not found: %s", defaultExtension(*argv, "exe"));
	}
	/* bug: OutFile may be InFile. Then the next open() empties the input, and fatal() deletes it. */
	if (argc == 2 && !fromDbg)
		outName = defaultExtension(*argv, separate ? "tds" : "exe");
	else {
		outIsTemporary = 1;
		outName = allocate(strlen(inName) + sizeof "XXXXXX");
		strcpy(outName, inName);
		name = strchr(outName, ':');
		name = name == 0 ? outName : name + 1;
		slash = strrchr(name, '\\');
		name = slash == 0 ? name : slash + 1;
		strcpy(name, "XXXXXX");
		if (mktemp(outName) != outName)
			fatal("Can't create file: %s", fileName(-1));
	}
	if ((outFile = open(outName, O_RDWR | O_CREAT | O_TRUNC | O_BINARY, S_IREAD | S_IWRITE)) == -1)
		fatal("Can't create file: %s", outName);
	if (mktemp(tempName) != tempName
			|| (tmpFile = open(tempName, O_RDWR | O_CREAT | O_TRUNC | O_BINARY, S_IREAD | S_IWRITE)) == -1)
		fatal("Can't create file: %s", fileName(-1));
	openSymbols();
	writeOutput();
	closeFiles();
	if (outIsTemporary) {
		if (separate)
			inName = replaceExtension(inName, "tds");
		unlink(inName);
		rename(outName, inName);
	}
	return 0;
}

/* not used */
char *addExtension(register char *name, char *extension)
{
	register int length;

	length = strlen(name);
	if (*extension != '.')
		name[length++] = '.';
	strcpy(name + length, extension);
	return name;
}

/* the dot of a name's extension, or NULL */
char *findExtension(register char *name)
{
	register char *dot;
	char *slash;

	if ((dot = strrchr(name, '.')) != 0) {
		slash = strrchr(name, '\\');
		if (dot > slash)
			return dot;
	}
	return 0;
}

/* name, with the extension added when it has none */
char *defaultExtension(register char *name, register char *extension)
{
	if (findExtension(name) == 0)
		return replaceExtension(name, extension);
	else
		return name;
}

/* a new string. NAME loses its extension too. */
char *replaceExtension(char *name, char *extension)
{
	register char *new;
	register char *dot;

	new = allocate(strlen(name) + 5);
	if ((dot = findExtension(name)) != 0)
		*dot = 0;
	strcpy(new, name);
	strcat(new, ".");
	strcat(new, extension);
	return new;
}

/* as printf(); too many warnings end the program */
void warning(register char *format, ...)
{
	register va_list arguments;

	if (!silent) {
		arguments = _va_ptr;
		vprintf(format, arguments);
	}
	if (++warnings > MOST_ERRORS)
		fatal("Too many errors");
}

/* as printf(). Ends the program, and deletes the output and the temporary file */
void fatal(register char *format, ...)
{
	register va_list arguments;

	if (!silent) {
		arguments = _va_ptr;
		printf("\n");
		vprintf(format, arguments);
		printf("\n");
	}
	closeFiles();
	if (tmpFile)
		unlink(tempName);
	unlink(outName);
	exit(1);
}

/* as printf(), unless -s is used */
void message(register char *format, ...)
{
	register va_list arguments;

	if (!silent) {
		arguments = _va_ptr;
		vprintf(format, arguments);
	}
}
