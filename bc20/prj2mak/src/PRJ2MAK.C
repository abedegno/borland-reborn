/* opts: -ms -d */
/* opts101: -ml */
/* PRJ2MAK.C: PRJ2MAK 2.0, which makes a makefile from a project file (.PRJ) of the IDE of Borland
 * C++ 2.0. The makefile also writes the compiler's configuration file (.CFG), with the options
 * of the project. This file has the command line and the order of the work. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"

#ifndef TC101
extern SWITCH switches[];
#endif
extern char objpath[];

char *cfgfilename;
char *prjfilename;
char exename[80];		/* the file the project makes, with the output directory */
FILE *makfp;			/* NULL when not open, as the next two */
#ifndef TC101
int switch_count;
#endif
FILE *cfgfile;			/* never opened: the makefile makes the .CFG file */
FILE *prjfile;
char *makfilename;

int any_nodebug = 0;		/* some file has no debug information. Set, never used. */
#ifndef TC101
int writing = 1;		/* what the functions of SWITCHES.C do: 1: the option's value to the
				 * text of a switch, 0: the switch to a value. Always 1. */
#endif
char unused_flag = 1;
/* idblock is never read by PRJ2MAK itself */
#ifdef TC101
char idblock[] = "$*$*$*\1\25\0\1PRJ2MAK";
char banner[] = "PRJ2MAK  1.0  Copyright (c) 1990 Borland International";
#else
char idblock[] = "$*$*$*\2\5\0\2PRJ2MAK";
char banner[] = "PRJ2MAK  2.0  Copyright (c) 1991 Borland International";
#endif
char usage[] =
	"Syntax:  PRJ2MAK <project-file>[.PRJ] [<makefile>[.MAK] [<config>[.CFG]]]\n\n"
	"Convert a .PRJ file to a .MAK file for use with the MAKE utility.\n\n"
	"The default name for the new MAKE file is the base file name of the .PRJ\n"
	"file with the extension .MAK.  The default name for the new .CFG file is\n"
	"the base file name of the .MAK file with the extension .CFG.";

/* run at exit: after an error, closes and deletes the unfinished makefile.
 * bug: it deletes the .CFG file too, which PRJ2MAK did not make: an older one of that name is
 * lost. */
void cleanup(void)
{
	if (err_count) {
		if (makfp)
			fclose(makfp);
		unlink(makfilename);
		if (cfgfile)
			fclose(cfgfile);
		unlink(cfgfilename);
	}
}

/* PRJ2MAK project [makefile [config]] */
int main(int argc, char **argv)
{
	PRJNODE *files;
	TRANS *transfers;
#ifdef TC101
	TARGET *target;
#endif
	long start;
	OPTNODE *options;
	char linkopts[128];
#ifndef TC101
	TARGET *target;
#endif

	puts(banner);
	if (argc < 2 || argc > 4) {
		puts(usage);
		return 0;
	}
	prjfilename = strupr(add_ext(argv[1], ".PRJ", 0, 1));
	if ((prjfile = fopen(prjfilename, "rb")) == NULL) {
		perror(prjfilename);
		return 1;
	}
	/* the default names have no directory: they go into the current one */
	prjfilename = strupr(add_ext(argv[1], ".PRJ", 0, 0));
	argv[1] = prjfilename;
	makfilename = strupr(add_ext(argv[(argc > 2) + 1], ".MAK", argc < 3, 1));
	/* bug: with no config name but a makefile name, the usage text promises the makefile's
	 * name with .CFG; this takes the project's */
	cfgfilename = strupr(add_ext(argv[(argc > 3) * 2 + 1], ".CFG", argc < 4, 1));
	if ((makfp = fopen(makfilename, "w")) == NULL) {
		perror(makfilename);
		return 1;
	}
	atexit(cleanup);

	if (!is_project(prjfile))
		error(msg_badprj);
	start = ftell(prjfile);
#ifndef TC101
	switch_count = sort_switches(switches);
#endif
	options = read_options(prjfile);
	linkopts[0] = 0;
	strcpy(linkopts, linker_switches(options));
	strcpy(exename, exe_name(prjfilename, objpath));
	fseek(prjfile, start, SEEK_SET);
	files = read_project(prjfile);
	fseek(prjfile, start, SEEK_SET);
	transfers = read_transfers(prjfile);
	target = build_targets(exename, files, transfers);
	fseek(prjfile, start, SEEK_SET);

	write_header(makfp, transfers);
#ifdef TC101
	write_link(makfp, target, cfgfilename, linkopts);
#else
	write_link(makfp, target, cfgfilename, linkopts, transfers);
#endif
	target = target->next;
	while (target) {
		write_rule(makfp, target);
		target = target->next;
	}
	fseek(prjfile, start, SEEK_SET);
	write_config(makfp, options, cfgfilename, makfilename);
#ifdef TC101
	finish_makefile(makfp);
#endif
	fclose(prjfile);
	fclose(makfp);
#ifdef TC101
	fclose(cfgfile);		/* bug: NULL */
#endif
	prjfile = makfp = cfgfile = NULL;
	return 0;
}
