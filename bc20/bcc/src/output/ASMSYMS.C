/* target: ovr114_C56UNIT */
/* opts: -mm -G- -O -Z -p -Y */
/* Role: assembly text output (-S): end-of-module symbol declarations (EXTRN, PUBLIC, COMM,
   EQU), ?debug hex records and symbol name text. Entry points: CPP_WRITE_DEBUG_BYTES, CPP_WRITE_ASM_EXTERNALS,
   CPP_PUT_SYMBOL_NAME. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the C++ front end's twin of ASMEXTRN.C. When BCC writes assembly text (-S,
   or -B for TASM), these write the end-of-module declarations and the symbol spellings,
   reading the C++ symbol records (SYMBOL_POOL_SEG) where ASMEXTRN.C reads the C ones.
   - CPP_WRITE_DEBUG_BYTES writes a debug record as "?debug C xx,xx,..." lines (the same code as
     C_WRITE_DEBUG_BYTES).
   - CPP_WRITE_ASM_EXTERNALS walks every prepared storage record (GET_PREPARED_SYMBOL,
     10 bytes apart) and DUMP_ONE writes extrn, COMM, public, publicdll and equ lines
     for it; with -v DUMP_FINISH then writes the Turbo Debugger header and one "?debug
     F" line per function.
   - CPP_PUT_SYMBOL_NAME writes the assembly spelling of a symbol: the mangled name for C++
     names, the upper-case name for pascal ones, "_name" under -u, "d@+n"/"b@+n" for
     static data addressed from the data or BSS base labels.
   The storage class (SC_) is SYM_STORAGE_CLASS >> 3; the flags of a prepared symbol are
   the PREPF_ bits. The string name ASM_TEXT_EQU_STATIC misleads: it is "\tequ\ts@+" (an
   offset in the string-literal block s@, not the stack). STR_BSS_BASE_LABEL is "b@",
   the BSS base label. */
#include "VERSION.H"
#include "ASMSYMS.H"
#ifdef TC101       /* 1.01 has the texts of a communal declaration here */
extern char near ASM_TEXT_COMM[],ASM_TEXT_FAR_COMMA[],ASM_TEXT_NEAR_COMMA[];
#endif
#include "KIND.H"
#include "SYMCLASS.H"
#include "POOL.H"
#include "OMF.H"

#define W(seg,record,field) (*(RecordWord far *)MK_FP((seg),(record)+(field)))
#define B(seg,record,field) (*(RecordByte far *)MK_FP((seg),(record)+(field)))
#define NW(record,field) W(SYMBOL_POOL_SEG,record,field)
#define NB(record,field) B(SYMBOL_POOL_SEG,record,field)
#define PREDICATE_NODE(record) ((struct SymbolRecordView far *)MK_FP(SYMBOL_POOL_SEG,(record)))
#define TW(record,field) W(TYPE_POOL,record,field)
#define TB(record,field) B(TYPE_POOL,record,field)
#define MW(record,field) W(MEMBER_SEGMENT,record,field)
#define MB(record,field) B(MEMBER_SEGMENT,record,field)
/* A name record holds a near pointer to the word with its string segment. */
#define NAME_TEXT(record) ((char far *)MK_FP(*((RecordWord near *)W(NAME_POOL_SEG,record,4)),W(NAME_POOL_SEG,record,2)))

/* NEEDS_CPP_MANGLING: returns nonzero when symbol node gets a C++ mangled name: in C++
   mode, a class member or a function with C++ linkage (SYM_LINKAGE is 1). */
static int near pascal NEEDS_CPP_MANGLING(register unsigned int node)
{
    return CPP_MODE &&
        ((PREDICATE_NODE(node)->flags&SFLAG_MEMBER) ||
         (TW(PREDICATE_NODE(node)->type,TYPE_KIND)==TK_FUNCTION &&
#ifdef TC101       /* 1.01's symbol record has the predicate value at offset 10h */
          NW(node,0x10)==1));
#else
          PREDICATE_NODE(node)->predicate_value==1));
#endif
}

