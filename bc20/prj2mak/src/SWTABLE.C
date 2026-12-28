/* opts: -ms -d */
/* SWTABLE.C: the switches of the options. */
#include <stdio.h>
#include "PRJFILE.H"
#include "PRJ2MAK.H"
#include "OPTIONS.H"

/* SWITCHES.C */
char *hdr_switch(char *s);
char *debug_switch(char *s);
char *map_switch(char *s);
char *exe_switch(int *s);
char *pack_switch(char *s);
char *fardata_switch(char *s);
char *align_switch(char *s);
char *thresh_switch(char *s);
char *ssds_switch(char *s);
char *fm_switch(char *s);
char *reg_switch(char *s);
char *float_switch(char *s);
char *ansi_switch(char *s);
char *virt_switch(char *s);
char *cpu_switch(char *s);
char *cpp_switch(char *s);
char *ext_switch(char *s);
char *code_switch(char *s);
char *model_switch(char *s);

char defext[6] = ".CPP";	/* the extension of a name without one (option 323) */

/* sort_switches() sorts it. The addresses are never used: switch_text() gets the address from
 * the table of options. Those of /P, -V and -w-lvc are not even of the right option. */
SWITCH switches[] = {
	{ 205, "/v", 1, SW_CONVERT, 2, &debuginfo, debug_switch },
	{ 241, "/x", 1, SW_CONVERT, 1, &linkopts.map, map_switch },
	{ 242, "/i", 1, SW_FLAG, 1, &linkopts.initall },
	{ 243, "/n", 1, SW_FLAG, 1, &linkopts.nodeflibs },
	{ 244, "/c", 1, SW_FLAG, 1, &linkopts.casesens },
	{ 245, "/d", 1, SW_FLAG, 1, &linkopts.dupwarn },
	{ 246, "/o", 1, SW_CONVERT, 2, &exetype, exe_switch },
	{ 248, "/P", 0, SW_CONVERT, 2, &linkopts.packsize, pack_switch },
	{ 249, "/C", 1, SW_FLAG, 1, &linkopts.caseexport },
	{ 250, "", 0x2000, SW_NUMBER, 2, &linkopts.packsize },
	{ 1200, "/A", 0x200, SW_CONVERT, 2, &linkopts.align, align_switch },
	{ 252, "-m", 1, SW_CONVERT, 1, &compopts.model, model_switch },
	{ 253, "-1", 1, SW_CONVERT, 1, &compopts.cpu, cpu_switch },
	{ 253, "-2", 2, SW_CONVERT, 1, &compopts.cpu, cpu_switch },
	{ 254, "-F", 1, SW_FLAG, 1, &compopts.opt254 },
	{ 255, "-a", 1, SW_FLAG, 1, &compopts.align },
	{ 256, "-f", 1, SW_CONVERT, 1, &compopts.floatmode, float_switch },
	{ 257, "-ff-", 0, SW_FLAG, 1, &compopts.fastfloat },
	{ 259, "-A", 1, SW_CONVERT, 1, &compopts.ansi, ansi_switch },
	{ 260, "-K", 1, SW_FLAG, 1, &compopts.uchars },
	{ 261, "-C", 1, SW_FLAG, 1, &compopts.nested },
	{ 262, "-w-", 0, SW_FLAG, 1, &compopts.warn },
	{ 263, "-j", 25, SW_NUMBER, 1, &compopts.errstop },
	{ 264, "-g", 0x64, SW_NUMBER, 1, &compopts.warnstop },
	{ 265, "-i", 32, SW_NUMBER, 1, &compopts.identlen },
	{ 269, "-N", 1, SW_FLAG, 1, &compopts.stackcheck },
	{ 270, "-v", 1, SW_FLAG, 1, &compopts.debug },
	{ 271, "-y", 1, SW_FLAG, 1, &compopts.linenumbers },
	{ 272, "-G", 1, SW_FLAG, 1, &compopts.fast },
	{ 273, "-O", 1, SW_FLAG, 1, &compopts.jumpopt },
	{ 274, "-Z", 1, SW_FLAG, 1, &compopts.regopt },
	{ 275, "-p", 1, SW_FLAG, 1, &compopts.pascalcall },
	{ 276, "-k-", 0, SW_FLAG, 1, &compopts.stdframe },
	{ 277, "-r", 1, SW_CONVERT, 1, &compopts.regvars, reg_switch },
	{ 278, "-d", 1, SW_FLAG, 1, &compopts.mergestr },
	{ 279, "-Y", 1, SW_CONVERT, 2, &codegen, code_switch },
	{ 279, "-W", 0, SW_CONVERT, 2, &codegen, code_switch },
	{ 280, "-h", 1, SW_FLAG, 1, &compopts.fasthuge },
	{ 282, "-S", 1, SW_FLAG, 1, &compopts.asmout },
	{ 283, "-B", 1, SW_FLAG, 1, &compopts.viaasm },
	{ 284, "-u-", 0, SW_FLAG, 1, &compopts.underbars },
	{ 286, "-V", 3, SW_CONVERT, 1, &compopts.opt285, virt_switch },
	{ 287, "-b-", 0, SW_FLAG, 1, &compopts.enumints },
	{ 288, "-vi", 0, SW_FLAG, 1, &compopts.outline },
	{ 290, "-H", 2, SW_CONVERT, 1, &compopts.headers, hdr_switch },
	{ 291, "-Vf", 1, SW_FLAG, 1, &compopts.farvirt },
	{ 299, "-P", 1, SW_CONVERT, 2, &opt_cpp, cpp_switch },
	{ 292, "-Fc", 1, SW_FLAG, 1, &compopts.comdefs },
	{ 293, "-Ff", 1, SW_CONVERT, 1, &compopts.fardata, fardata_switch },
	{ 294, "thresh", 1, SW_CONVERT, 2, &compopts.threshold, thresh_switch },
	{ 295, "-Fm", 0, SW_CONVERT, 0, NULL, fm_switch },
	{ 281, "-Fs", 0x100, SW_CONVERT, 2, &ss_ds, ssds_switch },
	{ 323, "defext", 0, SW_CONVERT, 5, defext, ext_switch },
	{ 301, "-n", 0, SW_STRING, 68, objpath },
	{ 302, "-I", 0, SW_STRING, 128, include_dirs },
	{ 303, "-L", 0, SW_STRING, 128, lib_dirs },
	{ 307, "-D", 0, SW_STRING, 127, userdefs },
	{ 308, "-zC", 0, SW_STRING, 30, code_seg_name },
	{ 309, "-zP", 0, SW_STRING, 30, code_group_name },
	{ 310, "-zA", 0, SW_STRING, 30, code_class_name },
	{ 311, "-zR", 0, SW_STRING, 30, data_seg_name },
	{ 312, "-zS", 0, SW_STRING, 30, data_group_name },
	{ 313, "-zT", 0, SW_STRING, 30, data_class_name },
	{ 314, "-zD", 0, SW_STRING, 30, bss_seg_name },
	{ 315, "-zG", 0, SW_STRING, 30, bss_group_name },
	{ 316, "-zB", 0, SW_STRING, 30, bss_class_name },
	{ 317, "-zE", 0, SW_STRING, 30, far_seg_name },
	{ 318, "-zF", 0, SW_STRING, 30, far_group_name },
	{ 319, "-zH", 0, SW_STRING, 30, far_class_name },
	{ 601, "-w-att", 0, SW_FLAG, 1, &warnings[0].on },
	{ 602, "-w-bdf", 0, SW_FLAG, 1, &warnings[2].on },
	{ 603, "-w-bei", 0, SW_FLAG, 1, &warnings[3].on },
	{ 604, "-w-scp", 0, SW_FLAG, 1, &warnings[4].on },
	{ 605, "-w-lin", 0, SW_FLAG, 1, &warnings[5].on },
	{ 608, "-w-lvc", 0, SW_FLAG, 1, &warnings[9].on },
	{ 610, "-w-ret", 0, SW_FLAG, 1, &warnings[10].on },
	{ 611, "-w-nci", 0, SW_FLAG, 1, &warnings[11].on },
	{ 612, "-w-inl", 0, SW_FLAG, 1, &warnings[12].on },
	{ 613, "-w-obi", 0, SW_FLAG, 1, &warnings[13].on },
	{ 614, "-w-ofp", 0, SW_FLAG, 1, &warnings[14].on },
	{ 615, "-w-ovl", 0, SW_FLAG, 1, &warnings[15].on },
	{ 616, "-wpin", 1, SW_FLAG, 1, &warnings[16].on },
	{ 617, "-w-omf", 0, SW_FLAG, 1, &warnings[17].on },
	{ 621, "-wamb", 1, SW_FLAG, 1, &warnings[20].on },
	{ 622, "-wamp", 1, SW_FLAG, 1, &warnings[21].on },
	{ 623, "-w-par", 0, SW_FLAG, 1, &warnings[22].on },
	{ 624, "-w-asc", 0, SW_FLAG, 1, &warnings[23].on },
	{ 625, "-wasm", 1, SW_FLAG, 1, &warnings[24].on },
	{ 628, "-wpro", 1, SW_FLAG, 1, &warnings[27].on },
	{ 629, "-wcln", 1, SW_FLAG, 1, &warnings[28].on },
	{ 630, "-w-cpt", 0, SW_FLAG, 1, &warnings[29].on },
	{ 631, "-wdef", 1, SW_FLAG, 1, &warnings[30].on },
	{ 632, "-w-rng", 0, SW_FLAG, 1, &warnings[31].on },
	{ 633, "-w-dup", 0, SW_FLAG, 1, &warnings[32].on },
	{ 634, "-w-pia", 0, SW_FLAG, 1, &warnings[33].on },
	{ 635, "-w-rvl", 0, SW_FLAG, 1, &warnings[34].on },
	{ 636, "-wsig", 1, SW_FLAG, 1, &warnings[35].on },
	{ 637, "-w-eff", 0, SW_FLAG, 1, &warnings[37].on },
	{ 638, "-w-aus", 0, SW_FLAG, 1, &warnings[38].on },
	{ 639, "-w-ill", 0, SW_FLAG, 1, &warnings[39].on },
	{ 640, "-w-sus", 0, SW_FLAG, 1, &warnings[40].on },
	{ 641, "-w-rch", 0, SW_FLAG, 1, &warnings[41].on },
	{ 642, "-w-rpt", 0, SW_FLAG, 1, &warnings[42].on },
	{ 643, "-wstv", 1, SW_FLAG, 1, &warnings[43].on },
	{ 644, "-w-voi", 0, SW_FLAG, 1, &warnings[44].on },
	{ 645, "-w-big", 0, SW_FLAG, 1, &warnings[45].on },
	{ 646, "-wucp", 1, SW_FLAG, 1, &warnings[46].on },
	{ 647, "-wuse", 1, SW_FLAG, 1, &warnings[47].on },
	{ 648, "-w-zdi", 0, SW_FLAG, 1, &warnings[48].on },
	{ 649, "-w-bgt", 0, SW_FLAG, 1, &warnings[49].on },
	{ 650, "-w-stu", 0, SW_FLAG, 1, &warnings[50].on },
	{ 651, "-w-ext", 0, SW_FLAG, 1, &warnings[51].on },
	{ 652, "-w-bfs", 0, SW_FLAG, 1, &warnings[52].on },
	{ 653, "-w-dpu", 0, SW_FLAG, 1, &warnings[53].on },
	{ 654, "-wnod", 1, SW_FLAG, 1, &warnings[36].on },
	{ 655, "-w-fdt", 0, SW_FLAG, 1, &warnings[54].on },
	{ 656, "-w-eas", 0, SW_FLAG, 1, &warnings[55].on },
	{ 657, "-w-hid", 0, SW_FLAG, 1, &warnings[56].on },
	{ 658, "-w-ncf", 0, SW_FLAG, 1, &warnings[57].on },
	{ 659, "-w-ias", 0, SW_FLAG, 1, &warnings[59].on },
	{ END_ID }
};
