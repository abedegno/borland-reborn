/* OPTIONS.H: the options of the command line, the configuration file and #pragma option. One byte or word for each, in OPTIONS.C;
   the letter of the option is given. CPP.EXE knows all the options of BCC.EXE, and uses few of them. */
#ifndef OPTIONS_H
#define OPTIONS_H

/* from here to SMART_DLL_OPTION the options are one block: it is saved before a file and put back after it */
extern byte FIRST_OPTION;
extern byte MEMORY_MODEL;               /* -m: 0 tiny to 5 huge, MODEL_... */
extern byte TARGET_CPU;                 /* -1, -2 */
extern byte NEAR_HELPER_CALLS;
extern byte OPTION_ALIGN;               /* -a */
#ifdef BCC
extern byte FLOAT_MODE;                 /* -f: FLOAT_... */
#define FLOAT_NONE      0
#define FLOAT_EMULATOR  1
#define FLOAT_8087      2
#define FLOAT_80287     3
extern char FAST_FLOAT;                 /* -ff, and on without it */
#endif
extern byte OPTION_LINE_INFO;           /* -P: lines with the name of the file and the number in the output */
extern byte OPTION_S_C;                 /* -Sc */
extern byte LANGUAGE;                   /* -A: LANG_... */
extern byte UNSIGNED_CHAR;              /* -K */
extern byte NESTED_COMMENTS;            /* -C */
extern byte MAX_ERRORS;                 /* -j */
extern byte MAX_WARNINGS;               /* -g */
extern byte NAME_LIMIT;                 /* -i: how many characters of a name count */
extern byte SKIP_LINK;                  /* -c */
extern byte OPTION_LINK_MAP;            /* -M */
extern byte OPTION_NO_AUTODEPEND;       /* -X */
extern byte OPTION_STACK_CHECK;         /* -N */
extern byte OPTION_DEBUG;               /* -v */
extern byte OPTION_LINE_NUMBERS;        /* -y */
extern char OPTIMIZE_SPEED;             /* -G */
#ifdef BCC
/* -O... */
extern char OPTIMIZE_JUMPS;             /* -O alone */
extern char REMOVE_DEAD_STORES;         /* -Ob */
extern char LOCAL_SUBEXPRESSIONS;       /* -Oc: an expression is computed once in a block */
extern char GLOBAL_REGISTERS;           /* -Oe */
extern char GLOBAL_SUBEXPRESSIONS;      /* -Og: once in a function */
extern char OPTION_UNUSED_1A;           /* set by -Ox and -O2, and never read */
extern char COMPACT_LOOPS;              /* -Ol */
extern char MOVE_INVARIANTS;            /* -Om */
extern char INDUCTION_VARIABLES;        /* -Ov */
extern char ASSUME_NO_ALIASES;          /* -Oa */
extern char PROPAGATE_COPIES;           /* -Op */
extern char INLINE_INTRINSICS;          /* -Oi */
#ifdef IDE
#define THIS_IN_REGISTER 0              /* the compiler in the IDE cannot do it */
extern char OPTION_THIS_IN_REGISTER;    /* -Oo sets this, and nothing reads it */
#else
extern char THIS_IN_REGISTER;           /* -Oo: member functions get their object in registers */
#endif
#endif
extern byte OPTIMIZATIONS[13];          /* for -O, which CPP.EXE ignores */
extern char SUPPRESS_RELOADS;           /* -Z */
extern byte CALLING_CONVENTION;         /* -p: CALL_... */
extern byte STANDARD_FRAME;             /* -k */
extern byte REGISTER_VARIABLES;         /* -r: 2 only with the word register */
extern byte MERGE_STRINGS;              /* -d */
extern byte OPTION_OVERLAY_CODE;        /* -Y */
extern byte OS2_OPTION;                 /* these three have no letter */
extern byte MULTITHREAD_OPTION;
extern byte DLL_OPTION;
extern char HUGE_POINTER_CALLS;         /* -h in part: arithmetic with huge pointers is fast */
extern byte DS_IS_NOT_SS;               /* -m!: as in -ms! */
#ifdef CODE_H
extern char ASSEMBLY_OUTPUT, COMPILE_VIA_ASSEMBLY;      /* the back end reads them as plain char */
#else
extern byte ASSEMBLY_OUTPUT;            /* in BCC -S */
extern byte COMPILE_VIA_ASSEMBLY;       /* -B */
#endif
extern byte OPTION_UNDERSCORES;         /* -u */
extern char far *CODE_SEGMENT_OPTION, far *CODE_GROUP_OPTION, far *CODE_CLASS_OPTION;   /* -z..., names of segments */
extern char far *DATA_SEGMENT_OPTION, far *DATA_GROUP_OPTION, far *DATA_CLASS_OPTION;
extern char far *BSS_SEGMENT_OPTION, far *BSS_GROUP_OPTION, far *BSS_CLASS_OPTION;
extern char far *FAR_SEGMENT_OPTION, far *FAR_GROUP_OPTION, far *FAR_CLASS_OPTION;
extern char far *OPTION_OUTPUT_DIR;     /* -n */
extern char far *OPTION_OUTPUT_NAME;    /* -o */
#ifdef IDE
extern char far *OPTION_LIBRARIES, far *OPTION_INCLUDES;        /* the texts of the dialogs: directories with ; between them */
#define INCLUDE_GIVEN   OPTION_INCLUDES /* only whether it is empty */
extern char far *OPTION_DEFINES;        /* macros: name=value;name=value */
extern char far *OPTIONS_OF_FILE;       /* those that the project has for it */
#else
extern char far *INCLUDE_GIVEN;         /* "g" after -I */
#endif
extern char far *EXE_NAME;              /* -e; the first file otherwise */
extern byte CPP_OPTION;                 /* -P: 1 C++ always, 2 a .cpp file has been seen */
extern byte VTABLE_MODE;                /* -V */
extern byte ENUMS_ARE_INT;              /* -b */
#ifdef BCC
extern byte HEADER_MODE;                /* -H: HEADERS_... */
#define HEADERS_NONE    0
#define HEADERS_MAKE    2               /* they are used, and made when they are not there */
#define HEADERS_USE     4               /* -Hu: only used */
extern char far *HEADER_FILE_NAME;      /* -H= */
#endif
extern int OPTION_EMS_PAGES;            /* -Qe: EMS pages to use, -1 for all */
extern unsigned long OPTION_EXT_MEMORY; /* -Qx: bytes of extended memory to use */
extern byte OVERLAID_PROGRAM;           /* -Yo */
extern byte EXPAND_INLINES;             /* -vi- and -v say no */
extern char WINDOWS_MODE;               /* -W, -tW: WIN_... */
extern byte OPTION_Q_S;                 /* -Qs */
extern byte FAR_VTABLES;                /* -Vf */
extern byte COMDEF_VARIABLES;           /* -Fc */
extern byte SS_EQUALS_DS;               /* -Fs */
extern byte AUTO_FAR_DATA;              /* -Ff */
extern unsigned FAR_DATA_THRESHOLD;     /* -Ff=n */
extern byte MEMBER_POINTERS;            /* -Vm: what a pointer to a member can point to */
extern byte EXACT_MEMBER_POINTERS;      /* -Vmp */
extern byte DEEP_VIRTUAL_BASES;         /* -Vv */
extern byte THIS_SIZED_BASES;           /* -Vb */
extern byte PASCAL_THIS_FIRST;          /* -Vp */
extern byte NO_HIDDEN_MEMBERS;          /* -Vc */
extern byte CLASS_ARGUMENTS_BY_ADDRESS; /* -Va */
extern byte VTABLE_POINTER_LAST;        /* -Vt */
extern byte TEMPLATE_MODE;              /* -Jg: 1 -Jgd, 2 -Jgx */
#ifdef BCC
extern byte BROWSER_INFO;               /* -R */
extern byte PROFILE_OPTION;             /* -vg: every function calls the profiler */
#endif
extern byte SMART_DLL_OPTION;           /* -WDs in part: __DLLSMALL__ */

