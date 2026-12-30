/* target: ovr103_C238UNIT */
/* opts: -mm -O -Z -p -Y -y */
/* Role: command-line option handlers. Entry points: COMPILE_ONE_FILE, MODE_FALLBACK,
   RECORD_SOURCE_NAME, RESET_WARNINGS_TO_DEFAULT, SAVE_WARNINGS_AS_DEFAULT, APPLY_OPTION,
   ADD_COMMAND_LINE_MACRO, REMOVE_COMMAND_LINE_MACRO (+3 more). Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: the command-line option machinery and the per-file compile entry.
   Options: APPLY_OPTION is called for every option word (without its '-') from the
   configuration file and the command line (CONFIG.C, RMAIN13C). It walks
   COMMAND_OPTION_TABLE, a table of Option rows (letter, level, handler, variable,
   value) kept in the data segment; every row whose letter matches the first character
   and whose level allows the current SESSION_PHASE calls its handler with the rest of the
   word. Handlers here: on/off flags (HANDLE_FLAG_OPTION and its negated twin), fixed
   values, numbers, strings, warning switches (-w), name lists (-T for TASM), -P (C++ and
   the default extension), -l (linker switches), -D/-U macros, -I/-L directories, and
   EMS/extended-memory limits. A row with HANDLE_SUBTABLE_OPTION points to a second
   table for two-letter options. The option bytes most rows change lie in OPTION_BLOCK
   (OPTION_BLOCK_SIZE bytes); "-x." copies the current value of one of them into
   SAVED_OPTION_BLOCK, so that it holds after the compile too, and is allowed only
   inside a compile, probably for #pragma option.
   Compile: COMPILE_ONE_FILE compiles one .c/.cpp file with setjmp-style error recovery
   (SET_JUMP on ERROR_JUMP_BUFFER). Fatal errors and the error limit long-jump back
   with code 2. Code 3 (MODE_FALLBACK(3), raised when inline assembly or a precompiled
   header needs it) restarts the compile writing assembly and running TASM, the
   "restarting compile using assembly" path. Options changed during a compile are undone
   afterwards by copying SAVED_OPTION_BLOCK back.
   Also here: the list of source file names of a compile (RECORD_SOURCE_NAME), the
   -D macro list (ADD/REMOVE_COMMAND_LINE_MACRO, DEFINE_COMMAND_LINE_MACROS) and the
   include-file search (OPEN_INCLUDE_FILE). */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "MSG.H"
#include "FIELDS.H"
#include "IDE.H"
/* One command-line option: letter, level, handler, variable, value. */
typedef struct Option Option;
struct Option {
    char letter;
    signed char level;
    int (near pascal *handler)(Option near *,char far *);
    void near *variable;
    unsigned int value;
};

/* One extra TASM argument (see ADD_NAME_LIST_OPTION). */
typedef struct NameEntry NameEntry;
struct NameEntry {
    NameEntry far *next;
    char text[1];
};
extern NameEntry far *ARGUMENT_LIST;
extern NameEntry far *ARGUMENT_LIST_TAIL;


/* The option settings and their saved copy; copied whole. */
#ifdef IDE
#ifdef TC101
#define OPTION_BLOCK_SIZE 0x77
#else
#define OPTION_BLOCK_SIZE 0x82
#endif
#elif defined(TC101)
#define OPTION_BLOCK_SIZE 0x86
#else
#define OPTION_BLOCK_SIZE 0x90
#endif
typedef struct OptionBlock { char data[OPTION_BLOCK_SIZE]; } OptionBlock;
extern char OPTION_BLOCK[];
extern char  OPTION_FLAGS,HUGE_PTR_AHSHIFT_MODE,OPTION_WINDOWS_MODE,MEMORY_LIMIT_GIVEN;
extern unsigned char  COMPILER_MODE,OPTION_COMPILE_VIA_ASM;
extern unsigned char  ERROR_JUMP_BUFFER[];
extern unsigned int SESSION_OWNER_TAG; extern unsigned int ERROR_COUNT; extern unsigned int STRING_POOL_SEG;
extern int  SESSION_PHASE;
extern void (far pascal *FINISH_COMPILATION_HOOK)(int);
extern void (far pascal *BEGIN_BACKEND_OUTPUT_HOOK)(void);
extern void far pascal SAVE_MALLOC_POOL_MARK(void);
extern signed char far pascal ALLOCATE_OWNER_TAG(void);
extern unsigned char far pascal GET_DEFAULT_OWNER_TAG(void);
extern int far pascal SET_JUMP(void far *);
extern unsigned int far pascal POP_INPUT_CONTEXT(unsigned int);
extern unsigned int far pascal RESTORE_MALLOC_POOL_MARK(void);
extern void far pascal BEGIN_SESSION(char far *);
extern void far pascal COMPILE_C_SOURCE(char far *);
extern void far pascal RUN_ASSEMBLER(char far *,unsigned int,unsigned int);
extern unsigned long far pascal SET_MEMORY_LIMIT(unsigned long);
extern unsigned long far pascal GET_MEMORY_LIMIT(void);
extern void far pascal ADOPT_EXTERNAL_REGIONS(unsigned int,unsigned int);
extern void far CPP_REGION_START_MARK(void),CPP_REGION_END_MARK(void),INIT_END_C_START_MARK(void),C_REGION_END_MARK(void);
extern void far pascal SET_DEFAULT_OWNER_TAG(unsigned char);

#ifdef IDE
/* What the IDE keeps for a compile. */
extern char far *INCLUDE_DIRECTORIES;   /* the "Include directories" box */
extern unsigned int near TEXT_BANKS[];   /* the banks of name texts (NAMEPOOL.C); starts with the first one's handle */
extern char far *FUNCTION_NAME_TEXT;
extern char far *OPTION_OBJECT_NAME;
extern char far *OPTION_OUTPUT_DIR;
extern unsigned int DIAGNOSTIC_COUNT;
extern unsigned int far pascal FREE_HANDLE_BLOCK(unsigned int far *);
extern unsigned long IDE_MEMORY_LIMIT;  /* the heap's limit before the compile */
/* For the TASM run that follows a compile to assembly; all three lie in TOKEN_TEXT_BUFFER. */
extern char far *TASM_SOURCE_NAME;
extern char far *TASM_OPTIONS;
extern char far *TASM_OBJECT_NAME;
extern void far pascal BUILD_TASM_OPTIONS(char near *);         /* DRVLINK.C */

/* SET_TASM_NAMES: only in the IDE: leaves the names and options for TASM, which the IDE
   runs after the compiler has returned. BCC.EXE's RUN_ASSEMBLER (DRVLINK.C) builds one
   command line of them and runs TASM itself. Shortens path to the bare name when there
   is no object name. */
