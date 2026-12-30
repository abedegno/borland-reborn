/* target: ovr087_C31UNIT */
/* opts: -mm -y -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: compiler initialisation: pools, keywords. Entry points: BEGIN_SESSION, CPP_END_COMPILE,
   CPP_BEGIN_OUTPUT. Map of all sources: docs/SOURCE-MAP.md. */
#include <dos.h>
#include "INITPOOL.H"
#include "MSG.H"
#include "IDE.H"
#include "FIELDS.H"
#ifdef IDE
extern unsigned int far pascal MACRO_DEFINE(char far *,char far *,signed char,unsigned int);
#ifdef TC101
#define OVERLAY_MEMORY (125000L/16)    /* 1.01 counts it in paragraphs */
#else
#define OVERLAY_MEMORY 125000L
#endif
#elif defined(TC101)
#define OVERLAY_MEMORY (135000L/16)    /* 1.01 counts it in paragraphs */
#else
#define OVERLAY_MEMORY 135000L
#endif

/* Overview: start and end of one compile ("session") of the C++ front end, which
   COMPILE_ONE_FILE (OPTIONS.C) uses for .cpp files and -P (C files go through
   COMPILE_C_SOURCE instead).
   BEGIN_SESSION reserves conventional memory for the overlays, installs the default
   back-end hook table (OBJ_RECORD_HOOK, a 196-byte block of far function pointers copied
   from CPP_FRONTEND_HOOK_TABLE), opens the source file and runs the whole parse
   (PARSE_EXTERNAL_DECLARATIONS). Opening the source (OPEN_SESSION_SOURCE) first resets
   the front end: INIT_POOLS_AND_KEYWORDS sets up the symbol, name, hash, expression and
   string pools and enters every keyword into the name table (TOKEN_NAMES[token] =
   its name record), and the lexer and precompiled-header state are reset.
   SESSION_PHASE tracks the session: 0 none, 1 parsing, 2 back end running.
   CPP_BEGIN_OUTPUT is the switch from 1 to 2, made once when the first code or data
   must be written: it sets up segment names, starts the back end (INIT_BACKEND) and
   defines the code, data and BSS segments; then it passes every source file name seen
   so far (SOURCE_FILE_LIST in the string pool) to EMIT_DEPENDENCY_HOOK, which probably
   writes them as dependency records into the object file.
   CPP_END_COMPILE records the free-memory low-water mark, shuts the back end down and frees
   everything allocated under the session's owner tag (SESSION_OWNER_TAG). */
/* BEGIN_SESSION: compiles the C++ source file name. Unless a memory limit was given
   (MEMORY_LIMIT_GIVEN) it asks the heap to leave 135000 bytes (the IDE: 125000) of
   conventional memory free, probably for the overlay buffer; too little memory is
   fatal. HEAP_RESERVE_BYTES records how much of that reserve could not be had. */
void far pascal BEGIN_SESSION(char far *name)
{
    if(!MEMORY_LIMIT_GIVEN)
        if(SET_MEMORY_LIMIT(OVERLAY_MEMORY)<OVERLAY_MEMORY)
            REPORT_FATAL(MSG_OUT_MEMORY);
#ifdef TC101
    HEAP_RESERVE_BYTES=(OVERLAY_MEMORY-GET_MEMORY_LIMIT())<<4;
#else
    HEAP_RESERVE_BYTES=OVERLAY_MEMORY-(long)GET_MEMORY_LIMIT();
#endif
    OBJ_RECORD_HOOK=CPP_FRONTEND_HOOK_TABLE;
    OPEN_SESSION_SOURCE(name);
    PARSE_EXTERNAL_DECLARATIONS();
}
/* CPP_END_COMPILE: status: nonzero when the compile failed (passed to
   SHUT_DOWN_BACKEND, which then deletes the output file). available is the free heap
   left now; MIN_FREE_HEAP keeps the lowest value seen, printed at the end as
   "Available memory". The calls through casts to FREE_TAG_NODES and FREE_OWNER_TAG are
   the same functions; the casts only give the prototype this unit needs. */