/* of a file with the extension that is used for names without one */
extern char DEFAULT_EXTENSION[];

extern byte SESSION_PHASE;              /* PHASE_...; many options are only allowed before a file is begun */
#define PHASE_NONE      0
#define PHASE_SOURCE    1               /* the file is open */
#define PHASE_OUTPUT    2               /* and the output, too */

/* WINDOWS_MODE */
#define WIN_NONE        0
#define WIN_EXPORT_ALL  1               /* -W */
#define WIN_DLL         2               /* -WD */
#define WIN_EXPLICIT    3               /* -WE */
#define WIN_SMART       4               /* -WS */
#define WIN_DLL_EXPLICIT 5              /* -WDE */

/* MEMORY_MODEL */
#define MODEL_TINY      0
#define MODEL_SMALL     1
#define MODEL_MEDIUM    2
#define MODEL_COMPACT   3
#define MODEL_LARGE     4
#define MODEL_HUGE      5

/* LANGUAGE; LANG_ANSI is in CPP.H */
#define LANG_BORLAND    0
#define LANG_UNIX       2
#define LANG_KR         3

#define CALL_CDECL      0
#define CALL_PASCAL     1
#define CALL_FASTCALL   2

/* when an option of the command line is applied */
#define PASS_DIRECTORIES (-1)           /* only -I and -L */
#define PASS_OTHERS     0               /* all the others */
#define PASS_ALL        1

int far pascal APPLY_OPTION(char far *option, int pass);
void far pascal RESET_WARNINGS_TO_DEFAULT(void);
void far pascal SAVE_WARNINGS_AS_DEFAULT(void);
void far pascal REVERSE_DIRECTORY_LISTS(void);
int far pascal COMPILE_ONE_FILE(char far *name);
int far pascal OPEN_INCLUDE_FILE(char far *name);       /* looks in the directories of -I */
void far pascal BEGIN_OUTPUT(void);
void far pascal RECORD_SOURCE_NAME(void);

/* DRIVER.C */
void far pascal PROCESS_FILE_ARGUMENT(char far *path);
void far pascal EXPAND_RESPONSE_FILES(int far *count, char far *far *far *arguments);
void far pascal FATAL_EXIT(int message);
void far pascal CHECK_CTRL_BREAK(void);
char far *far pascal ADD_DEFAULT_EXTENSION(char far *name, char far *extension);
/* CONFIG.C */
void far pascal READ_CONFIG_AND_ARGS(int argc, char far *far *argv);
/* a source file */
struct SourceName {
    struct SourceName far *next;
    char text[1];
};

/* all options that a file can change stand together, from FIRST_OPTION on */
#ifdef IDE
#define OPTION_BLOCK_SIZE       0xA1
#elif defined(BCC)
#define OPTION_BLOCK_SIZE       0xB0
#else
#define OPTION_BLOCK_SIZE       0xA9
#endif

struct Directory { struct Directory far *next; char far *path; };

struct Model { char far *name; byte far_data, far_code; };      /* name: the macro for it */
#ifdef IDE
extern struct Model MODELS[];           /* SEGNAMES.C */
#endif
#endif
