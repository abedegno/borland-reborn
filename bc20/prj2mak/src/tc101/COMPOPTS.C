/* opts: -ml */
/* COMPOPTS.C of PRJ2MAK 1.0: the options of the compiler, with the IDE's defaults. */
#include <stdio.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

extern char far_seg_name[], far_group_name[], far_class_name[];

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
	0, 0, 1, 0,			/* opt285, virtuals, enumints, headers */
	{ 0, 0, 0, 0, 0, 0 },
	1, 1				/* outline */
};

/* no option of the project file sets them */
char far_seg_name[] = "*";
char far_group_name[] = "*";
char far_class_name[] = "*";