void far pascal CPP_END_COMPILE(unsigned int status)
{
#ifndef IDE
    long available;
    available=HEAP_SPACE_BELOW_LIMIT()-HEAP_RESERVE_BYTES;
    if(MIN_FREE_HEAP>available)
        MIN_FREE_HEAP=available;
#endif
    if(SESSION_PHASE==2)
        SHUT_DOWN_BACKEND(status);
    ((void (far pascal *)(unsigned int))FREE_TAG_NODES)(SESSION_OWNER_TAG);
    ((void (far pascal *)(unsigned int))FREE_OWNER_TAG)(SESSION_OWNER_TAG);
#ifndef IDE
    RESTORE_MALLOC_POOL_MARK();     /* neither this nor the low-water mark is in the IDE */
#endif
}
/* OPEN_SESSION_SOURCE: resets the front end and opens name as the main source file
   (fatal if it cannot be opened). CURRENT_FILE_NAME becomes a copy of name in the
   string pool. Then the name is added to the source-file list and the -D macros are
   defined. */
static void near pascal OPEN_SESSION_SOURCE(char far *name)
{
#ifdef IDE
    char far *text;
    char near *value;
    register char near *end;
    register char near *macro;
#endif
    CODE_SEGMENT_ID=0;
#ifdef IDE
    SHOW_FILE_IN_MESSAGES(name);
#endif
    INIT_POOLS_AND_KEYWORDS();
    OBJ_EXTERN_INDEX=1;
    INIT_LEXER_STATE();
#ifndef TC101
    INIT_PCH_STATE();
#endif
    CURRENT_FILE_NAME=POOL_ALLOC(&STRING_POOL_SEG.segment,STRING_LENGTH(name)+1);
#ifdef IDE
    CURRENT_FILE_POOL=&STRING_POOL_SEG.segment;
#endif
    STRING_COPY((char far *)MK_FP(STRING_POOL_SEG.segment,CURRENT_FILE_NAME),name);
    SOURCE_FILE_LIST=0;
    if(!OPEN_SOURCE_FILE(name))
        REPORT_FATAL(MSG_UNABLE_OPEN_INPUT_FILE,name);
    SESSION_PHASE=1;
    RECORD_SOURCE_NAME();
#ifdef IDE
    /* No -D options here but the text of the "Defines" box: name=value;name=value ...
       A backslash takes the character after it as it is.  Name and value lose the spaces
       around them, and the value ends with 0xFB. */
    text=IDE_DEFINES;
    while(*text) {
        end=TOKEN_TEXT_BUFFER;
        while(*text && *text!=';' && *text!='=') {
            *end=*text;
            ++text;
            ++end;
        }
        while(end>TOKEN_TEXT_BUFFER && end[-1]==' ')
            --end;
        *end=0;
        macro=TOKEN_TEXT_BUFFER;
        while(*macro==' ')
            ++macro;
        if(*text==0) {
            MACRO_DEFINE(macro,"\xFB",-1,0);
            continue;
        }
        if(*text==';') {
            ++text;
            MACRO_DEFINE(macro,"\xFB",-1,0);
            continue;
        }
        ++text;
        ++end;
        value=end;
        while(*text && *text!=';') {
            *end=*text;
            ++text;
            ++end;
            if(text[-1]=='\\') {
                if(*text==';')
                    end[-1]=';';
                else if(*text==0)
                    break;
                else {
                    *end=*text;
                    ++end;
                }
                ++text;
            }
        }
        while(end>value && end[-1]==' ')
            --end;
        *end=0xFB;
        ++end;
        *end=0;
        end=value;
        while(*end==' ')
            ++end;
        if(*text)
            ++text;
        MACRO_DEFINE(macro,end,-1,0);
    }
#else
    DEFINE_COMMAND_LINE_MACROS();
#endif
}
/* CPP_BEGIN_OUTPUT: enters SESSION_PHASE 2 (does nothing if already there).
   BCC_DEBUG_NAME receives the main source file name (first entry of SOURCE_FILE_LIST)
   and is used as the module name. DEFINE_SEGMENT's first
   argument is the alignment (1 byte, 2 word, 16 paragraph). The code segment is defined
   twice with the same names; the second call finds the record made by the first
   (DEFINE_SEGMENT matches name, group and class), so DEFAULT_CODE_SEGMENT_ID and
   CODE_SEGMENT_ID get the same id and the first alignment stays: word for Windows code,
   else byte. Data and BSS are word aligned. BSS gets its own segment only when
   BSS_SEGMENT_SEPARATE is set (INIT_SEGMENT_NAMES clears it for the huge model). */