static void near pascal SET_TASM_NAMES(char far *path)
{
#ifdef TC101
    STRING_COPY(TOKEN_TEXT_BUFFER,path);
    TASM_SOURCE_NAME=TOKEN_TEXT_BUFFER;
    TASM_OBJECT_NAME=TOKEN_TEXT_BUFFER+200;
    TASM_OPTIONS=TOKEN_TEXT_BUFFER+400;
    BUILD_TASM_OPTIONS((char near *)TASM_OPTIONS);
    STRING_COPY(TASM_OBJECT_NAME,OPTION_OUTPUT_DIR);
    ADD_TRAILING_BACKSLASH(TASM_OBJECT_NAME);
    FNSPLIT(TASM_SOURCE_NAME,0,0,path,0);
    STRING_APPEND(TASM_OBJECT_NAME,path);
#else
    TASM_SOURCE_NAME=TOKEN_TEXT_BUFFER;
    STRING_COPY(TOKEN_TEXT_BUFFER,path);
    TASM_OPTIONS=TOKEN_TEXT_BUFFER+400;
    BUILD_TASM_OPTIONS((char near *)TASM_OPTIONS);
    TASM_OBJECT_NAME=TOKEN_TEXT_BUFFER+200;
    if(OPTION_OBJECT_NAME)
        STRING_COPY(TASM_OBJECT_NAME,OPTION_OBJECT_NAME);
    else {
        *TASM_OBJECT_NAME=0;
        if(OPTION_OUTPUT_DIR) {
            STRING_COPY(TASM_OBJECT_NAME,OPTION_OUTPUT_DIR);
            ADD_TRAILING_BACKSLASH(TASM_OBJECT_NAME);
        }
        FNSPLIT(TASM_SOURCE_NAME,0,0,path,0);
        STRING_APPEND(TASM_OBJECT_NAME,path);
    }
#endif
}

#ifdef TC101            /* 1.01 counts memory in paragraphs */
#define RESERVED_FOR_OVERLAYS (90000L/16)
#define MORE_MEMORY 0x400
#else
#define RESERVED_FOR_OVERLAYS 90000L
#define MORE_MEMORY 0x4000
#endif
/* COMPILE_ONE_FILE: compiles one source file for the IDE. Returns 0 on success, 1 when
   there were warnings, 2 when there were errors or the compile was abandoned, 3 when it
   was abandoned with code 4, and 4 when TASM must still assemble the output (see
   SET_TASM_NAMES). */
int far pascal COMPILE_ONE_FILE(char far *name)
{
    int saved_owner_tag;
    unsigned long limit;
    char path[80];
    int result;
    int is_cpp;
    FNSPLIT(name,0,0,0,TOKEN_TEXT_BUFFER);
#ifdef TC101
    if(OPTION_FLAGS || STRING_COMPARE_NOCASE(TOKEN_TEXT_BUFFER,STR_CPP)==0)
#else
    if((OPTION_FLAGS&1) || STRING_COMPARE_NOCASE(TOKEN_TEXT_BUFFER,STR_CPP)==0)
#endif
        is_cpp=1;
    else
        is_cpp=0;
    COMPILER_USE=1;
    SESSION_OWNER_TAG=ALLOCATE_OWNER_TAG();
#ifndef TC101
    ARGUMENT_LIST=0;
#endif
    *(OptionBlock *)SAVED_OPTION_BLOCK=*(OptionBlock *)OPTION_BLOCK;
#ifndef TC101
    HUGE_PTR_AHSHIFT_MODE|=OPTION_WINDOWS_MODE;
#endif
    saved_owner_tag=GET_DEFAULT_OWNER_TAG();
    result=SET_JUMP(ERROR_JUMP_BUFFER);
    if(result!=0) {
        if(CURRENT_FILE_CONTEXT!=0) {
            while(POP_INPUT_CONTEXT(1)!=0)
                ;
        }
        if(result==2 || result==4) {
            FINISH_COMPILATION_HOOK(1);
            if(result==2)
                result=2;
            else
                result=3;
        }
        else if(result!=3) {
            /* Out of memory (code 1, from ABANDON_COMPILE): give the name texts back for the message. */
            FREE_HANDLE_BLOCK(TEXT_BANKS);
            FUNCTION_NAME_TEXT=0;
            REPORT_ERROR(MSG_OUT_MEMORY);
            FINISH_COMPILATION_HOOK(1);
            result=2;
        }
        else {
            /* Again from the start, now writing assembly. */
            FINISH_COMPILATION_HOOK(1);
            COMPILER_MODE=OPTION_COMPILE_VIA_ASM=1;
            if(is_cpp)
                BEGIN_SESSION(name);
            else
                COMPILE_C_SOURCE(name);
            if(ERROR_COUNT==0) {
                BEGIN_BACKEND_OUTPUT_HOOK();
                STRING_COPY(path,(char far *)MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH));
            }
            FINISH_COMPILATION_HOOK(ERROR_COUNT);
            if(ERROR_COUNT!=0)
                result=2;
            else {
                result=4;
                SET_TASM_NAMES(path);
            }
        }
    }
    else {
        /* Leave conventional memory free for the overlays: 90000 bytes, or 16K more than now. */
        IDE_MEMORY_LIMIT=GET_MEMORY_LIMIT();
        if(MEMORY_LIMIT_GIVEN!=0) {
            limit=IDE_MEMORY_LIMIT+MORE_MEMORY;
            if(SET_MEMORY_LIMIT(limit)<limit)
                REPORT_FATAL(MSG_OUT_MEMORY);
        }
        else {
            if(SET_MEMORY_LIMIT(RESERVED_FOR_OVERLAYS)<RESERVED_FOR_OVERLAYS)
                REPORT_FATAL(MSG_OUT_MEMORY);
        }
#ifdef TC101
        HEAP_RESERVE_BYTES=(RESERVED_FOR_OVERLAYS-GET_MEMORY_LIMIT())<<4;
#else
        HEAP_RESERVE_BYTES=RESERVED_FOR_OVERLAYS-GET_MEMORY_LIMIT();
#endif
        if(is_cpp)
            BEGIN_SESSION(name);
        else
            COMPILE_C_SOURCE(name);
        if(ERROR_COUNT==0) {
            BEGIN_BACKEND_OUTPUT_HOOK();
            STRING_COPY(path,(char far *)MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH));
        }
        if(ERROR_COUNT==0)
            STOP_COMPILING(0);
        FINISH_COMPILATION_HOOK(ERROR_COUNT);
        if(ERROR_COUNT!=0)
            result=2;
        else if(OPTION_COMPILE_VIA_ASM!=0) {
            result=4;
            SET_TASM_NAMES(path);
        }
        else
            result=DIAGNOSTIC_COUNT!=0;
    }
    SESSION_PHASE=0;
    *(OptionBlock *)OPTION_BLOCK=*(OptionBlock *)SAVED_OPTION_BLOCK;
    CURRENT_FILE_NAME=0;
    CURRENT_LINE=0;
    SET_MEMORY_LIMIT(IDE_MEMORY_LIMIT);
    COMPILER_USE=0;
    SET_DEFAULT_OWNER_TAG(saved_owner_tag);
    return result;
}
#else
/* COMPILE_ONE_FILE: compiles one source file. Returns 0 on success, 2 when there were
   errors or the compile was abandoned by a long jump with code 2, 3 when abandoned with
   code 4. is_cpp is 1 when the file is compiled as C++ (-P given, OPTION_FLAGS bit 0,
   or the extension is .cpp), and then the C++ front end runs (BEGIN_SESSION), else the
   C front end (COMPILE_C_SOURCE). SESSION_OWNER_TAG gets a new heap owner tag for everything
   the compile allocates; saved_owner_tag keeps the previous default tag so it can be
   restored at the end. ASM_OUTPUT_PATH (in the string pool) is
   the output name without extension; when assembly was written RUN_ASSEMBLER(path,1,0)
   runs TASM on it and deletes the .asm file. */
