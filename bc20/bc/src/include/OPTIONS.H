/* OPTIONS.H: the options that the dialogs of the menu Options set. In a comment: the number of the option in the configuration file.
   A number that is typed is kept as text; a function of the dialog puts it into the variable that the program uses.
   The names in capitals are the compiler's own switches, with their names there (bcc/src) */
#ifndef OPTIONS_H
#define OPTIONS_H
#include "LINKER.H"		/* debugInfo, option 205 */

extern int autoSaveDesktop;                       /* 418 */
extern int autoSaveProject;                       /* 420 */
extern int saveHistories;                         /* 422 */
extern int saveClipboard;                         /* 423 */
extern int saveWatches;                           /* 424 */
extern int saveBreakpoints;                       /* 425 */
#ifdef BC30
extern long prologKind;                           /* 279 */
#else
extern int prologKind;                            /* 279 */
#endif
#ifdef TC101
extern char outputKind;                           /* 246 */
#elif defined(BC30)
extern long outputKind;                           /* 246 */
#else
extern int outputKind;                            /* 246 */
#endif
extern int importLibraryKind;                     /* 215 */
extern int assumeSsIsDs;                          /* 281 */
extern char mapFileKind;                          /* 241 */
extern char linkCaseSensitive;                    /* 244 */
extern char linkInitSegments;                     /* 242 */
extern char linkWarnDuplicates;                   /* 245 */
extern char linkDefaultLibraries;                 /* 243 */
extern char linkPackCode;                         /* 248 */
extern char linkCaseExports;                      /* 249 */
extern char linkWarnNoStack;                      /* 247 */
extern int checkAutoDependencies;                 /* 203 */
#ifdef BC30
extern int afterCompiling;		/* Options|Make, After compiling: */
#define STOP_COMPILED	0
#define RUN_LINKER	1
#define RUN_LIBRARIAN	2
#endif
extern int stopAfter;                             /* 201 */
#define STOP_AT_WARNINGS	0		/* Break make on: Warnings, */
#define STOP_AT_ERRORS	1		/* Errors, */
#define STOP_AT_FATAL	2		/* Fatal errors, */
#define STOP_BEFORE_LINK	3		/* Link */
extern int alwaysCpp;                             /* 299 */
extern int autoSaveFiles;                         /* 401 */
extern int autoSaveEnvironment;                   /* 406 */
extern int createBackups;                         /* 402 */
extern int keepOldMessages;                       /* 202 */
extern int displaySwapping;                       /* 204 */
extern int linkGraphics;                          /* 206 */
#ifdef BC30
/* Options|Linker|Libraries: */
extern int linkTurboVision;
extern int linkObjectWindows;			/* LIBRARY_ */
extern int linkClassLibrary;			/* LIBRARY_ */
extern int linkRunTime;				/* LIBRARY_ */
#define LIBRARY_NONE	0
#define LIBRARY_STATIC	1
#define LIBRARY_DYNAMIC	2
#endif
extern char identifierText[4];                    /* 304 */
extern char errorsText[5];                        /* 305 */
extern char warningsText[5];                      /* 306 */
#ifndef BC30
extern char codeSegmentName[30];                  /* 308 */
extern char codeGroupName[30];                    /* 309 */
extern char codeClassName[30];                    /* 310 */
extern char dataSegmentName[30];                  /* 311 */
extern char dataGroupName[30];                    /* 312 */
extern char dataClassName[30];                    /* 313 */
extern char bssSegmentName[30];                   /* 314 */
extern char bssGroupName[30];                     /* 315 */
extern char bssClassName[30];                     /* 316 */
extern char farSegmentName[30];                   /* 317 */
extern char farGroupName[30];                     /* 318 */
extern char farClassName[30];                     /* 319 */
#endif
extern char definesText[127];                     /* 307 */
extern char tabSizeText[4];                       /* 412 */
extern char includeDirectories[128];              /* 302 */
extern char outputDirectory[68];                  /* 301 */
extern char libraryDirectories[128];              /* 303 */
extern char programArguments[128];                /* 320 */
extern char farThresholdText[8];                  /* 324 */
extern char codePackSizeText[8];                  /* 325 */
extern char segmentAlignText[8];
extern char heapSizeText[20];
extern int heapSize;                              /* 214: in KB */
extern unsigned char tabSize;                     /* 405 */
extern unsigned findFlags;                        /* 419: the switches of the dialog Search|Find */
extern char messageTracking;                      /* 421 */
extern char defaultExtension[4];
extern int inspectInherited;                      /* 210 */
extern int inspectMethods;                        /* 211 */
extern int inspectNumbers;                        /* 212 */
extern int rightButtonDoes;                       /* 417 */
#ifdef BC30
/* the switches of the compiler have the names of 3.0's sources (bc30/cpp/src/include/OPTIONS.H) */
extern unsigned char FIRST_OPTION;                /* 251 */
extern char MEMORY_MODEL;                         /* 252 */
extern unsigned char TARGET_CPU;                  /* 253 */
extern unsigned char NEAR_HELPER_CALLS;           /* 254 */
extern unsigned char OPTION_ALIGN;                /* 255 */
extern unsigned char FLOAT_MODE;                  /* 256 */
extern char FAST_FLOAT;                           /* 257 */
extern unsigned char LANGUAGE;                    /* 259 */
extern unsigned char UNSIGNED_CHAR;               /* 260 */
extern char NESTED_COMMENTS;                      /* 261 */
extern unsigned char MAX_ERRORS;                  /* 263 */
extern unsigned char MAX_WARNINGS;                /* 264 */
extern signed char NAME_LIMIT;                    /* 265 */
extern unsigned char OPTION_NO_AUTODEPEND;        /* 268 */
extern unsigned char OPTION_STACK_CHECK;          /* 269 */
extern unsigned char OPTION_DEBUG;                /* 270 */
extern unsigned char OPTION_LINE_NUMBERS;         /* 271 */
extern char OPTIMIZE_SPEED;                       /* 272 */
extern char OPTIMIZE_JUMPS;                       /* 273 */
extern char REMOVE_DEAD_STORES;                   /* 4007 */
extern char LOCAL_SUBEXPRESSIONS;                 /* 4002 */
extern char GLOBAL_REGISTERS;                     /* 4003 */
extern char GLOBAL_SUBEXPRESSIONS;                /* 4001 */
extern char COMPACT_LOOPS;                        /* 4006 */
extern char MOVE_INVARIANTS;                      /* 4004 */
extern char INDUCTION_VARIABLES;                  /* 4005 */
extern char ASSUME_NO_ALIASES;                    /* 4016 */
extern char PROPAGATE_COPIES;                     /* 4017 */
extern char INLINE_INTRINSICS;                    /* 4018 */
extern char OPTION_THIS_IN_REGISTER;              /* 4019 */
extern char SUPPRESS_RELOADS;                     /* 274 */
extern unsigned char CALLING_CONVENTION;          /* 275 */
extern unsigned char STANDARD_FRAME;              /* 276 */
extern unsigned char REGISTER_VARIABLES;          /* 277 */
extern unsigned char MERGE_STRINGS;               /* 278 */
extern char HUGE_POINTER_CALLS;                   /* 280 */
extern char ASSEMBLY_OUTPUT;                      /* 282 */
extern char COMPILE_VIA_ASSEMBLY;                 /* 283 */
extern unsigned char OPTION_UNDERSCORES;          /* 284 */
extern unsigned char VTABLE_MODE;                 /* 286 */
extern unsigned char ENUMS_ARE_INT;               /* 287 */
extern unsigned char HEADER_MODE;                 /* 290 */
extern unsigned char EXPAND_INLINES;              /* 288 */
extern unsigned char FAR_VTABLES;                 /* 291 */
extern unsigned char COMDEF_VARIABLES;            /* 292 */
extern unsigned char AUTO_FAR_DATA;               /* 293 */
extern unsigned FAR_DATA_THRESHOLD;               /* 294 */
extern unsigned char MEMBER_POINTERS;             /* 4010 */
extern unsigned char EXACT_MEMBER_POINTERS;       /* 4014 */
extern unsigned char DEEP_VIRTUAL_BASES;          /* 4012 */
extern unsigned char THIS_SIZED_BASES;            /* 4011 */
extern unsigned char PASCAL_THIS_FIRST;           /* 4013 */
extern unsigned char NO_HIDDEN_MEMBERS;           /* 4015 */
extern unsigned char CLASS_ARGUMENTS_BY_ADDRESS;  /* 4021 */
extern unsigned char VTABLE_POINTER_LAST;         /* 4022 */
extern unsigned char TEMPLATE_MODE;               /* 4009 */
extern unsigned char BROWSER_INFO;                /* 4020 */
extern char warningsOn;                           /* 262 */
/* the names of the segments, in the order of the switches -z */
#define SEGMENT_NAMES		12
extern char SEGMENT_NAME_BOXES[SEGMENT_NAMES][30];
#define codeSegmentName		SEGMENT_NAME_BOXES[0]		/* 308 */
#define codeGroupName		SEGMENT_NAME_BOXES[1]
#define codeClassName		SEGMENT_NAME_BOXES[2]
#define dataSegmentName		SEGMENT_NAME_BOXES[3]
#define dataGroupName		SEGMENT_NAME_BOXES[4]
#define dataClassName		SEGMENT_NAME_BOXES[5]
#define bssSegmentName		SEGMENT_NAME_BOXES[6]
#define bssGroupName		SEGMENT_NAME_BOXES[7]
#define bssClassName		SEGMENT_NAME_BOXES[8]
#define farSegmentName		SEGMENT_NAME_BOXES[9]
#define farGroupName		SEGMENT_NAME_BOXES[10]
#define farClassName		SEGMENT_NAME_BOXES[11]	/* 319 */
extern int compressDebugInfo;                     /* 240 */
extern int extendedDictionary;                    /* 3032: of a library */
#else
extern signed char OPTION_MEMORY_MODEL;         /* 252 */
extern unsigned char OPTION_TARGET_CPU;           /* 253 */
extern unsigned char BCC_PACK_FLAG;               /* 255 */
extern unsigned char OPTION_FLOAT_MODE;           /* 256 */
extern unsigned char OPTION_FAST_FLOAT;           /* 257 */
extern unsigned char LANGUAGE_MODE;               /* 259 */
extern unsigned char UNSIGNED_CHAR;               /* 260 */
extern char COMMENT_NESTED;              /* 261 */
extern char warningsOn;                           /* 262 */
extern unsigned char OPTION_STACK_CHECK;          /* 269 */
extern unsigned char OPTION_SOURCE_DEBUG;         /* 270 */
extern unsigned char OPTION_LINE_NUMBERS;         /* 271 */
extern unsigned char OPTION_OPTIMIZE_SPEED;       /* 272 */
extern unsigned char OPTIMIZE_ENABLED;            /* 273 */
extern signed char OPTION_SUPPRESS_RELOADS;     /* 274 */
extern unsigned char OPTION_CALLING_CONVENTION;   /* 275 */
extern unsigned char OPTION_STANDARD_FRAME;       /* 276 */
extern unsigned char OPTION_REGISTER_VARS;        /* 277 */
extern unsigned char OPTION_MERGE_STRINGS;        /* 278 */
extern unsigned char HUGE_PTR_AHSHIFT_MODE;       /* 280 */
extern unsigned char OPTION_UNDERSCORES;          /* 284 */
extern unsigned char VTABLE_MODE;                 /* 286 */
extern unsigned char OPTION_ENUMS_AS_INT;         /* 287 */
extern signed char PCH_OPTION_MODE;             /* 290 */
extern unsigned char OPTION_EXPAND_INLINES;       /* 288 */
extern unsigned char OPTION_FLAG;                 /* 291 */
extern signed char OPTION_COMDEFS;              /* 292 */
extern unsigned char OPTION_AUTO_FAR_DATA;        /* 293 */
#endif
#ifdef TC101
extern unsigned char OPTION_OVERLAY_CODE;
extern unsigned char OPTION_DS_NOT_SS;
#endif

