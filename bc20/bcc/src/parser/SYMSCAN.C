/* target: ovr078_C22UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: end-of-file symbol scan: undefined, unused, zero-size symbols. Entry points:
   CHECK_FILE_SYMBOLS. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: runs once at the end of a compilation unit, after the whole
   file has been parsed.  It walks every symbol reachable from the name
   hash table (NAME_HASH_TABLE, 1024 buckets; each bucket is a chain of
   name nodes in HASH_CHAIN_LINK_SEG, and each name node in NAME_POOL_SEG
   heads a list of symbols in SYMBOL_POOL_SEG that share the name).  For
   each symbol it:
     - reports a structure tag that was used but never defined (C only);
     - reports static functions or data declared but never used, and
       extern references to undefined functions;
     - for tentative definitions (data declared without an initializer)
       actually reserves the storage now: in the BSS segment, a far
       segment, or huge data segments, through the output hooks;
     - reports objects whose size is still unknown or zero.
   The S/SB/T/TB macros read words and bytes of symbol and type records at
   raw offsets (offset 4 of a symbol is its type, offset 8 probably its
   definition or initializer; offset 0 of a type is its kind).
   The real work is in the near helper; CHECK_FILE_SYMBOLS is only the far
   entry point the driver calls. */
#include <dos.h>
#include "SYMSCAN.H"
#include "MSG.H"
#include "POOL.H"
#include "SYMCLASS.H"
#define S(n,o) AT_W(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define SB(n,o) (*(unsigned char far *)MK_FP(SYMBOL_POOL_SEG,(unsigned int)(n)+(o)))
#define T(n,o) AT_W(TYPE_POOL,(unsigned int)(n)+(o))
#define TB(n,o) (*(unsigned char far *)MK_FP(TYPE_POOL,(unsigned int)(n)+(o)))

/* SCAN_FILE_SYMBOLS: goes through all symbols of the name hash table; see the overview. */
static void near pascal SCAN_FILE_SYMBOLS(void)
{
    int bucket;
    unsigned int chain;
    unsigned int flags;
    unsigned int size;
    register unsigned int symbol;
    register unsigned int prepared;
    for(bucket=0;bucket<1024;++bucket) {
        for(chain=NAME_HASH_TABLE[bucket];chain;chain=AT_W(HASH_CHAIN_LINK_SEG,chain)) {
            for(symbol=AT_W(NAME_POOL_SEG,chain);symbol;symbol=S(symbol,SYM_NEXT)) {
                /* Name-space kind 2 is a structure tag.  In C, a struct whose
                   size is still 0 was never defined.  A tag ends the walk of
                   this name's symbol list. */
                if((SB(symbol,SYM_STORAGE_CLASS)&7)==SK_TAG) {
                    if(!CPP_MODE && (EXPR_FLAGS[T(S(symbol,SYM_TYPE),TYPE_KIND)]&TAG_KIND) &&
                       !TYPE_SIZE(S(symbol,SYM_TYPE)))
                        REPORT_DIAGNOSTIC(MSG_UNDEFINED_STRUCTURE_383,SYMBOL_NAME_TEXT(symbol),0L);
                    break;
                }
                flags=SB(symbol,SYM_FLAGS);
                /* Dispatch on the storage class (bits 3-7; DECLARE_IN_SCOPE in
                   EXTDECL.C assigns them): 2 extern, which reserves no
                   storage and only clears prepared flag 0x80 when the type
                   has no size; 3 file static and 4 block static, which can
                   be reported unused; 1 a global definition.  Cases 3 and
                   4 fall through into case 1 on purpose. */
                switch(SB(symbol,SYM_STORAGE_CLASS)>>3) {
                case SC_EXTERN:
                    if(S(symbol,SYM_STORAGE))
                        break;
                    prepared=PREPARE_SYMBOL(symbol);
                    if((GET_PREPARED_FLAGS(prepared)&0x80) && !TYPE_SIZE(S(symbol,SYM_TYPE)))
                        CLEAR_PREPARED_FLAGS(prepared,0x80);
                    break;
                case SC_STATIC:
                case SC_BLOCK_STATIC:
                    /* Never used , no errors so far (NO_ERRORS_YET), and not a C++
                       inline function. */
                    if(!(flags&SFLAG_USED) && NO_ERRORS_YET &&
                       !(CPP_MODE && (SB(symbol,SYM_INLINE_ACCESS)&3)==1))
                        REPORT_DIAGNOSTIC(MSG_DECLARED_BUT_NEVER,SYMBOL_NAME_TEXT(symbol),0L);
                case SC_GLOBAL:
                    /* Initialised: storage already emitted. */
                    if(flags&1)
                        break;
                    prepared=PREPARE_SYMBOL(symbol);
                    /* A function (TK_FUNCTION) that is used but has no body. */
                    if(T(S(symbol,SYM_TYPE),TYPE_KIND)==TK_FUNCTION) {
                        if(flags&SFLAG_USED)
                            REPORT_DIAGNOSTIC(MSG_UNDEFINED_SYMBOL,SYMBOL_NAME_TEXT(symbol),0L);
                        break;
                    }
                    /* A far array (TYPEF_FAR_ARRAY) gets its own data segments through
                       DEFINE_HUGE_DATA_SEGMENTS. */
                    if(T(S(symbol,SYM_TYPE),TYPE_KIND)==TK_ARRAY && (TB(S(symbol,SYM_TYPE),TYPE_ATTRS)&TYPEF_FAR_ARRAY)) {
                        SET_SYMBOL_SEGMENT_HOOK(prepared,DEFINE_HUGE_DATA_SEGMENTS(S(symbol,SYM_TYPE)));
                        EMIT_HUGE_DATA(symbol);
                        break;
                    }
                    /* Otherwise it is a tentative definition: choose a segment
                       (far data if attribute 0x80, else BSS), align, place the
                       label and reserve its size in bytes. */
                    if(GET_SYMBOL_SEGMENT_HOOK(prepared)==0xFFFF) {
                        if(TB(S(symbol,SYM_TYPE),TYPE_ATTRS)&0x80)
                            SET_SYMBOL_SEGMENT_HOOK(prepared,DEFINE_FAR_SEGMENT());
                        else
                            SET_SYMBOL_SEGMENT_HOOK(prepared,BSS_SEGMENT_ID);
                    }
                    STREAM_HOOK(GET_SYMBOL_SEGMENT_HOOK(prepared));
                    ALIGN_OUTPUT_HOOK(TYPE_ALIGNMENT_HOOK(S(symbol,SYM_TYPE)));
                    DEFINE_SYMBOL_HERE_HOOK(prepared);
                    size=(unsigned int)SIZE_OF_TYPE_CHECKED_HOOK(S(symbol,SYM_TYPE));
                    if(!size)
                        REPORT_DIAGNOSTIC(MSG_SIZE_UNKNOWN_ZERO,SYMBOL_NAME_TEXT(symbol),0L);
                    else
                        RESERVE_BYTES_HOOK(size);
                }
            }
        }
    }
}

/* CHECK_FILE_SYMBOLS: the entry point: only calls SCAN_FILE_SYMBOLS. */
void far pascal CHECK_FILE_SYMBOLS(void)
{
    SCAN_FILE_SYMBOLS();
}
