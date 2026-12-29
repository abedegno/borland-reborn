/* OPTVARS.C: the settings that are compiler options, with their values in a new project. A
 * setting named set_ and a number is that of the section of the number, for which PRJCFG has
 * no option. */
/* opts: -ml -d */
#include <stdio.h>
#include "PRJCFG.H"

char set_FB = 0;		/* section 0FBh: no option of it here */
char optModel = 1;		/* -m: 0 to 5 for t s m c l h */
char optCpu = 0;		/* -1 -2: 0 for neither */
char optF = 0;			/* -F */
char optAlign = 0;		/* -a */
char optFloat = 1;		/* 0 -f-, 1 -f, 2 -f87, 3 -f287 */
char optFastFloat = 1;		/* -ff */
char optKeywords = 0;		/* 0 all, 1 -A, 2 -AU, 3 -AK */
char optUChar = 0;		/* -K */
char optNested = 0;		/* -C */
char optWarn = 1;		/* -w */
char optMaxErr = 25;		/* -j */
char optMaxWarn = 100;		/* -g */
char optIdLen = 32;		/* -i */
char set_10A = 0;
char set_10B = 0;
char set_10C = 0;
char optChkStack = 0;		/* -N */
char optDebug = 0;		/* -v */
char optLineNos = 0;		/* -y */
char optSpeed = 0;		/* -G */
char optJumpOpt = 0;		/* -O */
char optRegOpt = 0;		/* -Z */
char optPascal = 0;		/* -p */
char optFrame = 1;		/* -k */
char optRegVars = 1;		/* 0 -r-, 1 -r, 2 -rd */
char optMergeStr = 0;		/* -d */
char notUsed1 = 0;
char optFastHuge = 0;		/* -h */
char dllModel = 0;		/* 1 after -mt!, -ms! or -mm!; nothing reads it */
char optAsmOut = 0;		/* -S */
char optViaAsm = 0;		/* -B */
char optUnderbar = 1;		/* -u */
char notUsed2[3] = { 0, 0, 0 };

/* the settings that are strings; PRJCFG does not use this list */
char *optStrings[18] = {
	optZC, optZP, optZA, optZR, optZS, optZT, optZD, optZG, optZB, optZE, optZF, optZH,
	optOutDir, NULL, optLibDirs, optIncDirs, optDefines, NULL
};

char set_11D = 0;		/* no option, but see SEC_VTABLES in OPTTABLE.C */
char optVTables = 3;		/* 0 -Vs, 1 -V0, 2 -V1, 3 -V */
char optEnumInt = 1;		/* -b */
char optPrecomp = 0;		/* -H: 0 off, 2 on */
char notUsed3[9] = { 0 };
char optNoInline = 0;		/* 1 -vi- */
char notUsed4[2] = { 0, 1 };
char optFarVT = 0;		/* -Vf */
char optComdef = 0;		/* -Fc */
char notUsed5 = 0;
char optFarData = 0;		/* -Ff */
int optThresh = DEFAULT_THRESH;		/* the size in -Ff=size */

WARNING warnings[WARNINGS] = {
	{ { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 },	/* W_ATT to W_SCP */
	{ { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 },	/* W_LIN to W_261 */
	{ { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 },	/* W_RET to W_OFP */
	{ { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 1 },	/* W_OVL to W_26C */
	{ { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 0 },	/* W_AMB to W_ASM */
	{ { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 1 },	/* W_272 to W_CPT */
	{ { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 },	/* W_DEF to W_RVL */
	{ { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 },	/* W_SIG to W_ILL */
	{ { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 1 },	/* W_SUS to W_VOI */
	{ { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 0 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 },	/* W_BIG to W_BGT */
	{ { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 },	/* W_STU to W_FDT */
	{ { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 }, { { 0, 0, 0 }, 1 },	/* W_EAS to W_IAS */
};