int far pascal COMPILE_ONE_FILE(char far *name)
{
    int saved_owner_tag;
    char path[80];
    register int result;
    register int is_cpp;

    FNSPLIT(name,0,0,0,TOKEN_TEXT_BUFFER);
#ifdef TC101
    if(OPTION_FLAGS || STRING_COMPARE_NOCASE(TOKEN_TEXT_BUFFER,STR_CPP)==0)
#else
    if((OPTION_FLAGS&1) || STRING_COMPARE_NOCASE(TOKEN_TEXT_BUFFER,STR_CPP)==0)
#endif
        is_cpp=1;
    else
        is_cpp=0;
    SAVE_MALLOC_POOL_MARK();
    SESSION_OWNER_TAG=ALLOCATE_OWNER_TAG();
    *(OptionBlock *)SAVED_OPTION_BLOCK=*(OptionBlock *)OPTION_BLOCK;
#ifndef TC101                   /* 1.01: no Windows options */
    HUGE_PTR_AHSHIFT_MODE|=OPTION_WINDOWS_MODE;
#endif
    saved_owner_tag=GET_DEFAULT_OWNER_TAG();
    result=SET_JUMP(ERROR_JUMP_BUFFER);
        /* Reached through a long jump. First close every open input file and macro
           context. Codes 2 and 4: give up on this file. Any other code (3): run the
           compile again, now writing assembly (COMPILER_MODE) and assembling it. */
    if(result!=0) {
        if(CURRENT_FILE_CONTEXT!=0) {
            while(POP_INPUT_CONTEXT(1)!=0)
                ;
        }
        if(result==2 || result==4) {
            FINISH_COMPILATION_HOOK(1);
            RESTORE_MALLOC_POOL_MARK();
            /* match: result=2 restates the value; the later result=2 paths
               are joined into this copy. */
            if(result==2)
                result=2;
            else
                result=3;
        }
        else {
            FINISH_COMPILATION_HOOK(1);
            COMPILER_MODE=OPTION_COMPILE_VIA_ASM=1;
            if(is_cpp)
                BEGIN_SESSION(name);
            else
                COMPILE_C_SOURCE(name);
            if(ERROR_COUNT==0) {
                BEGIN_BACKEND_OUTPUT_HOOK();
                STRING_COPY(path,(char far *)MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH));
            }
            FINISH_COMPILATION_HOOK(ERROR_COUNT);
            if(ERROR_COUNT!=0)
                result=2;
            else {
                result=0;
                RUN_ASSEMBLER(path,1,0);
            }
        }
    }
        /* Normal first entry from SET_JUMP. Unless a memory limit was given, keep
           100000 bytes of conventional memory free (too little is fatal). The first
           compile also calls ADOPT_EXTERNAL_REGIONS (heap/RHAPI.C) with the segments of
           two placeholder marks: those named for the C++ region for a C++ compile,
           those of the C region otherwise, so the heap takes over that span of the
           program image. */
    else {
        if(MEMORY_LIMIT_GIVEN==0) {
#ifdef TC101                    /* 1.01 counts it in paragraphs */
            if(SET_MEMORY_LIMIT(100000L/16)<100000L/16)
#else
            if(SET_MEMORY_LIMIT(100000L)<100000L)
#endif
                REPORT_FATAL(MSG_OUT_MEMORY);
        }
#ifdef TC101
        HEAP_RESERVE_BYTES=(100000L/16-GET_MEMORY_LIMIT())<<4;
#else
        HEAP_RESERVE_BYTES=100000L-GET_MEMORY_LIMIT();
#endif
        if(COMPILE_FILE_COUNT++==0) {
            /* The arguments are the segments of four one-byte placeholder
               overlays (CO051/CO068 or CO044/CO067), relocated by the linker. */
            if(is_cpp)
                ADOPT_EXTERNAL_REGIONS(FP_SEG(CPP_REGION_START_MARK),FP_SEG(CPP_REGION_END_MARK));
            else
                ADOPT_EXTERNAL_REGIONS(FP_SEG(INIT_END_C_START_MARK),FP_SEG(C_REGION_END_MARK));
        }
        if(is_cpp)
            BEGIN_SESSION(name);
        else
            COMPILE_C_SOURCE(name);
        if(ERROR_COUNT==0) {
            BEGIN_BACKEND_OUTPUT_HOOK();
            STRING_COPY(path,(char far *)MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH));
        }
        FINISH_COMPILATION_HOOK(ERROR_COUNT);
        if(ERROR_COUNT!=0)
            result=2;
        else {
            result=0;
            if(OPTION_COMPILE_VIA_ASM!=0)
                RUN_ASSEMBLER(path,1,0);
        }
    }
    SESSION_PHASE=0;
    *(OptionBlock *)OPTION_BLOCK=*(OptionBlock *)SAVED_OPTION_BLOCK;
    CURRENT_FILE_NAME=0;
    CURRENT_LINE=0;
    SET_DEFAULT_OWNER_TAG(saved_owner_tag);
    return result;
}
#endif

extern void far pascal LONG_JUMP(void far *,int);

/* MODE_FALLBACK: abandons the current compile: long-jumps to COMPILE_ONE_FILE with code
   mode. Called with 3 to restart the compile through the assembler. */
