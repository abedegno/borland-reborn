/* segment: 10 at 01AD */
/* in BCC: 36 at 0000 */
/* in the IDE: 164 at 0000 */
/* cc: BC20 */
/* opts: -O -G -d -K -y */
/* opts in the IDE: -d -K */
/* OPTIONS.C: what the options mean, and the compile of one file with them. APPLY_OPTION is given every option of the command line and
   the configuration file, without its "-", and looks in OPTIONS for all rows with its letter; a row names the function that reads the
   rest of the option, and the variable it is for. The rows for options of BCC.EXE that CPP.EXE ignores are there, too. */
#ifndef IDE
/* the compiler of Borland C++ 2.0, which this file was compiled with, does not know the word */
#define _fastcall
#endif

#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "TOKEN.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "RTL.H"
#include "FUNCSTAT.H"
#ifdef BCC
#include "KIND.H"
#include "DECL.H"
#include "COMPILER.H"
#endif

struct Option {
    byte letter;
    byte last_phase;                    /* the option is refused when the file has come further than this */
    int (near pascal *handler)(struct Option near *option, char far *text);     /* 0 when the text is wrong */
    void near *variable;
    unsigned value;
};
#define ANY_LETTER      0xFF


#define LAST_WARNING    (sizeof(WARNINGS) / sizeof(WARNINGS[0]) - 2)    /* an empty entry ends the table */

/* a word or sign that has a token of its own */
struct Word { int token; char near *text; };
struct WordGroup { struct Word near *words; int count; };


/* a macro of -D. After the name and its 0 comes the value */
struct Definition { struct Definition far *next; char name[1]; };

extern byte LINKER_SWITCHES[];          /* the letters that TLINK is given, small ones first */
#define LINKER_SWITCH(letter)   LINKER_SWITCHES[letter - 'a']
extern char far *ASSEMBLER_NAME;
extern int WARNINGS_OFF;
#ifdef BCC
#define WINDOWS_OPTION_GIVEN LINK_T_SWITCHES['w' - 'a']         /* /Tw */
extern char far *CODE_SEGMENT_NAME, far *CODE_GROUP_NAME;
extern char far *DATA_SEGMENT_NAME, far *DATA_GROUP_NAME, far *DATA_CLASS_NAME;
extern char far *BSS_SEGMENT_NAME, far *BSS_GROUP_NAME, far *BSS_CLASS_NAME;
extern char far *OUTPUT_NAME;
extern SYMBOL BP_SYMBOL, SP_SYMBOL;     /* SEGNAMES.C; only written here */
extern byte NEVER_READ;                 /* a byte after CPLUSPLUS that only BEGIN_OUTPUT clears */
void far pascal INIT_PEEK(void);
#else
extern byte WINDOWS_OPTION_GIVEN;
#endif

#ifdef IDE
#include "DEBUGEXP.H"
extern int FILE_JOB, SESSION_JOB;       /* YOM's numbers for the memory of one file, and for what all files of a Make or Build use */
byte far pascal GETCURJOB(void);
void far pascal SETCURJOB(byte job);
void far pascal DISPOSEJOB(int job);
void far pascal YOMFORGETJOB(int job);

/* for the run of TASM after a file with inline assembler; all three lie in NUMBER_TEXT */
extern char far *TASM_SOURCE_NAME, far *TASM_OBJECT_NAME, far *TASM_ARGUMENTS;
void far pascal BUILD_TASM_ARGUMENTS(char near *arguments);     /* DRIVER.C */

extern unsigned far *MESSAGE_FILE_SEGMENT;      /* where the segment of MESSAGE_FILE lies */
void far pascal SHOW_FILE_IN_MESSAGES(char far *name);
extern char SEGMENT_NAME_BOXES[9][30];
extern char LIBRARY_BOX[], INCLUDE_BOX[], DEFINES_BOX[], OUTPUT_BOX[];         /* the texts of the dialogs */
void far pascal FREE_EXPR_POOL(void);
void far pascal RTL_STRUPR(char far *text);
static int near pascal OPEN_IN_DIRECTORIES(char far *directories, char far *name);
#else
extern int FILE_JOB, FILE_JOB2;
#endif
extern char SAVED_OPTIONS[];
extern char far *MAIN_FILE;
extern struct SourceName far *SOURCE_NAMES;
extern struct Directory far *INCLUDE_DIRECTORIES;
extern struct Directory far *LIBRARY_DIRECTORIES;
extern struct Definition far *DEFINITIONS, far *LAST_DEFINITION;
extern int COMPILE_JMPBUF[];
#ifndef BCC
extern byte FRIEND_COUNT;               /* see DECL.H */
extern char LAST_DECLARATION[], DECLARATION[];
#endif
NAME far NAME_TABLE[1024];       /* the first name of each list, by the hash of its text */
extern NAME MAIN_NAME, TEMPORARY_NAME, BLANK_NAME, TEMPLATE_NAME, THUNK_NAME;

byte far pascal YOMNEWJOB(void);
int far pascal SET_JUMP(int far *buffer);
void far pascal LONG_JUMP(int far *buffer, int value);
void far pascal INIT_TYPES(void);
void far pascal INIT_EXPR_POOL(void);
void far pascal INIT_BACKEND(void);
void far pascal INIT_PRECOMPILED_HEADER(void);
void far pascal INIT_WORDS(void);
long far pascal RTL_ATOL(char far *text);
void far pascal PROCESS_FILE(void);
void far pascal END_COMPILE(int failed);
void far pascal DEFINE_STANDARD_MACROS(char far *file);
void far pascal DEFINE_MACRO(char far *name, char far *value);

static int near pascal APPLY_FROM_TABLE(struct Option near *option, char far *text);
static void near pascal DEFINE_OPTION_MACROS(void);
static void near pascal ADD_DIRECTORIES(char far *text, struct Directory far *far *list);
static void near pascal ADD_DEFINITION(char far *name, char far *value);
static void near pascal REMOVE_DEFINITION(char far *name);
static char far *near pascal COPY_DIRECTORY(char far *path);

typedef int near pascal OptionHandler(struct Option near *option, char far *text);
#ifdef BCC
#ifndef IDE
static OptionHandler SET_CPP_OPTION;
#endif
#define IGNORE_OPTIMIZATION     SET_OPTIMIZATIONS
#define IGNORE_TASM_OPTION      ADD_TASM_OPTION
#define IGNORE_LINKER_OPTION    SET_LINKER_SWITCHES
#endif
#ifdef IDE
static OptionHandler HANDLE_SUBTABLE, IGNORE_OPTION, SET_FLAG, SET_VALUE, SET_OPTIMIZATIONS, ADD_TASM_OPTION, SET_VTABLE_FLAGS,
    DEFINE_MACROS, UNDEFINE_MACRO, SET_TEXT, SET_BYTE_NUMBER, SET_NUMBER, SET_WARNINGS, KEEP_VALUE;
#else
static OptionHandler HANDLE_SUBTABLE, IGNORE_OPTION, SET_FLAG, SET_NEGATED_FLAG, SET_VALUE, IGNORE_OPTIMIZATION,
    IGNORE_TASM_OPTION, SET_VTABLE_FLAGS, IGNORE_LINKER_OPTION, DEFINE_MACROS, UNDEFINE_MACRO, ADD_INCLUDE_DIRECTORIES,
    ADD_LIBRARY_DIRECTORIES, SET_TEXT, SET_BYTE_NUMBER, SET_NUMBER, SET_WARNINGS, KEEP_VALUE, SET_EMS_LIMIT,
    SET_EXT_MEMORY_LIMIT;
#endif

/* -w: the letters of every warning, in the order of their messages, and whether it is on */
struct Warning WARNINGS[] = {
    { "amb", 0 }, { "pia", 1 }, { "asm", 0 }, { "obi", 1 }, { "bbf", 0 }, { "pro", 0 }, { "pro", 0 }, { "cln", 0 }, { "ccc", 1 },
    { "use", 0 }, { "rng", 1 }, { "dsz", 1 }, { "zdi", 1 }, { "eas", 1 }, { "bei", 1 }, { "amp", 0 }, { "ext", 1 }, { "big", 1 },
    { "ibc", 1 }, { "hid", 1 }, { "ias", 1 }, { "nci", 1 }, { "sig", 0 }, { "dup", 1 }, { "ucp", 0 }, { "ret", 1 }, { "nst", 1 },
    { "inl", 1 }, { "eff", 1 }, { "par", 1 }, { "rvl", 1 }, { "ofp", 1 }, { "ovl", 1 }, { "pin", 0 }, { "ill", 1 }, { "pre", 1 },
    { "dpu", 1 }, { "rpt", 1 }, { "rch", 1 }, { "lin", 1 }, { "lvc", 1 }, { "lvc", 1 }, { "lvc", 1 }, { "lvc", 1 }, { "stv", 0 },
    { "cpt", 1 }, { "sus", 1 }, { "nod", 0 }, { "stu", 1 }, { "def", 0 }, { "aus", 1 }, { "voi", 1 }, { "ncf", 1 }, { "ncf", 1 },
    { "mpc", 1 }, { "mpd", 1 },
    { "", 0 }
};

#ifdef IDE
char VERSION_MARK[] = "$*$*$*\x03\xF0\x02\x04" "TURBOC";        /* nothing reads it */
#elif defined(BCC)
char VERSION_MARK[] = "$*$*$*\x03\xEC\x02\x04" "TURBOC";        /* nothing reads it */
#else
char VERSION_MARK[] = "$*$*$*\x03\xE2\x02\x04" "TURBOC";        /* nothing reads it */
#endif
byte SESSION_PHASE = PHASE_NONE;
#ifndef IDE
char DEFAULT_EXTENSION[] = ".cpp";
#endif

/* also the names of operators, so they are only needed for C++ */
static struct Word SIGNS[] = {
    { TOK_LPAREN, "()" }, { TOK_RPAREN, ")" }, { TOK_LBRACKET, "[]" }, { TOK_RBRACKET, "]" }, { TOK_LBRACE, "{" },
    { TOK_RBRACE, "}" }, { TOK_SEMICOLON, ";" }, { TOK_COMMA, "," }, { TOK_ELLIPSIS, "..." }, { TOK_ASSIGN, "=" },
    { TOK_ADD_ASSIGN, "+=" }, { TOK_SUB_ASSIGN, "-=" }, { TOK_MUL_ASSIGN, "*=" }, { TOK_DIV_ASSIGN, "/=" },
    { TOK_MOD_ASSIGN, "%=" }, { TOK_AND_ASSIGN, "&=" }, { TOK_OR_ASSIGN, "|=" }, { TOK_XOR_ASSIGN, "^=" },
    { TOK_SHL_ASSIGN, "<<=" }, { TOK_SHR_ASSIGN, ">>=" }, { TOK_PLUS, "+" }, { TOK_MINUS, "-" }, { TOK_STAR, "*" },
    { TOK_DIVIDE, "/" }, { TOK_MODULO, "%" }, { TOK_AMPERSAND, "&" }, { TOK_OR, "|" }, { TOK_XOR, "^" }, { TOK_SHL, "<<" },
    { TOK_SHR, ">>" }, { TOK_QUESTION, "?" }, { TOK_COLON, ":" }, { TOK_OROR, "||" }, { TOK_ANDAND, "&&" }, { TOK_EQ, "==" },
    { TOK_NE, "!=" }, { TOK_LT, "<" }, { TOK_GT, ">" }, { TOK_LE, "<=" }, { TOK_GE, ">=" }, { TOK_NOT, "!" }, { TOK_TILDE, "~" },
    { TOK_INC, "++" }, { TOK_DEC, "--" }, { TOK_DOT, "." }, { TOK_ARROW, "->" }, { TOK_DOT_STAR, ".*" },
    { TOK_ARROW_STAR, "->*" }, { TOK_SCOPE, "::" }
};

