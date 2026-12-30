/* target: ovr126_C240UNIT */
/* opts: -mm -G -O -Z -p -Y -y */
/* Role: end-of-file symbol scan (C mode); initialisation. Entry points: COMPILE_C_SOURCE,
   C_END_COMPILE, C_BEGIN_OUTPUT. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: start and end of a compilation by the C-mode front end.  BCC
   2.0 has two front ends: the C front end (this directory's CDECL.C,
   CDECLR.C and STMTC.C, with C symbol records CSYM_* and scopes
   C_GLOBAL_SCOPE / C_FUNCTION_SCOPE) and the C++ front end (STMTCPP.C,
   DECLSPEC.C and the rest).  The driver (OPTIONS.C) calls
   COMPILE_C_SOURCE for a C compile.  The order is:
     COMPILE_C_SOURCE -> BEGIN_SOURCE_FILE -> INIT_COMPILER_TABLES (pools, keyword
       names, pseudo-register symbols _AX.., intrinsics), then TRY_PCH_LOAD and
       BCC_STATEMENT_MAIN, which parses the file; C_BEGIN_OUTPUT (called through
       BEGIN_BACKEND_OUTPUT_HOOK from several places: BCC_STATEMENT_MAIN, some directive
       and macro paths in src/preproc, and the driver at the end) opens the back end:
       segment names, the code, data and BSS segments, the dependency records, and a few
       types and symbols the parser needs; C_END_COMPILE -> SCAN_FILE_SYMBOLS_C reports
       unused and undefined names and reserves storage for tentative definitions, then
       shuts the back end down and frees the compile's memory.
   SESSION_PHASE tracks progress: 1 after the source is open, 2 once the
   back end has been started (C_BEGIN_OUTPUT returns at once if it
   is already 2).  The C++ front end has its own scan, CHECK_FILE_SYMBOLS
   in SYMSCAN.C. */
#include <dos.h>
#include "VERSION.H"
#include "RTL.H"
#include "DATA.H"
#include "SYMCLASS.H"
#include "KIND.H"
#include "TOKEN.H"
#include "MSG.H"
#include "IDE.H"
#ifdef IDE
extern unsigned int far pascal MACRO_DEFINE(char far *,char far *,signed char,unsigned int);
#endif
#include "POOL.H"

struct OutputHooks { unsigned char representation[196]; };
extern struct OutputHooks  OBJ_RECORD_HOOK,C_FRONTEND_HOOK_TABLE;
extern void far pascal TRY_PCH_LOAD(void);
extern void far pascal BCC_STATEMENT_MAIN(void);
static void near pascal BEGIN_SOURCE_FILE(char far *);
/* COMPILE_C_SOURCE: entry point of the C front end for one source file (name is its
   path): installs the C front end's hook table into OBJ_RECORD_HOOK, opens the file and
   initialises every table, loads a precompiled header if one applies, then parses the
   whole file. */
void far pascal COMPILE_C_SOURCE(char far *name)
{
    OBJ_RECORD_HOOK=C_FRONTEND_HOOK_TABLE;
    BEGIN_SOURCE_FILE(name);
#ifndef TC101      /* 1.01 has no precompiled headers */
    TRY_PCH_LOAD();
#endif
    BCC_STATEMENT_MAIN();
}


static void near pascal SCAN_FILE_SYMBOLS_C(void);
extern unsigned int  SESSION_PHASE,SESSION_OWNER_TAG;
extern void (far pascal *BEGIN_BACKEND_OUTPUT_HOOK)(void);
extern long far pascal HEAP_SPACE_BELOW_LIMIT(void);
extern void far pascal SHUT_DOWN_BACKEND(unsigned int);
extern void far pascal FREE_TAG_NODES(unsigned int);
extern void far pascal FREE_OWNER_TAG(unsigned int);
extern unsigned int far pascal RESTORE_MALLOC_POOL_MARK(void);
/* C_END_COMPILE: end of a C compile. status is the error count (0 means success).
   Records the lowest free heap seen (MIN_FREE_HEAP, for statistics),
   and on success makes sure the back end is open and runs the
   end-of-file symbol scan.  Then closes the back end if it was started
   and frees all memory owned by the compile's owner tag SESSION_OWNER_TAG. */
