/* target: INITPOOL */
/* opts: -mm -G- -O -Z -p */
/* The same file as bcc's src/driver/INITPOOL.C. "CPP.EXE:" marks what is different. */
/* Role: start and end of preprocessing one file: pools, keywords, opening the source and
   the output. Entry points: BEGIN_SESSION, CPP_END_COMPILE, CPP_BEGIN_OUTPUT. */
#include <dos.h>
#include "INITPOOL.H"
#include "MSG.H"

/* Overview: start and end of preprocessing one file (a "session"), used by
   COMPILE_ONE_FILE (OPTIONS.C).
   BEGIN_SESSION opens the source file and runs the preprocessor's output loop
   (WRITE_PREPROCESSED_TOKENS, TOKADV.C). Opening the source (OPEN_SESSION_SOURCE) first
   resets the front end: INIT_POOLS_AND_KEYWORDS sets up the symbol, name, hash,
   expression and string pools and enters every keyword into the name table
   (TOKEN_NAMES[token] = its name record), and the lexer state is reset.
   SESSION_PHASE tracks the session: 0 none, 1 source open, 2 output started.
   CPP_BEGIN_OUTPUT is the switch from 1 to 2 (the name is BCC's: there it started the
   code generator). In CPP.EXE it only calls INIT_SEGMENT_NAMES (SEGNAMES.C), which
   defines the predefined macros and creates the .i output file.
   CPP_END_COMPILE records the free-memory low-water mark, closes the output file and frees
   everything allocated under the session's owner tag (SESSION_OWNER_TAG).
   BCC's BEGIN_SESSION also reserved memory for its overlays and installed the back-end
   hook table; CPP.EXE has neither. */
/* Preprocesses the source file name. */
/* CPP.EXE: no memory reserve and no back-end hook table. CPP.EXE's BEGIN_SESSION
   is only the two calls: OPEN_SESSION_SOURCE (near call) and, instead of
   PARSE_EXTERNAL_DECLARATIONS, the preprocessor's token loop,
   WRITE_PREPROCESSED_TOKENS (TOKADV.C); it reads CURRENT_TOKEN until 0 and writes each
   token through RFILEIO. */
extern void far pascal WRITE_PREPROCESSED_TOKENS(void);
void far pascal BEGIN_SESSION(char far *name)   /* Opens the source file name and writes all of its preprocessed tokens to the output. */
{
    OPEN_SESSION_SOURCE(name);
    WRITE_PREPROCESSED_TOKENS();
}
/* status: nonzero when the compile failed (in BCC passed to SHUT_DOWN_BACKEND, which
   then deletes the output file; unused here). "elapsed" is really the free heap left now; MIN_FREE_HEAP
   keeps the lowest value seen, printed at the end as "Available memory". The calls
   through casts to FREE_TAG_NODES and FREE_OWNER_TAG are the same functions; the casts
   only give the prototype this unit needs. */
/* CPP.EXE: elapsed is HEAP_SPACE_BELOW_LIMIT() itself (no HEAP_RESERVE_BYTES), and
   instead of SHUT_DOWN_BACKEND(status) under SESSION_PHASE==2 the output file is closed
   unconditionally (CLOSE_OUTPUT_FILE); status is unused. */
void far pascal CPP_END_COMPILE(unsigned int status)
{
    long elapsed;
    elapsed=HEAP_SPACE_BELOW_LIMIT();
    if(MIN_FREE_HEAP>elapsed)
        MIN_FREE_HEAP=elapsed;
    CLOSE_OUTPUT_FILE();
    ((void (far pascal *)(unsigned int))FREE_TAG_NODES)(SESSION_OWNER_TAG);
    ((void (far pascal *)(unsigned int))FREE_OWNER_TAG)(SESSION_OWNER_TAG);
    RESTORE_MALLOC_POOL_MARK();
}
/* Resets the front end and opens name as the main source file (fatal if it cannot be
   opened). CURRENT_FILE_NAME becomes a copy of name in the string pool. Then the name is
   added to the source-file list and the -D macros are defined. */
/* CPP.EXE: no CODE_SEGMENT_ID, OBJ_EXTERN_INDEX or INIT_PCH_STATE (0x5DBC goes
   from the INIT_POOLS_AND_KEYWORDS call straight to INIT_LEXER_STATE and then to the
   string pool). */