void far pascal MODE_FALLBACK(unsigned int mode)
{
    LONG_JUMP(ERROR_JUMP_BUFFER,mode);
}
#ifdef IDE
/* ABANDON_COMPILE: only in the IDE: gives up the compile with code 1, for
   COMPILE_ONE_FILE's "Out of memory". */
void far ABANDON_COMPILE(void)
{
    if(COMPILER_USE==1)
        LONG_JUMP(ERROR_JUMP_BUFFER,1);
}
#endif


extern void (far pascal *EMIT_DEPENDENCY_HOOK)(char far *);
extern void far pascal ADD_PCH_DEPENDENCY(void);
extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
#define W(o) (*(unsigned int far *)MK_FP(STRING_POOL_SEG,(o)))

/* RECORD_SOURCE_NAME: notes CURRENT_FILE_NAME as a source file of this compile, after
   ADD_PCH_DEPENDENCY. Before the back end runs (SESSION_PHASE not 2) the name is
   appended to SOURCE_FILE_LIST, a list in the string pool (link word, then the text;
   W() reads a word there); CPP_BEGIN_OUTPUT later hands the whole list to
   EMIT_DEPENDENCY_HOOK. Once the back end runs the name goes to EMIT_DEPENDENCY_HOOK at
   once. */
void far pascal RECORD_SOURCE_NAME(void)
{
    register unsigned int link;
    register unsigned int node;

#ifndef TC101
    ADD_PCH_DEPENDENCY();
#endif
    if(SESSION_PHASE==2) {
        STRING_COPY(BCC_DEBUG_NAME,(char far *)MK_FP(STRING_POOL_SEG,CURRENT_FILE_NAME));
        EMIT_DEPENDENCY_HOOK(BCC_DEBUG_NAME);
    }
    else {
        node=POOL_ALLOC(&STRING_POOL_SEG,STRING_LENGTH((char far *)MK_FP(STRING_POOL_SEG,CURRENT_FILE_NAME))+3);
        W(node)=0;
        STRING_COPY((char far *)MK_FP(STRING_POOL_SEG,node+STRPOOL_SRCLIST_NAME),(char far *)MK_FP(STRING_POOL_SEG,CURRENT_FILE_NAME));
        if(SOURCE_FILE_LIST==0)
            SOURCE_FILE_LIST=node;
        else {
            link=SOURCE_FILE_LIST;
            while(W(link)!=0)
                link=W(link);
            W(link)=node;
        }
    }
}
#undef W

#ifdef IDE
/* The next five are only here in the IDE.  It keeps RESET_WARNINGS_TO_DEFAULT and
   SAVE_WARNINGS_AS_DEFAULT with its other start-up functions. */
extern void far pascal RESET_WARNINGS_TO_DEFAULT(void);
extern unsigned int far pascal OPEN_SOURCE_FILE(char far *);

/* NO_ACTION: does nothing. */
void far NO_ACTION(void)
{
}

static int near pascal OPEN_IN_DIRECTORIES(char far *directories,char far *name);
/* OPEN_INCLUDE_FILE: tries to open name in each directory of the "Include directories" box. */
int far pascal OPEN_INCLUDE_FILE(char far *name)
{
    return OPEN_IN_DIRECTORIES(INCLUDE_DIRECTORIES,name);
}

#ifdef TC101
#define MSG_USER_BREAK 97
#else
#define MSG_USER_BREAK 98       /* User break; BCC.EXE does not have this message */
#endif
/* USER_BREAK: stops the compile after Ctrl-Break, and after a DOS critical error that
   the user cancelled (inferred). */
void far USER_BREAK(void)
{
    if(COMPILER_USE==1)
        REPORT_FATAL(MSG_USER_BREAK);
}

/* OPEN_IN_DIRECTORIES: directories: names separated by ';', with blanks around them
   allowed. Returns 1 when name was opened in one of them, else 0. */
static int near pascal OPEN_IN_DIRECTORIES(char far *directories,char far *name)
{
    char near *cursor;
    while(*directories) {
        cursor=TOKEN_TEXT_BUFFER;
        while(*directories && *directories!=';') {
            *cursor=*directories;
            ++directories;
            ++cursor;
        }
        if(*directories==';')
            ++directories;
        *cursor=0;
        while(cursor>TOKEN_TEXT_BUFFER && (cursor[-1]==' ' || cursor[-1]=='\t')) {
            --cursor;
            *cursor=0;
        }
        ADD_TRAILING_BACKSLASH(TOKEN_TEXT_BUFFER);
        cursor=TOKEN_TEXT_BUFFER+STRING_LENGTH(TOKEN_TEXT_BUFFER);
        RTL_STRUPR(TOKEN_TEXT_BUFFER);
        STRING_COPY(cursor,name);
        cursor=TOKEN_TEXT_BUFFER;
        while(*cursor==' ' || *cursor=='\t')
            ++cursor;
        if(OPEN_SOURCE_FILE(cursor))
            return 1;
    }
    return 0;
}
#endif

#ifndef IDE     /* the IDE has these two with its start-up functions */


#ifdef TC101
#define LAST_WARNING 58
#else
#define LAST_WARNING 59         /* index of the last of the 60 warnings */
#endif
#define WARNING_ENTRY_SIZE 4    /* a WARNING_SWITCH_TABLE entry: the 3-letter -w code, then the default state */
#define WARNING_DEFAULT 3       /* offset of the default state in an entry */
/* RESET_WARNINGS_TO_DEFAULT: sets the on/off state of all 60 warnings
   (WARNING_SWITCH_STATE) from the defaults kept in WARNING_SWITCH_TABLE. */
void far pascal RESET_WARNINGS_TO_DEFAULT(void)
{
    register int i;

    for(i=0;i<=LAST_WARNING;i++)
        WARNING_SWITCH_STATE[i]=WARNING_SWITCH_TABLE[i*WARNING_ENTRY_SIZE+WARNING_DEFAULT];
}


/* SAVE_WARNINGS_AS_DEFAULT: the reverse: makes the current warning states the defaults,
   so the -w options from the command line and configuration file hold for every file. */
void far pascal SAVE_WARNINGS_AS_DEFAULT(void)
{
    register int i;

    for(i=0;i<=LAST_WARNING;i++)
        WARNING_SWITCH_TABLE[i*WARNING_ENTRY_SIZE+WARNING_DEFAULT]=WARNING_SWITCH_STATE[i];
}
#endif

static int near pascal DISPATCH_OPTION_TABLE(Option near *option,char far *argument);
extern Option  COMMAND_OPTION_TABLE[];