/* in C++ */
static struct Word CPP_WORDS[] = {
    { TOK_CLASS, "class" }, { TOK_DELETE, "delete" }, { TOK_FRIEND, "friend" }, { TOK_INLINE, "inline" }, { TOK_NEW, "new" },
    { TOK_OPERATOR, "operator" }, { TOK_OVERLOAD, "overload" }, { TOK_PRIVATE, "private" }, { TOK_PROTECTED, "protected" },
    { TOK_PUBLIC, "public" }, { TOK_TEMPLATE, "template" }, { TOK_THIS, "this" }, { TOK_VIRTUAL, "virtual" }
};

/* Borland's own */
static struct Word BORLAND_WORDS[] = {
    { TOK_CS, "_cs" }, { TOK_DS, "_ds" }, { TOK_ES, "_es" }, { TOK_SS, "_ss" }, { TOK_SEG, "_seg" },
    { TOK_FASTCALL, "_fastcall" }, { TOK_ASM, "asm" }, { TOK_ASM, "_asm" }, { TOK_CDECL, "cdecl" }, { TOK_CDECL, "_cdecl" },
    { TOK_EXPORT, "_export" }, { TOK_FAR, "far" }, { TOK_FAR, "_far" }, { TOK_HUGE, "huge" }, { TOK_HUGE, "_huge" },
    { TOK_INTERRUPT, "interrupt" }, { TOK_INTERRUPT, "_interrupt" }, { TOK_LOADDS, "_loadds" }, { TOK_NEAR, "near" },
    { TOK_NEAR, "_near" }, { TOK_PASCAL, "pascal" }, { TOK_PASCAL, "_pascal" }, { TOK_SAVEREGS, "_saveregs" }
};

/* new in ANSI C */
static struct Word ANSI_WORDS[] = {
    { TOK_CONST, "const" }, { TOK_SIGNED, "signed" }, { TOK_VOLATILE, "volatile" }
};

/* new in the C of Unix V */
static struct Word UNIX_WORDS[] = {
    { TOK_ENUM, "enum" }, { TOK_VOID, "void" }
};

/* in all of C */
static struct Word KR_WORDS[] = {
    { TOK_AUTO, "auto" }, { TOK_BREAK, "break" }, { TOK_CASE, "case" }, { TOK_CHAR, "char" }, { TOK_CONTINUE, "continue" },
    { TOK_DEFAULT, "default" }, { TOK_DO, "do" }, { TOK_DOUBLE, "double" }, { TOK_ELSE, "else" }, { TOK_EXTERN, "extern" },
    { TOK_FLOAT, "float" }, { TOK_FOR, "for" }, { TOK_GOTO, "goto" }, { TOK_IF, "if" }, { TOK_INT, "int" }, { TOK_LONG, "long" },
    { TOK_REGISTER, "register" }, { TOK_RETURN, "return" }, { TOK_SHORT, "short" }, { TOK_SIZEOF, "sizeof" },
    { TOK_STATIC, "static" }, { TOK_STRUCT, "struct" }, { TOK_SWITCH, "switch" }, { TOK_TYPEDEF, "typedef" },
    { TOK_UNION, "union" }, { TOK_UNSIGNED, "unsigned" }, { TOK_WHILE, "while" }
};

/* a file is read with the groups from LANGUAGE on, the last two only for C++ */
struct WordGroup WORD_GROUPS[] = {
    { BORLAND_WORDS, 23 }, { ANSI_WORDS, 3 }, { UNIX_WORDS, 2 }, { KR_WORDS, 27 }, { SIGNS, 49 }, { CPP_WORDS, 13 }
};

#ifndef BCC                             /* the compiler has them elsewhere */
/* the texts of the tokens, for messages and for the output, by TOK_... */
char near *TOKEN_TEXTS[] = {
    "*EOF*", "(", ")", "[", "]", "{", "}", ";", ",", "...", "*EOL*", "=", "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "<<=",
    ">>=", "+", "-", "*", "/", "%", "&", "|", "^", "<<", ">>", "?", ":", "||", "&&", ".*", "->*", "==", "!=", "<", ">", "<=",
    ">=", "!", "~", "sizeof", "++", "--", ".", "->", "ident", "qual-ident", "char constant", "icon", "fcon", "string", "static",
    "extern", "typedef", "register", "auto", "char", "short", "int", "unsigned", "signed", "long", "float", "double", "struct",
    "union", "enum", "void", "interrupt", "pascal", "cdecl", "_fastcall", "const", "volatile", "_loadds", "_saveregs", "_export",
    "near", "far", "_seg", "_cs", "_ds", "_es", "_ss", "huge", "asm", "goto", "if", "else", "for", "while", "do", "switch",
    "return", "break", "continue", "default", "case", "::", "class", "delete", "friend", "inline", "new", "operator", "overload",
    "private", "protected", "public", "this", "virtual", "template", "asm instruction", "asm call instruction", "asm rep prefix",
    "asm string function", "asm jump instruction", "asm size operator", "asm register name", "asm punctuation text",
    "asm end of statement", "asm lock prefix", "asm distance operator", "asm distance operator", "asm distance operator",
    "asm ptr modifier", "*NOTOKEN*", "*TOKEN STREAM: END*", "*TOKEN STREAM: LINE-ADD*", "*TOKEN STREAM: FILE_NEW*"
};
#endif

/* the options that are saved before a file, and put back after it: OPTION_BLOCK_SIZE bytes from FIRST_OPTION on */
byte FIRST_OPTION = 0;
byte MEMORY_MODEL = MODEL_SMALL;
byte TARGET_CPU = 0;
byte NEAR_HELPER_CALLS = 0;
byte OPTION_ALIGN = 0;
#ifdef BCC
byte FLOAT_MODE = FLOAT_EMULATOR;
char FAST_FLOAT = 1;
#else
byte OPTION_LINE_INFO = 1;
byte OPTION_S_C = 0;
#endif
byte LANGUAGE = LANG_BORLAND;
byte UNSIGNED_CHAR = 0;
byte NESTED_COMMENTS = 0;
byte OPTION_UNUSED_10 = 1;
byte MAX_ERRORS = 25;
byte MAX_WARNINGS = 100;
byte NAME_LIMIT = 32;
byte SKIP_LINK = 0;
byte OPTION_LINK_MAP = 0;
byte OPTION_NO_AUTODEPEND = 0;
byte OPTION_STACK_CHECK = 0;
#ifdef IDE
byte OPTION_DEBUG = 1;
#else
byte OPTION_DEBUG = 0;
#endif
byte OPTION_LINE_NUMBERS = 0;
char OPTIMIZE_SPEED = 0;
#ifdef BCC
char OPTIMIZE_JUMPS = 0;
char REMOVE_DEAD_STORES = 0;
char LOCAL_SUBEXPRESSIONS = 0;
char GLOBAL_REGISTERS = 0;
char GLOBAL_SUBEXPRESSIONS = 0;
char OPTION_UNUSED_1A = 0;
char COMPACT_LOOPS = 0;
char MOVE_INVARIANTS = 0;
char INDUCTION_VARIABLES = 0;
char ASSUME_NO_ALIASES = 0;
char PROPAGATE_COPIES = 0;
char INLINE_INTRINSICS = 0;
#ifdef IDE
char OPTION_THIS_IN_REGISTER = 0;
#else
char THIS_IN_REGISTER = 0;
#endif
#else
byte OPTIMIZATIONS[13] = { 0 };
#endif
char SUPPRESS_RELOADS = 0;
byte CALLING_CONVENTION = CALL_CDECL;
byte STANDARD_FRAME = 1;
byte REGISTER_VARIABLES = 1;
byte MERGE_STRINGS = 0;
byte OPTION_OVERLAY_CODE = 0;
#ifndef IDE
byte OS2_OPTION = 0;
byte MULTITHREAD_OPTION = 0;
byte DLL_OPTION = 0;
#ifdef BCC
byte OPTION_UNUSED_2B = 0;
char far *MODULE_DEFINITION_FILE = 0;
#else
byte OPTION_UNUSED_2B[5] = { 0 };
#endif
#endif
char HUGE_POINTER_CALLS = 0;
byte DS_IS_NOT_SS = 0;
byte ASSEMBLY_OUTPUT = 0;
byte COMPILE_VIA_ASSEMBLY = 0;
byte OPTION_UNDERSCORES = 1;
byte OPTION_UNUSED_35[3] = { 0 };
#ifdef IDE
char far *CODE_SEGMENT_OPTION = SEGMENT_NAME_BOXES[0];
char far *CODE_GROUP_OPTION = SEGMENT_NAME_BOXES[1];
char far *CODE_CLASS_OPTION = SEGMENT_NAME_BOXES[2];
char far *DATA_SEGMENT_OPTION = SEGMENT_NAME_BOXES[3];
char far *DATA_GROUP_OPTION = SEGMENT_NAME_BOXES[4];
char far *DATA_CLASS_OPTION = SEGMENT_NAME_BOXES[5];
char far *BSS_SEGMENT_OPTION = SEGMENT_NAME_BOXES[6];
char far *BSS_GROUP_OPTION = SEGMENT_NAME_BOXES[7];
char far *BSS_CLASS_OPTION = SEGMENT_NAME_BOXES[8];
#else
char far *CODE_SEGMENT_OPTION = "*";    /* "*" is the name that the compiler gives */
char far *CODE_GROUP_OPTION = "*";
char far *CODE_CLASS_OPTION = "*";
char far *DATA_SEGMENT_OPTION = "*";
char far *DATA_GROUP_OPTION = "*";
char far *DATA_CLASS_OPTION = "*";
char far *BSS_SEGMENT_OPTION = "*";
char far *BSS_GROUP_OPTION = "*";
char far *BSS_CLASS_OPTION = "*";
#endif
char far *FAR_SEGMENT_OPTION = "*";
char far *FAR_GROUP_OPTION = "*";
char far *FAR_CLASS_OPTION = "*";
char far *VTABLE_SEGMENT_OPTION = "*";
char far *VTABLE_CLASS_OPTION = "*";
#ifdef IDE
char far *OPTION_OUTPUT_DIR = OUTPUT_BOX;
char far *OPTION_OUTPUT_NAME = 0;
char far *OPTION_LIBRARIES = LIBRARY_BOX;       /* nothing in the compiler reads it */
char far *OPTION_INCLUDES = INCLUDE_BOX;
char far *OPTION_DEFINES = DEFINES_BOX;
#else
char far *OPTION_OUTPUT_DIR = "";
char far *OPTION_OUTPUT_NAME = 0;
char far *OPTION_UNUSED_78 = "";
char far *INCLUDE_GIVEN = "";
char far *OPTION_UNUSED_80 = 0;
#endif
char far *EXE_NAME = 0;
byte CPP_OPTION = 0;
byte VTABLE_MODE = 3;
byte ENUMS_ARE_INT = 1;
#ifdef BCC
byte HEADER_MODE = HEADERS_NONE;
char far *HEADER_FILE_NAME = 0;
#endif
#ifdef IDE
char far *OPTIONS_OF_FILE = 0;          /* in the project */
#else
int OPTION_EMS_PAGES = 0;
long OPTION_UNUSED_8D = -1;
unsigned long OPTION_EXT_MEMORY = 0;
#endif
byte OVERLAID_PROGRAM = 0;
#ifdef IDE
byte EXPAND_INLINES = 0;
#else
byte EXPAND_INLINES = 1;
#endif
char WINDOWS_MODE = WIN_NONE;
byte OPTION_Q_S = 1;
byte FAR_VTABLES = 0;
byte COMDEF_VARIABLES = 0;
byte SS_EQUALS_DS = 0;
byte AUTO_FAR_DATA = 0;
unsigned FAR_DATA_THRESHOLD = 0x7FFF;
byte MEMBER_POINTERS = 3;
byte EXACT_MEMBER_POINTERS = 0;
byte DEEP_VIRTUAL_BASES = 0;            /* -Vv */
byte THIS_SIZED_BASES = 0;              /* -Vb: the pointer to a virtual base is as long as this */
byte PASCAL_THIS_FIRST = 0;             /* -Vp */
byte NO_HIDDEN_MEMBERS = 0;             /* -Vc */
byte CLASS_ARGUMENTS_BY_ADDRESS = 0;    /* -Va */
byte VTABLE_POINTER_LAST = 0;           /* -Vt */
byte TEMPLATE_MODE = 0;
#ifdef BCC
byte BROWSER_INFO = 0;
#ifndef IDE
byte PROFILE_OPTION = 0;
#endif
#endif
byte SMART_DLL_OPTION = 0;