void far pascal CPP_BEGIN_OUTPUT(void)
{
    register unsigned int entry;
    if(SESSION_PHASE==2)
        return;
    SESSION_PHASE=2;
    STRING_COPY(BCC_DEBUG_NAME,(char far *)MK_FP(STRING_POOL_SEG.segment,SOURCE_FILE_LIST+STRPOOL_SRCLIST_NAME));
    INIT_SEGMENT_NAMES(BCC_DEBUG_NAME);
    INIT_BACKEND(BCC_DEBUG_NAME);
#ifdef TC101
    DEFAULT_CODE_SEGMENT_ID=CODE_SEGMENT_ID=((unsigned int (far pascal *)(unsigned int,unsigned int,unsigned int,unsigned int))DEFINE_SEGMENT)(1,CODE_SEGMENT_NAME,CODE_GROUP_NAME,CODE_CLASS_NAME);
#else
    DEFAULT_CODE_SEGMENT_ID=CODE_SEGMENT_ID=((unsigned int (far pascal *)(unsigned int,unsigned int,unsigned int,unsigned int))DEFINE_SEGMENT)(OPTION_WINDOWS_MODE?2:1,CODE_SEGMENT_NAME,CODE_GROUP_NAME,CODE_CLASS_NAME);
#endif
    CODE_SEGMENT_ID=((unsigned int (far pascal *)(unsigned int,unsigned int,unsigned int,unsigned int))DEFINE_SEGMENT)(1,CODE_SEGMENT_NAME,CODE_GROUP_NAME,CODE_CLASS_NAME);
    DATA_SEGMENT_ID=((unsigned int (far pascal *)(unsigned int,unsigned int,unsigned int,unsigned int))DEFINE_SEGMENT)(2,DATA_SEGMENT_NAME,DATA_GROUP_NAME,DATA_CLASS_NAME);
    if(BSS_SEGMENT_SEPARATE)
        BSS_SEGMENT_ID=((unsigned int (far pascal *)(unsigned int,unsigned int,unsigned int,unsigned int))DEFINE_SEGMENT)(2,BSS_SEGMENT_NAME,BSS_GROUP_NAME,BSS_CLASS_NAME);
    else
        BSS_SEGMENT_ID=DATA_SEGMENT_ID;
    PRAGMA_CODESEG_SEEN=0;
        /* Each list node: a link word, then the file name. */
    for(entry=SOURCE_FILE_LIST;entry;entry=*(unsigned int far *)MK_FP(STRING_POOL_SEG.segment,entry)) {
        STRING_COPY(BCC_DEBUG_NAME,(char far *)MK_FP(STRING_POOL_SEG.segment,entry+STRPOOL_SRCLIST_NAME));
        EMIT_DEPENDENCY_HOOK(BCC_DEBUG_NAME);
    }
}
/* INIT_POOLS_AND_KEYWORDS: fresh front-end state for a compile: clears the 1024-entry
   name hash table, makes SESSION_OWNER_TAG the heap's default owner tag
   (SET_DEFAULT_OWNER_TAG), sets up eight pools, resets the error counts, warnings and
   back-end state, and clears TOKEN_TEXT_BUFFER together with the 0x1083 bytes of
   globals that follow it.
   Each PoolBank is a pool of heap/POOLS.C: segment, capacity, bytes used (set to the
   same value: 2 or 1, so no item is at offset 0) and the head of the list of freed
   items, cleared to 0; POOL_INIT allocates the block. The writes through TEXT_BANKS[CURRENT_BANK_INDEX=0] set CURRENT_BANK_INDEX to
   0 each time and fill bank 0. */