void far pascal C_END_COMPILE(unsigned int status)
{
#ifndef IDE
    long elapsed;
    elapsed=HEAP_SPACE_BELOW_LIMIT()-HEAP_RESERVE_BYTES;
    if(MIN_FREE_HEAP>elapsed)
        MIN_FREE_HEAP=elapsed;
#endif
    if(!status) {
        BEGIN_BACKEND_OUTPUT_HOOK();
        SCAN_FILE_SYMBOLS_C();
    }
    if(SESSION_PHASE==2)
        SHUT_DOWN_BACKEND(status);
    FREE_TAG_NODES(SESSION_OWNER_TAG);
    FREE_OWNER_TAG(SESSION_OWNER_TAG);
#ifndef IDE
    RESTORE_MALLOC_POOL_MARK();     /* neither this nor the low-water mark is in the IDE */
#endif
}


static void near pascal INIT_COMPILER_TABLES(void);
extern unsigned int SCOPE_POOL_SEG; extern unsigned int NAME_POOL_SEG; extern unsigned int HASH_CHAIN_LINK_SEG;
extern unsigned int DIAG_NAME_BUFFER;
extern unsigned int near  NAME_HASH_TABLE[];
extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern void (far pascal *STREAM_HOOK)(unsigned int);
extern unsigned int (far pascal *TYPE_ALIGNMENT_HOOK)(unsigned int);
extern void (far pascal *ALIGN_OUTPUT_HOOK)(unsigned int);
extern void (far pascal *DEFINE_SYMBOL_HERE_HOOK)(unsigned int);
extern void (far pascal *RESERVE_BYTES_HOOK)(unsigned int);
extern char far * far pascal NAME_TEXT_COPY(unsigned int);
extern void far pascal RESERVE_ARRAY_STORAGE(unsigned int);
/* SCAN_FILE_SYMBOLS_C: end-of-file scan for the C front end. Walks every name in the
   hash table and every C symbol on it, and as a side effect relinks all those symbols
   into one list headed by SCOPE_TAGS of C_GLOBAL_SCOPE. By symbol class (CSYM_CLASS):
     SC_TAG: a struct/union tag never defined: warning "undefined structure"; SC_EXTERN:
      drops CFLAG_TENTATIVE on a symbol whose type has no size (probably
         an extern array of unknown size);
   SC_STATIC, SC_BLOCK_STATIC: static names never used: "declared but never used", then
         the same storage handling as SC_GLOBAL;
      SC_GLOBAL: unless CFLAG_HAS_DEFINITION says storage is already done: a used
         function with no body is "undefined symbol"; otherwise the variable is a
         tentative definition and gets its storage now (in BSS unless a segment was
         chosen), with "size unknown or zero" if it has no size. Arrays with TYPE_PARAMS
         set go to RESERVE_ARRAY_STORAGE. */
