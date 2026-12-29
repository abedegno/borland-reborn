/* PRJDATA.C: what goes into a project file: the signature, the table of its sections, and
 * the settings that are not in OPTVARS.C or LINKOPTS.C. These are the environment's own settings
 * (BC.EXE has much of the same data), with the values of a new project. A setting named set_ and
 * a number is that of the section of the number; what it is for is not known. */
/* opts: -ml -d */
#include <stdio.h>
#include "PRJCFG.H"

extern int showInherited, showMethods, showIntegers, heapSize;	/* PRJCFG.C */
extern char linkMap, linkInitSegs, linkNoDefLibs, linkCase, linkDupWarn;	/* LINKOPTS.C */
extern char linkNoStackWarn[], linkPack, linkCaseExports;
extern int linkPackSize, linkAlign;

/* the program the data was made for, and its version: 2.0 */
struct {
	char mark[6];
	char build[2];
	int version;
	char name[4];
} madeBy = { { '$', '*', '$', '*', '$', '*' }, { 0, 0 }, 0x200, "IDE" };

/* the signatures and versions of the environment's files */
char prjMark[] = "\x01\r\x12\x17\x01\x1a";
int prjVersion = 0x701;
char prjSig[] = "Turbo C Project File \x1a";
int ctxVersion = 0x900;
char ctxSig[] = "Turbo C Context File \x1a";
int cfgVersion = 0xB00;
char cfgSig[] = "Turbo C Configuration File \x1a";
int notUsedVersion = 0x900;
void *itself = &itself;
extern SECTION sections[];
SECTION near *sectionTable = (SECTION near *)sections;
char versionText[] = " Version 1.00 ";
int notUsedA[10] = { 0xFF, 2, 25, 24, 1, 1, 1, 1, 0, 0 };

int emsPages = -1;		/* what the environment may swap to: pages of EMS, */
int extMemStart = -1;		/* and extended memory: from this KB */
int extMemSize = -1;		/* so many KB */
int notUsedB = 0x8000;
int optOverlay = CODE_NONE;	/* -Y, -W */
int linkOutput = OUT_NONE;	/* /o, /Twe, /Twd */
int implibFrom = 1;
int optSSDS = 0;		/* -Fs */
char set_146[127] = "";

/* the sections of SEC_OPTIONS */
extern int breakMakeOn, saveMessages, autoDepend, screenSwap, debugInfo, useGraphics;
extern char strIdLen[], strMaxErr[], strMaxWarn[], programArgs[], set_144[], set_145[];

