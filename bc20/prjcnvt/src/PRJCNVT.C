/* opts: -ms */
/* opts101: -ml */
/* PRJCNVT.C: PRJCNVT 2.0, which makes a Borland C++ 2.0 project file (.PRJ) from a project of
 * Turbo C 1.0, 1.5 or 2.0: the command line and the order of the work. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <io.h>
#include "PRJFILE.H"
#include "PRJCNVT.H"

char *infilename;		/* the file being read; later the old project file, or its .BAK name */
#ifndef TC101
FILE *mapfile;			/* never used */
#endif
FILE *outfile;			/* the new project file, while it is open */
FILE *infile;
char *outfilename;

#ifdef TC101
char banner[] = "PRJCNVT 1.0  Copyright (C) 1990 Borland International.";
#else
char banner[] = "PRJCNVT 2.0  Copyright (C) 1990, 1991 Borland International.";
#endif
#ifdef TC101
#define PRODUCT	"Turbo C++ 1.0"
#define SHORT	"TC++ 1.0"
#define OLD	"2.0"
#elif defined(BC30)
#define PRODUCT	"Borland C++ 3.0"
#define SHORT	"BC++ 3.0"
#define OLD	"TC 2.0"
#else
#define PRODUCT	"Borland C++ 2.0"
#define SHORT	"BC++ 2.0"
#define OLD	"TC 2.0"
#endif
char usage[] =
	"\nConverts Turbo C 1.0, 1.5 or 2.0 style project files to\n"
	PRODUCT " project files.\n\n"
	"  Syntax:\n"
	"    PRJCNVT infile[.prj] [outfile[.prj]]\n"
	"      or\n"
	"    PRJCNVT infile[.tc]  [outfile[.prj]]\n\n"
	"   If a configuration file is specified as input, it must have a\n"
	"project file defined.  The compiler options in the .CFG file\n"
	"and the dependencies in the " OLD " style .PRJ file will be placed \n"
	"into the corresponding " SHORT " style .PRJ file.\n"
	"   If a project file is specified as input, only dependencies\n"
	"information will be placed into the " SHORT " style .PRJ file.  All \n"
	"compiler options will remain default.\n"
	"   If no extension is provided .TC is assumed.  If no .TC file\n"
	"is found a .PRJ file will be looked for.\n"
	"   The default name of the output file is the base name of the\n"
	"input file with the extension .PRJ (i.e. FOO.TC will turn into\n"
	"FOO.PRJ).  If the input and the output name are the same, the\n"
	"the old file will be renamed to a .BAK file.";
/* never read by PRJCNVT itself */
#ifdef TC101
char idblock[] = "$*$*$*\1\5\0\1PRJCNVT";
#elif defined(BC30)
char idblock[] = "$*$*$*\1\3\0\2PRJCNVT";
#else
char idblock[] = "$*$*$*\1\0\0\2PRJCNVT";
#endif

/* run at exit: after an error, closes and deletes the unfinished output file */
void cleanup(void)
{
	if (error_count) {
		if (outfile)
			fclose(outfile);
#ifdef BC30
		if (stricmp(infilename, outfilename))	/* not the user's own file */
#endif
			unlink(outfilename);
	}
}

/* PRJCNVT infile [outfile] */
int main(int argc, char **argv)
{
#ifndef TC101
	int config;
	char msg[128];

#endif
	puts(banner);
	if (argc < 2 || argc > 3) {
		puts(usage);
		return 0;
	}
	infilename = add_ext(argv[1], ".TC", 0);
	if (!file_stamp(infilename)) {
		infilename = add_ext(argv[1], ".PRJ", 0);
		if (!file_stamp(infilename))
			error(msg_nofile);
	}
	outfilename = add_ext(argv[(argc != 2) + 1], ".PRJ", argc == 2);
#ifdef TC101
	if (stricmp(infilename, outfilename) == 0) {
		infilename = add_ext(infilename, ".BAK", 1);
		unlink(infilename);
		if (rename(outfilename, infilename)) {
			perror(outfilename);
			return 1;
		}
	}

	if ((infile = fopen(infilename, "rb")) == NULL) {
		perror(infilename);
		error_count = 1;
		return 1;
	}
	if ((outfile = fopen(outfilename, "wb")) == NULL) {
		perror(outfilename);
		error_count = 1;
		return 1;
	}
	atexit(cleanup);
	write_header(outfile);
	if (is_config(infile, CFG_VERSION)) {
		read_config(infile);
		write_options(outfile);
		if (projfilename[0] == 0)
			error("No project file specified in configuration file.");
		/* bug: infilename has only the room of the configuration file's name */
		strcpy(infilename, projfilename);
	}
	fclose(infile);
#else
	atexit(cleanup);

	if ((infile = fopen(infilename, "rb")) == NULL) {
		perror(infilename);
		error_count = 1;
		return 1;
	}
	if (is_project(infile)) {
		error("Input file is already a Borland C++ project file");
		error_count = 1;
		return 1;
	}
	rewind(infile);
	if ((config = is_config(infile, CFG_VERSION)) != 0) {
		read_config(infile);
		if (projfilename[0] == 0)
			error("No project file specified in configuration file.");
		if (access(projfilename, 0)) {
			/* bug: no argument for the %s, so the message has garbage for the name */
			sprintf(msg, "%s : Project file does not exist\n");
			error(msg);
		}
		infilename = projfilename;
	}
	fclose(infile);

	if (stricmp(infilename, outfilename) == 0) {
		infilename = add_ext(infilename, ".BAK", 1);
		unlink(infilename);
		printf(msg_renaming, strupr(outfilename), strupr(infilename));
		if (rename(outfilename, infilename)) {
			perror(outfilename);
			return 1;
		}
	}

	if ((outfile = fopen(outfilename, "wb")) == NULL) {
		perror(outfilename);
		error_count = 1;
		return 1;
	}
	write_header(outfile);
	if (config)
		write_options(outfile);
#endif
	if ((infile = fopen(infilename, "r")) == NULL) {
		perror(infilename);
		error_count = 1;
		return 1;
	}
	convert(infile, outfile);
	write_end(outfile);
	fclose(outfile);
	outfile = NULL;
	fclose(infile);
	infile = NULL;
	return 0;
}