struct OptionBlock { byte data[OPTION_BLOCK_SIZE]; };
#define OPTION_BLOCK            (*(struct OptionBlock *) &FIRST_OPTION)
#define SAVED_OPTION_BLOCK      (*(struct OptionBlock *) SAVED_OPTIONS)

/* the same options as they were before the file, from DEEP_VIRTUAL_BASES on */
#ifdef IDE
#define SAVED_VTABLE_OPTIONS    (SAVED_OPTIONS + 0x98)
#elif defined(BCC)
#define SAVED_VTABLE_OPTIONS    (SAVED_OPTIONS + 0xA6)
#else
#define SAVED_VTABLE_OPTIONS    (SAVED_OPTIONS + 0xA1)
#endif

/* all options that are looked up in tables of their own, by the letter that follows */
extern struct Option DOS_PROGRAM_OPTIONS[], TARGET_OPTIONS[], SMART_DLL_OPTIONS[], DLL_OPTIONS[], EXPLICIT_EXPORT_OPTIONS[],
    WINDOWS_OPTIONS[], CALL_OPTIONS[], OVERLAY_OPTIONS[], LANGUAGE_OPTIONS[], S_OPTIONS[],
    MODEL_OPTIONS[], MODEL_TAIL_OPTIONS[], REGISTER_OPTIONS[], SEGMENT_NAME_OPTIONS[], FAR_DATA_OPTIONS[],
    FAST_MODEL_OPTIONS[], F_OPTIONS[], MEMBER_POINTER_OPTIONS[], VTABLE_TABLE[], DEBUG_OPTIONS[],
    TEMPLATE_OPTIONS[], J_OPTIONS[], MEMORY_OPTIONS[];

#ifdef BCC
extern struct Option FLOAT_OPTIONS[], BROWSER_OPTIONS[], HEADER_OPTIONS[];
#endif

struct Option OPTIONS[] = {
    { 'A', PHASE_OUTPUT, HANDLE_SUBTABLE, LANGUAGE_OPTIONS, 0 },
#ifdef BCC
    { 'f', PHASE_OUTPUT, HANDLE_SUBTABLE, FLOAT_OPTIONS, 0 },
#else
    { 'f', PHASE_OUTPUT, IGNORE_OPTION, 0, 0 },
#endif
    { 'm', PHASE_SOURCE, HANDLE_SUBTABLE, MODEL_OPTIONS, 0 },
    { 'r', PHASE_OUTPUT, HANDLE_SUBTABLE, REGISTER_OPTIONS, 0 },
    { 'z', PHASE_OUTPUT, HANDLE_SUBTABLE, SEGMENT_NAME_OPTIONS, 0 },
    { '1', PHASE_OUTPUT, SET_FLAG, &TARGET_CPU, 0 },
    { '2', PHASE_OUTPUT, SET_VALUE, &TARGET_CPU, 2 },
    { 'C', PHASE_OUTPUT, SET_FLAG, &NESTED_COMMENTS, 0 },
    { 'G', PHASE_OUTPUT, SET_FLAG, &OPTIMIZE_SPEED, 0 },
    { 'K', PHASE_OUTPUT, SET_FLAG, &UNSIGNED_CHAR, 0 },
    { 'N', PHASE_OUTPUT, SET_FLAG, &OPTION_STACK_CHECK, 0 },
    { 'O', PHASE_OUTPUT, IGNORE_OPTIMIZATION, 0, 0 },
    { 'Z', PHASE_OUTPUT, SET_FLAG, &SUPPRESS_RELOADS, 0 },
    { 'a', PHASE_OUTPUT, SET_FLAG, &OPTION_ALIGN, 0 },
    { 'b', PHASE_OUTPUT, SET_FLAG, &ENUMS_ARE_INT, 0 },
    { 'd', PHASE_OUTPUT, SET_FLAG, &MERGE_STRINGS, 0 },
    { 'k', PHASE_OUTPUT, SET_FLAG, &STANDARD_FRAME, 0 },
    { 'p', PHASE_OUTPUT, HANDLE_SUBTABLE, CALL_OPTIONS, 0 },
    { 'u', PHASE_SOURCE, SET_FLAG, &OPTION_UNDERSCORES, 0 },
    { 'v', PHASE_OUTPUT, HANDLE_SUBTABLE, DEBUG_OPTIONS, 0 },
    { 'y', PHASE_OUTPUT, SET_FLAG, &OPTION_LINE_NUMBERS, 0 },
    { 'n', PHASE_SOURCE, SET_TEXT, &OPTION_OUTPUT_DIR, 0 },
    { 'o', PHASE_SOURCE, SET_TEXT, &OPTION_OUTPUT_NAME, 0 },
    { 'g', PHASE_OUTPUT, SET_BYTE_NUMBER, &MAX_WARNINGS, 255 },
    { 'i', PHASE_SOURCE, SET_BYTE_NUMBER, &NAME_LIMIT, 32 },
    { 'j', PHASE_OUTPUT, SET_BYTE_NUMBER, &MAX_ERRORS, 255 },
    { 'w', PHASE_OUTPUT, SET_WARNINGS, 0, 0 },
#ifndef IDE
    { 'Y', PHASE_SOURCE, SET_VALUE, &WINDOWS_OPTION_GIVEN, 0 },
#endif
    { 'Y', PHASE_SOURCE, SET_VALUE, &WINDOWS_MODE, WIN_NONE },
    { 'Y', PHASE_SOURCE, HANDLE_SUBTABLE, OVERLAY_OPTIONS, 0 },
    { 't', PHASE_OUTPUT, HANDLE_SUBTABLE, TARGET_OPTIONS, 0 },
#ifdef BCC
    { 'R', PHASE_SOURCE, HANDLE_SUBTABLE, BROWSER_OPTIONS, 0 },
#endif
    { 'B', PHASE_NONE, SET_FLAG, &COMPILE_VIA_ASSEMBLY, 0 },
#ifdef BCC
    { 'S', PHASE_NONE, SET_FLAG, &ASSEMBLY_OUTPUT, 0 },
#endif
#ifdef IDE
    { 'T', PHASE_NONE, ADD_TASM_OPTION, 0, 0 },
    { 'D', PHASE_SOURCE, DEFINE_MACROS, 0, 0 },
    { 'U', PHASE_SOURCE, UNDEFINE_MACRO, 0, 0 },
#else
    { 'y', PHASE_NONE, SET_FLAG, &LINKER_SWITCH('l'), 0 },
    { 'E', PHASE_NONE, SET_TEXT, &ASSEMBLER_NAME, 0 },
    { 'M', PHASE_NONE, SET_FLAG, &OPTION_LINK_MAP, 1 },
    { 'M', PHASE_NONE, SET_FLAG, &LINKER_SWITCH('m'), 0 },
    { 'M', PHASE_NONE, SET_NEGATED_FLAG, &LINKER_SWITCH('x'), 0 },
    { 'c', PHASE_NONE, SET_FLAG, &SKIP_LINK, 0 },
    { 'e', PHASE_NONE, SET_TEXT, &EXE_NAME, 0 },
    { 'D', PHASE_NONE, DEFINE_MACROS, 0, 0 },
    { 'I', PHASE_NONE, ADD_INCLUDE_DIRECTORIES, 0, 0 },
    { 'L', PHASE_NONE, ADD_LIBRARY_DIRECTORIES, 0, 0 },
    { 'U', PHASE_NONE, UNDEFINE_MACRO, 0, 0 },
    { 'l', PHASE_NONE, IGNORE_LINKER_OPTION, 0, 0 },
    { 'T', PHASE_NONE, IGNORE_TASM_OPTION, 0, 0 },
#endif
    { 'h', PHASE_OUTPUT, SET_FLAG, &HUGE_POINTER_CALLS, 0 },
#ifdef BCC
#ifndef IDE
    { 'P', PHASE_NONE, SET_CPP_OPTION, 0, 0 },
#endif
#else
    { 'S', PHASE_NONE, HANDLE_SUBTABLE, S_OPTIONS, 0 },
    { 'P', PHASE_NONE, SET_FLAG, &OPTION_LINE_INFO, 0 },
#endif
    { 'X', PHASE_NONE, SET_FLAG, &OPTION_NO_AUTODEPEND, 0 },
    { 'V', PHASE_OUTPUT, HANDLE_SUBTABLE, VTABLE_TABLE, 0 },
    { 'J', PHASE_OUTPUT, HANDLE_SUBTABLE, J_OPTIONS, 0 },
#ifdef BCC
    { 'H', PHASE_NONE, HANDLE_SUBTABLE, HEADER_OPTIONS, 0 },
#else
    { 'H', PHASE_NONE, IGNORE_OPTION, 0, 0 },
#endif
#ifndef IDE
    { 'Q', PHASE_NONE, HANDLE_SUBTABLE, MEMORY_OPTIONS, 0 },
#endif
    { 'W', PHASE_SOURCE, HANDLE_SUBTABLE, WINDOWS_OPTIONS, 0 },
    { 'F', PHASE_NONE, HANDLE_SUBTABLE, F_OPTIONS, 0 },
    { 0 }
};

/* -tD */
struct Option DOS_PROGRAM_OPTIONS[] = {
    { ANY_LETTER, PHASE_SOURCE, SET_VALUE, &WINDOWS_MODE, WIN_NONE },
#ifndef IDE
    { ANY_LETTER, PHASE_SOURCE, SET_VALUE, &LINKER_SWITCH('w'), 0 },
    { 0, PHASE_SOURCE, SET_VALUE, &LINKER_SWITCH('t'), 0 },
    { 'e', PHASE_SOURCE, SET_VALUE, &LINKER_SWITCH('t'), 0 },
    { 'c', PHASE_SOURCE, SET_VALUE, &LINKER_SWITCH('t'), 1 },
#endif
    { 0 }
};

/* -t */
struct Option TARGET_OPTIONS[] = {
    { 'W', PHASE_SOURCE, HANDLE_SUBTABLE, WINDOWS_OPTIONS, 0 },
    { 'D', PHASE_SOURCE, HANDLE_SUBTABLE, DOS_PROGRAM_OPTIONS, 0 },
    { 0 }
};