static void near pascal SCAN_FILE_SYMBOLS_C(void)
{
    unsigned int next;
    int bucket;
    unsigned int size;
    unsigned int chain;
    unsigned int record;
    SCOPE_W(C_GLOBAL_SCOPE,SCOPE_TAGS)=0;
    for(bucket=0;bucket<0x400;bucket++) {
        for(chain=NAME_HASH_TABLE[bucket];chain;chain=HLINK_W(chain,HLINK_NEXT)) {
            for(record=NAME_W(chain,NAME_SYMBOLS);record;record=next) {
                /* Push the symbol onto the global list (see above). */
                next=CSYM_W(record,CSYM_NEXT);
                CSYM_W(record,CSYM_NEXT)=SCOPE_W(C_GLOBAL_SCOPE,SCOPE_TAGS);
                SCOPE_W(C_GLOBAL_SCOPE,SCOPE_TAGS)=record;
                switch(CSYM_B(record,CSYM_CLASS)) {
                case SC_TAG:
                    if(TYPE_B(CSYM_W(record,CSYM_TYPE),TYPE_C_KIND)!=TK_ENUM
                       && TYPE_W(CSYM_W(record,CSYM_TYPE),TYPE_C_TARGET)==0) {
                        DIAG_NAME_BUFFER=0;
                        REPORT_WARNING(MSG_UNDEFINED_STRUCTURE_383,NAME_TEXT_COPY(CSYM_W(record,CSYM_NAME)));
                    }
                    break;
                case SC_EXTERN:
                    if(CSYM_W(record,CSYM_FLAGS)&CFLAG_TENTATIVE
                       && !SIZE_OF_TYPE_CHECKED_HOOK(CSYM_W(record,CSYM_TYPE))
#ifndef TC101
                       /* Exception: the high word that the call leaves in DX is tested
                          as well; no long, far or huge return type gives that pair of
                          tests. */
                       && !_DX
#endif
                       )
                        CSYM_W(record,CSYM_FLAGS)&=~CFLAG_TENTATIVE;
                    break;
                case SC_STATIC: case SC_BLOCK_STATIC:
                    if(!(CSYM_W(record,CSYM_FLAGS)&CFLAG_USED)) {
                        DIAG_NAME_BUFFER=0;
                        REPORT_WARNING(MSG_DECLARED_BUT_NEVER,NAME_TEXT_COPY(CSYM_W(record,CSYM_NAME)));
                    }
                    /* fall through */
                case SC_GLOBAL:
                    if(CSYM_W(record,CSYM_FLAGS)&CFLAG_HAS_DEFINITION) break;
                    if(TYPE_B(CSYM_W(record,CSYM_TYPE),TYPE_C_KIND)==TK_FUNCTION) {
                        if(CSYM_W(record,CSYM_FLAGS)&CFLAG_USED) {
                            DIAG_NAME_BUFFER=0;
                            REPORT_ERROR(MSG_UNDEFINED_SYMBOL,NAME_TEXT_COPY(CSYM_W(record,CSYM_NAME)));
                        }
                        break;
                    }
                    if(CSYM_W(record,CSYM_SEGMENT)==0xFFFF)
                        CSYM_W(record,CSYM_SEGMENT)=BSS_SEGMENT_ID;
                    STREAM_HOOK(CSYM_W(record,CSYM_SEGMENT));
                    if(TYPE_B(CSYM_W(record,CSYM_TYPE),TYPE_C_KIND)==TK_ARRAY
                       && TYPE_B(CSYM_W(record,CSYM_TYPE),TYPE_PARAMS)!=0) {
                        RESERVE_ARRAY_STORAGE(record);
                        break;
                    }
                    ALIGN_OUTPUT_HOOK(TYPE_ALIGNMENT_HOOK(CSYM_W(record,CSYM_TYPE)));
                    DEFINE_SYMBOL_HERE_HOOK(record);
                    size=SIZE_OF_TYPE_CHECKED_HOOK(CSYM_W(record,CSYM_TYPE));
                    if(size==0) {
                        DIAG_NAME_BUFFER=0;
                        REPORT_ERROR(MSG_SIZE_UNKNOWN_ZERO,NAME_TEXT_COPY(CSYM_W(record,CSYM_NAME)));
                    } else RESERVE_BYTES_HOOK(size);
                }
            }
        }
    }
}

extern unsigned int STRING_POOL_SEG;
extern void far pascal INIT_LEXER_STATE(void);
extern void far pascal INIT_PCH_STATE(void);
extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
extern unsigned int far pascal OPEN_SOURCE_FILE(char far *);
extern void far pascal RECORD_SOURCE_NAME(void);
extern void far pascal DEFINE_COMMAND_LINE_MACROS(void);
/* BEGIN_SOURCE_FILE: prepares a C compile of the file name: resets error state
   (NO_ERRORS_YET=1 means no error yet), initialises the tables, the lexer and the
   precompiled-header state, copies the name into the string pool as CURRENT_FILE_NAME,
   opens the file (a fatal error if it cannot be opened), records its name for the
   dependency list and defines the -D macros from the command line. */