static void near pascal INIT_POOLS_AND_KEYWORDS(void)
{
    int extended;
    struct Keyword far *words;
    register int group;
    register int left;
    RTL_MEMSET(NAME_HASH_TABLE,0,2048);
    SET_DEFAULT_OWNER_TAG((unsigned char)SESSION_OWNER_TAG);
    SCOPE_POOL_SEG.used=SCOPE_POOL_SEG.capacity=2;
    SCOPE_POOL_SEG.free_list=0;
    POOL_INIT(&SCOPE_POOL_SEG.segment,2);
    NAME_POOL_SEG.used=NAME_POOL_SEG.capacity=2;
    NAME_POOL_SEG.free_list=0;
    POOL_INIT(&NAME_POOL_SEG.segment,2);
    HASH_CHAIN_LINK_SEG.used=HASH_CHAIN_LINK_SEG.capacity=2;
    HASH_CHAIN_LINK_SEG.free_list=0;
    POOL_INIT(&HASH_CHAIN_LINK_SEG.segment,2);
    EXPR_POOL_SEG.used=EXPR_POOL_SEG.capacity=2;
    EXPR_POOL_SEG.free_list=0;
    POOL_INIT(&EXPR_POOL_SEG.segment,2);
    STRING_POOL_SEG.used=STRING_POOL_SEG.capacity=1;
    STRING_POOL_SEG.free_list=0;
    POOL_INIT(&STRING_POOL_SEG.segment,1);
#ifndef TC101
    POOL_HASH.used=POOL_HASH.capacity=1;
    POOL_HASH.free_list=0;
    POOL_INIT(&POOL_HASH.segment,1);
#endif
    TEXT_BANKS[CURRENT_BANK_INDEX=0].used=TEXT_BANKS[CURRENT_BANK_INDEX=0].capacity=1;
    TEXT_BANKS[CURRENT_BANK_INDEX=0].free_list=0;
    POOL_INIT(&TEXT_BANKS[CURRENT_BANK_INDEX=0].segment,1);
    SRCFILE_POOL_SEG.used=SRCFILE_POOL_SEG.capacity=2;
    SRCFILE_POOL_SEG.free_list=0;
    POOL_INIT(&SRCFILE_POOL_SEG.segment,2);
    FUNCTION_NAME_TEXT=0;
#ifdef IDE
    ERROR_TOTAL=ERROR_COUNT=DIAGNOSTIC_COUNT=0;
    RESET_WARNINGS_TO_DEFAULT();
    if(COMPILING) {
        CLEAR_BACKEND_STATE();
        INIT_LEXER_POOLS();
        APPLY_OPTION_TEXT(IDE_EXTRA_OPTIONS);
        COMPILER_MODE|=OPTION_COMPILE_VIA_ASM;
    }
#else
    ERROR_COUNT=DIAGNOSTIC_COUNT=0;
    RESET_WARNINGS_TO_DEFAULT();
    CLEAR_BACKEND_STATE();
    INIT_LEXER_POOLS();
#endif
#if defined(TC101) && !defined(IDE)
    RTL_MEMSET(TOKEN_TEXT_BUFFER,0,0x1086);
#else
    RTL_MEMSET(TOKEN_TEXT_BUFFER,0,0x1083);
#endif
    /* Enter keywords into the name table, group by group. LANGUAGE_MODE (the
       language-mode switch: 0 Borland, 1 ANSI, and so on, set by -A) is the first
       group used, so stricter modes skip the leading groups of extension keywords
       (probably near, far, asm and the like). Group 5 is used only for C++
       (OPTION_FLAGS bit 0), probably the C++ keywords. */
#ifdef IDE
    extended=!COMPILING?DEBUG_LANGUAGE:(OPTION_FLAGS&1)!=0;
#else
    extended=(OPTION_FLAGS&1)!=0;
#endif
    for(group=LANGUAGE_MODE;group<=extended+4;++group) {
        words=KEYWORD_GROUPS[group].entries;
        left=KEYWORD_GROUPS[group].count;
        while(left) {
            TOKEN_NAMES[words->token]=BCC_SYMBOL_CREATE(words->text,words->token);
            ++words;
            --left;
        }
    }
}
#ifdef IDE
/* BEGIN_DEBUG_EXPRESSIONS: only in the IDE: prepares the compiler for expressions of
   the debugger. Its caller then sets the memory model from the debugged program. */