/* -WDs */
struct Option SMART_DLL_OPTIONS[] = {
    { ANY_LETTER, PHASE_OUTPUT, SET_VALUE, &SMART_DLL_OPTION, 1 },
    { 'E', PHASE_OUTPUT, SET_VALUE, &WINDOWS_MODE, WIN_DLL_EXPLICIT },
    { 0, PHASE_OUTPUT, SET_VALUE, &WINDOWS_MODE, WIN_DLL },
    { 0 }
};

/* -WD */
struct Option DLL_OPTIONS[] = {
    { ANY_LETTER, PHASE_OUTPUT, SET_VALUE, &DS_IS_NOT_SS, 1 },
    { 0, PHASE_OUTPUT, SET_VALUE, &WINDOWS_MODE, WIN_DLL },
    { 'E', PHASE_OUTPUT, SET_VALUE, &WINDOWS_MODE, WIN_DLL_EXPLICIT },
    { 's', PHASE_OUTPUT, HANDLE_SUBTABLE, SMART_DLL_OPTIONS, 0 },
    { 0 }
};

/* -WE */
struct Option EXPLICIT_EXPORT_OPTIONS[] = {
    { 0, PHASE_OUTPUT, SET_VALUE, &WINDOWS_MODE, WIN_EXPLICIT },
    { 'D', PHASE_OUTPUT, SET_VALUE, &WINDOWS_MODE, WIN_DLL_EXPLICIT },
    { 0 }
};

/* -W, and -tW */
struct Option WINDOWS_OPTIONS[] = {
    { ANY_LETTER, PHASE_OUTPUT, SET_VALUE, &OPTION_OVERLAY_CODE, 0 },
#ifndef IDE
    { ANY_LETTER, PHASE_OUTPUT, SET_VALUE, &WINDOWS_OPTION_GIVEN, 1 },
#endif
    { 0, PHASE_OUTPUT, SET_VALUE, &WINDOWS_MODE, WIN_EXPORT_ALL },
    { '-', PHASE_OUTPUT, SET_VALUE, &WINDOWS_MODE, WIN_NONE },
#ifndef IDE
    { '-', PHASE_OUTPUT, SET_VALUE, &WINDOWS_OPTION_GIVEN, 0 },
#endif
    { 'S', PHASE_OUTPUT, SET_VALUE, &WINDOWS_MODE, WIN_SMART },
    { 'D', PHASE_OUTPUT, HANDLE_SUBTABLE, DLL_OPTIONS, 0 },
    { 'E', PHASE_OUTPUT, HANDLE_SUBTABLE, EXPLICIT_EXPORT_OPTIONS, 0 },
    { 0 }
};

/* -p */
struct Option CALL_OPTIONS[] = {
    { 0, PHASE_OUTPUT, SET_VALUE, &CALLING_CONVENTION, CALL_PASCAL },
    { '-', PHASE_OUTPUT, SET_VALUE, &CALLING_CONVENTION, CALL_CDECL },
    { 'r', PHASE_OUTPUT, SET_VALUE, &CALLING_CONVENTION, CALL_FASTCALL },
    { 0 }
};

/* -Y */
struct Option OVERLAY_OPTIONS[] = {
    { 0, PHASE_SOURCE, SET_VALUE, &OPTION_OVERLAY_CODE, 1 },
    { '-', PHASE_SOURCE, SET_VALUE, &OPTION_OVERLAY_CODE, 0 },
    { 'f', PHASE_SOURCE, SET_VALUE, &OPTION_OVERLAY_CODE, 1 },
    { 'n', PHASE_SOURCE, SET_VALUE, &OPTION_OVERLAY_CODE, 2 },
    { 'o', PHASE_SOURCE, SET_FLAG, &OVERLAID_PROGRAM, 0 },
    { 0 }
};

/* -A */
struct Option LANGUAGE_OPTIONS[] = {
    { 0, PHASE_OUTPUT, SET_VALUE, &LANGUAGE, LANG_ANSI },
    { '+', PHASE_OUTPUT, SET_VALUE, &LANGUAGE, LANG_ANSI },
    { 'K', PHASE_OUTPUT, SET_VALUE, &LANGUAGE, LANG_KR },
    { 'T', PHASE_OUTPUT, SET_VALUE, &LANGUAGE, LANG_BORLAND },
    { 'U', PHASE_OUTPUT, SET_VALUE, &LANGUAGE, LANG_UNIX },
    { '-', PHASE_OUTPUT, SET_VALUE, &LANGUAGE, LANG_BORLAND },
    { '.', PHASE_OUTPUT, KEEP_VALUE, &LANGUAGE, 0 },
    { 0 }
};

#ifdef BCC
/* -f */
struct Option FLOAT_OPTIONS[] = {
    { 0, PHASE_SOURCE, SET_VALUE, &FLOAT_MODE, FLOAT_EMULATOR },
    { '+', PHASE_SOURCE, SET_VALUE, &FLOAT_MODE, FLOAT_EMULATOR },
    { '2', PHASE_SOURCE, SET_VALUE, &FLOAT_MODE, FLOAT_80287 },
    { '8', PHASE_SOURCE, SET_VALUE, &FLOAT_MODE, FLOAT_8087 },
    { '-', PHASE_SOURCE, SET_VALUE, &FLOAT_MODE, FLOAT_NONE },
    { '.', PHASE_SOURCE, KEEP_VALUE, &FLOAT_MODE, 0 },
    { 'f', PHASE_OUTPUT, SET_FLAG, &FAST_FLOAT, 0 },
    { 0 }
};
#else
/* -S */
struct Option S_OPTIONS[] = {
    { 0, PHASE_NONE, SET_VALUE, &OPTION_LINE_INFO, 1 },
    { '-', PHASE_NONE, SET_VALUE, &OPTION_LINE_INFO, 0 },
    { 'c', PHASE_NONE, SET_FLAG, &OPTION_S_C, 0 },
    { 0 }
};

#endif

/* -m */
struct Option MODEL_OPTIONS[] = {
    { 'c', PHASE_SOURCE, SET_VALUE, &MEMORY_MODEL, MODEL_COMPACT },
    { 'h', PHASE_SOURCE, SET_VALUE, &MEMORY_MODEL, MODEL_HUGE },
    { 'l', PHASE_SOURCE, SET_VALUE, &MEMORY_MODEL, MODEL_LARGE },
    { 'm', PHASE_SOURCE, SET_VALUE, &MEMORY_MODEL, MODEL_MEDIUM },
    { 's', PHASE_SOURCE, SET_VALUE, &MEMORY_MODEL, MODEL_SMALL },
    { 't', PHASE_SOURCE, SET_VALUE, &MEMORY_MODEL, MODEL_TINY },
    { 't', PHASE_SOURCE, HANDLE_SUBTABLE, MODEL_TAIL_OPTIONS, 0 },
    { 'm', PHASE_SOURCE, HANDLE_SUBTABLE, MODEL_TAIL_OPTIONS, 0 },
    { 's', PHASE_SOURCE, HANDLE_SUBTABLE, MODEL_TAIL_OPTIONS, 0 },
    { 0 }
};

/* -ms, -mm and -mt: DS is not SS after ! */
struct Option MODEL_TAIL_OPTIONS[] = {
    { 0, PHASE_SOURCE, IGNORE_OPTION, 0, 0 },
    { '!', PHASE_SOURCE, SET_FLAG, &DS_IS_NOT_SS, 0 },
    { 0 }
};

/* -r */
struct Option REGISTER_OPTIONS[] = {
    { 'd', PHASE_OUTPUT, SET_VALUE, &REGISTER_VARIABLES, 2 },
    { '-', PHASE_OUTPUT, SET_VALUE, &REGISTER_VARIABLES, 0 },
    { '+', PHASE_OUTPUT, SET_VALUE, &REGISTER_VARIABLES, 1 },
    { 0, PHASE_OUTPUT, SET_VALUE, &REGISTER_VARIABLES, 1 },
    { '.', PHASE_OUTPUT, KEEP_VALUE, &REGISTER_VARIABLES, 0 },
    { 0 }
};

/* -z */
struct Option SEGMENT_NAME_OPTIONS[] = {
    { 'D', PHASE_SOURCE, SET_TEXT, &BSS_SEGMENT_OPTION, 0 },
    { 'G', PHASE_SOURCE, SET_TEXT, &BSS_GROUP_OPTION, 0 },
    { 'B', PHASE_SOURCE, SET_TEXT, &BSS_CLASS_OPTION, 0 },
    { 'C', PHASE_SOURCE, SET_TEXT, &CODE_SEGMENT_OPTION, 0 },
    { 'P', PHASE_SOURCE, SET_TEXT, &CODE_GROUP_OPTION, 0 },
    { 'A', PHASE_SOURCE, SET_TEXT, &CODE_CLASS_OPTION, 0 },
    { 'R', PHASE_SOURCE, SET_TEXT, &DATA_SEGMENT_OPTION, 0 },
    { 'S', PHASE_SOURCE, SET_TEXT, &DATA_GROUP_OPTION, 0 },
    { 'T', PHASE_SOURCE, SET_TEXT, &DATA_CLASS_OPTION, 0 },
    { 'E', PHASE_OUTPUT, SET_TEXT, &FAR_SEGMENT_OPTION, 0 },
    { 'H', PHASE_OUTPUT, SET_TEXT, &FAR_GROUP_OPTION, 0 },
    { 'F', PHASE_OUTPUT, SET_TEXT, &FAR_CLASS_OPTION, 0 },
    { 'V', PHASE_SOURCE, SET_TEXT, &VTABLE_SEGMENT_OPTION, 0 },
    { 'W', PHASE_SOURCE, SET_TEXT, &VTABLE_CLASS_OPTION, 0 },
    { 0 }
};

/* -Ff */
struct Option FAR_DATA_OPTIONS[] = {
    { '-', PHASE_NONE, SET_VALUE, &AUTO_FAR_DATA, 0 },
    { 0, PHASE_NONE, SET_VALUE, &AUTO_FAR_DATA, 1 },
    { '=', PHASE_NONE, SET_NUMBER, &FAR_DATA_THRESHOLD, 0xFFFF },
    { 0 }
};

/* -Fm: all of -Fc, -Ff and -Fs */
struct Option FAST_MODEL_OPTIONS[] = {
    { '-', PHASE_NONE, SET_VALUE, &COMDEF_VARIABLES, 0 },
    { '-', PHASE_NONE, SET_VALUE, &SS_EQUALS_DS, 0 },
    { '-', PHASE_NONE, SET_VALUE, &AUTO_FAR_DATA, 0 },
    { 0, PHASE_NONE, SET_VALUE, &COMDEF_VARIABLES, 1 },
    { 0, PHASE_NONE, SET_VALUE, &SS_EQUALS_DS, 1 },
    { 0, PHASE_NONE, SET_VALUE, &AUTO_FAR_DATA, 1 },
    { 0 }
};

/* -F */
struct Option F_OPTIONS[] = {
    { 'c', PHASE_NONE, SET_FLAG, &COMDEF_VARIABLES, 0 },
    { 's', PHASE_NONE, SET_FLAG, &SS_EQUALS_DS, 0 },
    { 'f', PHASE_NONE, SET_VALUE, &AUTO_FAR_DATA, 1 },
    { 'f', PHASE_NONE, HANDLE_SUBTABLE, FAR_DATA_OPTIONS, 0 },
    { 'm', PHASE_NONE, HANDLE_SUBTABLE, FAST_MODEL_OPTIONS, 0 },
    { 0 }
};

