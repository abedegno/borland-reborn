/* MAIN.C: TEMC, the Turbo Editor Macro Compiler: compiles a script (.TEM) with keys and macros for
 * the editor of the Borland C++ environment into the environment's configuration file.
 *
 *	TEMC [-c] <input-file>[.TEM] <config-file>
 *
 * Without -c, the keys of the script are added to those that the file has already. The version of
 * Turbo C++ 1.01 has no -c, and always does that. */
/* opts: -mc -N -d -K -O -Z -G -y */
/* opts101: -mc -d -K -O -Z -G */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dir.h>
#include <dos.h>
#include <io.h>
#include <fcntl.h>
#include "TEMC.H"
#include "CONFIG.H"

#define DOS_IOCTL_GET	0x4400
#define IOCTL_DEVICE	0x80		/* the handle is a device, not a file */
#define READ_MAX	0x7FFF		/* bytes of one read() */

/* the end after an error in the arguments; 2.0 says first how to use TEMC */
#ifdef TC101
#define QUIT(code)	exit(code)
#else
#define QUIT(code)	usage(code)
#endif

/* marks the program and its version, 2.0 or 1.1; not used here */
#ifdef TC101
#ifdef TC100
char idBlock[] = "$*$*$*\1\10\0\1TEMC";
#else
char idBlock[] = "$*$*$*\1\12\0\1TEMC";
#endif
#else
char idBlock[] = "$*$*$*\1\0\0\2TEMC";
#endif
int warnings = 0;
int unusedFlag = 1;		/* not used */
#ifndef TC101
char createNew = 0;		/* -c: begin with an empty table */
#endif

char nameBuffer[80];		/* addExtension()'s result */

/* Gives name the extension ext, if it has none or force is set. */
char *addExtension(char *name, char *ext, int force)
{
	char drive[MAXDRIVE], dir[MAXDIR], file[MAXFILE];

	if (!(fnsplit(name, drive, dir, file, NULL) & EXTENSION) || force) {
		fnmerge(nameBuffer, drive, dir, file, ext);
		return nameBuffer;
	}
	return name;
}

#ifndef TC101	/* it has no -c, and the arguments have fixed places */
/* Prints how to use TEMC, and ends it. */
void usage(int code)
{
	puts("\n  Turbo Editor Macro Language Compiler\n"
	     "  Syntax: TEMC [-c] <input-file>[.TEM] <config-file>\n"
	     "\n"
	     "  Use the -c option to create a new command table.\n"
	     "  The default is to update the existing table.\n");
	exit(code);
}

/* Goes to the next argument that is not -c, and notes any -c on the way. The -c can thus be
 * anywhere. */
void nextArgument(int *argc, char ***argv)
{
	if (*argc <= 0)
		return;
	(*argv)++;
	(*argc)--;
	while (*argc != 0 && (stricmp(**argv, "-c") == 0 || stricmp(**argv, "/c") == 0)) {
		createNew = 1;
		(*argv)++;
		(*argc)--;
	}
}
#endif

/* bug: returns 1 after a good run, and 0 after one with errors, so that a batch file or MAKE takes
 * a good run for a failed one. */
