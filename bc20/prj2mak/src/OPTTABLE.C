/* opts: -ms -d */
/* OPTTABLE.C: the options of a project file, and where their values are kept. */
#include <stdio.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

int unused_code = 0x8000;
int codegen = 0x8000;			/* CODE_... */
int exetype = EXE_PLAIN;
int implib = IMPLIB_EXE;
int ss_ds = 0;				/* SS equals DS: 0 by the memory model, 1 never, 0x100 always */
char opt_text326[127] = "";

/* read_options() sorts it. The comments are the switches; options without one are read, but not
 * written. */
OPTION options[] = {
	{ 203, 2, &opt_autodepend },
	{ 205, 2, &debuginfo },	/* /v */
	{ 206, 2, &use_graphics },
	{ 215, 2, &implib },
	{ 241, 1, &linkopts.map },	/* /x */
	{ 242, 1, &linkopts.initall },	/* /i */
	{ 243, 1, &linkopts.nodeflibs },	/* /n */
	{ 244, 1, &linkopts.casesens },	/* /c */
	{ 245, 1, &linkopts.dupwarn },	/* /d */
	{ 246, 2, &exetype },	/* /o */
	{ 247, 1, &linkopts.opt247 },
	{ 248, 1, &linkopts.pack },	/* /P */
	{ 249, 1, &linkopts.caseexport },	/* /C */
	{ 250, 2, &linkopts.packsize },
	{ 1200, 2, &linkopts.align },	/* /A */
	{ 251, 1, &compopts.opt251 },
	{ 252, 1, &compopts.model },	/* -m */
	{ 253, 1, &compopts.cpu },	/* -1 -2 */
	{ 254, 1, &compopts.opt254 },	/* -F */
	{ 255, 1, &compopts.align },	/* -a */
	{ 256, 1, &compopts.floatmode },	/* -f */
	{ 257, 1, &compopts.fastfloat },	/* -ff- */
	{ 259, 1, &compopts.ansi },	/* -A */
	{ 260, 1, &compopts.uchars },	/* -K */
	{ 261, 1, &compopts.nested },	/* -C */
	{ 262, 1, &compopts.warn },	/* -w- */
	{ 263, 1, &compopts.errstop },	/* -j */
	{ 264, 1, &compopts.warnstop },	/* -g */
	{ 265, 1, &compopts.identlen },	/* -i */
	{ 266, 1, &compopts.opt266 },
	{ 267, 1, &compopts.opt267 },
	{ 268, 1, &compopts.opt268 },
	{ 269, 1, &compopts.stackcheck },	/* -N */
	{ 270, 1, &compopts.debug },	/* -v */
	{ 271, 1, &compopts.linenumbers },	/* -y */
	{ 272, 1, &compopts.fast },	/* -G */
	{ 273, 1, &compopts.jumpopt },	/* -O */
	{ 274, 1, &compopts.regopt },	/* -Z */
	{ 275, 1, &compopts.pascalcall },	/* -p */
	{ 276, 1, &compopts.stdframe },	/* -k- */
	{ 277, 1, &compopts.regvars },	/* -r */
	{ 278, 1, &compopts.mergestr },	/* -d */
	{ 279, 2, &codegen },	/* -Y -W */
	{ 280, 1, &compopts.fasthuge },	/* -h */
	{ 281, 2, &ss_ds },	/* -Fs */
	{ 282, 1, &compopts.asmout },	/* -S */
	{ 283, 1, &compopts.viaasm },	/* -B */
	{ 284, 1, &compopts.underbars },	/* -u- */
	{ 285, 1, &compopts.opt285 },
	{ 286, 1, &compopts.virtuals },	/* -V */
	{ 287, 1, &compopts.enumints },	/* -b- */
	{ 288, 1, &compopts.outline },	/* -vi */
	{ 290, 1, &compopts.headers },	/* -H */
	{ 291, 1, &compopts.farvirt },	/* -Vf */
	{ 292, 1, &compopts.comdefs },	/* -Fc */
	{ 293, 1, &compopts.fardata },	/* -Ff */
	{ 294, 2, &compopts.threshold },
	{ 295, 0, NULL },	/* -Fm */
	{ 299, 2, &opt_cpp },	/* -P */
	{ 601, 1, &warnings[0].on },	/* -w-att */
	{ 619, 1, &warnings[1].on },
	{ 602, 1, &warnings[2].on },	/* -w-bdf */
	{ 603, 1, &warnings[3].on },	/* -w-bei */
	{ 604, 1, &warnings[4].on },	/* -w-scp */
	{ 605, 1, &warnings[5].on },	/* -w-lin */
	{ 606, 1, &warnings[6].on },
	{ 607, 1, &warnings[7].on },
	{ 608, 1, &warnings[8].on },	/* -w-lvc */
	{ 609, 1, &warnings[9].on },
	{ 610, 1, &warnings[10].on },	/* -w-ret */
	{ 611, 1, &warnings[11].on },	/* -w-nci */
	{ 612, 1, &warnings[12].on },	/* -w-inl */
	{ 613, 1, &warnings[13].on },	/* -w-obi */
	{ 614, 1, &warnings[14].on },	/* -w-ofp */
	{ 615, 1, &warnings[15].on },	/* -w-ovl */
	{ 616, 1, &warnings[16].on },	/* -wpin */
	{ 617, 1, &warnings[17].on },	/* -w-omf */
	{ 620, 1, &warnings[19].on },
	{ 621, 1, &warnings[20].on },	/* -wamb */
	{ 622, 1, &warnings[21].on },	/* -wamp */
	{ 623, 1, &warnings[22].on },	/* -w-par */
	{ 624, 1, &warnings[23].on },	/* -w-asc */
	{ 625, 1, &warnings[24].on },	/* -wasm */
	{ 626, 1, &warnings[25].on },
	{ 627, 1, &warnings[26].on },
	{ 628, 1, &warnings[27].on },	/* -wpro */
	{ 629, 1, &warnings[28].on },	/* -wcln */
	{ 630, 1, &warnings[29].on },	/* -w-cpt */
	{ 631, 1, &warnings[30].on },	/* -wdef */
	{ 632, 1, &warnings[31].on },	/* -w-rng */
	{ 633, 1, &warnings[32].on },	/* -w-dup */
	{ 634, 1, &warnings[33].on },	/* -w-pia */
	{ 635, 1, &warnings[34].on },	/* -w-rvl */
	{ 636, 1, &warnings[35].on },	/* -wsig */
	{ 654, 1, &warnings[36].on },	/* -wnod */
	{ 637, 1, &warnings[37].on },	/* -w-eff */
	{ 638, 1, &warnings[38].on },	/* -w-aus */
	{ 639, 1, &warnings[39].on },	/* -w-ill */
	{ 640, 1, &warnings[40].on },	/* -w-sus */
	{ 641, 1, &warnings[41].on },	/* -w-rch */
	{ 642, 1, &warnings[42].on },	/* -w-rpt */
	{ 643, 1, &warnings[43].on },	/* -wstv */
	{ 644, 1, &warnings[44].on },	/* -w-voi */
	{ 645, 1, &warnings[45].on },	/* -w-big */
	{ 646, 1, &warnings[46].on },	/* -wucp */
	{ 647, 1, &warnings[47].on },	/* -wuse */
	{ 648, 1, &warnings[48].on },	/* -w-zdi */
	{ 649, 1, &warnings[49].on },	/* -w-bgt */
	{ 650, 1, &warnings[50].on },	/* -w-stu */
	{ 651, 1, &warnings[51].on },	/* -w-ext */
	{ 652, 1, &warnings[52].on },	/* -w-bfs */
	{ 653, 1, &warnings[53].on },	/* -w-dpu */
	{ 655, 1, &warnings[54].on },	/* -w-fdt */
	{ 656, 1, &warnings[55].on },	/* -w-eas */
	{ 657, 1, &warnings[56].on },	/* -w-hid */
	{ 658, 1, &warnings[57].on },	/* -w-ncf */
	{ 659, 1, &warnings[59].on },	/* -w-ias */
	{ 301, 68, objpath },	/* -n */
	{ 302, 128, include_dirs },	/* -I */
	{ 303, 128, lib_dirs },	/* -L */
	{ 304, 4, ident_length },
	{ 305, 5, maxerrors },
	{ 306, 5, maxwarnings },
	{ 307, 127, userdefs },	/* -D */
	{ 308, 30, code_seg_name },	/* -zC */
	{ 309, 30, code_group_name },	/* -zP */
	{ 310, 30, code_class_name },	/* -zA */
	{ 311, 30, data_seg_name },	/* -zR */
	{ 312, 30, data_group_name },	/* -zS */
	{ 313, 30, data_class_name },	/* -zT */
	{ 314, 30, bss_seg_name },	/* -zD */
	{ 315, 30, bss_group_name },	/* -zG */
	{ 316, 30, bss_class_name },	/* -zB */
	{ 317, 30, far_seg_name },	/* -zE */
	{ 318, 30, far_group_name },	/* -zF */
	{ 319, 30, far_class_name },	/* -zH */
	{ 320, 128, opt_text320 },
	{ 324, 8, opt_text324 },
	{ 325, 8, opt_text325 },
	{ 326, 127, opt_text326 },
	{ 323, 5, defext },
	{ END_ID }
};