/* CPP_WRITE_DEBUG_BYTES: writes the current object record buffer (skipping its first
   byte) as hex values after "\t?debug\tC ", 20 per line, continuing with
   "+\r\n\t?debug\tC ". count is the record length; the first byte (the COMENT
   attribute) is skipped, so count - 1 bytes are written. DEBUG_STATE is -1 while
   writing unless the comment class is E6h. */
void far pascal CPP_WRITE_DEBUG_BYTES(int count)
{
    int saved;
    register char near *p;
    register int printed;
    saved=DEBUG_STATE;
    p=OBJ_RECORD_BUFFER()+1;
    if(*p!=(char)0xE6) DEBUG_STATE=-1;
    PUT_CODE_STRING(DEBUG_PREFIX);
    printed=0;
    for(;;) {
        EMIT_HEX_BYTE(*p);
        ++printed;
        ++p;
        --count;
        if(count<=1) break;
        if(printed>=20) {
            PUT_CODE_STRING(DEBUG_MORE);
            printed=0;
        }
    }
    PUT_CODE_STRING(DEBUG_SUFFIX);
    DEBUG_STATE=saved;
}

/* DUMP_ONE: writes the declarations for one public, external or static symbol that has
   storage and is used or communal: "extrn name:type" (or a COMM line with element size
   and count for arrays) for externals; "public name" or "publicdll name" (PREPF_EXPORT)
   for publics, which then fall into the case of statics; "name equ s@+n" for a
   non-function in segment 0; and, for a defined symbol whose public spelling differs
   from its plain name (pascal name with lower case, or -u on a non-mangled name),
   "public-spelling equ name". The class is set to SC_GLOBAL and back to SC_STATIC so
   NAME_HOOK writes the two spellings. */
