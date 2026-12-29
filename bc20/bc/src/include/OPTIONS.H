/* OPTIONS.H: the options that the dialogs of the menu Options set. Behind an address: the number of the option in the configuration file
   (the list at DS:013F). A number that is typed is kept as text; a function of the dialog puts it into the variable that the program uses.
   The names in capitals are the compiler's own switches, with their names there (bcc/src) */
#ifndef OPTIONS_H
#define OPTIONS_H
#include "LINKER.H"		/* debugInfo, option 205 */

extern int autoSaveDesktop;                       /* DS:00A4, 418 */
extern int autoSaveProject;                       /* DS:00A6, 420 */
extern int saveHistories;                         /* DS:00A8, 422 */
extern int saveClipboard;                         /* DS:00AA, 423 */
extern int saveWatches;                           /* DS:00AC, 424 */
extern int saveBreakpoints;                       /* DS:00AE, 425 */
extern int prologKind;                            /* DS:00B8, 279 */
extern int outputKind;                            /* DS:00BA, 246 */
extern int importLibraryKind;                     /* DS:00BC, 215 */
extern int assumeSsIsDs;                          /* DS:00BE, 281 */
extern char mapFileKind;                          /* DS:0670, 241 */
extern char linkCaseSensitive;                    /* DS:0672, 244 */
extern char linkInitSegments;                     /* DS:0673, 242 */
extern char linkWarnDuplicates;                   /* DS:0674, 245 */
extern char linkDefaultLibraries;                 /* DS:0675, 243 */
extern char linkPackCode;                         /* DS:0678, 248 */
extern char linkCaseExports;                      /* DS:0679, 249 */
extern char linkWarnNoStack;                      /* DS:067C, 247 */
extern int checkAutoDependencies;                 /* DS:0698, 203 */
extern int stopAfter;                             /* DS:069A, 201 */
extern int alwaysCpp;                             /* DS:069C, 299 */
extern int autoSaveFiles;                         /* DS:069E, 401 */
extern int autoSaveEnvironment;                   /* DS:06A0, 406 */
extern int createBackups;                         /* DS:06A2, 402 */
extern int keepOldMessages;                       /* DS:06A6, 202 */
extern int displaySwapping;                       /* DS:06A8, 204 */
extern int linkGraphics;                          /* DS:06AA, 206 */
extern char identifierText[4];                    /* DS:06AE, 304 */
extern char errorsText[5];                        /* DS:06B2, 305 */
extern char warningsText[5];                      /* DS:06B7, 306 */
extern char codeSegmentName[30];                  /* DS:06BC, 308 */
extern char codeGroupName[30];                    /* DS:06DA, 309 */
extern char codeClassName[30];                    /* DS:06F8, 310 */
extern char dataSegmentName[30];                  /* DS:0716, 311 */
extern char dataGroupName[30];                    /* DS:0734, 312 */
extern char dataClassName[30];                    /* DS:0752, 313 */
extern char bssSegmentName[30];                   /* DS:0770, 314 */
extern char bssGroupName[30];                     /* DS:078E, 315 */
extern char bssClassName[30];                     /* DS:07AC, 316 */
extern char farSegmentName[30];                   /* DS:07CA, 317 */
extern char farGroupName[30];                     /* DS:07E8, 318 */
extern char farClassName[30];                     /* DS:0806, 319 */
extern char definesText[127];                     /* DS:0824, 307 */
extern char tabSizeText[4];                       /* DS:08A3, 412 */
extern char includeDirectories[128];              /* DS:08A7, 302 */
extern char outputDirectory[68];                  /* DS:0927, 301 */
extern char libraryDirectories[128];              /* DS:096B, 303 */
extern char programArguments[128];                /* DS:09EB, 320 */
extern char farThresholdText[8];                  /* DS:0A6B, 324 */
extern char codePackSizeText[8];                  /* DS:0A73, 325 */
extern char segmentAlignText[8];                  /* DS:0A7B */
extern char heapSizeText[20];                     /* DS:0A83 */
extern int heapSize;                              /* DS:2014, 214: in KB */
extern unsigned char tabSize;                     /* DS:21B5, 405 */
extern unsigned textFlags;                         /* DS:21B6, 416: the switches of the editor; BCINST names their bits */
extern unsigned findFlags;                        /* DS:21B8, 419: the switches of the dialog Search|Find */
extern char messageTracking;                      /* DS:21B4, 421 */
extern char defaultExtension[4];                  /* DS:220F */
extern int inspectInherited;                      /* DS:225C, 210 */
extern int inspectMethods;                        /* DS:225E, 211 */
extern int inspectNumbers;                        /* DS:2260, 212 */
extern int rightButtonDoes;                       /* DS:2854, 417 */
extern signed char OPTION_MEMORY_MODEL;         /* DS:6698, 252 */
extern unsigned char OPTION_TARGET_CPU;           /* DS:6699, 253 */
extern unsigned char BCC_PACK_FLAG;               /* DS:669B, 255 */
extern unsigned char OPTION_FLOAT_MODE;           /* DS:669C, 256 */
extern unsigned char OPTION_FAST_FLOAT;           /* DS:669D, 257 */
extern unsigned char LANGUAGE_MODE;               /* DS:669E, 259 */
extern unsigned char UNSIGNED_CHAR;               /* DS:669F, 260 */
extern char COMMENT_NESTED;              /* DS:66A0, 261 */
extern char warningsOn;                           /* DS:66A1, 262 */
extern unsigned char OPTION_STACK_CHECK;          /* DS:66A8, 269 */
extern unsigned char OPTION_SOURCE_DEBUG;         /* DS:66A9, 270 */
extern unsigned char OPTION_LINE_NUMBERS;         /* DS:66AA, 271 */
extern unsigned char OPTION_OPTIMIZE_SPEED;       /* DS:66AB, 272 */
extern unsigned char OPTIMIZE_ENABLED;            /* DS:66AC, 273 */
extern signed char OPTION_SUPPRESS_RELOADS;     /* DS:66AD, 274 */
extern unsigned char OPTION_CALLING_CONVENTION;   /* DS:66AE, 275 */
extern unsigned char OPTION_STANDARD_FRAME;       /* DS:66AF, 276 */
extern unsigned char OPTION_REGISTER_VARS;        /* DS:66B0, 277 */
extern unsigned char OPTION_MERGE_STRINGS;        /* DS:66B1, 278 */
extern unsigned char HUGE_PTR_AHSHIFT_MODE;       /* DS:66B3, 280 */
extern unsigned char OPTION_UNDERSCORES;          /* DS:66B7, 284 */
extern unsigned char VTABLE_MODE;                 /* DS:6704, 286 */
extern unsigned char OPTION_ENUMS_AS_INT;         /* DS:6705, 287 */
extern signed char PCH_OPTION_MODE;             /* DS:6706, 290 */
extern unsigned char OPTION_EXPAND_INLINES;       /* DS:6710, 288 */
extern unsigned char OPTION_FLAG;                 /* DS:6713, 291 */
extern signed char OPTION_COMDEFS;              /* DS:6714, 292 */
extern unsigned char OPTION_AUTO_FAR_DATA;        /* DS:6716, 293 */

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
#define OUTPUT_DOS		0x8000
#define OUTPUT_OVERLAID		1
#define OUTPUT_WINDOWS		0x700
#define OUTPUT_DLL		0x4800
/* assumeSsIsDs */
#define SS_BY_MODEL		0
#define SS_NEVER_DS		1
#define SS_ALWAYS_DS		0x100

#endif
