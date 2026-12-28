/* opts: -ms -d */
/* PRJ2MAK.C: PRJ2MAK 2.0, which makes a makefile from a project file (.PRJ) of the IDE of Borland
 * C++ 2.0. The makefile also writes the compiler's configuration file (.CFG), with the options
 * of the project. This file has the command line and the order of the work. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"

extern SWITCH switches[];
extern char objpath[];

char *cfgfname;
char *prjfname;
char exename[80];		/* the file the project makes, with the output directory */
FILE *makfp;			/* NULL when not open, as the next two */
int switch_count;
FILE *cfgfile;			/* never opened: the makefile makes the .CFG file */
FILE *prjfile;
char *makfilename;

int any_nodebug = 0;		/* some file has no debug information. Set, never used. */
int writing = 1;		/* what the functions of SWITCHES.C do: 1: the option's value to the
				 * text of a switch, 0: the switch to a value. Always 1. */
char unused_flag = 1;
char idblock[] = "$*$*$*\2\5\0\2PRJ2MAK";	/* never read by PRJ2MAK itself */
char banner[] = "PRJ2MAK  2.0  Copyright (c) 1991 Borland International";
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
	if (errcount) {
		if (makfp)
			fclose(makfp);
		unlink(makfilename);
		if (cfgfile)
			fclose(cfgfile);
		unlink(cfgfname);
	}
}

/* PRJ2MAK project [makefile [config]] */
int main(int argc, char **argv)
{
	PRJNODE *files;
	TRANS *transfers;
	long start;
	OPTNODE *options;
	char linkopts[128];
	TARGET *target;

	puts(banner);
	if (argc < 2 || argc > 4) {
		puts(usage);
		return 0;
	}
	prjfname = strupr(add_ext(argv[1], ".PRJ", 0, 1));
	if ((prjfile = fopen(prjfname, "rb")) == NULL) {
		perror(prjfname);
		return 1;
	}
	/* the default names have no directory: they go into the current one */
	prjfname = strupr(add_ext(argv[1], ".PRJ", 0, 0));
	argv[1] = prjfname;
	makfilename = strupr(add_ext(argv[(argc > 2) + 1], ".MAK", argc < 3, 1));
	/* bug: with no config name but a makefile name, the usage text promises the makefile's
	 * name with .CFG; this takes the project's */
	cfgfname = strupr(add_ext(argv[(argc > 3) * 2 + 1], ".CFG", argc < 4, 1));
	if ((makfp = fopen(makfilename, "w")) == NULL) {
		perror(makfilename);
		return 1;
	}
	atexit(cleanup);

	if (!is_project(prjfile))
		error(msg_badprj);
	start = ftell(prjfile);
	switch_count = sort_switches(switches);
	options = read_options(prjfile);
	linkopts[0] = 0;
	strcpy(linkopts, linker_switches(options));
	strcpy(exename, exe_name(prjfname, objpath));
	fseek(prjfile, start, SEEK_SET);
	files = read_project(prjfile);
	fseek(prjfile, start, SEEK_SET);
	transfers = read_transfers(prjfile);
	target = build_targets(exename, files, transfers);
	fseek(prjfile, start, SEEK_SET);

	write_header(makfp, transfers);
	write_link(makfp, target, cfgfname, linkopts, transfers);
	target = target->next;
	while (target) {
		write_rule(makfp, target);
		target = target->next;
	}
	fseek(prjfile, start, SEEK_SET);
	write_config(makfp, options, cfgfname, makfilename);
	fclose(prjfile);
	fclose(makfp);
	prjfile = makfp = cfgfile = NULL;
	return 0;
}