static void near pascal DUMP_ONE(register unsigned int node)
{
    int kind;
#ifdef TC101
    unsigned long count;
#else
    long count;
#endif
    unsigned int type;
    unsigned int flags;
    int state;
    char far *text;
    register unsigned int name;
    state=NB(node,SYM_STORAGE_CLASS)>>3;
    if((state!=SC_EXTERN && state!=SC_GLOBAL && state!=SC_STATIC) || NW(node,SYM_STORAGE)==0) return;
    name=PREPARE_SYMBOL(node);
    flags=GET_PREPARED_FLAGS(name);
    if((NB(node,SYM_FLAGS)&(SFLAG_DEFINED|SFLAG_USED))==0 && !(flags&PREPF_COMMUNAL)) return;
    /* Storage class: 2 external, 1 public, 3 defined here. */
    switch(NB(node,SYM_STORAGE_CLASS)>>3) {
    case SC_EXTERN:
        type=NW(node,SYM_TYPE);
        if(flags&PREPF_COMMUNAL) {
#ifdef TC101
            PUT_CODE_STRING(ASM_TEXT_COMM);
            NAME_HOOK(name);
            ((PutCharWithWord)PUT_CODE_CHAR)(',');
            if(flags&PREPF_FAR_DATA) PUT_CODE_STRING(ASM_TEXT_FAR_COMMA);
            else PUT_CODE_STRING(ASM_TEXT_NEAR_COMMA);
#endif
            count=1;
            while(TW(type,TYPE_KIND)==TK_ARRAY) {
                count*=TYPE_L(type,TYPE_PARAMS);
                type=TW(type,TYPE_TARGET);
            }
#ifdef TC101
            EMIT_DECIMAL((unsigned int)TYPE_SIZE(type));
            ((PutCharWithWord)PUT_CODE_CHAR)(',');
            if(count>=0x10000L) {
                EMIT_HEX_BYTE((unsigned int)(count>>24));
                EMIT_HEX_BYTE((unsigned int)(count>>16));
                EMIT_HEX_BYTE((unsigned int)(count>>8));
                EMIT_HEX_BYTE((unsigned int)count);
                ((PutCharWithWord)PUT_CODE_CHAR)('H');
            } else EMIT_DECIMAL((unsigned int)count);
#else
            EMIT_COMM_DECLARATION(name,flags&PREPF_FAR_DATA,(unsigned int)TYPE_SIZE(type),count);
#endif
        } else {
            PUT_CODE_STRING(ASM_TEXT_EXTERN);
            NAME_HOOK(name);
            ((PutCharWithWord)PUT_CODE_CHAR)(':');
            kind=SYMBOL_ELEMENT_KIND_HOOK(name);
            if(kind==TK_FUNCTION && GET_SYMBOL_SEGMENT_HOOK(name)!=-1)
                PUT_CODE_STRING(ASM_TEXT_NEAR);
            else
#ifdef TC101       /* 1.01's table has near pointers */
                PUT_CODE_STRING(((char near * near *)ASM_TYPE_NAME_TABLE)[kind]);
#else
                PUT_CODE_STRING(ASM_TYPE_NAME_TABLE[kind]);
#endif
        }
        PUT_CODE_STRING(DEBUG_SUFFIX);
        break;
    case SC_GLOBAL:
#ifndef TC101       /* 1.01 has no _export */
        if(W(CSYM_POOL_SEG,name,CSYM_PREP_FLAGS)&PREPF_EXPORT)
            PUT_CODE_STRING(ASM_TEXT_PUBLICDLL);
        else
#endif
            PUT_CODE_STRING(ASM_TEXT_PUBLIC);
        NAME_HOOK(name);
        PUT_CODE_STRING(DEBUG_SUFFIX);
        /* A public declaration may also need the stack-relative definition. */
        /* (Note: ASM_TEXT_EQU_STATIC is "\tequ\ts@+": the definition is relative to the
           string-literal block s@, not to the stack. SC_GLOBAL falls into SC_STATIC on
           purpose.) */
    case SC_STATIC:
        if(GET_SYMBOL_SEGMENT_HOOK(name)!=0 || TW(NW(node,SYM_TYPE),TYPE_KIND)==TK_FUNCTION ||
                ((NB(node,SYM_FLAGS)&SFLAG_COMPILER_MADE)!=0 && !(NB(node,SYM_FLAGS)&SFLAG_USED))) break;
        NAME_HOOK(name);
        PUT_CODE_STRING(ASM_TEXT_EQU_STATIC);
        EMIT_SIGNED_DECIMAL(SYMBOL_INDEX_HOOK(name));
        PUT_CODE_STRING(DEBUG_SUFFIX);
        break;
    default:
        break;
    }
    if((NB(node,SYM_STORAGE_CLASS)>>3)!=SC_STATIC) return;
    if(GET_SYMBOL_SEGMENT_HOOK(name)==0) return;
    if(flags&SFLAG_PASCAL) {
        text=NAME_TEXT(NW(node,SYM_NAME));
        while(*text) {
            if(_CTYPE[(int)*text+1]&8) break;
            ++text;
        }
        if(*text==0) return;
    } else {
        if(OPTION_UNDERSCORES==0 || NEEDS_CPP_MANGLING(node)) return;
    }
    NB(node,SYM_STORAGE_CLASS)=(NB(node,SYM_STORAGE_CLASS)&7)|(SC_GLOBAL<<3);
    NAME_HOOK(name);
    PUT_CODE_STRING(ASM_TEXT_EQU);
    NB(node,SYM_STORAGE_CLASS)=(NB(node,SYM_STORAGE_CLASS)&7)|(SC_STATIC<<3);
    NAME_HOOK(name);
    PUT_CODE_STRING(DEBUG_SUFFIX);
}

/* CPP_WRITE_ASM_EXTERNALS: end of module: declarations for every prepared symbol, then
   the -v debug lines. The gotos form an ordinary loop over the prepared records (10
   bytes each, from 10 up to NODE_COUNT). */
void far pascal CPP_WRITE_ASM_EXTERNALS(void)
{
    register unsigned int node;
#ifdef TC101       /* 1.01 counts the records in a register, up to STORAGE_RECORD_COUNT */
    register unsigned int index;

    for (node = 0, node += 10, index = 1; index <= STORAGE_RECORD_COUNT; index++, node += 10)
        DUMP_ONE(GET_PREPARED_SYMBOL(node));
#else
    for (node = 0, node += 10; node < NODE_COUNT; node += 10)
        DUMP_ONE(GET_PREPARED_SYMBOL(node));
#endif
    if (OPTION_SOURCE_DEBUG)
        DUMP_FINISH();
}