/* -Vm */
struct Option MEMBER_POINTER_OPTIONS[] = {
    { 'd', PHASE_OUTPUT, SET_VALUE, &MEMBER_POINTERS, 0 },
    { 's', PHASE_OUTPUT, SET_VALUE, &MEMBER_POINTERS, 1 },
    { 'm', PHASE_OUTPUT, SET_VALUE, &MEMBER_POINTERS, 2 },
    { 'v', PHASE_OUTPUT, SET_VALUE, &MEMBER_POINTERS, 3 },
    { '.', PHASE_OUTPUT, KEEP_VALUE, &MEMBER_POINTERS, 0 },
    { 'p', PHASE_OUTPUT, SET_FLAG, &EXACT_MEMBER_POINTERS, 0 },
    { 0 }
};

/* -V */
struct Option VTABLE_TABLE[] = {
    { 0, PHASE_NONE, SET_VALUE, &VTABLE_MODE, 3 },
    { '0', PHASE_NONE, SET_VALUE, &VTABLE_MODE, 1 },
    { '1', PHASE_NONE, SET_VALUE, &VTABLE_MODE, 2 },
    { 's', PHASE_NONE, SET_VALUE, &VTABLE_MODE, 0 },
#ifndef IDE
    { 'f', PHASE_NONE, SET_FLAG, &FAR_VTABLES, 0 },
#endif
    { 'v', PHASE_OUTPUT, SET_FLAG, &DEEP_VIRTUAL_BASES, 0 },
    { 'b', PHASE_OUTPUT, SET_FLAG, &THIS_SIZED_BASES, 0 },
    { 'p', PHASE_OUTPUT, SET_FLAG, &PASCAL_THIS_FIRST, 0 },
    { 'c', PHASE_OUTPUT, SET_FLAG, &NO_HIDDEN_MEMBERS, 0 },
    { 'a', PHASE_OUTPUT, SET_FLAG, &CLASS_ARGUMENTS_BY_ADDRESS, 0 },
    { 't', PHASE_OUTPUT, SET_FLAG, &VTABLE_POINTER_LAST, 0 },
    { 'm', PHASE_OUTPUT, HANDLE_SUBTABLE, MEMBER_POINTER_OPTIONS, 0 },
    { 'o', PHASE_OUTPUT, SET_VTABLE_FLAGS, 0, 0 },
    { 0 }
};

/* -v */
struct Option DEBUG_OPTIONS[] = {
    { 0, PHASE_OUTPUT, SET_VALUE, &OPTION_DEBUG, 1 },
    { '-', PHASE_OUTPUT, SET_VALUE, &OPTION_DEBUG, 0 },
    { '.', PHASE_OUTPUT, KEEP_VALUE, &OPTION_DEBUG, 0 },
    { 0, PHASE_OUTPUT, SET_VALUE, &EXPAND_INLINES, 0 },
    { '-', PHASE_OUTPUT, SET_VALUE, &EXPAND_INLINES, 1 },
    { '.', PHASE_OUTPUT, KEEP_VALUE, &EXPAND_INLINES, 0 },
#if defined(BCC) && !defined(IDE)
    { '.', PHASE_OUTPUT, KEEP_VALUE, &PROFILE_OPTION, 0 },
#endif
    { 'i', PHASE_OUTPUT, SET_FLAG, &EXPAND_INLINES, 0 },
#if defined(BCC) && !defined(IDE)
    { 'g', PHASE_OUTPUT, SET_FLAG, &PROFILE_OPTION, 0 },
#endif
#ifndef IDE
    { '-', PHASE_NONE, SET_VALUE, &LINKER_SWITCH('v'), 0 },
    { 0, PHASE_NONE, SET_VALUE, &LINKER_SWITCH('v'), 1 },
#endif
    { 0 }
};

#ifdef BCC
/* -R */
struct Option BROWSER_OPTIONS[] = {
    { 0, PHASE_SOURCE, SET_VALUE, &BROWSER_INFO, 1 },
    { '-', PHASE_SOURCE, SET_VALUE, &BROWSER_INFO, 0 },
    { 0 }
};
#endif

/* -Jg */
struct Option TEMPLATE_OPTIONS[] = {
    { 0, PHASE_OUTPUT, SET_VALUE, &TEMPLATE_MODE, 0 },
    { 'd', PHASE_OUTPUT, SET_VALUE, &TEMPLATE_MODE, 1 },
    { 'x', PHASE_OUTPUT, SET_VALUE, &TEMPLATE_MODE, 2 },
    { '.', PHASE_OUTPUT, KEEP_VALUE, &TEMPLATE_MODE, 0 },
    { 0 }
};

/* -J */
struct Option J_OPTIONS[] = {
    { 'g', PHASE_OUTPUT, HANDLE_SUBTABLE, TEMPLATE_OPTIONS, 0 },
    { 0 }
};

#ifdef BCC
/* -H */
struct Option HEADER_OPTIONS[] = {
    { '-', PHASE_NONE, SET_VALUE, &HEADER_MODE, HEADERS_NONE },
    { 'u', PHASE_NONE, SET_VALUE, &HEADER_MODE, HEADERS_USE },
    { '=', PHASE_NONE, SET_VALUE, &HEADER_MODE, HEADERS_MAKE },
    { '=', PHASE_NONE, SET_TEXT, &HEADER_FILE_NAME, 0 },
    { 0, PHASE_NONE, SET_VALUE, &HEADER_MODE, HEADERS_MAKE },
    { 0 }
};
#endif

#ifndef IDE
/* -Q */
struct Option MEMORY_OPTIONS[] = {
    { 'e', PHASE_NONE, SET_EMS_LIMIT, 0, 0 },
    { 'x', PHASE_NONE, SET_EXT_MEMORY_LIMIT, 0, 0 },
    { 's', PHASE_NONE, SET_FLAG, &OPTION_Q_S, 0 },
    { 0 }
};
#endif

#ifdef IDE
/* leaves the names and the arguments for TASM, which the IDE runs after the compiler has returned */
static void near pascal SET_TASM_NAMES(char far *path)
{
    STRING_COPY(NUMBER_TEXT, path);
    TASM_SOURCE_NAME = NUMBER_TEXT;
    TASM_OBJECT_NAME = NUMBER_TEXT + 200;
    TASM_ARGUMENTS = NUMBER_TEXT + 400;
    BUILD_TASM_ARGUMENTS((char near *) TASM_ARGUMENTS);
    STRING_COPY(TASM_OBJECT_NAME, OPTION_OUTPUT_DIR);
    ADD_TRAILING_BACKSLASH(TASM_OBJECT_NAME);
    FNSPLIT(TASM_SOURCE_NAME, 0, 0, path, 0);
    STRING_APPEND(TASM_OBJECT_NAME, path);
}
#endif

/* forgets what is known from an earlier file */
void far pascal CLEAR_FILE_STATE(void)
{
    RTL_MEMSET(NUMBER_TEXT, 0, 0x1033);
    RTL_MEMSET(&FUNCTION_STATE, 0, sizeof(FUNCTION_STATE));
    RTL_MEMSET(&LAST_DECLARATION, 0, 30);
    RTL_MEMSET(&DECLARATION, 0, 30);
    RTL_MEMSET(&FRIEND_COUNT, 0, 8);    /* and the seven bytes after it in DECL.H */
}

static void near pascal OPEN_FILE(char far *name)
{
#ifdef IDE
    char far *text, far *macro, far *end;

    COMPILER_USE = USE_COMPILE;
    MESSAGE_FILE_SEGMENT = (unsigned far *) &MESSAGE_FILE + 1;
    SHOW_FILE_IN_MESSAGES(name);
#endif
    CLEAR_FILE_STATE();
#ifdef BCC
    CODE_SEGMENT = 0;
    LINKAGE_STACK = 0;
    CURRENT_LINKAGE = 0;
#endif
    INIT_TYPES();
    INIT_EXPR_POOL();
    INIT_WORDS();
    INIT_BACKEND();
    WARNINGS_OFF = WARNING_COUNT = ERROR_COUNT = 0;
    RESET_WARNINGS_TO_DEFAULT();
#ifdef BCC
#ifdef IDE
    if (COMPILER_USE != USE_EXPRESSION) {
        CLEAR_BACKEND_COUNTERS();
        INIT_INPUT();
        APPLY_OPTION_TEXT(OPTIONS_OF_FILE);
        ASSEMBLY_OUTPUT |= COMPILE_VIA_ASSEMBLY;
    }
#else
    CLEAR_BACKEND_COUNTERS();
    INIT_INPUT();
#endif
    INIT_PEEK();
    INIT_PRECOMPILED_HEADER();
#else
    INIT_PRECOMPILED_HEADER();
    INIT_INPUT();
#endif
    MAIN_FILE = MESSAGE_FILE = HEAP_ALLOC(STRING_LENGTH(name) + 1);
    STRING_COPY(MESSAGE_FILE, name);
    SOURCE_NAMES = 0;
    if (!OPEN_INPUT_FILE(name))
        REPORT_FATAL(MSG_CANNOT_OPEN_INPUT, name);
    SESSION_PHASE = PHASE_SOURCE;
    RECORD_SOURCE_NAME();
#ifdef BCC
    SOURCE_FILE_NUMBER();
#endif
#ifdef IDE
    /* not the macros of -D but the text of the "Defines" box: name=value;name=value ...  A \ takes the meaning from the character
       after it. The name and the value lose the spaces around them. */
    text = OPTION_DEFINES;
    while (*text) {
        end = NUMBER_TEXT;
        while (*text && *text != ';' && *text != '=')
            *end++ = *text++;
        while (end > NUMBER_TEXT && end[-1] == ' ')
            end--;
        *end = 0;
        macro = NUMBER_TEXT;
        while (*macro == ' ')
            macro++;
        if (*text == 0) {
            DEFINE_MACRO(macro, "\xFB");
            continue;
        }
        if (*text == ';') {
            text++;
            DEFINE_MACRO(macro, "\xFB");
            continue;
        }
        text++;
        end = NUMBER_TEXT + 100;
        while (*text && *text != ';') {
            *end++ = *text++;
            if (text[-1] == '\\') {
                if (*text == ';')
                    end[-1] = ';';
                else if (*text == 0)
                    break;
                else
                    *end++ = *text;
                text++;
            }
        }
        while (end > NUMBER_TEXT + 100 && end[-1] == ' ')
            end--;
        *end++ = CHAR_SEPARATOR;
        *end = 0;
        end = NUMBER_TEXT + 100;
        while (*end == ' ')
            end++;
        if (*text)
            text++;
        DEFINE_MACRO(macro, end);
    }
#else
    DEFINE_OPTION_MACROS();
#endif
}

#ifdef BCC
/* what ABANDON_FILE gives to COMPILE_ONE_FILE */
#define ABANDONED_ERROR         2
#define ABANDONED_FOR_TASM      3       /* there is inline assembler: once more, this time with TASM. Anything else has the same effect. */
#define ABANDONED_NO_MEMORY     1       /* only in the IDE */
#define ABANDONED_4             4       /* COMPILE_ONE_FILE returns 3 */
#endif

#ifdef IDE
/* compiles a file for the IDE. Returns 0, or 1 when there were warnings, 2 when there were errors, 3 after ABANDONED_4 and
   4 when TASM has to be run (see SET_TASM_NAMES). The options that the file changes are put back. */
