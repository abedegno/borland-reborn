/* PRJCFG.H: what the modules of PRJCFG share. */
#include <stdio.h>
#include "PRJFILE.H"

/* one compiler option: how it is written in a configuration file, and the setting it is
 * (OPTTABLE.C) */
typedef struct {
	int id;			/* its section in the project file */
	char opt[8];		/* the option as written */
	unsigned value;		/* K_FLAG: the setting's value when opt is given */
	int kind;		/* K_... */
	int size;		/* bytes of the setting */
	void *var;		/* the setting */
	char *(*convert)(char *arg);	/* K_FUNC: turns the option into the setting, or back */
} OPTION;

#define K_FLAG		0	/* on or off */
#define K_STRING	1	/* text after the option */
#define K_NUMBER	2	/* a number after the option */
#define K_FUNC		3	/* convert knows */

/* values of the setting of -Y and -W */
#define CODE_NONE	0x8000	/* in a new project */
#define CODE_OVERLAY	1	/* -Y */
#define CODE_WINDOWS	0x100	/* -W */
#define CODE_EXPORT	0x200	/* -WE */
#define CODE_SMART	0x400	/* -WS */
#define CODE_DLL	0x800	/* -WD */
#define CODE_DLLEXPORT	0x4000	/* -WDE */

/* values of the setting of -Fs: does SS equal DS? */
#define SSDS_MODEL	0	/* as the memory model has it */
#define SSDS_NEVER	1	/* a model with a '!' */
#define SSDS_ALWAYS	0x100	/* -Fs */

/* what the linker makes */
#define OUT_NONE	0x8000	/* nothing was chosen: a DOS program */
#define OUT_OVERLAID	1	/* /o */
#define OUT_WINDOWS	0x700	/* /Twe */
#define OUT_DLL		0x4800	/* /Twd */

/* the defaults, for which no option is written */
#define DEFAULT_ALIGN	512	/* of a Windows program's segments */
#define DEFAULT_THRESH	32767	/* the size from which -Ff makes data far */

/* PRJCFG.C */
extern char *cfgPath, *prjPath;
extern FILE *cfgStream, *prjStream;
extern int fromProject;		/* 1: project to configuration file, 0: the other way */
extern int prjExists;		/* the project file is there and valid */

/* PRJTOCFG.C, CFGTOPRJ.C, PRJWRITE.C */
int writeConfig(void);
int readConfig(void);
int writeProject(void);

/* CHKPRJ.C */
int checkProject(FILE *f);

/* UTIL.C */
extern int errCount, warnCount;
void error(char *format, ...);
void warning(char *format, ...);
char *flagArg(OPTION *o, char *arg);
void *allocate(unsigned size);
char *newString(char *s);
char *makeName(char *path, char *ext, int force, int keepPath);

/* MESSAGES.C */
extern char msgNoMemory[], msgNoInput[], msgBadProject[], msgNoProject[], msgDiskFull[];
extern char msgReadCfg[], msgNoFile[], msgUpdate[], msgBanner[], msgUsage[];

/* OPTTABLE.C */
extern OPTION options[];
extern char optCppExt[];

/* OPTVARS.C: the settings that are compiler options. PRJFILE.H has their option letters,
 * at the SEC_ name of the same thing. */
extern char set_FB, optModel, optCpu, optF, optAlign, optFloat, optFastFloat, optKeywords;
extern char optUChar, optNested, optWarn, optMaxErr, optMaxWarn, optIdLen;
extern char set_10A, set_10B, set_10C;
extern char optChkStack, optDebug, optLineNos, optSpeed, optJumpOpt, optRegOpt, optPascal;
extern char optFrame, optRegVars, optMergeStr, optFastHuge, dllModel, optAsmOut, optViaAsm;
extern char optUnderbar, set_11D, optVTables, optEnumInt, optPrecomp, optNoInline;
extern char optFarVT, optComdef, optFarData;
extern int optThresh;

/* The warnings, in the order of the environment's table. The names are the letters after
 * -w; W_ with a number is a section PRJCFG has no option for, and the two W_NONE have no
 * section either. */
enum {
	W_ATT, W_26B, W_BDF, W_BEI, W_SCP, W_LIN, W_25E, W_25F,
	W_LVC, W_261, W_RET, W_NCI, W_INL, W_OBI, W_OFP, W_OVL,
	W_PIN, W_OMF, W_NONE1, W_26C, W_AMB, W_AMP, W_PAR, W_ASC,
	W_ASM, W_272, W_273, W_PRO, W_CLN, W_CPT, W_DEF, W_RNG,
	W_DUP, W_PIA, W_RVL, W_SIG, W_NOD, W_EFF, W_AUS, W_ILL,
	W_SUS, W_RCH, W_RPT, W_STV, W_VOI, W_BIG, W_UCP, W_USE,
	W_ZDI, W_BGT, W_STU, W_EXT, W_BFS, W_DPU, W_FDT, W_EAS,
	W_HID, W_NCF, W_NONE2, W_IAS,
	WARNINGS
};

typedef struct {
	char other[3];		/* always 0 here */
	char on;
} WARNING;
extern WARNING warnings[];

/* OPTIONS.C */
char *cvtPrecomp(char *arg);
char *cvtFarData(char *arg);
char *cvtThresh(char *arg);
char *cvtSSDS(char *arg);
char *cvtFm(char *arg);
char *cvtRegVars(char *arg);
char *cvtFloat(char *arg);
char *cvtKeywords(char *arg);
char *cvtVTables(char *arg);
char *cvtCpu(char *arg);
char *cvtCPlus(char *arg);
char *cvtCppExt(char *arg);
char *cvtOverlay(char *arg);
char *cvtModel(char *arg);

/* PRJDATA.C */
extern char prjMark[];
extern int prjVersion;
extern char prjSig[];
extern SECTION sections[];
extern int optOverlay, optSSDS, optCPlus;
extern char optOutDir[], optIncDirs[], optLibDirs[], optDefines[];
extern char optZC[], optZP[], optZA[], optZR[], optZS[], optZT[];
extern char optZD[], optZG[], optZB[], optZE[], optZF[], optZH[];