/* DUMP_NODE: writes "\t?debug\tF name typeindex flags" for function symbol node, unless
   it has PREPF_AT_NAME. flags is TDF_FUNCTION, or TDF_INTERRUPT for an interrupt
   function, for symbols with PREPF_DEBUG_FLAGS; else 0. */
static void near pascal DUMP_NODE(register unsigned int node)
{
    unsigned char kind;
    REGISTER_101 int flags;
    REGISTER_20 unsigned int name;

    name = PREPARE_SYMBOL(node);
    flags = GET_PREPARED_FLAGS(name);
    if (flags & PREPF_AT_NAME)
        return;
    kind = 0;
    if (flags & PREPF_DEBUG_FLAGS) {
        kind = ((unsigned char far *)MK_FP(TYPE_POOL,
                ((unsigned int far *)MK_FP(SYMBOL_POOL_SEG, node))[SYM_TYPE/2]))[TYPE_CALL_CONV] == CC_INTERRUPT ?
               TDF_INTERRUPT : TDF_FUNCTION;
    }
    PUT_CODE_STRING(DEBUG_NODE_PREFIX);
    NAME_HOOK(name);
    ((PutCharWithWord)PUT_CODE_CHAR)(' ');
#ifdef TC101       /* 1.01: every type record has its debug id */
    EMIT_DECIMAL(TW(NW(node,SYM_TYPE),TYPE_DEBUG_ID));
#else
    EMIT_DECIMAL(GET_TYPE_DEBUG_ID(((unsigned int far *)MK_FP(SYMBOL_POOL_SEG, node))[SYM_TYPE/2]));
#endif
    ((PutCharWithWord)PUT_CODE_CHAR)(' ');
    EMIT_DECIMAL(kind);
    PUT_CODE_STRING(DEBUG_SUFFIX);
}

/* DUMP_FINISH: writes "\t?debug\tC EA" + version ("05" in C++, "01" in C) + memory
   model with the -u flag in bit 3, calls DEBUG_HEADER_DONE_HOOK, then walks every name
   of the name hash table (1024 buckets, chains in HASH_CHAIN_LINK_SEG, symbols of each
   name) and writes a ?debug F line for each static function and, in C++, each overload
   of it. For a class with bit 0 of TAG_CLASS_FLAGS, the member functions are walked
   too, and their overloads that are inline (SYM_INLINE_ACCESS & 3 is 1) and have bit 1
   of SYM_FUNC_FLAGS are written. */