int main(int argc, char **argv)
{
#ifdef TC101
	int count;
	int config, file;
	unsigned total;
#else
	int config;
	int count;
#endif
	int result;
#ifndef TC101
	int file;
	int total;
#endif
	long length;
	char *text;
#ifdef TC101
	struct time now[2];		/* only the first is used */
#else
	struct time now[1];
#endif
	int hour, min, sec, hund;	/* when the parser began */
	int hour2, min2, sec2, hund2;	/* when it ended, and then the difference */

#ifdef TC101
#ifdef TC100
	puts("TEMC  Version 1.0  Copyright (c) 1989, 1990 Borland International");
#else
	puts("TEMC  Version 1.01 Copyright (c) 1989, 1990 Borland International");
#endif
	if (argc < 3) {
		puts("\n  Turbo Editor Macro Language Compiler\n"
		     "  Syntax: TEMC <input-file>[.TEM] <config-file>\n");
		return 1;
	}
	scriptPath = strupr(strdup(addExtension(argv[1], ".TEM", 0)));
#else
	puts("TEMC  Version 2.0  Copyright (c) 1989, 1991 Borland International");
	nextArgument(&argc, &argv);
	if (argc < 2)
		usage(1);
	scriptPath = strupr(strdup(addExtension(*argv, ".TEM", 0)));
#endif
	file = open(scriptPath, 0);
	if (file < 0) {
		printf("File %s not found.\n", scriptPath);
		QUIT(2);
	}
	_AX = DOS_IOCTL_GET;		/* is it a device? */
	_BX = file;
	geninterrupt(0x21);
	if (_DX & IOCTL_DEVICE) {
#ifdef TC101
		printf("Cannot read input from a device.");
#else
		printf("%s is the name of a device, not a file.\n", scriptPath);
#endif
		QUIT(8);
	}
	length = filelength(file);
	if (length > 0xFFF0L) {
		printf("File %s larger than 64K.\n", scriptPath);
		QUIT(3);
	}
	/* bug: the Ctrl-Z below needs one byte more. That byte is past the block if the file has no
	 * carriage returns, which read() takes out. */
	if ((text = malloc((unsigned)length)) == NULL) {
		printf("Cannot allocate memory for file.\n");
		exit(4);
	}
	if ((count = read(file, text, READ_MAX)) == 0) {
		printf("File %s is empty.\n", scriptPath);
		QUIT(5);
	}
	total = count;
	if (count > 0)
		count = read(file, text + count, READ_MAX);
	if (count < 0) {
		printf("Read error on file %s.\n", scriptPath);
		exit(6);
	}
	close(file);
#ifdef TC101
	configName = argv[2];
	config = open(configName, 0);
	if (config < 0) {	/* it does not make a new file */
		printf("File %s not found.\n", configName);
		exit(2);
	}
#else
	nextArgument(&argc, &argv);
	if (argc < 1)
		usage(1);
	configName = *argv;
	nextArgument(&argc, &argv);
	if (argc > 0)
		usage(1);
	config = open(configName, 0);
	if (config < 0) {
		createNew = 1;
		createConfig(configName);	/* stays, with no table, if the script has errors */
		config = open(configName, 0);
		if (config < 0) {
			printf("Can't create new file %s.\n", configName);
			usage(2);
		}
	}
#endif
	if (config > 0) {
		_AX = DOS_IOCTL_GET;		/* is it a device? */
		_BX = config;
		geninterrupt(0x21);
		if (_DX & IOCTL_DEVICE) {
#ifdef TC101
			printf("Cannot write output to a device.");
#else
			printf("%s is the name of a device, not a file.\n", configName);
#endif
			QUIT(8);
		}
		close(config);
	}
	total += count;
	lineNo = 1;
	thisLine = tokenEndPos = text;
	text[total++] = CTRL_Z;
	tokensAhead = 10;
	initActions();
	initScanner();
	gettime(now);
	hour = now->ti_hour;
	min = now->ti_min;
	sec = now->ti_sec;
	hund = now->ti_hund;
	result = parse();
	gettime(now);
	hour2 = now->ti_hour;
	min2 = now->ti_min;
	sec2 = now->ti_sec;
	hund2 = now->ti_hund;
	if (result == 0)
		printf("No errors, ");
	else if (result > 0)
		printf("%d Error%s, ", result, result == 1 ? "" : "s");
	else
		printf("%d Fatal Error%s, ", -result, result == -1 ? "" : "s");
	if (warnings == 0)
		printf("No warnings, ");
	else
		printf("%d Warning%s, ", warnings, warnings == 1 ? "" : "s");
	/* bug: lines inside comments are missing; see scan() */
	printf("%d lines, ", lineNo - 1);
	hund2 -= hund;
	if (hund2 < 0) {
		hund2 += 100;
		sec2--;
	}
	sec2 -= sec;
	if (sec2 < 0) {
		sec2 += 60;
		min2--;
	}
	min2 -= min;
	if (min2 < 0) {
		min2 += 60;
		hour2--;
	}
	hour2 -= hour;
	if (hour2 < 0)
		hour2 += 24;
	if (hour2 > 0)
		printf("%d hr ", hour2);
	if (min2 > 0)
		printf("%d min ", min2);
	printf("%d.", sec2);
	printf("%02d sec.\n", hund2);
	return result != 0 ? 0 : 1;
}