/* APPLY_OPTION: applies one option word (argument has no leading '-'). Returns nonzero
   when the option was accepted, 0 when it is unknown or bad. pass selects which options
   act now: 0xFFFF (-1) only -I and -L, 0 everything except -I and -L, any other value
   (1, from the configuration file) everything; skipped options count as accepted. */
#ifdef TC101
int far pascal APPLY_OPTION(char far *argument,unsigned int pass)
#else
int far pascal APPLY_OPTION(char far *argument,register unsigned int pass)
#endif
{
    if(*argument=='I' || *argument=='L') {
        if(pass==0)
            return 1;
    }
    else if(pass==-1)
        return 1;
    return DISPATCH_OPTION_TABLE(COMMAND_OPTION_TABLE,argument);
}


/* DISPATCH_OPTION_TABLE: runs every row of the table option whose letter is argument[0]
   and whose level is at least SESSION_PHASE (so options with a low level are refused
   inside a compile). Returns 0 as soon as a handler refuses, else 1 if any row matched,
   0 if none did. */
static int near pascal DISPATCH_OPTION_TABLE(Option near *option,char far *argument)
{
    int found;

    found=0;
    for(;option->handler!=0;option++) {
        if(option->letter==*argument) {
            if(option->level<SESSION_PHASE)
                continue;
            if(option->handler(option,argument+1)==0)
                return 0;
            found=1;
        }
    }
    return found;
}


/* HANDLE_FLAG_OPTION: byte flag: "x" or "x+" sets it to 1, "x-" to 0. "x." (only inside
   a compile) stores the current value into SAVED_OPTION_BLOCK at the same offset, so
   that the value stays after the compile instead of being undone. Anything else is
   refused. */
static int near pascal HANDLE_FLAG_OPTION(Option near *option,char far *argument)
{
    int offset;

    switch(*argument) {
    case '-':
        *(char near *)option->variable=0;
        break;
    case 0:
    case '+':
        *(char near *)option->variable=1;
        break;
    case '.':
        if(SESSION_PHASE==0)
            return 0;
        offset=(char near *)option->variable-OPTION_BLOCK;
        SAVED_OPTION_BLOCK[offset]=*(char near *)option->variable;
        break;
    default:
        return 0;
    }
    return 1;
}

/* HANDLE_NEGATED_FLAG_OPTION: like HANDLE_FLAG_OPTION for options whose flag means the
   opposite: "x" or "x+" clears the byte, "x-" sets it. */
static int near pascal HANDLE_NEGATED_FLAG_OPTION(register Option near *option,char far *argument)
{
    switch(*argument) {
    case '-':
        *(char near *)option->variable=1;
        break;
    case 0:
    case '+':
        *(char near *)option->variable=0;
        break;
    default:
        return 0;
    }
    return 1;
}


/* HANDLE_WARNING_OPTION: -w options: "-w" / "-w-" turn all warnings on or off; "-wxxx"
   / "-w-xxx" one warning by its 3-letter code; "-w." (inside a compile) all warnings
   back to their defaults and "-w.xxx" one warning back to its default. An entry of
   WARNING_SWITCH_TABLE is the 3-letter code and the default state; a 0 ends the table.
   A code that no entry has is accepted and does nothing. */
static int near pascal HANDLE_WARNING_OPTION(Option near *option,char far *argument)
{
    unsigned char far *entry;
    int value;
    char first;
    register int i;

    first=*argument;
    if(*argument=='-') {
        value=0;
        argument++;
    }
    else if(*argument=='.') {
        if(SESSION_PHASE==0)
            return 0;
        argument++;
    }
    else {
        if(*argument=='+')
            argument++;
        value=1;
    }
    if(*argument==0) {
        if(first=='.')
            RESET_WARNINGS_TO_DEFAULT();
        else {
            for(i=0,entry=WARNING_SWITCH_TABLE;*entry!=0;entry+=4,i++)
                WARNING_SWITCH_STATE[i]=value;
        }
    }
    else {
        for(i=0,entry=WARNING_SWITCH_TABLE;*entry!=0;entry+=4,i++) {
            if(argument[0]==entry[0] && argument[1]==entry[1] && argument[2]==entry[2])
                if(first=='.')
                    WARNING_SWITCH_STATE[i]=entry[3];
                else
                    WARNING_SWITCH_STATE[i]=value;
        }
    }
    return 1;
}


/* KEEP_OPTION_VALUE: same as the "." case of HANDLE_FLAG_OPTION: keeps the current
   value of the option byte past the end of the compile. Refused outside a compile.
   The name says the opposite of what it does: nothing is restored here. */
static int near pascal KEEP_OPTION_VALUE(Option near *option,char far *argument)
{
    int offset;

    if(SESSION_PHASE==0)
        return 0;
    offset=(char near *)option->variable-OPTION_BLOCK;
    SAVED_OPTION_BLOCK[offset]=*(char near *)option->variable;
    return 1;
}


/* HANDLE_SUBTABLE_OPTION: for multi-letter options: the row's variable is a second
   option table, searched with the next letter. */
#ifdef TC101
static int near pascal HANDLE_SUBTABLE_OPTION(Option near *option,char far *argument)
#else
static int near pascal HANDLE_SUBTABLE_OPTION(register Option near *option,char far *argument)
#endif
{
    return DISPATCH_OPTION_TABLE((Option near *)option->variable,argument);
}


/* SET_OPTION_VALUE: stores the row's fixed value into its byte variable (for example a memory model). */
static int near pascal SET_OPTION_VALUE(register Option near *option,char far *argument)
{
    *(char near *)option->variable=option->value;
    return 1;
}


/* IGNORE_OPTION: accepts the option and does nothing (handler of an option row that is ignored). */
static int near pascal IGNORE_OPTION(Option near *option,char far *argument)
{
    return 1;
}


/* SET_STRING_OPTION: stores a MALLOC copy of the rest of the word into the row's
   far-pointer variable (file and directory names such as -o, -n, -e). */
#ifdef TC101
static int near pascal SET_STRING_OPTION(Option near *option,char far *argument)
#else
static int near pascal SET_STRING_OPTION(register Option near *option,char far *argument)
#endif
{
    char far *copy;

    copy=(char far *)MALLOC(STRING_LENGTH(argument)+1);
    STRING_COPY(copy,argument);
    *(char far * near *)option->variable=copy;
    return 1;
}


extern char  _CTYPE[];
#define isdigit(c) (_CTYPE[(c)+1]&2)

/* SET_BYTE_NUMBER_OPTION: decimal number option stored into a byte; refused if not a
   number or above the row's value (the maximum). The number is converted twice; the
   first result is only for the range check. */