static void near pascal DUMP_FINISH(void)
{
    int bucket;
    unsigned int chain;
    unsigned int member;
    unsigned int associated;
    register unsigned int node;
    register unsigned int head;
    PUT_CODE_STRING(DEBUG_PREFIX);
    EMIT_HEX_BYTE(0xEA);
    PUT_CODE_STRING(CPP_MODE?DEBUG_VERSION_CPP:DEBUG_VERSION_C);
    EMIT_HEX_BYTE((signed char)OPTION_MEMORY_MODEL|((int)(signed char)OPTION_UNDERSCORES<<3));
    PUT_CODE_STRING(DEBUG_SUFFIX);
    DEBUG_HEADER_DONE_HOOK();
    for(bucket=0;bucket<1024;++bucket) {
        for(chain=NAME_HASH_TABLE[bucket];chain;chain=W(HASH_CHAIN_LINK_SEG,chain,0)) {
            for(head=W(NAME_POOL_SEG,chain,0);head;head=NW(head,SYM_NEXT)) {
                node=head;
                do {
                    switch(NB(node,SYM_STORAGE_CLASS)>>3) {
                    case SC_STATIC:
                        if(TW(NW(node,SYM_TYPE),TYPE_KIND)==TK_FUNCTION) DUMP_NODE(node);
                        break;
                    case SC_TAG:
                        if(CPP_MODE && (EXPR_FLAGS[TW(NW(node,SYM_TYPE),TYPE_KIND)]&TAG_KIND) &&
#ifdef TC101       /* 1.01 reads the class flags and the function flags as bytes */
                                (B(TAG_BODY_POOL_SEG,CLASS_BODY(NW(node,SYM_TYPE)),TAG_CLASS_FLAGS)&1)) {
#else
                                (W(TAG_BODY_POOL_SEG,CLASS_BODY(NW(node,SYM_TYPE)),TAG_CLASS_FLAGS)&1)) {
#endif
                            for(member=W(TAG_BODY_POOL_SEG,CLASS_BODY(NW(node,SYM_TYPE)),TAG_MEMBERS);member;member=MW(member,MEMB_NEXT)) {
                                if((MB(member,MEMB_FLAGS)&MEMBF_KIND)!=MEMBER_IS_FUNCTION || (MB(member,MEMB_FLAGS)&MEMBF_HIDDEN)!=0) continue;
                                for(associated=MW(member,MEMB_VALUE);associated;associated=NW(associated,SYM_NEXT_OVERLOAD)) {
#ifdef TC101
                                    if((NB(associated,SYM_INLINE_ACCESS)&3)==1 && (NB(associated,SYM_FUNC_FLAGS)&2))
#else
                                    if((NB(associated,SYM_INLINE_ACCESS)&3)==1 && (NW(associated,SYM_FUNC_FLAGS)&2))
#endif
                                        DUMP_NODE(associated);
                                }
                            }
                        }
                        break;
                    default:
                        break;
                    }
                } while(CPP_MODE && TW(NW(node,SYM_TYPE),TYPE_KIND)==TK_FUNCTION && ((node=NW(node,SYM_NEXT_OVERLOAD))!=0));
            }
        }
    }
}

/* CPP_PUT_SYMBOL_NAME: writes the assembly spelling of prepared symbol name (see the
   overview). A static is written as is (after an optional '@'); a static of a block as
   "d@+n", "b@+n", or with "w+" for kinds above 2; a pascal name in upper case; else '_'
   is added under -u unless the name is mangled. */
void far pascal CPP_PUT_SYMBOL_NAME(unsigned int name)
{
    char far *text;
    int special;
    register unsigned int node;
    node=GET_PREPARED_SYMBOL(name);
    special=NEEDS_CPP_MANGLING(node);
    text=special ? MANGLE_SYMBOL_NAME(node) : STRING_COPY(BCC_DEBUG_NAME,NAME_TEXT(NW(node,SYM_NAME)));
    if(GET_PREPARED_FLAGS(name)&PREPF_AT_NAME) ((PutCharWithWord)PUT_CODE_CHAR)('@');
    if((NB(node,SYM_STORAGE_CLASS)>>3)==SC_STATIC) {
        PUT_CODE_STRING(text);
    } else if((NB(node,SYM_STORAGE_CLASS)>>3)==SC_BLOCK_STATIC) {
        if(GET_SYMBOL_SEGMENT_HOOK(name)==DATA_SEGMENT_ID)
            PUT_CODE_STRING(ASM_TEXT_DATA_PREFIX);
        else
            PUT_CODE_STRING(STR_BSS_BASE_LABEL);
        if(SYMBOL_ELEMENT_KIND_HOOK(name)<=TK_UCHAR)
            PUT_CODE_STRING(ASM_TEXT_PLUS);
        else
            PUT_CODE_STRING(ASM_TEXT_WORD_PLUS);
        EMIT_DECIMAL(SYMBOL_INDEX_HOOK(name));
    } else if(GET_PREPARED_SYMBOL_FLAGS(name)&SFLAG_PASCAL) {
        while(*text) {
            ((PutCharWithWord)PUT_CODE_CHAR)(RTL_TOUPPER((int)*text));
            ++text;
        }
    } else {
        if(!special && OPTION_UNDERSCORES) ((PutCharWithWord)PUT_CODE_CHAR)('_');
        PUT_CODE_STRING(text);
    }
}
