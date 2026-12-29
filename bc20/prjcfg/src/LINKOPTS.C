/* LINKOPTS.C: the linker's settings in a new project file. PRJCFG does not change them, as
 * a configuration file has no linker options. PRJ2MAK.EXE has the same settings, and its
 * table of options shows which is which. */
/* opts: -ml -d */

int linkNotUsed1 = 3;
char linkMap = 0;		/* /x, nothing, /m or /s */
char linkNotUsed2 = 0;
char linkCase = 1;		/* /c */
char linkInitSegs = 0;		/* /i */
char linkDupWarn = 0;		/* /d */
char linkNoDefLibs = 0;		/* /n */
char linkNotUsed3[2] = { 0, 0 };
char linkPack = 1;		/* /P */
char linkCaseExports = 0;	/* /C */
char linkNotUsed4[2] = { 0, 0 };
char linkNoStackWarn[24] = { 0 };	/* 1: no "No stack" warning. Only the first byte is in the file */
int linkPackSize = 0x2000;	/* /P=8192 */
int linkAlign = 512;		/* /A=512 */

/* 24 bytes of uninitialised data that nothing in the program uses; they are between
 * PRJCFG.C's and UTIL.C's, and so of one of the modules from PRJCFG.C to here */
char linkNotUsed5[24];