static int near pascal SET_BYTE_NUMBER_OPTION(register Option near *option,char far *argument)
{
    unsigned int number;

    if(!isdigit(*argument))
        return 0;
    number=RTL_ATOL(argument);
    if(option->value<number)
        return 0;
    *(char near *)option->variable=RTL_ATOL(argument);
    return 1;
}


/* SET_INT_NUMBER_OPTION: as SET_BYTE_NUMBER_OPTION, storing into a word. */
#ifndef TC101
static int near pascal SET_INT_NUMBER_OPTION(register Option near *option,char far *argument)
{
    unsigned int number;

    if(!isdigit(*argument))
        return 0;
    number=RTL_ATOL(argument);
    if(option->value<number)
        return 0;
    *(int near *)option->variable=RTL_ATOL(argument);
    return 1;
}
#endif


/* ADD_NAME_LIST_OPTION: appends the text to ARGUMENT_LIST, the list of extra TASM
   arguments that RUN_ASSEMBLER (DRVLINK.C) adds; the text "-" alone empties the list. A
   node is a far link (4 bytes) and the text, hence MALLOC(length+5). */
static int near pascal ADD_NAME_LIST_OPTION(Option near *option,char far *argument)
{
    NameEntry far *entry;

    if(argument[0]=='-' && argument[1]==0) {
        ARGUMENT_LIST=0;
        return 1;
    }
    entry=(NameEntry far *)MALLOC(STRING_LENGTH(argument)+5);
    if(ARGUMENT_LIST!=0)
        ARGUMENT_LIST_TAIL->next=entry;
    else
        ARGUMENT_LIST=entry;
    ARGUMENT_LIST_TAIL=entry;
    entry->next=0;
    STRING_COPY(entry->text,argument);
    return 1;
}

#ifndef IDE


#ifndef TC101         /* 1.01: no -P */
/* HANDLE_CPP_EXT_OPTION: -P: compile every file as C++ (OPTION_FLAGS=1) with ".cpp" as
   default extension. -P- turns C++ forcing off. A following text (-Pext or -P-ext, with
   or without a leading '.') sets the default extension in DEFAULT_SOURCE_EXT, at most 3
   characters; "-P." and "-P-." with nothing after the '.' make it empty. */
static int near pascal HANDLE_CPP_EXT_OPTION(Option near *option,char far *argument)
{
    register char near *cursor;

    OPTION_FLAGS=1;
    STRING_COPY(DEFAULT_SOURCE_EXT,STR_CPP);
    if(*argument==0)
        return 1;
    if(*argument=='-') {
        OPTION_FLAGS=0;
        argument++;
        if(*argument==0)
            return 1;
    }
    if(*argument=='.')
        argument++;
    for(cursor=DEFAULT_SOURCE_EXT+1;*argument!=0;argument++) {
        if(cursor<DEFAULT_SOURCE_EXT+4)
            *cursor++=*argument;
    }
    /* match: compared as far pointers */
    if((char far *)cursor==(char far *)(DEFAULT_SOURCE_EXT+1))
        cursor--;
    *cursor=0;
    return 1;
}
#endif


/* The linker options (-l). This part was compiled with -G and
   without line records: the pragmas switch to that and back to the default of the file. */
#pragma option -G -y-
extern char LINKER_SWITCH_FLAGS[];
#define isalnum(c) (_CTYPE[(c)+1]&14)
#define isalpha(c) (_CTYPE[(c)+1]&12)
#define islower(c) (_CTYPE[(c)+1]&8)
#ifdef TC101
#define LINKER_SWITCH_COUNT 36  /* a..z, 0..9 */
#else
#define LINKER_SWITCH_COUNT 62  /* a..z, A..Z, 0..9 */
#endif
/* SET_LINKER_SWITCHES_OPTION: -l: linker switches for RUN_LINKER (not libraries, whatever the name says). "-l-" clears them all.
   Otherwise each character (optionally preceded by '-' to turn it off) sets a flag:
   LINKER_SWITCH_FLAGS holds 62 bytes, a..z at 0..25, A..Z at 26..51 and 0..9 at 52..61
   (the LINK_UPPER_FLAGS and LINK_DIGIT_FLAGS arrays are the upper parts of the same
   block). "y?" and "T?" set the /y? and /T? flags (LINKER_Y_SWITCH_FLAGS and
   LINKER_T_SWITCH_FLAGS, indexed by the lower-case letter; their 'a'.. parts are
   LINK_Y_FLAGS and LINK_T_FLAGS). Setting /m or /s (map file) clears /x (no map). */
static int near pascal SET_LINKER_SWITCHES_OPTION(Option near *option, char far *argument)
{
    int value;
    register int index;

    if (argument[0] == '-' && argument[1] == 0) {
        RTL_MEMSET(LINKER_SWITCH_FLAGS, 0, LINKER_SWITCH_COUNT);
        RTL_MEMSET(LINKER_Y_SWITCH_FLAGS + 'a', 0, 26);
#ifndef TC101
        RTL_MEMSET(LINKER_T_SWITCH_FLAGS + 'a', 0, 26);
#endif
    }
    else {
        while (*argument != 0) {
            value = 1;
            if (*argument == '-') {
                value = 0;
                argument++;
            }
            if (!isalnum(*argument))
                return 0;
            if (isalpha(*argument)) {
                if (*argument == 'y') {
                    argument++;
                    if (isalpha(*argument))
                        LINKER_Y_SWITCH_FLAGS[TOLOWER(*argument)] = value;
                    else {
                        /* match: the empty statement keeps the compiler from threading
                           this jump: the je goes to a jmp of its own. */
                        (void)0;
                        goto next_library_character;
                    }
                }
#ifndef TC101         /* 1.01: no -lT, and the letters without case */
                else if (*argument == 'T') {
                    argument++;
                    if (isalpha(*argument))
                        LINKER_T_SWITCH_FLAGS[TOLOWER(*argument)] = value;
                    /* match: as above, keeps the je onto the branch's own jmp. */
                    (void)0;
                }
#endif
                else {
#ifdef TC101
                    index = -'a' + TOLOWER(*argument);
#else
                    index = *argument - (islower(*argument) ? 'a' : 'A' - 26);
#endif
                    goto set_library_flag;
                }
            }
            else {
#ifdef TC101
                index = *argument - '0' + 26;
#else
                index = *argument + 4;
#endif
set_library_flag:
                LINKER_SWITCH_FLAGS[index] = value;
                if (LINKER_SWITCH_FLAGS['m' - 'a'] != 0 || LINKER_SWITCH_FLAGS['s' - 'a'] != 0)
                    LINKER_SWITCH_FLAGS['x' - 'a'] = 0;
            }
next_library_character:
            argument++;
        }
    }
    return 1;
}
#pragma option -G- -y
#endif