static void near pascal OPEN_SESSION_SOURCE(char far *name)
{
#if defined(TC101) && !defined(TC100)
    CODE_SEGMENT_ID=0;          /* as BCC does; nothing in CPP.EXE reads it, and only 1.01 has it */
#endif
    INIT_POOLS_AND_KEYWORDS();
    INIT_LEXER_STATE();
    CURRENT_FILE_NAME=POOL_ALLOC(&STRING_POOL_SEG.segment,STRING_LENGTH(name)+1);
    STRING_COPY((char far *)MK_FP(STRING_POOL_SEG.segment,CURRENT_FILE_NAME),name);
    SOURCE_FILE_LIST=0;
    if(!OPEN_SOURCE_FILE(name))
        REPORT_FATAL(MSG_UNABLE_OPEN_INPUT_FILE,name);
    SESSION_PHASE=1;
    RECORD_SOURCE_NAME();
    DEFINE_COMMAND_LINE_MACROS();
}
/* Enters SESSION_PHASE 2 (does nothing if already there). BCC_DEBUG_NAME receives the
   main source file name (first entry of SOURCE_FILE_LIST; +2 skips the link word) and is
   used as the module name. */
/* CPP.EXE: reduced to the phase switch and one call. After STRING_COPY of the
   main file name into BCC_DEBUG_NAME, CPP.EXE calls only
   INIT_SEGMENT_NAMES (SEGNAMES.C). No INIT_BACKEND, segment definitions or dependency list. */
void far pascal CPP_BEGIN_OUTPUT(void)
{
    if(SESSION_PHASE==2)
        return;
    SESSION_PHASE=2;
    STRING_COPY(BCC_DEBUG_NAME,(char far *)MK_FP(STRING_POOL_SEG.segment,SOURCE_FILE_LIST+2));
    INIT_SEGMENT_NAMES(BCC_DEBUG_NAME);
}
/* Fresh front-end state for a file: clears the 1024-entry name hash table, makes
   SESSION_OWNER_TAG the heap's default owner tag (SET_DEFAULT_OWNER_TAG), sets up seven pools,
   resets the error counts and warnings, and clears TOKEN_TEXT_BUFFER together with the
   globals that follow it (0x1083 bytes in all; 0x1086 in 1.01).
   Each PoolBank is a pool descriptor: segment, growth step ("capacity"), unit ("used",
   set to the same value) and an extra word cleared to 0; POOL_INIT allocates the first
   segment. The writes through TEXT_BANKS[CURRENT_BANK_INDEX=0] set CURRENT_BANK_INDEX to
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
    SCOPE_POOL_SEG.extra=0;
    POOL_INIT(&SCOPE_POOL_SEG.segment,2);
    NAME_POOL_SEG.used=NAME_POOL_SEG.capacity=2;
    NAME_POOL_SEG.extra=0;
    POOL_INIT(&NAME_POOL_SEG.segment,2);
    HASH_CHAIN_LINK_SEG.used=HASH_CHAIN_LINK_SEG.capacity=2;
    HASH_CHAIN_LINK_SEG.extra=0;
    POOL_INIT(&HASH_CHAIN_LINK_SEG.segment,2);
    EXPR_POOL_SEG.used=EXPR_POOL_SEG.capacity=2;
    EXPR_POOL_SEG.extra=0;
    POOL_INIT(&EXPR_POOL_SEG.segment,2);
    STRING_POOL_SEG.used=STRING_POOL_SEG.capacity=1;
    STRING_POOL_SEG.extra=0;
    POOL_INIT(&STRING_POOL_SEG.segment,1);
    /* CPP.EXE: no POOL_HASH pool (seven POOL_INIT calls, not eight). */
    TEXT_BANKS[CURRENT_BANK_INDEX=0].used=TEXT_BANKS[CURRENT_BANK_INDEX=0].capacity=1;
    TEXT_BANKS[CURRENT_BANK_INDEX=0].extra=0;
    POOL_INIT(&TEXT_BANKS[CURRENT_BANK_INDEX=0].segment,1);
    SRCFILE_POOL_SEG.used=SRCFILE_POOL_SEG.capacity=2;
    SRCFILE_POOL_SEG.extra=0;
    POOL_INIT(&SRCFILE_POOL_SEG.segment,2);
    FUNCTION_NAME_TEXT=0;
    ERROR_COUNT=DIAGNOSTIC_COUNT=0;
    RESET_WARNINGS_TO_DEFAULT();
    /* CPP.EXE: no CLEAR_BACKEND_STATE. */
    INIT_LEXER_POOLS();
#ifdef TC100
    RTL_MEMSET(TOKEN_TEXT_BUFFER,0,0x1082);
#elif defined(TC101)
    RTL_MEMSET(TOKEN_TEXT_BUFFER,0,0x1086);
#else
    RTL_MEMSET(TOKEN_TEXT_BUFFER,0,0x1083);
#endif
    /* Enter keywords into the name table, group by group. LANGUAGE_MODE (the
       language-mode switch: 0 Borland, 1 ANSI, and so on, set by -A) is the first
       group used, so stricter modes skip the leading groups of extension keywords
       (probably near, far, asm and the like). Group 5 is used only for C++
       (OPTION_FLAGS bit 0), probably the C++ keywords. */
    extended=(OPTION_FLAGS&1)!=0;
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