SECTION settings[] = {
	{ SEC_BREAKMAKE, 2, &breakMakeOn },
	{ SEC_SAVEMSGS, 2, &saveMessages },
	{ SEC_AUTODEP, 2, &autoDepend },
	{ SEC_SWAP, 2, &screenSwap },
	{ SEC_DEBUGINFO, 2, &debugInfo },
	{ SEC_GRAPHICS, 2, &useGraphics },
	{ SEC_EMSPAGES, 2, &emsPages },
	{ SEC_EXTSTART, 2, &extMemStart },
	{ SEC_EXTSIZE, 2, &extMemSize },
	{ SEC_INHERITED, 2, &showInherited },
	{ SEC_METHODS, 2, &showMethods },
	{ SEC_INTEGERS, 2, &showIntegers },
	{ SEC_HEAP, 2, &heapSize },
	{ SEC_IMPLIB, 2, &implibFrom },
	{ SEC_LMAP, 1, &linkMap },
	{ SEC_LINITSEG, 1, &linkInitSegs },
	{ SEC_LNODEFLIB, 1, &linkNoDefLibs },
	{ SEC_LCASE, 1, &linkCase },
	{ SEC_LDUPWARN, 1, &linkDupWarn },
	{ SEC_LOUTPUT, 2, &linkOutput },
	{ SEC_LNOSTACK, 1, linkNoStackWarn },
	{ SEC_LPACK, 1, &linkPack },
	{ SEC_LCASEEXP, 1, &linkCaseExports },
	{ SEC_LPACKSIZE, 2, &linkPackSize },
	{ SEC_LALIGN, 2, &linkAlign },
	{ 0xFB, 1, &set_FB },
	{ SEC_MODEL, 1, &optModel },
	{ SEC_CPU, 1, &optCpu },
	{ SEC_F, 1, &optF },
	{ SEC_ALIGN, 1, &optAlign },
	{ SEC_FLOAT, 1, &optFloat },
	{ SEC_FASTFLOAT, 1, &optFastFloat },
	{ SEC_KEYWORDS, 1, &optKeywords },
	{ SEC_UCHAR, 1, &optUChar },
	{ SEC_NESTED, 1, &optNested },
	{ SEC_WARN, 1, &optWarn },
	{ SEC_MAXERR, 1, &optMaxErr },
	{ SEC_MAXWARN, 1, &optMaxWarn },
	{ SEC_IDLEN, 1, &optIdLen },
	{ 0x10A, 1, &set_10A },
	{ 0x10B, 1, &set_10B },
	{ 0x10C, 1, &set_10C },
	{ SEC_CHKSTACK, 1, &optChkStack },
	{ SEC_DEBUG, 1, &optDebug },
	{ SEC_LINENOS, 1, &optLineNos },
	{ SEC_SPEED, 1, &optSpeed },
	{ SEC_JUMPOPT, 1, &optJumpOpt },
	{ SEC_REGOPT, 1, &optRegOpt },
	{ SEC_PASCAL, 1, &optPascal },
	{ SEC_FRAME, 1, &optFrame },
	{ SEC_REGVARS, 1, &optRegVars },
	{ SEC_MERGESTR, 1, &optMergeStr },
	{ SEC_OVERLAY, 2, &optOverlay },
	{ SEC_FASTHUGE, 1, &optFastHuge },
	{ SEC_SSDS, 2, &optSSDS },
	{ SEC_ASMOUT, 1, &optAsmOut },
	{ SEC_VIAASM, 1, &optViaAsm },
	{ SEC_UNDERBAR, 1, &optUnderbar },
	{ SEC_11D, 1, &set_11D },
	{ SEC_VTABLES, 1, &optVTables },
	{ SEC_ENUMINT, 1, &optEnumInt },
	{ SEC_NOINLINE, 1, &optNoInline },
	{ SEC_PRECOMP, 1, &optPrecomp },
	{ SEC_FARVT, 1, &optFarVT },
	{ SEC_COMDEF, 1, &optComdef },
	{ SEC_FARDATA, 1, &optFarData },
	{ SEC_THRESH, 2, &optThresh },
	{ SEC_FM, 0, NULL },
	{ SEC_CPLUS, 2, &optCPlus },
	{ SEC_WARNINGS + 0, 1, &warnings[W_ATT].on },
	{ SEC_WARNINGS + 18, 1, &warnings[W_26B].on },
	{ SEC_WARNINGS + 1, 1, &warnings[W_BDF].on },
	{ SEC_WARNINGS + 2, 1, &warnings[W_BEI].on },
	{ SEC_WARNINGS + 3, 1, &warnings[W_SCP].on },
	{ SEC_WARNINGS + 4, 1, &warnings[W_LIN].on },
	{ SEC_WARNINGS + 5, 1, &warnings[W_25E].on },
	{ SEC_WARNINGS + 6, 1, &warnings[W_25F].on },
	{ SEC_WARNINGS + 7, 1, &warnings[W_LVC].on },
	{ SEC_WARNINGS + 8, 1, &warnings[W_261].on },
	{ SEC_WARNINGS + 9, 1, &warnings[W_RET].on },
	{ SEC_WARNINGS + 10, 1, &warnings[W_NCI].on },
	{ SEC_WARNINGS + 11, 1, &warnings[W_INL].on },
	{ SEC_WARNINGS + 12, 1, &warnings[W_OBI].on },
	{ SEC_WARNINGS + 13, 1, &warnings[W_OFP].on },
	{ SEC_WARNINGS + 14, 1, &warnings[W_OVL].on },
	{ SEC_WARNINGS + 15, 1, &warnings[W_PIN].on },
	{ SEC_WARNINGS + 16, 1, &warnings[W_OMF].on },
	{ SEC_WARNINGS + 19, 1, &warnings[W_26C].on },
	{ SEC_WARNINGS + 20, 1, &warnings[W_AMB].on },
	{ SEC_WARNINGS + 21, 1, &warnings[W_AMP].on },
	{ SEC_WARNINGS + 22, 1, &warnings[W_PAR].on },
	{ SEC_WARNINGS + 23, 1, &warnings[W_ASC].on },
	{ SEC_WARNINGS + 24, 1, &warnings[W_ASM].on },
	{ SEC_WARNINGS + 25, 1, &warnings[W_272].on },
	{ SEC_WARNINGS + 26, 1, &warnings[W_273].on },
	{ SEC_WARNINGS + 27, 1, &warnings[W_PRO].on },
	{ SEC_WARNINGS + 28, 1, &warnings[W_CLN].on },
	{ SEC_WARNINGS + 29, 1, &warnings[W_CPT].on },
	{ SEC_WARNINGS + 30, 1, &warnings[W_DEF].on },
	{ SEC_WARNINGS + 31, 1, &warnings[W_RNG].on },
	{ SEC_WARNINGS + 32, 1, &warnings[W_DUP].on },
	{ SEC_WARNINGS + 33, 1, &warnings[W_PIA].on },
	{ SEC_WARNINGS + 34, 1, &warnings[W_RVL].on },
	{ SEC_WARNINGS + 35, 1, &warnings[W_SIG].on },
	{ SEC_WARNINGS + 53, 1, &warnings[W_NOD].on },
	{ SEC_WARNINGS + 36, 1, &warnings[W_EFF].on },
	{ SEC_WARNINGS + 37, 1, &warnings[W_AUS].on },
	{ SEC_WARNINGS + 38, 1, &warnings[W_ILL].on },
	{ SEC_WARNINGS + 39, 1, &warnings[W_SUS].on },
	{ SEC_WARNINGS + 40, 1, &warnings[W_RCH].on },
	{ SEC_WARNINGS + 41, 1, &warnings[W_RPT].on },
	{ SEC_WARNINGS + 42, 1, &warnings[W_STV].on },
	{ SEC_WARNINGS + 43, 1, &warnings[W_VOI].on },
	{ SEC_WARNINGS + 44, 1, &warnings[W_BIG].on },
	{ SEC_WARNINGS + 45, 1, &warnings[W_UCP].on },
	{ SEC_WARNINGS + 46, 1, &warnings[W_USE].on },
	{ SEC_WARNINGS + 47, 1, &warnings[W_ZDI].on },
	{ SEC_WARNINGS + 48, 1, &warnings[W_BGT].on },
	{ SEC_WARNINGS + 49, 1, &warnings[W_STU].on },
	{ SEC_WARNINGS + 50, 1, &warnings[W_EXT].on },
	{ SEC_WARNINGS + 51, 1, &warnings[W_BFS].on },
	{ SEC_WARNINGS + 52, 1, &warnings[W_DPU].on },
	{ SEC_WARNINGS + 54, 1, &warnings[W_FDT].on },
	{ SEC_WARNINGS + 55, 1, &warnings[W_EAS].on },
	{ SEC_WARNINGS + 56, 1, &warnings[W_HID].on },
	{ SEC_WARNINGS + 57, 1, &warnings[W_NCF].on },
	{ SEC_WARNINGS + 58, 1, &warnings[W_IAS].on },
	{ SEC_OUTDIR, 68, optOutDir },
	{ SEC_INCDIRS, 128, optIncDirs },
	{ SEC_LIBDIRS, 128, optLibDirs },
	{ SEC_STRIDLEN, 4, strIdLen },
	{ SEC_STRMAXERR, 5, strMaxErr },
	{ SEC_STRMAXWARN, 5, strMaxWarn },
	{ SEC_DEFINES, 127, optDefines },
	{ SEC_ZC, 30, optZC },
	{ SEC_ZP, 30, optZP },
	{ SEC_ZA, 30, optZA },
	{ SEC_ZR, 30, optZR },
	{ SEC_ZS, 30, optZS },
	{ SEC_ZT, 30, optZT },
	{ SEC_ZD, 30, optZD },
	{ SEC_ZG, 30, optZG },
	{ SEC_ZB, 30, optZB },
	{ SEC_ZE, 30, optZE },
	{ SEC_ZF, 30, optZF },
	{ SEC_ZH, 30, optZH },
	{ SEC_ARGS, 128, programArgs },
	{ 0x144, 8, set_144 },
	{ 0x145, 8, set_145 },
	{ 0x146, 127, set_146 },
	{ SEC_CPPEXT, 5, optCppExt },
	{ SEC_END, 0, NULL }
};