void far pascal BEGIN_DEBUG_EXPRESSIONS(void)
{
    COMPILER_USE=3;
    OBJ_RECORD_HOOK=CPP_FRONTEND_HOOK_TABLE;
    INIT_POOLS_AND_KEYWORDS();
}
#endif

#ifdef IDE_GATHERED     /* only in the IDE, with its start-up functions */
/* bc20/bc/src has these three by longer names, which give their places in _BSS (DEBUGTAB.H, EVALUATE.H, EVALUATE.C) */
#define savedRegisters ownSavedRegistersSet
#define evalDepth evalDepthItem
#define classesMade madeClassesChain
/* The registers of the debugged program. */
struct DebuggedRegisters {
    unsigned int ax,bx,cx,dx,bp,si,di,ds,es;
    unsigned int ip,cs,flags,sp,ss;
};
/* These functions and records are the IDE's own: bc20/bc/src/include/DEBUGTAB.H has all of them.
   A symbol of the debugged program, as Turbo Debugger's information in the .EXE file has it. */
struct DebugSymbol {
    unsigned int name,type,offset,segment;
    unsigned int storage:3;
    unsigned int has_return:1;          /* return_words is valid */
    unsigned int return_words:3;        /* words between the place of BP and the return address */
};
struct DebugModule { unsigned int words[8]; };   /* a module's record in the same information */
extern struct DebuggedRegisters savedRegisters;             /* the evaluator's own copy */
extern struct DebuggedRegisters far *programRegisters;
#ifdef BCX      /* the protected-mode IDE: the program's memory needs selectors (DEBUGTAB.H explains) */
extern signed char haveExtended;
extern struct DebuggedRegisters far *serverCopy;      /* room for savedRegisters, at an address of the program's kind */
extern void far pascal storeInProgram(void far *to,void far *from,unsigned int n);
#endif
extern unsigned char evalDepth;
extern unsigned int USE_STATE;          /* 2 during an expression; purpose not known */
extern unsigned int CALLER_OWNER_TAG;
extern unsigned int classesMade;        /* a list of the structs, unions and classes that the evaluator has made */
extern unsigned int EVALUATION_JUMP_BUFFER[];
/* where the debugged program stands */
extern struct {
    unsigned int module;                /* offset of the module's record, 16 bytes each */
    unsigned int scope;
    unsigned int function;              /* the symbol, 0 when there is none */
    unsigned int has_module:1;
    unsigned int from_program:1;        /* set together with has_module; purpose not known */
} DEBUG_PLACE;
extern unsigned char CPP_MODE;
extern int far pascal SET_JUMP(void far *);
extern void far pascal INIT_LEXER_POOLS(void);
extern void far pascal INIT_PARSER(void);
#ifdef TC101
#include "POOL.H"
extern unsigned int TYPE_POOL;
#else
extern void far pascal SET_TYPE_DEBUG_ID(unsigned int type,unsigned int id);
#endif
extern void far firstFrame(void);       /* starts at the place where the program stopped */
extern int far nextFrame(void);         /* goes to the next function on the stack */
extern unsigned int far pascal whichFunction(char far *address,int is_function,struct DebugSymbol far *found);
extern unsigned int far * far pascal findSegment(char far *address);     /* its record, or 0 */
extern unsigned int far pascal blockWithOffset(unsigned int far *segment,unsigned int offset,unsigned int);