int far pascal COMPILE_ONE_FILE(char far *name)
{
    int result;
    int caller_job;
    char path[80];

    INIT_MEMORY_MANAGER();
    FNSPLIT(name, 0, 0, 0, NUMBER_TEXT);
    if (COMPILER_USE == USE_EXPRESSION)
        CPLUSPLUS = 1;
    else
        CPLUSPLUS = CPP_OPTION & 1;
    *(struct ExprHooks *) &SIMPLIFY_HOOK = CPLUSPLUS ? CPP_HOOKS : C_HOOKS;
    COMPILER_USE = USE_COMPILE;
    FILE_JOB = YOMNEWJOB();
    SESSION_JOB = YOMNEWJOB();
    TASM_OPTIONS = 0;
    SAVED_OPTION_BLOCK = OPTION_BLOCK;
    HUGE_POINTER_CALLS |= WINDOWS_MODE;
    caller_job = GETCURJOB();
    result = SET_JUMP(COMPILE_JMPBUF);
    if (result != 0) {
        if (FILE_INPUT)
            while (POP_INPUT(1))
                ;
        if (result == ABANDONED_ERROR || result == ABANDONED_4) {
            END_COMPILE(1);
            if (result == ABANDONED_ERROR)
                result = 2;
            else
                result = 3;
        } else if (result != ABANDONED_FOR_TASM) {
            /* the pool is given back so that there is room for the message */
            FREE_EXPR_POOL();
            FUNCTION_STATE.name = 0;
            REPORT_ERROR(MSG_OUT_OF_MEMORY);
            END_COMPILE(1);
            result = 2;
        } else {
            END_COMPILE(1);
            ASSEMBLY_OUTPUT = COMPILE_VIA_ASSEMBLY = 1;
            OPEN_FILE(name);
            LOAD_HEADER();
            PROCESS_FILE();
            if (ERROR_COUNT == 0) {
                BEGIN_OUTPUT();
                STRING_COPY(path, OUTPUT_NAME);
            }
            END_COMPILE(ERROR_COUNT);
            if (ERROR_COUNT)
                result = 2;
            else {
                result = 4;
                SET_TASM_NAMES(path);
            }
        }
    } else {
        OPEN_FILE(name);
        LOAD_HEADER();
        PROCESS_FILE();
        if (ERROR_COUNT == 0) {
            BEGIN_OUTPUT();
            STRING_COPY(path, OUTPUT_NAME);
        }
        if (ERROR_COUNT == 0)
            STOP_COMPILING(0);
        END_COMPILE(ERROR_COUNT);
        if (ERROR_COUNT)
            result = 2;
        else if (COMPILE_VIA_ASSEMBLY) {
            result = 4;
            SET_TASM_NAMES(path);
        } else
            result = WARNING_COUNT ? 1 : 0;
    }
    SESSION_PHASE = PHASE_NONE;
    OPTION_BLOCK = SAVED_OPTION_BLOCK;
    MESSAGE_FILE = 0;
    CURRENT_LINE = 0;
    DISPOSEJOB(SESSION_JOB);
    YOMFORGETJOB(SESSION_JOB);
    SETCURJOB(caller_job);
    COMPILER_USE = USE_NONE;
    return result;
}
#else
/* returns 2 when there was an error, otherwise 0. The options that the file changes are put back. */
int far pascal COMPILE_ONE_FILE(char far *name)
{
    register int result;

    FNSPLIT(name, 0, 0, 0, NUMBER_TEXT);
    CPLUSPLUS = CPP_OPTION & 1;
#ifdef BCC
    *(struct ExprHooks *) &SIMPLIFY_HOOK = CPLUSPLUS ? CPP_HOOKS : C_HOOKS;
#endif
    FORGET_TRACKED_BLOCKS();
    FILE_JOB = YOMNEWJOB();
    FILE_JOB2 = YOMNEWJOB();
    SAVED_OPTION_BLOCK = OPTION_BLOCK;
    HUGE_POINTER_CALLS |= WINDOWS_MODE;
    result = SET_JUMP(COMPILE_JMPBUF);
    if (result) {
        if (FILE_INPUT)
            while (POP_INPUT(1))
                ;
#ifdef BCC
        if (result == ABANDONED_ERROR || result == ABANDONED_4) {
            END_COMPILE(1);
            if (result == ABANDONED_ERROR)
                result = 2;             /* match: it is 2 already */
            else
                result = 3;
        } else {
            char path[80];

            END_COMPILE(1);
            ASSEMBLY_OUTPUT = COMPILE_VIA_ASSEMBLY = 1;
            OPEN_FILE(name);
            LOAD_HEADER();
            PROCESS_FILE();
            if (ERROR_COUNT == 0) {
                BEGIN_OUTPUT();
                STRING_COPY(path, OUTPUT_NAME);
            }
            END_COMPILE(ERROR_COUNT);
            if (ERROR_COUNT)
                result = 2;
            else {
                result = 0;
                RUN_ASSEMBLER(path, 1, 0);
            }
        }
#else
        END_COMPILE(1);
        result = 2;
#endif
    } else {
#ifdef BCC
        char path[80];

#endif
        OPEN_FILE(name);
#ifdef BCC
        LOAD_HEADER();
        PROCESS_FILE();
        if (ERROR_COUNT == 0) {
            BEGIN_OUTPUT();
            STRING_COPY(path, OUTPUT_NAME);
        }
#else
        PROCESS_FILE();
        if (ERROR_COUNT == 0)
            BEGIN_OUTPUT();
#endif
        END_COMPILE(ERROR_COUNT);
        if (ERROR_COUNT)
            result = 2;
#ifdef BCC
        else {
            result = 0;
            if (COMPILE_VIA_ASSEMBLY)
                RUN_ASSEMBLER(path, 1, 0);
        }
#else
        else
            result = 0;
#endif
    }
    SESSION_PHASE = PHASE_NONE;
    OPTION_BLOCK = SAVED_OPTION_BLOCK;
    MESSAGE_FILE = 0;
    CURRENT_LINE = 0;
    return result;
}
#endif

void far pascal ABANDON_FILE(int result)
{
    LONG_JUMP(COMPILE_JMPBUF, result);
}

#ifdef IDE
void far pascal NO_MEMORY_FOR_COMPILE(void)
{
    if (COMPILER_USE == USE_COMPILE)
        LONG_JUMP(COMPILE_JMPBUF, ABANDONED_NO_MEMORY);
}
#endif

/* FIND_NAME takes the address of the text in SI */
#define NAME_OF(text)   (_SI = (unsigned) (text), FIND_NAME())

/* opens the output file, once */
#ifdef BCC
/* and defines the segments, and what the parser needs from now on */
void far pascal BEGIN_OUTPUT(void)
{
    struct SourceName far *source;
    struct SourceName far *done;

    if (SESSION_PHASE == PHASE_OUTPUT)
        return;
    SESSION_PHASE = PHASE_OUTPUT;
    SWITCH_ALL_INTRINSICS();
#ifdef IDE
    if (COMPILER_USE != USE_EXPRESSION) {
#endif
    DEFINE_STANDARD_MACROS(SOURCE_NAMES->text);
    START_BACKEND(SOURCE_NAMES->text);
    DEFAULT_CODE_SEGMENT = CODE_SEGMENT = DEFINE_SEGMENT(WINDOWS_MODE ? 2 : 1, CODE_SEGMENT_NAME, CODE_GROUP_NAME, CODE_CLASS_NAME);
    DATA_SEGMENT = DEFINE_SEGMENT(2, DATA_SEGMENT_NAME, DATA_GROUP_NAME, DATA_CLASS_NAME);
    if (BSS_IS_SEPARATE)
        BSS_SEGMENT = DEFINE_SEGMENT(2, BSS_SEGMENT_NAME, BSS_GROUP_NAME, BSS_CLASS_NAME);
    else
        BSS_SEGMENT = DATA_SEGMENT;
    NEVER_READ = 0;
#ifdef IDE
    }
#endif
    STRING_SYMBOL = DECLARE_SYMBOL(NAME_OF("s@"), GLOBAL_SCOPE, 0, SC_STATIC, BASIC_TYPES[TK_INT], 0,
                                   SYMF_USED | SYMF_WARNED | SYMF_ASSIGNED | 4);
    STRING_SYMBOL->segment = DATA_SEGMENT;
    IMPLICIT_FUNCTION_TYPE = MAKE_FUNCTION_TYPE(BASIC_TYPES[TK_INT], 0, 0, FF_NO_PROTOTYPE);
    UNDECLARED_TYPE = MAKE_FUNCTION_TYPE(BASIC_TYPES[TK_VOID], 0, 0, FF_NO_PROTOTYPE);
    HELPER_TYPE = MAKE_FUNCTION_TYPE(BASIC_TYPES[TK_INT], 0, CONV_PASCAL, NEAR_HELPER_CALLS ? FF_NEAR : FF_FAR);
#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION)
        return;
#endif
    source = SOURCE_NAMES;
    do {
        EMIT_DEPENDENCY(source->text);
        done = source;
        source = source->next;
        HEAP_FREE(done);
    } while (source);
}
#else
void far pascal BEGIN_OUTPUT(void)
{
    if (SESSION_PHASE != PHASE_OUTPUT) {
        SESSION_PHASE = PHASE_OUTPUT;
        DEFINE_STANDARD_MACROS(SOURCE_NAMES->text);
    }
}

#endif

/* the same, when NUMBER_TEXT is in use */
void far pascal BEGIN_OUTPUT_IN_TOKEN(void)
{
    char saved[34];

    if (SESSION_PHASE != PHASE_OUTPUT) {
        STRING_COPY(saved, NUMBER_TEXT);
        BEGIN_OUTPUT();
        STRING_COPY(NUMBER_TEXT, saved);
    }
}

#ifdef IDE
/* does nothing. The IDE calls it where it waits. */
void far pascal NO_ACTION(void)
{
}

/* looks in the directories of the "Include directories" box */
int far pascal OPEN_INCLUDE_FILE(char far *name)
{
    return OPEN_IN_DIRECTORIES(OPTION_INCLUDES, name);
}

/* after Ctrl-Break */
void far pascal USER_BREAK(void)
{
    if (COMPILER_USE == USE_COMPILE)
        REPORT_FATAL(MSG_USER_BREAK);
}

/* the directories are separated by ; and can have blanks around them. Returns 1 when one of them has the file */
static int near pascal OPEN_IN_DIRECTORIES(char far *directories, char far *name)
{
    register char near *end;

    while (*directories) {
        end = NUMBER_TEXT;
        while (*directories && *directories != ';')
            *end++ = *directories++;
        if (*directories == ';')
            directories++;
        *end = 0;
        while (end > NUMBER_TEXT && (end[-1] == ' ' || end[-1] == '\t'))
            *--end = 0;
        ADD_TRAILING_BACKSLASH(NUMBER_TEXT);
        end = NUMBER_TEXT + STRING_LENGTH(NUMBER_TEXT);
        RTL_STRUPR(NUMBER_TEXT);
        STRING_COPY(end, name);
        end = NUMBER_TEXT;
        while (*end == ' ' || *end == '\t')
            end++;
        if (OPEN_INPUT_FILE(end))
            return 1;
    }
    return 0;
}
#else
void far pascal RESET_WARNINGS_TO_DEFAULT(void)
{
    register unsigned i;

    for (i = 0; i <= LAST_WARNING; i++)
        WARNING_ENABLED[i] = WARNINGS[i].on;
}

void far pascal SAVE_WARNINGS_AS_DEFAULT(void)
{
    register unsigned i;

    for (i = 0; i <= LAST_WARNING; i++)
        WARNINGS[i].on = WARNING_ENABLED[i];
}
#endif

/* returns 0 when the option is wrong. pass is PASS_...; an option that is not for this pass is right */
int far pascal APPLY_OPTION(char far *option, int pass)
{
    if (*option == 'I' || *option == 'L') {
        if (pass == PASS_OTHERS)
            return 1;
    } else if (pass == PASS_DIRECTORIES)
        return 1;
    return APPLY_FROM_TABLE(OPTIONS, option);
}