/* the project file */
SECTION sections[] = {
	{ SEC_OPTIONS, 0, settings },
	{ SEC_END, 0, NULL }
};

int autoDepend = 1;
int breakMakeOn = 1;		/* what ends Make: 0 warnings, 1 errors, 2 fatal errors, 3 before linking */
int optCPlus = 0;		/* -P */
int notUsedC[4] = { 0, 1, 1, 2 };
int saveMessages = 0;		/* 1: Make keeps the old messages */
int screenSwap = 1;		/* when debugging, change to the program's screen: 0 never, 1 smart, 2 always */
int useGraphics = 1;
int debugInfo = 0;
char strIdLen[4] = "32";
char strMaxErr[5] = "25";
char strMaxWarn[5] = "100";
char optZC[30] = "*";		/* "*": the compiler's own name */
char optZP[30] = "*";
char optZA[30] = "*";
char optZR[30] = "*";
char optZS[30] = "*";
char optZT[30] = "*";
char optZD[30] = "*";
char optZG[30] = "*";
char optZB[30] = "*";
char optZE[30] = "*";
char optZF[30] = "*";
char optZH[30] = "*";
char optDefines[127] = "";
char notUsedD[4] = "8";
char optIncDirs[128] = "";
char optOutDir[68] = "";
char optLibDirs[128] = "";
char programArgs[128] = "";	/* the command line of a program that is run in the environment */
char set_144[8] = "32767";
char set_145[8] = "4096";
char notUsedE[8] = "512";
char notUsedF[8] = "64";
char notUsedG[17] = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0 };