/* prologKind: what the code at the start of each function is for */
#define PROLOG_DOS		0x8000
#define PROLOG_OVERLAY		1
#define PROLOG_WINDOWS_ALL	0x100		/* all functions can be exported */
#define PROLOG_WINDOWS_EXPORTED	0x200
#define PROLOG_WINDOWS_SMART	0x400
#define PROLOG_DLL_ALL		0x800
#define PROLOG_DLL_EXPORTED	0x4000
/* importLibraryKind: what the import librarian reads */
#define LIBRARY_FROM_DLL	1
#define LIBRARY_FROM_DEF	2

/* outputKind: what the linker makes; the prologs that fit are bits of it */
#ifdef TC101
#define OUTPUT_DOS		0
#define OUTPUT_OVERLAID		1
#else
#define OUTPUT_DOS		0x8000
#define OUTPUT_OVERLAID		1
#define OUTPUT_WINDOWS		0x700
#define OUTPUT_DLL		0x4800
#endif
#ifdef BC30
#define OUTPUT_DUAL		0x20000		/* nothing sets it; it counts as DOS, but gets resources (inferred: a program for both) */
typedef long kindBits;
#else
typedef int kindBits;
#endif
/* assumeSsIsDs */
#define SS_BY_MODEL		0
#define SS_NEVER_DS		1
#define SS_ALWAYS_DS		0x100

#endif