/* beginEvaluation: gets the compiler ready for one expression of the debugger, at the place where the debugged program
   stands. Calls may be nested; only the first one does the work. Returns 1 after a fatal error, else 0.
   endEvaluation in bc20/bc/src/eval/EVALEND.C is the opposite. */
int far beginEvaluation(void)
{
    struct DebugSymbol function;
    unsigned int far *segment;

    evalDepth++;
    if(evalDepth>1) return 0;
    COMPILER_USE=3;
    USE_STATE=2;
    CPP_MODE=DEBUG_LANGUAGE;
    CALLER_OWNER_TAG=GET_DEFAULT_OWNER_TAG();
    SESSION_OWNER_TAG=(signed char)ALLOCATE_OWNER_TAG();
    if(SET_JUMP(EVALUATION_JUMP_BUFFER)) {
        COMPILER_USE=0;
        USE_STATE=0;
        ((void (far pascal *)(unsigned int))FREE_OWNER_TAG)(SESSION_OWNER_TAG);
        return 1;
    }
    BEGIN_DEBUG_EXPRESSIONS();
    SET_MODEL_POINTER_SIZES();
    INIT_LEXER_POOLS();
    INIT_PARSER();
#ifdef TC101
    TYPE_W(0,TYPE_DEBUG_ID)=0;
    TYPE_W(0,TAG_DEBUG_CLASS_INDEX)=0;
#else
    SET_TYPE_DEBUG_ID(0,0);
#endif
    classesMade=0;
    savedRegisters=*programRegisters;
#ifdef BCX
    /* the frames' SI and DI are read through addresses of the program */
    if(haveExtended)
        storeInProgram(serverCopy,&savedRegisters,sizeof(struct DebuggedRegisters));
#endif
    firstFrame();
    nextFrame();
    DEBUG_PLACE.function=whichFunction(MK_FP(savedRegisters.cs,savedRegisters.ip),1,&function);
    segment=findSegment(MK_FP(savedRegisters.cs,savedRegisters.ip));
    if(segment) {
        DEBUG_PLACE.has_module=1;
        DEBUG_PLACE.from_program=1;
        DEBUG_PLACE.module=(unsigned int)((struct DebugModule near *)0+*segment-1);     /* they count from 1 */
        DEBUG_PLACE.scope=blockWithOffset(segment,savedRegisters.ip,0);
    } else {
        DEBUG_PLACE.has_module=0;
        DEBUG_PLACE.scope=0;
    }
    /* at the first instruction of a function BP is still the caller's: what it will be follows from SP */
    if(DEBUG_PLACE.function && function.offset==savedRegisters.ip && function.segment==savedRegisters.cs && function.has_return) {
        savedRegisters.bp=savedRegisters.sp-function.return_words*2;
#ifdef BCX
        /* bug (read, not run): this sends *programRegisters again, not savedRegisters with the new BP */
        if(haveExtended)
            storeInProgram(serverCopy,programRegisters,sizeof(struct DebuggedRegisters));
#endif
    }
    SET_DEFAULT_OWNER_TAG((unsigned char)CALLER_OWNER_TAG);
    COMPILER_USE=0;
    USE_STATE=0;
    return 0;
}
#endif