#ifdef IDE
extern unsigned int far pascal MACRO_DEFINE(char far *,char far *,signed char,unsigned int);
extern void far pascal MACRO_REMOVE(char far *);
#endif
void far pascal ADD_COMMAND_LINE_MACRO(char far *name, char far *value);
/* DEFINE_MACROS_OPTION: -Dname, -Dname=value, several separated by ';' (a backslash
   protects the next character from being taken as a separator). Each one goes to
   ADD_COMMAND_LINE_MACRO; a name without "=" gets STR_EMPTY_MACRO_VALUE. The argument
   text is cut in place. */
static int near pascal DEFINE_MACROS_OPTION(Option near *option, char far *argument)
{
    char far *name;
    char far *value;
    char far *cursor;
#ifdef IDE
    char far *end;
#endif

    cursor = argument;
    while (*cursor != 0) {
        do {
            if (*cursor == ';') {
                *cursor = 0;
                cursor++;
                break;
            }
            else if (*cursor == '\\' && cursor[1] != 0)
                cursor += 2;
            else
                cursor++;
        } while (*cursor != 0);
        value = STR_EMPTY_MACRO_VALUE;
        name = argument;
        while (*argument != 0) {
            if (*argument == '=') {
                *argument = 0;
                argument++;
                value = argument;
                break;
            }
            argument++;
        }
#ifdef IDE
        /* Defined at once: the options come with the compile here. */
        STRING_COPY(TOKEN_TEXT_BUFFER, value);
        end = TOKEN_TEXT_BUFFER + STRING_LENGTH(TOKEN_TEXT_BUFFER);
        *end = 0xFB;
        end++;
        *end = 0;
        MACRO_DEFINE(name, TOKEN_TEXT_BUFFER, -1, 0);
#else
        ADD_COMMAND_LINE_MACRO(name, value);
#endif
        argument = cursor;
    }
    return 1;
}


void far pascal REMOVE_COMMAND_LINE_MACRO(char far *name);
/* UNDEFINE_MACRO_OPTION: -Uname: removes name from the -D list. */
static int near pascal UNDEFINE_MACRO_OPTION(Option near *option, char far *argument)
{
#ifdef IDE
    MACRO_REMOVE(argument);
#else
    REMOVE_COMMAND_LINE_MACRO(argument);
#endif
    return 1;
}

#ifndef IDE

/* The options for directories (-I, -L). This part was compiled with -G and without line
   records: the pragmas switch to that and back to the default of the file. */
#pragma option -G -y-
typedef struct PathNode PathNode;
extern PathNode far *INCLUDE_DIR_LIST;
extern PathNode far *SEARCH_LIST;
extern char far *INCLUDE_OPTION_TEXT_PTR;
static void near pascal BCC_ADD_PATHS(char far *,PathNode far * far *);
/* BCC_SET_OPTION_INCLUDE: -I dirs: adds the directories to INCLUDE_DIR_LIST and points
   INCLUDE_OPTION_TEXT_PTR at STR_INCLUDE_GIVEN_MARK, probably to note that -I was
   given. */
static int near pascal BCC_SET_OPTION_INCLUDE(Option near *option,char far *argument)
{
    BCC_ADD_PATHS(argument,&INCLUDE_DIR_LIST);
    INCLUDE_OPTION_TEXT_PTR=STR_INCLUDE_GIVEN_MARK;
    return 1;
}
/* BCC_SET_OPTION_LIBRARY_PATH: -L dirs: adds the directories to SEARCH_LIST, used by FIND_FILE in DRVLINK.C. */
static int near pascal BCC_SET_OPTION_LIBRARY_PATH(Option near *option,char far *argument)
{
    BCC_ADD_PATHS(argument,&SEARCH_LIST);
    return 1;
}
#pragma option -G- -y


static char far *near pascal BCC_COPY_PATH(char far *path);
/* Adds directories to a list. This part was compiled with -G and without line
   records: the pragmas switch to that and back to the default of the file. */
#pragma option -G -y-

struct PathNode {
    int kind;
    PathNode far *next;
    char far *path;
};
/* BCC_ADD_PATHS: splits argument at ';' (in place) and pushes each directory, with a
   trailing backslash added by BCC_COPY_PATH, onto the front of *list. The lists
   therefore come out reversed; BCC_REVERSE_PATHS puts them back in command-line order
   once all options are read. The kind word of a node is not set here. */
static void near pascal BCC_ADD_PATHS(char far *argument,PathNode far * far *list)
{
    PathNode far *node;
    char far *cursor;
    cursor=argument;
    while(*argument!=0) {
        while(*cursor!=0 && *cursor!=';') cursor++;
        if(*cursor!=0) {
            *cursor=0;
            cursor++;
        }
        node=(PathNode far *)MALLOC(sizeof(PathNode));
        node->path=BCC_COPY_PATH(argument);
        node->next=*list;
        *list=node;
        argument=cursor;
    }
}
#pragma option -G- -y


typedef struct DefineNode DefineNode;
struct DefineNode {
    DefineNode far *next;
    char name[1];
};
extern DefineNode far *DEFINE_LIST_TAIL;
extern DefineNode far *DEFINE_LIST_HEAD;
#define MACRO_BODY_END '\xFB'   /* the byte after the value text */
/* ADD_COMMAND_LINE_MACRO: adds a -D macro to the list (DEFINE_LIST_HEAD/TAIL). A node
   holds the far link, the name and 0, then the value followed by the byte FBh and 0;
   FBh probably marks the end of a macro body as the preprocessor stores it. A second -D
   of the same name with the same value is ignored; with another value it warns
   "Redefinition of name is not identical" and keeps the first.
   bug (read, not run): the comparison loop has no test for the end of the texts. When
   the new value is the old one with a character FBh added (-Dx=a, then -Dx=a and the
   character 251) both texts end together and the loop goes on comparing the bytes that
   follow them in memory. */
void far pascal ADD_COMMAND_LINE_MACRO(char far *name, char far *value)
{
    DefineNode far *node;
    char far *text;
    char far *other;

    for (node = DEFINE_LIST_HEAD; node != 0; node = node->next) {
        if (STRING_COMPARE(name, node->name) == 0) {
            text = node->name;
            text += STRING_LENGTH(text) + 1;
            other = value;
            while (*text == *other) {
                text++;
                other++;
            }
            if (*text == MACRO_BODY_END && text[1] == 0 && *other == 0)
                return;
            REPORT_WARNING(MSG_REDEFINITION_NOT, name);
            return;
        }
    }
    node = (DefineNode far *)MALLOC(STRING_LENGTH(name) + STRING_LENGTH(value) + 7);
    text = node->name;
    STRING_COPY(text, name);
    text += STRING_LENGTH(text) + 1;
    STRING_COPY(text, value);
    text += STRING_LENGTH(text);
    *text++ = MACRO_BODY_END;
    *text = 0;
    if (DEFINE_LIST_HEAD != 0)
        DEFINE_LIST_TAIL->next = node;
    else
        DEFINE_LIST_HEAD = node;
    DEFINE_LIST_TAIL = node;
    node->next = 0;
}