/* calls the function of every row for the first letter of the option */
static int near pascal APPLY_FROM_TABLE(struct Option near *option, char far *text)
{
    int found = 0;

    while (option->handler) {
        if ((option->letter == *text || option->letter == ANY_LETTER) && option->last_phase >= SESSION_PHASE) {
            if (!option->handler(option, text + 1))
                return 0;
            found = 1;
        }
        option++;
    }
    return found;
}

/* "x" and "x+" are 1, "x-" is 0; "x." is as it was before the file */
static int near pascal SET_FLAG(register struct Option near *option, char far *text)
{
    int offset;

    switch (*text) {
    case '-':
        *(byte near *) option->variable = 0;
        break;
    case 0:
    case '+':
        *(byte near *) option->variable = 1;
        break;
    case '.':
        if (SESSION_PHASE == PHASE_NONE)
            return 0;
        offset = (unsigned) option->variable - (unsigned) &FIRST_OPTION;
        *(byte near *) option->variable = SAVED_OPTIONS[offset];
        break;
    default:
        return 0;
    }
    return 1;
}

#ifndef IDE
static int near pascal SET_NEGATED_FLAG(struct Option near *option, char far *text)
{
    switch (*text) {
    case '-':
        *(byte near *) option->variable = 1;
        break;
    case 0:
    case '+':
        *(byte near *) option->variable = 0;
        break;
    default:
        return 0;
    }
    return 1;
}
#endif

/* -w, -w-: all warnings; -wxxx, -w-xxx: one. With "." they are what they are by default. */
static int near pascal SET_WARNINGS(struct Option near *option, char far *text)
{
    struct Warning far *warning;
    int on;
    char first;
    register int i;

    first = *text;
    if (*text == '-') {
        on = 0;
        text++;
    } else if (*text == '.') {
        if (SESSION_PHASE == PHASE_NONE)
            return 0;
        text++;
    } else {
        if (*text == '+')
            text++;
        on = 1;
    }
    if (*text == 0) {
        if (first == '.')
            RESET_WARNINGS_TO_DEFAULT();
        else
            for (i = 0, warning = WARNINGS; warning->letters[0]; warning++, i++)
                WARNING_ENABLED[i] = on;
    } else
        for (i = 0, warning = WARNINGS; warning->letters[0]; warning++, i++)
            if (text[0] == warning->letters[0] && text[1] == warning->letters[1] && text[2] == warning->letters[2])
                if (first == '.')
                    WARNING_ENABLED[i] = warning->on;
                else
                    WARNING_ENABLED[i] = on;
    return 1;
}

/* "x.": what the option was before the file */
static int near pascal KEEP_VALUE(register struct Option near *option, char far *text)
{
    int offset;

    if (SESSION_PHASE == PHASE_NONE)
        return 0;
    offset = (unsigned) option->variable - (unsigned) &FIRST_OPTION;
    *(byte near *) option->variable = SAVED_OPTIONS[offset];
    return 1;
}

/* the variable is a table for the next letter */
static int near pascal HANDLE_SUBTABLE(struct Option near *option, char far *text)
{
    return APPLY_FROM_TABLE(option->variable, text);
}

static int near pascal SET_VALUE(struct Option near *option, char far *text)
{
    *(byte near *) option->variable = option->value;
    return 1;
}

static int near pascal IGNORE_OPTION(struct Option near *option, char far *text)
{
    return 1;
}

static int near pascal SET_TEXT(struct Option near *option, char far *text)
{
    char far *copy;

    copy = MALLOC(STRING_LENGTH(text) + 1);
    STRING_COPY(copy, text);
    *(char far *near *) option->variable = copy;
    return 1;
}

/* a number from 0 to the value of the row */
static int near pascal SET_BYTE_NUMBER(struct Option near *option, char far *text)
{
    unsigned number;

    if (!(CHAR_TYPES[*text] & CT_DIGIT))
        return 0;
    number = RTL_ATOL(text);
    if (option->value < number)
        return 0;
    *(byte near *) option->variable = RTL_ATOL(text);
    return 1;
}

static int near pascal SET_NUMBER(struct Option near *option, char far *text)
{
    unsigned number;

    if (!(CHAR_TYPES[*text] & CT_DIGIT))
        return 0;
    number = RTL_ATOL(text);
    if (option->value < number)
        return 0;
    *(unsigned near *) option->variable = RTL_ATOL(text);
    return 1;
}

#ifdef BCC
/* -O, -O- and -O with any of the letters below, each with a - before it to turn it off */
static int near pascal SET_OPTIMIZATIONS(struct Option near *option, char far *text)
{
    int on;

    if (*text == '-' && text[1] == 0) {
        OPTIMIZE_JUMPS = 0;
        return 1;
    }
    if (*text == 0) {
        OPTIMIZE_JUMPS = 1;
        return 1;
    }
    while (*text) {
        on = 1;
        if (*text == '-') {
            on = 0;
            text++;
        }
        if (!(CHAR_TYPES[*text] & CT_ALNUM))
            return 0;
        switch (*text) {
        case 'd':                       /* none */
            if (!on)
                break;
            LOCAL_SUBEXPRESSIONS = 0;
            GLOBAL_SUBEXPRESSIONS = 0;
            REMOVE_DEAD_STORES = 0;
            OPTION_UNUSED_1A = 0;
            GLOBAL_REGISTERS = 0;
            COMPACT_LOOPS = 0;
            MOVE_INVARIANTS = 0;
            INDUCTION_VARIABLES = 0;
            OPTIMIZE_JUMPS = 0;
            SUPPRESS_RELOADS = 0;
            PROPAGATE_COPIES = 0;
            break;
        case 'x':                       /* fast code */
        case '2':
            if (!on)
                break;
            LOCAL_SUBEXPRESSIONS = !on;
            GLOBAL_SUBEXPRESSIONS = on;
            REMOVE_DEAD_STORES = on;
            OPTION_UNUSED_1A = on;
            GLOBAL_REGISTERS = on;
            COMPACT_LOOPS = on;
            MOVE_INVARIANTS = on;
            INDUCTION_VARIABLES = on;
            OPTIMIZE_JUMPS = on;
            OPTIMIZE_SPEED = on;
            SUPPRESS_RELOADS = on;
            PROPAGATE_COPIES = on;
            INLINE_INTRINSICS = on;
            SWITCH_ALL_INTRINSICS();
            STANDARD_FRAME = !on;
            break;
        case '1':                       /* small code */
            if (!on)
                break;
            GLOBAL_SUBEXPRESSIONS = !on;
            PROPAGATE_COPIES = !on;
            MOVE_INVARIANTS = !on;
            LOCAL_SUBEXPRESSIONS = !on;
            REMOVE_DEAD_STORES = on;
            GLOBAL_REGISTERS = on;
            COMPACT_LOOPS = on;
            INDUCTION_VARIABLES = !on;
            OPTIMIZE_JUMPS = on;
            OPTIMIZE_SPEED = !on;
            SUPPRESS_RELOADS = on;
            STANDARD_FRAME = !on;
            break;
        case 'a':
            ASSUME_NO_ALIASES = on;
            break;
        case 'b':
            REMOVE_DEAD_STORES = on;
            break;
        case 'c':
            LOCAL_SUBEXPRESSIONS = on;
            if (on)
                GLOBAL_SUBEXPRESSIONS = 0;
            break;
        case 'e':
            GLOBAL_REGISTERS = on;
            break;
        case 'g':
            GLOBAL_SUBEXPRESSIONS = on;
            if (on)
                LOCAL_SUBEXPRESSIONS = 0;
            break;
        case 'i':
            INLINE_INTRINSICS = on;
            SWITCH_ALL_INTRINSICS();
            break;
        case 'l':
            COMPACT_LOOPS = on;
            break;
        case 'm':
            GLOBAL_SUBEXPRESSIONS = on;
            if (on)
                LOCAL_SUBEXPRESSIONS = 0;
            MOVE_INVARIANTS = on;
            break;
        case 'o':
#ifdef IDE
            OPTION_THIS_IN_REGISTER = on;
#else
            THIS_IN_REGISTER = on;
#endif
            break;
        case 'p':
            GLOBAL_SUBEXPRESSIONS = on;
            if (on)
                LOCAL_SUBEXPRESSIONS = 0;
            PROPAGATE_COPIES = on;
            break;
        case 's':
            OPTIMIZE_SPEED = !on;
            break;
        case 't':
            OPTIMIZE_SPEED = on;
            break;
        case 'v':
            INDUCTION_VARIABLES = on;
            break;
        default:
            return 0;
        }
        text++;
    }
    return 1;
}

/* -T: an option for TASM; -T- forgets them all */
static int near pascal ADD_TASM_OPTION(struct Option near *option, char far *text)
{
    struct TasmOption far *added;

    if (*text == '-' && text[1] == 0) {
        TASM_OPTIONS = 0;
        return 1;
    }
    added = MALLOC(STRING_LENGTH(text) + sizeof(struct TasmOption));
    if (TASM_OPTIONS)
        LAST_TASM_OPTION->next = added;
    else
        TASM_OPTIONS = added;
    LAST_TASM_OPTION = added;
    added->next = 0;
    STRING_COPY(added->text, text);
    return 1;
}
#else
static int near pascal IGNORE_OPTIMIZATION(struct Option near *option, char far *text)
{
    return 1;
}

static int near pascal IGNORE_TASM_OPTION(struct Option near *option, char far *text)
{
    return 1;
}
#endif

/* -Vo: all the small options of -V */
static int near pascal SET_VTABLE_FLAGS(struct Option near *option, char far *text)
{
    int on;

    switch (*text) {
    case '-':
        on = 0;
        break;
    case 0:
    case '+':
        on = 1;
        break;
    case '.':
        DEEP_VIRTUAL_BASES = SAVED_VTABLE_OPTIONS[0];
        THIS_SIZED_BASES = SAVED_VTABLE_OPTIONS[1];
        CLASS_ARGUMENTS_BY_ADDRESS = SAVED_VTABLE_OPTIONS[4];
        PASCAL_THIS_FIRST = SAVED_VTABLE_OPTIONS[2];
        VTABLE_POINTER_LAST = SAVED_VTABLE_OPTIONS[5];
        NO_HIDDEN_MEMBERS = SAVED_VTABLE_OPTIONS[3];
        return 1;
    default:
        return 0;
    }
    DEEP_VIRTUAL_BASES = THIS_SIZED_BASES = CLASS_ARGUMENTS_BY_ADDRESS = PASCAL_THIS_FIRST = VTABLE_POINTER_LAST = NO_HIDDEN_MEMBERS = on;
    return 1;
}

#ifndef IDE
/* BCC's -P: C++ always, with the extension of files that are given without one. No row of CPP.EXE uses it. */
static int near pascal SET_CPP_OPTION(struct Option near *option, char far *text)
{
    register char near *end;

    CPP_OPTION = 1;
    STRING_COPY(DEFAULT_EXTENSION, ".cpp");
    if (*text == 0)
        return 1;
    if (*text == '-') {
        CPP_OPTION = 0;
        text++;
        if (*text == 0)
            return 1;
    }
    if (*text == '.')
        text++;
    end = DEFAULT_EXTENSION + 1;
    while (*text) {
        if (end < DEFAULT_EXTENSION + 4)
            *end++ = *text;
        text++;
    }
    if (end == DEFAULT_EXTENSION + 1)
        end--;                          /* no extension, and no dot either */
    *end = 0;
    return 1;
}

