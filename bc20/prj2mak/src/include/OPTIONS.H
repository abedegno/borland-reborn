/* OPTIONS.H: the options of the project file, as the IDE keeps them. */

/* codegen: entry and exit code of functions */
#define CODE_OVERLAY	0x0001		/* -Y */
#define CODE_WINDOWS	0x0100		/* -W */
#define CODE_EXPORT	0x0200		/* -WE */
#define CODE_SMART	0x0400		/* -WS */
#define CODE_DLL	0x0800		/* -WD */
#define CODE_DLLEXPORT	0x4000		/* -WDE */

/* exetype: what the linker makes */
#define EXE_PLAIN	((int)0x8000)
#define EXE_OVERLAID	0x0001		/* /o */
#define EXE_WINDOWS	0x0700		/* /Twe */
#define EXE_DLL		0x4800		/* /Twd */
#define EXE_ANYWIN	0x4F00		/* the bits of the last two */

/* ss_ds: does SS equal DS? */
#define SSDS_MODEL	0		/* as the memory model has it */
#define SSDS_NEVER	1		/* a model with a "!" */
#define SSDS_ALWAYS	0x100		/* -Fs */

/* the defaults, for which no switch is written */
#define DEF_ALIGN	512
#define DEF_THRESHOLD	32767

/* The numbers of the options that the code asks for by number. OPTTABLE.C has all. */
#define OPT_AUTODEPEND	203
#define OPT_DEBUGINFO	205		/* /v, for the linker */
#define OPT_LINKER	241		/* the linker's options: from here */
#define OPT_PACKSIZE	250
#define OPT_COMPILER	251		/* to before this */
#define OPT_SEGALIGN	1200		/* and this one */
#define OPT_SSDS	281
#define OPT_THRESHOLD	294
#define OPT_TEXTS	300		/* the options that are strings: from here */
#define OPT_TEXTS_END	400
#define OPT_DEFEXT	323
#define OPT_WARNINGS	600		/* the compiler's warnings: from here */
#define OPT_WARNINGS_END 700

/* implib: how the import library of a DLL is made */
#define IMPLIB_EXE	1		/* from the DLL */
#define IMPLIB_DEF	2		/* from the .DEF file */

/* OPTTABLE.C */
#ifdef TC101
extern char exetype;
#else
extern int codegen;
extern int exetype;
extern int implib;
extern int ss_ds;
extern char opt_text326[];
#endif
extern OPTION options[];

/* SETTINGS.C */
extern int opt_autodepend;
extern int opt_cpp;
extern int use_graphics;
extern int debuginfo;
extern char ident_length[], maxerrors[], maxwarnings[];
extern char code_seg_name[], code_group_name[], code_class_name[];
extern char data_seg_name[], data_group_name[], data_class_name[];
extern char bss_seg_name[], bss_group_name[], bss_class_name[];
extern char far_seg_name[], far_group_name[], far_class_name[];
extern char userdefs[], include_dirs[], objpath[], lib_dirs[];
extern char prog_args[], opt_text324[], opt_text325[];

/* the options of the compiler. The numbers are the options'. */
typedef struct {
	char opt251;
	char model;		/* memory model: 0 tiny, 1 small, 2 medium, 3 compact, 4 large, 5 huge */
	char cpu;		/* instruction set: 0 8086, 1 80186, 2 80286 */
	char opt254;		/* -F */
	char align;		/* -a: word alignment */
	char floatmode;		/* floating point: 0 none, 1 emulation, 2 8087, 3 80287 */
	char fastfloat;		/* -ff: fast floating point */
	char ansi;		/* keywords: 0 Borland C++, 1 ANSI, 2 Unix, 3 K&R */
	char uchars;		/* -K: unsigned characters */
	char nested;		/* -C: nested comments */
	char warn;		/* 0: no warnings (-w-) */
	char errstop;		/* -j: errors: stop after */
	char warnstop;		/* -g: warnings: stop after */
	char identlen;		/* -i: identifier length */
	char opt266;
	char opt267;
	char opt268;
	char stackcheck;	/* -N: test stack overflow */
	char debug;		/* -v: source debugging */
	char linenumbers;	/* -y: line numbers */
	char fast;		/* -G: optimize for speed */
	char jumpopt;		/* -O: jump optimization */
	char regopt;		/* -Z: register optimization */
	char pascalcall;	/* -p: Pascal calling convention */
	char stdframe;		/* standard stack frame; 0: -k- */
	char regvars;		/* register variables: 0 none, 1 automatic, 2 keyword only */
	char mergestr;		/* -d: merge duplicate strings */
#ifdef TC101
	char overlay;		/* -Y: overlay support */
#else
	char unused1;
#endif
	char fasthuge;		/* -h: fast huge pointers */
	char never_ds;		/* the model has a "!": SS never equals DS */
	char asmout;		/* -S: produce assembler source */
	char viaasm;		/* -B: compile through the assembler */
	char underbars;		/* generate underbars; 0: -u- */
	char unused2[3];
	char far *names[18];	/* the names and directories of SETTINGS.C */
	char opt285;
	char virtuals;		/* C++ virtual tables: 0 smart, 1 external (-V0), 2 public (-V1) */
	char enumints;		/* treat enums as ints; 0: -b- */
	char headers;		/* 2: precompiled headers (-H) */
#ifdef TC101
	char unused3[6];
#else
	char unused3[9];
#endif
	char outline;		/* -vi: out-of-line inline functions */
	char unused4;
#ifndef TC101
	char unused5;
	char farvirt;		/* -Vf: far virtual tables */
	char comdefs;		/* -Fc: generate COMDEFs */
	char unused6;
	char fardata;		/* -Ff: automatic far data */
	int threshold;		/* the size of what goes there, -Ff=n */
#endif
} COMPOPTS;
extern COMPOPTS compopts;

/* the options of the linker */
typedef struct {
	int other1;
	char map;		/* map file: 0 none, 1 segments, 2 publics, 3 detailed */
	char other2;
	char casesens;		/* /c: lower case significant */
	char initall;		/* /i: write uninitialized segments */
	char dupwarn;		/* /d: warn of duplicate symbols */
	char nodeflibs;		/* /n: ignore default libraries */
#ifdef TC101
	char other3[3];
	char nostackwarn;
	char other5[18];
#else
	char other3[2];
	char pack;		/* /P: pack code segments */
	char caseexport;	/* /C: case-sensitive exports */
	char other4[2];
	char nostackwarn;	/* no "No stack" warning; PRJ2MAK writes no switch for it */
	char other5[23];
	int packsize;		/* /P=n */
	int align;		/* /A=n: segment alignment */
#endif
} LINKOPTS;
extern LINKOPTS linkopts;

/* a warning of the compiler */
typedef struct {
	int unused1;
	char unused2;
	char on;
} WARNING;
extern WARNING warnings[];

/* SWITCHES.C */
extern int ss_is_ds;
extern int far_data;
extern int cpp_always;

/* SWTABLE.C */
#ifndef TC101
extern char defext[];
extern SWITCH switches[];
#endif