/* REMOVE_COMMAND_LINE_MACRO: unlinks the first -D node named name, if any. The node is not freed. */
void far pascal REMOVE_COMMAND_LINE_MACRO(char far *name)
{
    DefineNode far *node;
    DefineNode far *previous;

    previous = 0;
    for (node = DEFINE_LIST_HEAD; node != 0; node = node->next) {
        if (STRING_COMPARE(name, node->name) == 0) {
            if (previous != 0)
                previous->next = node->next;
            else
                DEFINE_LIST_HEAD = node->next;
            return;
        }
        previous = node;
    }
}


/* Puts the lists of directories in order. This part was compiled with -G and without line
   records: the pragmas switch to that and back to the default of the file. */
#pragma option -G -y-

/* BCC_REVERSE_PATHS: reverses INCLUDE_DIR_LIST and SEARCH_LIST in place (see
   BCC_ADD_PATHS). Called once from RMAIN13C. */
void pascal far BCC_REVERSE_PATHS(void)
{
    PathNode far *node;
    PathNode far *next;

    node = INCLUDE_DIR_LIST;
    INCLUDE_DIR_LIST = 0;
    while (node != 0) {
        next = node->next;
        node->next = INCLUDE_DIR_LIST;
        INCLUDE_DIR_LIST = node;
        node = next;
    }
    node = SEARCH_LIST;
    SEARCH_LIST = 0;
    while (node != 0) {
        next = node->next;
        node->next = SEARCH_LIST;
        SEARCH_LIST = node;
        node = next;
    }
}
#pragma option -G- -y


/* BCC_COPY_PATH: returns a MALLOC copy of the directory path with a backslash added,
   unless the path is empty or already ends in '/', '\' or ':'. */
static char far *near pascal BCC_COPY_PATH(char far *path)
{
    char far *copy;
    int extra;

    copy = path + STRING_LENGTH(path);
    if (copy == path || copy[-1] == '/' || copy[-1] == '\\' || copy[-1] == ':')
        extra = 0;
    else
        extra = 1;
    copy = (char far *)MALLOC(STRING_LENGTH(path) + extra + 1);
    STRING_COPY(copy, path);
    if (extra)
        STRING_APPEND(copy, STR_BACKSLASH);
    return copy;
}


extern unsigned int far pascal OPEN_SOURCE_FILE(char far *);
/* OPEN_INCLUDE_FILE: tries to open name in each -I directory in turn (the name is built
   in TOKEN_TEXT_BUFFER). Returns 1 when one opened, 0 when none did. */
int far pascal OPEN_INCLUDE_FILE(char far *name)
{
    PathNode far *node;

    for (node = INCLUDE_DIR_LIST; node != 0; node = node->next) {
        STRING_COPY(TOKEN_TEXT_BUFFER, node->path);
        STRING_APPEND(TOKEN_TEXT_BUFFER, name);
        if (OPEN_SOURCE_FILE(TOKEN_TEXT_BUFFER))
            return 1;
    }
    return 0;
}


extern unsigned int far pascal MACRO_DEFINE(char far *,char far *,signed char,unsigned int);
/* DEFINE_COMMAND_LINE_MACROS: defines every -D macro in the preprocessor at the start
   of a compile (called from OPEN_SESSION_SOURCE in INITPOOL.C). The value text follows
   the name's 0. */
void far pascal DEFINE_COMMAND_LINE_MACROS(void)
{
    DefineNode far *node;
    char far *text;

    for (node = DEFINE_LIST_HEAD; node != 0; node = node->next) {
        text = node->name;
        MACRO_DEFINE(text, text + STRING_LENGTH(text) + 1, -1, 0);
    }
}


/* HANDLE_EMS_OPTION: EMS use: "-" no EMS (EMS_PAGE_LIMIT -1), empty use all (0), "=n"
   use n KB, stored in 16 KB pages rounded up; "=0" means none. */
static int near pascal HANDLE_EMS_OPTION(Option near *option, char far *argument)
{
#ifndef TC101
    long size;
#endif

    switch (*argument) {
    case '-':
        EMS_PAGE_LIMIT = -1;
        break;
    case 0:
        EMS_PAGE_LIMIT = 0;
        break;
#ifndef TC101
    case '=':
        argument++;
        if (isdigit(*argument)) {
            size = RTL_ATOL(argument);
            if (size != 0)
                EMS_PAGE_LIMIT = (size + 15) / 16;
            else
                EMS_PAGE_LIMIT = -1;
        }
        else
            return 0;
        break;
#endif
    default:
        return 0;
    }
    return 1;
}


/* HANDLE_EXT_MEMORY_OPTION: extended memory use: "-" none (EXT_MEMORY_BASE -1), empty
   all (limit and bank size 0), "=n" sets the limit to (n+1024) KB in bytes, probably
   the top address with the first megabyte included; ",m" sets the bank size to m KB
   (the limit then defaults to 1 MB if it was -1). "=n,m" sets both. */
static int near pascal HANDLE_EXT_MEMORY_OPTION(Option near *option, char far *argument)
{
    switch (*argument) {
    case '=':
        argument++;
        if (isdigit(*argument)) {
            EXT_MEMORY_BASE = (RTL_ATOL(argument) + 1024) << 10;
            EXT_MEMORY_BANK_SIZE = -1L;
#ifdef TC101
            break;
        }
#else
            while (isdigit(*argument))
                argument++;
            if (*argument == 0)
                break;
        }
        if (*argument == ',') {
            argument++;
            if (!isdigit(*argument))
                return 0;
            EXT_MEMORY_BANK_SIZE = RTL_ATOL(argument) << 10;
            if (EXT_MEMORY_BASE == -1L)
                EXT_MEMORY_BASE = 0x100000L;
            while (isdigit(*argument))
                argument++;
            break;
        }
#endif
        return 0;
    case '-':
        EXT_MEMORY_BASE = -1L;
        break;
    case 0:
        EXT_MEMORY_BASE = 0;
        EXT_MEMORY_BANK_SIZE = 0;
        break;
    default:
        return 0;
    }
    return 1;
}
#endif
