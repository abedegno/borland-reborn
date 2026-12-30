/* opts: -ms -d */
/* opts101: -ml */
/* SETTINGS.C: the values of the options, with the IDE's defaults: an option that the project file
 * does not have, or has with this value, needs no switch. */
#include <stdio.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

/* The names unused_... are of variables that neither the code nor the table of options has. */
int opt_autodepend = 1;		/* check the dependencies of objects */
int unused_f4c = 1;
int opt_cpp = 0;		/* 1: compile everything as C++ (-P) */
int unused_f50 = 0;
int unused_f52 = 1;
int unused_f54 = 1;
int unused_f56 = 2;
int unused_f58 = 0;
int unused_f5a = 1;
int use_graphics = 1;		/* link GRAPHICS.LIB */
int debuginfo = 2;		/* debug information of the .EXE: 2 none */
/* identlen, errstop and warnstop of compopts, as they were typed */
char ident_length[4] = "32";
char maxerrors[5] = "25";
char maxwarnings[5] = "100";
char code_seg_name[30] = "*";	/* -zC */
char code_group_name[30] = "*";	/* -zP */
char code_class_name[30] = "*";	/* -zA */
char data_seg_name[30] = "*";	/* -zR */
char data_group_name[30] = "*";	/* -zS */
char data_class_name[30] = "*";	/* -zT */
char bss_seg_name[30] = "*";	/* -zD */
char bss_group_name[30] = "*";	/* -zG */
char bss_class_name[30] = "*";	/* -zB */
#ifndef TC101
char far_seg_name[30] = "*";	/* -zE */
char far_group_name[30] = "*";	/* -zF */
char far_class_name[30] = "*";	/* -zH */
#endif
char userdefs[127] = "";	/* -D: defines */
char unused_8[4] = "8";
char include_dirs[128] = "";	/* -I */
char objpath[68] = "";		/* -n: output directory */
char lib_dirs[128] = "";	/* -L: library directories */
char prog_args[128] = "";	/* the command line of a program that the IDE runs */
#ifndef TC101
char opt_text324[8] = "32767";
char opt_text325[8] = "4096";
char unused_512[8] = "512";
#endif
char unused_64[21] = "64";
char unused_134a[4] = { 1, 1, 0, 0 };

#ifndef TC101
COMPOPTS compopts = {
	0, 1, 0, 0, 0, 1, 1, 0, 0, 0,
	1, 25, 100, 32,			/* warn, errstop, warnstop, identlen */
	0, 0, 0,
	0, 0, 0, 0, 0, 0, 0,
	1, 1, 0,			/* stdframe, regvars, mergestr */
	0, 0, 0,
	0, 0, 1,			/* asmout, viaasm, underbars */
	{ 0, 0, 0 },
	{ code_seg_name, code_group_name, code_class_name,
	  data_seg_name, data_group_name, data_class_name,
	  bss_seg_name, bss_group_name, bss_class_name,
	  far_seg_name, far_group_name, far_class_name,
	  objpath, NULL, lib_dirs, include_dirs, userdefs, NULL },
	0, 3, 1, 0,			/* opt285, virtuals, enumints, headers */
	{ 0, 0, 0, 0, 0, 0, 0, 0, 0 },
	0, 0, 1,
	0, 0, 0, 0, DEF_THRESHOLD
};

/* the compiler's warnings. The table of options says which is which: most
 * have the option 600 + i or 601 + i. */
WARNING warnings[60] = {
	{ 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 },
	{ 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 },
	{ 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 1 },
	{ 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 1 },
	{ 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 1 },
	{ 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 0 },
	{ 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 },
	{ 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 0 }, { 0, 0, 0 },
	{ 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 },
	{ 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }, { 0, 0, 1 }
};
#endif