static void near pascal BEGIN_SOURCE_FILE(char far *name)
{
#ifdef IDE
    char far *text;
    char far *macro;
    char far *end;
    COMPILER_USE=1;
    SHOW_FILE_IN_MESSAGES(name);
#endif
    NO_ERRORS_YET=1;
    C_UNNAMED_GLOBAL_LIST=0;
    INIT_COMPILER_TABLES();
    INIT_LEXER_STATE();
#ifndef TC101
    INIT_PCH_STATE();
#endif
    CURRENT_FILE_NAME=POOL_ALLOC(&STRING_POOL_SEG,STRING_LENGTH(name)+1);
#ifdef IDE
    CURRENT_FILE_POOL=&STRING_POOL_SEG;
#endif
    STRING_COPY((char far *)MK_FP(STRING_POOL_SEG,CURRENT_FILE_NAME),name);
    SOURCE_FILE_LIST=0;
    if(!OPEN_SOURCE_FILE(name))
        REPORT_FATAL(MSG_UNABLE_OPEN_INPUT_FILE,name);
    SESSION_PHASE=1;
    RECORD_SOURCE_NAME();
#ifdef IDE
    /* As in INITPOOL.C: no -D options but the text of the "Defines" box: name=value;name=value ...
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
        end=TOKEN_TEXT_BUFFER+100;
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
        while(end>TOKEN_TEXT_BUFFER+100 && end[-1]==' ')
            --end;
        *end=0xFB;
        ++end;
        *end=0;
        end=TOKEN_TEXT_BUFFER+100;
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


extern unsigned int CODE_SEGMENT_ID;
extern unsigned char  NEAR_HELPER_CALLS,OPTION_WINDOWS_MODE;
extern unsigned int (far pascal *MODE_HOOK)(unsigned int);
extern void (far pascal *EMIT_DEPENDENCY_HOOK)(char far *);
extern void far pascal INIT_SEGMENT_NAMES(char far *);
extern unsigned int far pascal BUILD_FUNCTION_TYPE(unsigned int,unsigned int,unsigned char,signed char);
extern unsigned int far pascal NEW_FUNCTION_TYPE(unsigned int,unsigned int,unsigned char,int);
extern unsigned int far pascal BCC_SYMBOL_CREATE(char far *,unsigned int);
extern unsigned int far pascal DECLARE_SYMBOL(unsigned int,unsigned int,unsigned char,unsigned int,unsigned int,unsigned int,unsigned int);
extern void far pascal INIT_BACKEND(char far *);
extern unsigned int far pascal DEFINE_SEGMENT(unsigned int,unsigned int,unsigned int,unsigned int);
/* C_BEGIN_OUTPUT: starts the back end once per compile (no-op when SESSION_PHASE is
   already 2). Builds the types the C parser needs later (IMPLICIT_FUNCTION_TYPE for
   calls to undeclared functions, C_HELPER_FUNC_TYPE for run-time helpers), declares the
   internal symbol for string literals (C_STRING_LITERAL_SYMBOL, named STR_S),
   initialises the back end with the source file name, defines the code, data and BSS
   segments (BSS shares the data segment unless BSS_SEGMENT_SEPARATE), emits one
   dependency record per source file seen so far, and creates the name "main"
   (MAIN_SYMBOL) so the parser can recognise it. */
void far pascal C_BEGIN_OUTPUT(void)
{
    register unsigned int entry;
    if(SESSION_PHASE==2)
        return;
    BACKEND_MODE3_TYPE=MODE_HOOK(TK_SHORT);
    STRING_COPY(BCC_DEBUG_NAME,(char far *)MK_FP(STRING_POOL_SEG,SOURCE_FILE_LIST+STRPOOL_SRCLIST_NAME));
    INIT_SEGMENT_NAMES(BCC_DEBUG_NAME);
    BACKEND_OUTPUT_BEGUN_FLAG=1;
    IMPLICIT_FUNCTION_TYPE=BUILD_FUNCTION_TYPE(PLAIN_INT_TYPE,0,0,FUNCF_NO_PROTOTYPE);
    C_HELPER_FUNC_TYPE=NEW_FUNCTION_TYPE(PLAIN_INT_TYPE,0,CC_PASCAL,NEAR_HELPER_CALLS?FUNCF_NEAR:FUNCF_FAR);
    RTL_MEMSET(MK_FP(SCOPE_POOL_SEG,C_FUNCTION_SCOPE),0,8);
    C_STRING_LITERAL_SYMBOL=DECLARE_SYMBOL(BCC_SYMBOL_CREATE(STR_S,0),C_FUNCTION_SCOPE,0,SC_STATIC,PLAIN_INT_TYPE,0,CFLAG_USED|CFLAG_ASSIGNED|CFLAG_HAS_DEFINITION|CFLAG_NEAR);
    SESSION_PHASE=2;
    STRING_COPY(BCC_DEBUG_NAME,(char far *)MK_FP(STRING_POOL_SEG,SOURCE_FILE_LIST+STRPOOL_SRCLIST_NAME));
    INIT_BACKEND(BCC_DEBUG_NAME);
    DEFAULT_CODE_SEGMENT_ID=CODE_SEGMENT_ID=DEFINE_SEGMENT(
#ifdef TC101
        1,
#else
        OPTION_WINDOWS_MODE?2:1,
#endif
        CODE_SEGMENT_NAME,CODE_GROUP_NAME,CODE_CLASS_NAME);
    DATA_SEGMENT_ID=DEFINE_SEGMENT(2,DATA_SEGMENT_NAME,DATA_GROUP_NAME,DATA_CLASS_NAME);
    CSYM_W(C_STRING_LITERAL_SYMBOL,CSYM_SEGMENT)=DATA_SEGMENT_ID;
    if(BSS_SEGMENT_SEPARATE)
        BSS_SEGMENT_ID=DEFINE_SEGMENT(2,BSS_SEGMENT_NAME,BSS_GROUP_NAME,BSS_CLASS_NAME);
    else
        BSS_SEGMENT_ID=DATA_SEGMENT_ID;
    for(entry=SOURCE_FILE_LIST;entry;entry=FAR_W(STRING_POOL_SEG,entry,STRPOOL_CHAR)) {
        STRING_COPY(BCC_DEBUG_NAME,(char far *)MK_FP(STRING_POOL_SEG,entry+STRPOOL_SRCLIST_NAME));
        EMIT_DEPENDENCY_HOOK(BCC_DEBUG_NAME);
    }
    MAIN_SYMBOL=BCC_SYMBOL_CREATE(STR_MAIN,TOK_IDENT);
}


struct PoolBank { unsigned int segment,capacity,used,free_list; };
struct Keyword { unsigned int token; char near *text; };
struct KeywordGroup { struct Keyword far *entries; int count; };
struct PseudoRegister {
    char near *name;
    unsigned int flags;
    signed char type;
    unsigned char reserved[2];
};
struct Intrinsic {
    char near *name;
    signed char result;
    unsigned char reserved3;
    signed char count;
    unsigned char reserved5;
    signed char parameters[4];
};
extern unsigned int EXPR_POOL_SEG; extern unsigned int SRCFILE_POOL_SEG;
extern unsigned int DIAGNOSTIC_COUNT; extern unsigned int ERROR_COUNT;
extern unsigned int LOOP_BLOCK_WEIGHT;
extern char far *FUNCTION_NAME_TEXT;
extern signed char  LANGUAGE_MODE,OPTION_MEMORY_MODEL;
extern unsigned char UNSIGNED_CHAR;
extern struct PoolBank near  TEXT_BANKS[];
extern struct KeywordGroup near  KEYWORD_GROUPS[];
extern struct PseudoRegister near  PSEUDO_REGISTER_TABLE[];
extern struct Intrinsic  INTRINSIC_TABLE[];
extern void far pascal SET_DEFAULT_OWNER_TAG(unsigned char);
extern unsigned int far pascal POOL_INIT(unsigned int far *,unsigned int);
extern void far pascal RESET_WARNINGS_TO_DEFAULT(void);
extern void far pascal CLEAR_BACKEND_STATE(void);
extern void far pascal INIT_LEXER_POOLS(void);
#define BANK(name) (*(struct PoolBank near *)&(name))
#ifdef TC101
#define TYPE_IMAGE_SIZE (13*C_TYPE_BYTES)   /* the basic types */
#define C_TYPE_BYTES (10+2*WORD_PAD)
#ifdef IDE
#define TOKEN_BUFFER_SIZE 0x1083
#else
#define TOKEN_BUFFER_SIZE 0x1086
#endif
#else
#define TYPE_IMAGE_SIZE 0x82
#define TOKEN_BUFFER_SIZE 0x1083
#endif
/* INIT_COMPILER_TABLES: clears and initialises everything the C front end keeps per
   compile:
   the name hash table, the option set (SET_DEFAULT_OWNER_TAG), every record pool
   (types start from the fixed INITIAL_TYPE_POOL_IMAGE of 0x82 bytes holding
   the basic types), the pseudo-register symbols (_AX, _BX ... from
   PSEUDO_REGISTER_TABLE, which are not defined in strict ANSI mode, LANGUAGE_MODE
   nonzero), the intrinsic functions from INTRINSIC_TABLE (pointer-typed
   parameters and results become near or far pointers by memory model),
   error counters, warnings, the global and function scopes, the include
   search path buffer and the keyword names: keyword groups from
   LANGUAGE_MODE up to 3 are entered, so stricter modes skip the Borland
   extension keywords.  LANGUAGE_MODE is probably the
   language-level option (-A and similar). */
static void near pascal INIT_COMPILER_TABLES(void)
{
    int index;
    int number;
    struct Keyword far *words;
    struct Intrinsic far *entry;
    struct PseudoRegister near *token;
    unsigned int symbol;
    unsigned int record;
    int extended;
    RTL_MEMSET(NAME_HASH_TABLE,0,2048);
    SET_DEFAULT_OWNER_TAG((unsigned char)SESSION_OWNER_TAG);
    BANK(TYPE_POOL).used=BANK(TYPE_POOL).capacity=TYPE_IMAGE_SIZE;
    BANK(TYPE_POOL).free_list=0;
    POOL_INIT(&BANK(TYPE_POOL).segment,TYPE_IMAGE_SIZE);
    BANK(DECLARATOR_NODE_POOL_SEG).used=BANK(DECLARATOR_NODE_POOL_SEG).capacity=2;
    BANK(DECLARATOR_NODE_POOL_SEG).free_list=0;
    POOL_INIT(&BANK(DECLARATOR_NODE_POOL_SEG).segment,2);
    RTL_MEMMOVE(MK_FP(TYPE_POOL,0),(void far *)INITIAL_TYPE_POOL_IMAGE,TYPE_IMAGE_SIZE);
    BANK(CSYM_POOL_SEG).used=BANK(CSYM_POOL_SEG).capacity=2;
    BANK(CSYM_POOL_SEG).free_list=0;
    POOL_INIT(&BANK(CSYM_POOL_SEG).segment,2);
    BANK(MEMBER_SEGMENT).used=BANK(MEMBER_SEGMENT).capacity=2;
    BANK(MEMBER_SEGMENT).free_list=0;
    POOL_INIT(&BANK(MEMBER_SEGMENT).segment,2);
    BANK(SCOPE_POOL_SEG).used=BANK(SCOPE_POOL_SEG).capacity=2;
    BANK(SCOPE_POOL_SEG).free_list=0;
    POOL_INIT(&BANK(SCOPE_POOL_SEG).segment,2);
    BANK(NAME_POOL_SEG).used=BANK(NAME_POOL_SEG).capacity=2;
    BANK(NAME_POOL_SEG).free_list=0;
    POOL_INIT(&BANK(NAME_POOL_SEG).segment,2);
    BANK(HASH_CHAIN_LINK_SEG).used=BANK(HASH_CHAIN_LINK_SEG).capacity=2;
    BANK(HASH_CHAIN_LINK_SEG).free_list=0;
    POOL_INIT(&BANK(HASH_CHAIN_LINK_SEG).segment,2);
#ifndef TC101
    BANK(POOL_HASH).used=BANK(POOL_HASH).capacity=1;
    BANK(POOL_HASH).free_list=0;
    POOL_INIT(&BANK(POOL_HASH).segment,1);
#endif
    /* Documented exception (undefined behaviour in standard C, predictable in BC): the
       macro sets CURRENT_BANK_INDEX on every use of the bank, so it is stored four
       times. */
#define CURRENT_BANK(i) TEXT_BANKS[CURRENT_BANK_INDEX=(i)]
    CURRENT_BANK(0).used=CURRENT_BANK(0).capacity=1;
    CURRENT_BANK(0).free_list=0;
    POOL_INIT(&CURRENT_BANK(0).segment,1);
#undef CURRENT_BANK
    BANK(C_PARAM_POOL_SEG).used=BANK(C_PARAM_POOL_SEG).capacity=2;
    BANK(C_PARAM_POOL_SEG).free_list=0;
    POOL_INIT(&BANK(C_PARAM_POOL_SEG).segment,2);
    BANK(EXPR_POOL_SEG).used=BANK(EXPR_POOL_SEG).capacity=2;
    BANK(EXPR_POOL_SEG).free_list=0;
    POOL_INIT(&BANK(EXPR_POOL_SEG).segment,2);
    BANK(STRING_POOL_SEG).used=BANK(STRING_POOL_SEG).capacity=1;
    BANK(STRING_POOL_SEG).free_list=0;
    POOL_INIT(&BANK(STRING_POOL_SEG).segment,1);
    BANK(SRCFILE_POOL_SEG).used=BANK(SRCFILE_POOL_SEG).capacity=2;
    BANK(SRCFILE_POOL_SEG).free_list=0;
    POOL_INIT(&BANK(SRCFILE_POOL_SEG).segment,2);
    /* Pseudo-register symbols: CSYM_OFFSET holds the register number; 10 and 11 are _BP
       and _SP, remembered because the code generator treats them specially. */
    if(!LANGUAGE_MODE) {
        for(token=PSEUDO_REGISTER_TABLE;token->name;token++) {
            symbol=BCC_SYMBOL_CREATE(token->name,0);
            record=DECLARE_SYMBOL(symbol,C_GLOBAL_SCOPE,0,SC_PSEUDO_REG,MODE_HOOK(token->type),0,0);
            CSYM_W(record,CSYM_OFFSET)=token->flags;
            if(CSYM_W(record,CSYM_OFFSET)==10) PSEUDO_REG_BP_SYMBOL=record;
            else if(CSYM_W(record,CSYM_OFFSET)==11) PSEUDO_REG_SP_SYMBOL=record;
        }
    }
    /* Intrinsics: memory models from 3 up (probably compact, large, huge) have far data
       pointers, so pointer parameters become kind TK_FAR_PTR (TK_FAR_PTR) instead of 13
       (TK_NEAR_PTR). */
    extended=OPTION_MEMORY_MODEL>=MM_COMPACT;
    for(entry=INTRINSIC_TABLE,number=0;entry->name;entry++,number++) {
        for(index=0;index<entry->count;index++) {
            if(EXPR_FLAGS[(int)entry->parameters[index]]&POINTER_KIND)
                entry->parameters[index]=extended?TK_FAR_PTR:TK_NEAR_PTR;
        }
        record=DECLARE_SYMBOL(BCC_SYMBOL_CREATE(entry->name,0),C_GLOBAL_SCOPE,0,SC_INTRINSIC,0,0,0);
        if(EXPR_FLAGS[(int)entry->result]&POINTER_KIND)
            entry->result=extended?TK_FAR_PTR:TK_NEAR_PTR;
        CSYM_W(record,CSYM_OFFSET)=number;
    }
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
    C_GLOBAL_SCOPE=POOL_ALLOC(&BANK(SCOPE_POOL_SEG).segment,8);
    RTL_MEMSET(MK_FP(SCOPE_POOL_SEG,C_GLOBAL_SCOPE),0,8);
    C_FUNCTION_SCOPE=POOL_ALLOC(&BANK(SCOPE_POOL_SEG).segment,8);
    C_FUNC_DEF_SET_ONLY_FLAG=1;
    RTL_MEMSET(TOKEN_TEXT_BUFFER,0,TOKEN_BUFFER_SIZE);
    C_DECL_SCOPE=C_GLOBAL_SCOPE;
    GLOBAL_SCOPE=C_GLOBAL_SCOPE;
    CURRENT_SCOPE=GLOBAL_SCOPE;
    LOOP_BLOCK_WEIGHT=1;
    COMPILER_TABLES_INIT_FLAG=1;
    for(index=LANGUAGE_MODE;index<=3;++index) {
        words=KEYWORD_GROUPS[index].entries;
        for(number=KEYWORD_GROUPS[index].count;number;words++,number--)
            TOKEN_NAMES[words->token]=BCC_SYMBOL_CREATE(words->text,words->token);
    }
    PLAIN_INT_TYPE=MODE_HOOK(TK_INT);
    STRING_CHAR_TYPE=MODE_HOOK(UNSIGNED_CHAR?TK_UCHAR:TK_CHAR);
}
#undef BANK