#ifdef BCC
/* -l: switches for TLINK, each with a - before it to turn it off; /y and /T have a letter more. -l- turns them all off.
   bug: in 2.0 LINKER_SWITCHES had only small letters and digits. The digits still go where the capitals begin, and -l- clears
   the first 36 (only read in the code) */
static int near pascal SET_LINKER_SWITCHES(struct Option near *option, char far *text)
{
    int on;
    register int i;

    if (*text == '-' && text[1] == 0) {
        RTL_MEMSET(LINKER_SWITCHES, 0, 36);
        RTL_MEMSET(LINK_Y_SWITCHES, 0, 26);
        RTL_MEMSET(LINK_T_SWITCHES, 0, 26);
    } else while (*text) {
        on = 1;
        if (*text == '-') {
            on = 0;
            text++;
        }
        if (!(CHAR_TYPES[*text] & CT_ALNUM))
            return 0;
        if (CHAR_TYPES[*text] & CT_LETTER) {
            if (*text == 'y') {
                text++;
                if (CHAR_TYPES[*text] & CT_LETTER)
                    (LINK_Y_SWITCHES - 'a')[TOLOWER(*text)] = on;
                else {
                    (void) 0;           /* match: an empty statement, as in 2.0, keeps this jump on its own */
                    goto next;
                }
            } else if (*text == 'T') {
                text++;
                if (CHAR_TYPES[*text] & CT_LETTER)
                    (LINK_T_SWITCHES - 'a')[TOLOWER(*text)] = on;
                (void) 0;               /* match: as above */
            } else {
                if (*text <= 'Z')
                    i = *text - 'A' + 26;
                else {
                    i = *text - 'a';
                    (void) 0;           /* match: as above */
                }
                goto set;
            }
        } else {
            i = *text - '0' + 26;
set:
            LINKER_SWITCHES[i] = on;
            if (LINKER_SWITCH('m') || LINKER_SWITCH('s'))
                LINKER_SWITCH('x') = 0;
        }
next:
        text++;
    }
    return 1;
}
#else
static int near pascal IGNORE_LINKER_OPTION(struct Option near *option, char far *text)
{
    return 1;
}
#endif
#endif

/* -D name=value;name=value. A \ takes the meaning from the character after it */
static int near pascal DEFINE_MACROS(struct Option near *option, char far *text)
{
    char far *name;
    char far *value;
    char far *end;
#ifdef IDE
    char far *definition;
#endif

    end = text;
    while (*end) {
        do {
            if (*end == ';') {
                *end = 0;
                end++;
                break;
            }
            if (*end == '\\' && end[1])
                end += 2;
            else
                end++;
        } while (*end);
        value = "";
        name = text;
        while (*text) {
            if (*text == '=') {
                *text = 0;
                text++;
                value = text;
                break;
            }
            text++;
        }
#ifdef IDE
        definition = NUMBER_TEXT + 512;
        STRING_COPY(definition, value);
        definition += STRING_LENGTH(definition);
        *definition++ = CHAR_SEPARATOR;
        *definition = 0;
        DEFINE_MACRO(name, NUMBER_TEXT + 512);
#else
        ADD_DEFINITION(name, value);
#endif
        text = end;
    }
    return 1;
}

static int near pascal UNDEFINE_MACRO(struct Option near *option, char far *text)
{
#ifdef IDE
    REMOVE_MACRO(text);
#else
    REMOVE_DEFINITION(text);
#endif
    return 1;
}

#ifndef IDE
static int near pascal ADD_INCLUDE_DIRECTORIES(struct Option near *option, char far *text)
{
    ADD_DIRECTORIES(text, &INCLUDE_DIRECTORIES);
    INCLUDE_GIVEN = "g";
    return 1;
}

static int near pascal ADD_LIBRARY_DIRECTORIES(struct Option near *option, char far *text)
{
    ADD_DIRECTORIES(text, &LIBRARY_DIRECTORIES);
    return 1;
}

/* puts the directories, which ; separates, in front of the list: REVERSE_DIRECTORY_LISTS brings them into order */
static void near pascal ADD_DIRECTORIES(char far *text, struct Directory far *far *list)
{
    struct Directory far *directory;
    char far *end;

    end = text;
    while (*text) {
        while (*end && *end != ';')
            end++;
        if (*end) {
            *end = 0;
            end++;
        }
        directory = MALLOC(sizeof(struct Directory));
        directory->path = COPY_DIRECTORY(text);
        directory->next = *list;
        *list = directory;
        text = end;
    }
}

/* -Qe: all the EMS memory; -Qe-: none; -Qe=n: n kilobytes */
static int near pascal SET_EMS_LIMIT(struct Option near *option, char far *text)
{
    long size;

    switch (*text) {
    case '-':
        OPTION_EMS_PAGES = -1;
        break;
    case 0:
        OPTION_EMS_PAGES = 0;
        break;
    case '=':
        text++;
        if (CHAR_TYPES[*text] & CT_DIGIT) {
            size = RTL_ATOL(text);
            if (size)
                OPTION_EMS_PAGES = (size + 15) / 16;
            else
                OPTION_EMS_PAGES = -1;
        } else
            return 0;
        break;
    default:
        return 0;
    }
    return 1;
}

/* -Qx is read before the memory is set up, in MEMORY.C, and only on the command line */
static int near pascal SET_EXT_MEMORY_LIMIT(struct Option near *option, char far *text)
{
    return ON_COMMAND_LINE ? 1 : 0;
}

static void near pascal ADD_DEFINITION(char far *name, char far *value)
{
    struct Definition far *definition;
    char far *text;
    char far *other;

    for (definition = DEFINITIONS; definition; definition = definition->next) {
        if (STRING_COMPARE(name, definition->name) == 0) {
            text = definition->name;
            text += STRING_LENGTH(text) + 1;
            other = value;
            while (*text == *other) {
                text++;
                other++;
            }
            if (*text == CHAR_SEPARATOR && text[1] == 0 && *other == 0)
                return;
            REPORT_WARNING(MSG_REDEFINED, name);
            return;
        }
    }
    definition = MALLOC(STRING_LENGTH(name) + STRING_LENGTH(value) + 7);
    text = definition->name;
    STRING_COPY(text, name);
    text += STRING_LENGTH(text) + 1;
    STRING_COPY(text, value);
    text += STRING_LENGTH(text);
    *text++ = CHAR_SEPARATOR;
    *text = 0;
    if (DEFINITIONS)
        LAST_DEFINITION->next = definition;
    else
        DEFINITIONS = definition;
    LAST_DEFINITION = definition;
    definition->next = 0;
}

static void near pascal REMOVE_DEFINITION(char far *name)
{
    struct Definition far *definition;
    struct Definition far *before = 0;

    for (definition = DEFINITIONS; definition; definition = definition->next) {
        if (STRING_COMPARE(name, definition->name) == 0) {
            if (before)
                before->next = definition->next;
            else
                DEFINITIONS = definition->next;
            break;
        }
        before = definition;
    }
}

static void near pascal DEFINE_OPTION_MACROS(void)
{
    struct Definition far *definition;
    char far *name;

    for (definition = DEFINITIONS; definition; definition = definition->next) {
        name = definition->name;
        DEFINE_MACRO(name, name + STRING_LENGTH(name) + 1);
    }
}

void far pascal REVERSE_DIRECTORY_LISTS(void)
{
    struct Directory far *directory;
    struct Directory far *next;

    directory = INCLUDE_DIRECTORIES;
    INCLUDE_DIRECTORIES = 0;
    while (directory) {
        next = directory->next;
        directory->next = INCLUDE_DIRECTORIES;
        INCLUDE_DIRECTORIES = directory;
        directory = next;
    }
    directory = LIBRARY_DIRECTORIES;
    LIBRARY_DIRECTORIES = 0;
    while (directory) {
        next = directory->next;
        directory->next = LIBRARY_DIRECTORIES;
        LIBRARY_DIRECTORIES = directory;
        directory = next;
    }
}

/* with a \ at the end, where one is missing */
static char far *near pascal COPY_DIRECTORY(char far *path)
{
    char far *copy;
    register int extra;

    copy = path + STRING_LENGTH(path);
    if (copy == path || copy[-1] == '/' || copy[-1] == '\\' || copy[-1] == ':')
        extra = 0;
    else
        extra = 1;
    copy = MALLOC(STRING_LENGTH(path) + extra + 1);
    STRING_COPY(copy, path);
    if (extra)
        STRING_APPEND(copy, "\\");
    return copy;
}

int far pascal OPEN_INCLUDE_FILE(char far *name)
{
    struct Directory far *directory;

    for (directory = INCLUDE_DIRECTORIES; directory; directory = directory->next) {
        STRING_COPY(NUMBER_TEXT, directory->path);
        STRING_APPEND(NUMBER_TEXT, name);
        if (OPEN_INPUT_FILE(NUMBER_TEXT))
            return 1;
    }
    return 0;
}
#endif

/* makes the names of the words that are tokens, and those of the compiler itself */
void far pascal INIT_WORDS(void)
{
    int cpp;
    int count;
    unsigned group;
#ifdef BCC
    int data_pointer;                   /* the kind of a pointer to data */
    struct Intrinsic near *intrinsic;
#endif
    register struct Word near *word;

    RTL_MEMSET(NAME_TABLE, 0, sizeof(NAME_TABLE));
#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION)
        cpp = DEBUG_LANGUAGE;
    else
#endif
    cpp = CPP_OPTION & 1 ? 1 : 0;
    for (group = LANGUAGE; group <= cpp * 2 + 3; group++) {
        word = WORD_GROUPS[group].words;
        count = WORD_GROUPS[group].count;
        while (count) {
            (KEYWORDS[word->token] = NAME_OF(word->text))->token = word->token;
            word++;
            count--;
        }
    }
    BLANK_NAME = NAME_OF(" ");
    TEMPORARY_NAME = NAME_OF("<temp>");
    MAIN_NAME = NAME_OF(OPTION_UNDERSCORES ? "main" : "_main");
    TEMPLATE_NAME = NAME_OF("<template>");
    THUNK_NAME = NAME_OF("<vcall thunk>");
#ifdef BCC
    INIT_SYMBOLS();
    if (!LANGUAGE) {
        struct PseudoRegister near *known;
        NAME name;
        SYMBOL symbol;
        int number;

        for (known = PSEUDO_REGISTERS; known->name; known++) {
            name = NAME_OF(known->name);
            symbol = DECLARE_SYMBOL(name, GLOBAL_SCOPE, 0, SC_PSEUDO_REG, BASIC_TYPES[known->type], 0, 0);
            number = symbol->value = known->number;
            if (number == 10)
                BP_SYMBOL = symbol;
            else if (number == 11)
                SP_SYMBOL = symbol;
        }
    }
    data_pointer = MEMORY_MODEL >= MODEL_COMPACT ? TK_FAR_PTR : TK_NEAR_PTR;
    for (count = 0, intrinsic = INTRINSICS; intrinsic->name; intrinsic++, count++) {
        SYMBOL symbol;
        unsigned params;

        params = intrinsic->params;
        if (params > 4)
            params = 4;
        for (group = 0; group < params; group++)
            if (KIND_FLAGS[intrinsic->param_kinds[group]] & KF_POINTER)
                intrinsic->param_kinds[group] = data_pointer;
        symbol = DECLARE_SYMBOL(NAME_OF(intrinsic->name), GLOBAL_SCOPE, 0, SC_INTRINSIC, BASIC_TYPES[TK_VOID], 0, 0);
        symbol->type = 0;
        if (KIND_FLAGS[intrinsic->result] & KF_POINTER)
            intrinsic->result = data_pointer;
        symbol->value = count;
    }
#endif
}
