/* target: ovr136_C111UNIT */
/* Role: types: builds array, function, pointer and struct type records, type sizes,
   alignment, flags and compatibility, and reserves array storage. Entry points:
   C_BASIC_TYPE, NEW_ARRAY_TYPE, MAKE_ENUM_TYPE, NEW_FUNCTION_TYPE, NEW_POINTER_TYPE,
   NEW_STRUCT_TYPE, C_SIZE_OF_TYPE, TYPE_RECORDS_COMPATIBLE (+12 more). Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: the C-mode type records and the storage of huge arrays. In C mode (not C++)
   types are 10-byte TYPE_POOL records in the "C layout" (FIELDS.H fields TYPE_C_*), a
   different shape from the C++ records that types/TYPESIZE.C works on (see
   docs/FINDINGS.md, "Two record layouts for types"). Byte 0 is always the kind (TK_*).
   By kind the other words mean:
     array (0x11):   +3 element count (long), +7 element type (TYPE_TARGET), +9 huge flag;
     pointer (0x0D-0x10): +3 pointed-to type, +5 based-pointer base name (0 if none),
                     +7 qualifier byte, +8 near-pointer segment mode;
     function (0x12): +3 return type, +5 parameter list (C_PARAM_POOL_SEG records,
                     CPARM_*), +7 calling convention, +8 flags (1 far, 8 no prototype);
     struct/union (0x13/0x14): +3 size in bytes, +5 members, +7 tag symbol, +9 kind byte;
     enum (0x15):    +3 size (2), +5 a word set by the caller (0 when created).
   Several stores use a field name that belongs to another kind at the same offset (for
   example NEW_POINTER_TYPE writes the target through TYPE_C_SIZE); the comments below
   say what each offset means for the kind at hand.
   The constructors are called by the C declaration parser (parser/CDECL.C, CDECLR.C)
   and the expression parser (string literal arrays). The rest of the file sizes types
   (C_SIZE_OF_TYPE, reached through SIZE_OF_TYPE_CHECKED_HOOK), compares them
   (TYPE_RECORDS_COMPATIBLE), and reserves storage for arrays larger than 64K, which
   must be split over several far segments (ARRAY_DATA_LENGTH and the RESERVE_*
   functions, which emit through the back-end hooks STREAM_HOOK, RESERVE_BYTES_HOOK and
   DEFINE_SYMBOL_HERE_HOOK). KIND_INFO_TABLE has a 4-byte row per kind: byte 2 is the
   alignment, byte 3 the size (the same byte TYPESIZE.C reads as KIND_SIZE_TABLE).
   C_TRUNCATE_CONSTANT is a copy of CPP_TRUNCATE_CONSTANT in expr/TRUNCVAL.C. */
/* opts: -mm -G -O -Z -p -Y */
#include "VERSION.H"
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "SYMCLASS.H"
#include "KIND.H"
#include "MSG.H"
#include "POOL.H"
#ifdef TC101
#define C_TYPE_RECORD_SIZE (10+2*WORD_PAD)
#else
#define C_TYPE_RECORD_SIZE 10
#endif


/* C_BASIC_TYPE: probably the byte offset of a kind's 10-byte entry in some per-kind
   table; it has no other logic. */

int far pascal C_BASIC_TYPE(unsigned char kind)
{
    return kind*C_TYPE_RECORD_SIZE;
}

/* NEW_ARRAY_TYPE: makes a new (unshared) C array type of "extent" elements of "type".
   is_huge nonzero marks a huge array (byte 9), which may be up to 16M bytes; others
   must fit in 64K, else MSG_ARRAY_SIZE_TOO_LARGE is reported (the type is still built). */

extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern unsigned int far pascal POOL_ALLOC_REUSE(unsigned int far *,unsigned int);
unsigned int far pascal NEW_ARRAY_TYPE(long extent,unsigned int type,unsigned int is_huge)
{
    long size;
    register unsigned int node;
#ifdef TC101
#define child type
#else
    register unsigned int child=type;
#endif
    size=SIZE_OF_TYPE_CHECKED_HOOK(child);
    if(is_huge) {
#ifdef TC101
        if(size*extent>0xFFFFFFL) { REPORT_ERROR(MSG_ARRAY_SIZE_TOO_LARGE); (void)0; /* match: does nothing */ }
#else
        if(size*extent>0xFFFFFFL) { REPORT_ERROR(MSG_ARRAY_SIZE_TOO_LARGE); child=child; /* match: does nothing */ }
#endif
    } else {
        if(size*extent>0xFFFFL) REPORT_ERROR(MSG_ARRAY_SIZE_TOO_LARGE);
    }
    node=POOL_ALLOC_REUSE(&TYPE_POOL,C_TYPE_RECORD_SIZE);
    RTL_MEMSET(MK_FP(TYPE_POOL,node),0,C_TYPE_RECORD_SIZE);
    TYPE_B(node,TYPE_C_KIND)=TK_ARRAY;
    TYPE_W(node,TYPE_TARGET)=child;
    TYPE_L(node,TYPE_C_SIZE)=extent;
    TYPE_B(node,TYPE_C_BYTE9)=(unsigned char)is_huge;
    return node;
}
#ifdef TC101
#undef child
#endif

/* MAKE_ENUM_TYPE: makes a new enum type record (kind TK_ENUM, size 2) with "value" in
   the word at +5; parser/CDECL.C calls it with 0 for each new enum tag. */

struct EnumType { unsigned char kind,reserved1[2]; unsigned int size,value; unsigned char reserved7[3]; };
unsigned int far pascal MAKE_ENUM_TYPE(unsigned int value)
{
    register unsigned int node;
    node=POOL_ALLOC_REUSE(&TYPE_POOL,sizeof(struct EnumType));
    RTL_MEMSET(MK_FP(TYPE_POOL,node),0,sizeof(struct EnumType));
    ((struct EnumType far *)MK_FP(TYPE_POOL,node))->kind=TK_ENUM;
    ((struct EnumType far *)MK_FP(TYPE_POOL,node))->value=value;
    ((struct EnumType far *)MK_FP(TYPE_POOL,node))->size=2;
    return node;
}

/* NEW_FUNCTION_TYPE: makes a C function type: call_conv is a CC_ number, flags the
   FUNCF_ bits. */

struct FunctionType { unsigned char kind,reserved1[2]; unsigned int return_type,parameters; unsigned char call_conv,flags,reserved9; };
unsigned int far pascal NEW_FUNCTION_TYPE(unsigned int return_type,unsigned int parameters,unsigned char call_conv,int flags)
{
    register unsigned int node;
    node=POOL_ALLOC_REUSE(&TYPE_POOL,sizeof(struct FunctionType));
    RTL_MEMSET(MK_FP(TYPE_POOL,node),0,sizeof(struct FunctionType));
    ((struct FunctionType far *)MK_FP(TYPE_POOL,node))->kind=TK_FUNCTION;
    ((struct FunctionType far *)MK_FP(TYPE_POOL,node))->return_type=return_type;
    ((struct FunctionType far *)MK_FP(TYPE_POOL,node))->parameters=parameters;
    ((struct FunctionType far *)MK_FP(TYPE_POOL,node))->flags=flags;
    ((struct FunctionType far *)MK_FP(TYPE_POOL,node))->call_conv=call_conv;
    return node;
}

/* NEW_POINTER_TYPE: makes a C pointer type. target = pointed-to type, kind =
   TK_NEAR_PTR..TK_HUGE_PTR, qualifier = const and volatile bits, base = based-pointer
   base name, mode = near-pointer segment mode (kept in TYPE_C_FUNC_FLAGS). Called by
   PTR_TYPE_FOR_MODIFIER (types/PTRMOD.C). */

unsigned int far pascal NEW_POINTER_TYPE(unsigned int target,unsigned char kind,
                                  int qualifier,unsigned int base,int mode)
{
    register unsigned int node=POOL_ALLOC_REUSE((char far *)&TYPE_POOL,C_TYPE_RECORD_SIZE);
    RTL_MEMSET(MK_FP(TYPE_POOL,node),0,C_TYPE_RECORD_SIZE);
    *(unsigned char far *)MK_FP(TYPE_POOL,node)=kind;
    *(unsigned char far *)MK_FP(TYPE_POOL,node+TYPE_C_PTR_QUALS)=(unsigned char)qualifier;
    *(unsigned int far *)MK_FP(TYPE_POOL,node+TYPE_C_PTR_BASE)=base;
    *(unsigned char far *)MK_FP(TYPE_POOL,node+TYPE_C_FUNC_FLAGS)=(unsigned char)mode;
    *(unsigned int far *)MK_FP(TYPE_POOL,node+TYPE_C_TARGET)=target;
    return node;
}

/* NEW_STRUCT_TYPE: makes an empty struct record (kind TK_STRUCT, size 0 until the body
   is declared); byte9, which parser/CDECL.C passes (probably struct or union), is kept
   in TYPE_C_BYTE9. */

/* -Z: ES is kept across far stores into the same segment. */
unsigned int far pascal NEW_STRUCT_TYPE(signed char byte9)
{
    register unsigned int node=POOL_ALLOC_REUSE((char far *)&TYPE_POOL,C_TYPE_RECORD_SIZE);
    RTL_MEMSET(MK_FP(TYPE_POOL,node),0,C_TYPE_RECORD_SIZE);
    *(unsigned char far *)MK_FP(TYPE_POOL,node)=TK_STRUCT;
    *(unsigned char far *)MK_FP(TYPE_POOL,node+TYPE_C_BYTE9)=byte9;
    return node;
}

/* C_SIZE_OF_TYPE: size in bytes of a C type (1 for a null type). Arrays multiply
   their counts down to the element type. A struct/union whose size is still 0 has not
   been defined: MSG_UNDEFINED_STRUCTURE is reported with its tag name and the size is set
   to 1 so the error is given only once. Enums use their own size word; other kinds take
   the size from KIND_INFO_TABLE, in 1.01 enums too. */

extern unsigned int DIAG_NAME_BUFFER;
extern signed char KIND_INFO_TABLE[];
extern char far * far pascal NAME_TEXT_COPY(unsigned int);
long far pascal C_SIZE_OF_TYPE(unsigned int node)
{
    long length;
    register unsigned int current=node;
    register unsigned int factor;
    if (!current) return 1L;
    length=1L;
    while(TYPE_B(current,TYPE_C_KIND)==TK_ARRAY) {
        length*=TYPE_L(current,TYPE_C_SIZE);
        current=TYPE_W(current,TYPE_TARGET);
    }
    switch((unsigned int)TYPE_B(current,TYPE_C_KIND)) {
    case TK_STRUCT: case TK_UNION:
        factor=TYPE_W(current,TYPE_C_SIZE);
        if (!factor) {
            DIAG_NAME_BUFFER=0;
            REPORT_ERROR(MSG_UNDEFINED_STRUCTURE,NAME_TEXT_COPY(CSYM_W(TYPE_W(current,TYPE_C_TAG_SYMBOL),CSYM_NAME)));
            TYPE_W(current,TYPE_C_SIZE)=1;
        }
        break;
#ifndef TC101
    case TK_ENUM:
        factor=TYPE_W(current,TYPE_C_SIZE);
        break;
#endif
    default:
        factor=KIND_INFO_TABLE[(unsigned int)TYPE_B(current,TYPE_C_KIND)*4+3];
    }
    return length*factor;
}

/* PARAMS_UNCHANGED_BY_PROMOTE: returns 1 when every parameter of the C function type
   node keeps its type under the default argument promotions, so a declaration without a
   prototype can agree with it. float parameters always fail; char and short ones (kind
   < TK_INT) fail only in strict ANSI mode. */

extern unsigned char LANGUAGE_MODE;
#define KIND(n) (*(unsigned char far *)MK_FP(TYPE_POOL,FAR_W(C_PARAM_POOL_SEG,(n),CPARM_TYPE)))
static int near pascal PARAMS_UNCHANGED_BY_PROMOTE(unsigned int node)
{
    register unsigned int parameter;
    _BX=node;
    parameter=TYPE_W(_BX,TYPE_C_PARAMS);
    while(parameter) {
        if(KIND(parameter)<TK_INT) {
            if(LANGUAGE_MODE==LANG_ANSI)
                return 0;
        } else {
            if(KIND(parameter)==TK_FLOAT)
                return 0;
        }
        parameter=CPARM_W(parameter,CPARM_NEXT);
    }
    return 1;
}
#undef KIND

/* TYPE_RECORDS_COMPATIBLE: the C-mode type compatibility test, a loop that walks both
   types downwards (array element, function return type, pointer target) and recurses
   only for function parameters. Returns 1 if compatible.
   mode 0: pointer qualifier bytes must be equal at every level.
   mode 1: the left side may not have a const or volatile bit the right side lacks
           (probably the assignment rule "may add qualifiers, not drop them").
   mode 2: like 1 but the first level is not checked (it becomes 1 after one step).
   mode 3: qualifiers must be equal, but void * matches char * / unsigned char *; passed
           on to parameters as well.
   Struct, union and enum records are only compatible when they are the same record. */

#define K(n) (*(unsigned char far *)MK_FP(TYPE_POOL,n))
#define L(n) (*(long far *)MK_FP(TYPE_POOL,(n)+TYPE_C_SIZE))
int far pascal TYPE_RECORDS_COMPATIBLE(register unsigned int left,REGISTER_20 unsigned int right,signed char mode)
{
    signed char left_flags,right_flags;
    unsigned int left_parameter,right_parameter;
    int nested;
    do {
        if(left==right) return 1;
        if(K(left)!=K(right)) return 0;
        switch(K(left)) {
        case TK_ARRAY:
            if(L(left)!=L(right) && L(left) && L(right)) return 0;
            left=TYPE_W(left,TYPE_TARGET);
            right=TYPE_W(right,TYPE_TARGET);
            break;
        case TK_STRUCT:case TK_UNION:case TK_ENUM:
            return 0;
        case TK_FUNCTION:
            if(TYPE_SC(left,TYPE_C_CALL_CONV)!=TYPE_SC(right,TYPE_C_CALL_CONV)) return 0;
            left_flags=TYPE_SC(left,TYPE_C_FUNC_FLAGS); right_flags=TYPE_SC(right,TYPE_C_FUNC_FLAGS);
            /* left has no prototype: other flags must agree, and an unprototyped right side or
      promotion-safe parameters make it compatible (the mirror case follows) */
            if(left_flags&FUNCF_NO_PROTOTYPE) {
                if((left_flags&~FUNCF_NO_PROTOTYPE)!=(right_flags&~FUNCF_NO_PROTOTYPE)) return 0;
                if((right_flags&FUNCF_NO_PROTOTYPE)==0 && !PARAMS_UNCHANGED_BY_PROMOTE(right)) return 0;
            } else if(right_flags&FUNCF_NO_PROTOTYPE) {
                if((right_flags&~FUNCF_NO_PROTOTYPE)!=(left_flags&~FUNCF_NO_PROTOTYPE)) return 0;
                if((left_flags&FUNCF_NO_PROTOTYPE)==0 && !PARAMS_UNCHANGED_BY_PROMOTE(left)) return 0;
            } else {
                if(left_flags!=right_flags) return 0;
                /* both prototyped: compare parameters in step (mode 3 is passed on, others become 0) */
                nested=mode;
                if(mode!=3) nested=0;
                for(left_parameter=TYPE_W(left,TYPE_C_PARAMS),right_parameter=TYPE_W(right,TYPE_C_PARAMS);left_parameter&&right_parameter;left_parameter=CPARM_W(left_parameter,CPARM_NEXT),right_parameter=CPARM_W(right_parameter,CPARM_NEXT))
                    if(!TYPE_RECORDS_COMPATIBLE(CPARM_W(left_parameter,CPARM_TYPE),CPARM_W(right_parameter,CPARM_TYPE),(signed char)nested)) return 0;
                if(left_parameter!=right_parameter) return 0;
            }
            left=TYPE_W(left,TYPE_C_TARGET);
            right=TYPE_W(right,TYPE_C_TARGET);
            break;
        /* near pointer: based pointers must have the same base name, then fall through */
        case TK_NEAR_PTR:
            if(!TYPE_W(left,TYPE_C_PARAMS)) {
                if(TYPE_W(right,TYPE_C_PARAMS)) return 0;
            } else {
                if(!TYPE_W(right,TYPE_C_PARAMS))
                    return 0;
                else if(STRING_COMPARE(AT_NAME(POOL_HASH,TYPE_W(left,TYPE_C_PARAMS)),AT_NAME(POOL_HASH,TYPE_W(right,TYPE_C_PARAMS)))) return 0;
            }
        case TK_SEG_PTR:case TK_FAR_PTR:case TK_HUGE_PTR:
            if(TYPE_SC(left,TYPE_C_FUNC_FLAGS)!=TYPE_SC(right,TYPE_C_FUNC_FLAGS)) return 0;
            if(mode==0 && TYPE_SC(left,TYPE_C_PTR_QUALS)!=TYPE_SC(right,TYPE_C_PTR_QUALS)) return 0;
            if(mode==3) {
                if(TYPE_SC(left,TYPE_C_PTR_QUALS)!=TYPE_SC(right,TYPE_C_PTR_QUALS)) return 0;
                if((K(TYPE_W(left,TYPE_C_TARGET))==TK_VOID && K(TYPE_W(right,TYPE_C_TARGET))<=TK_UCHAR) ||
                    (K(TYPE_W(left,TYPE_C_TARGET))<=TK_UCHAR && K(TYPE_W(right,TYPE_C_TARGET))==TK_VOID)) return 1;
            } else if(mode==1) {
                if((TYPE_SC(left,TYPE_C_PTR_QUALS)&1)>(TYPE_SC(right,TYPE_C_PTR_QUALS)&1) || (TYPE_SC(left,TYPE_C_PTR_QUALS)&2)>(TYPE_SC(right,TYPE_C_PTR_QUALS)&2)) return 0;
            }
            /* step down to the target or return type */
            left=TYPE_W(left,TYPE_C_TARGET);
            right=TYPE_W(right,TYPE_C_TARGET);
        }
        if(mode==2) mode=1;
    } while(left && right);
    return left==right;
}
#undef K
#undef L

/* C_TRUNCATE_CONSTANT: truncates a constant to an integer width; same body and mode
   numbers as CPP_TRUNCATE_CONSTANT in expr/TRUNCVAL.C (1/2 signed/unsigned int, 3/4 char,
   5/6 long). */

extern long MASK_C;

long far pascal C_TRUNCATE_CONSTANT(long value, unsigned char mode)
{
    switch (mode) {
    case 1:
        value &= INT_LIMIT;
        if (value & ((INT_LIMIT + 1) >> 1)) {
            value |= ~INT_LIMIT;
        }
        break;
    case 2:
        value &= INT_LIMIT;
        break;
    case 3:
        value &= MASK_B;
        if (value & ((MASK_B + 1) >> 1)) {
            value |= ~MASK_B;
        }
        break;
    case 4:
        value &= MASK_B;
        break;
    case 5:
        value &= MASK_C;
        if (value & ((MASK_C + 1) >> 1)) {
            value |= ~MASK_C;
        }
        break;
    case 6:
        value &= MASK_C;
    }
    return value;
}

/* ARRAY_DATA_LENGTH: total bytes of the array type node (all dimensions times the
   element size). Arrays over 64K are huge arrays split into 64K segments: when the
   element size is not a power of two (LOG2_POWER_OF_TWO returns < 0), an element would
   straddle a segment boundary, so 0x10000 % element-size padding bytes are put in front
   and returned in *adjustment (0 otherwise); more than 128K with padding is reported as
   too large. */

extern int far pascal LOG2_POWER_OF_TWO(unsigned long);
static long far pascal ARRAY_DATA_LENGTH(unsigned int node,unsigned int far *adjustment)
{
    unsigned int alignment;
    long length;
    REGISTER_NOT_TC unsigned int type=node;
    register int padding;
    length=1L;
    while(TYPE_B(type,TYPE_C_KIND)==TK_ARRAY) {
        length*=TYPE_L(type,TYPE_C_SIZE);
        type=TYPE_W(type,TYPE_TARGET);
    }
    alignment=SIZE_OF_TYPE_CHECKED_HOOK(type);
    length*=alignment;
    *adjustment=0;
    if(length<=0x10000L) return length;
    padding=LOG2_POWER_OF_TWO((unsigned long)alignment);
    if(padding<0) {
        padding=(int)(0x10000L%(long)alignment);
        if(length+padding>0x20000L) REPORT_ERROR(MSG_ARRAY_SIZE_TOO_LARGE);
        length+=padding;
        *adjustment=padding;
    }
    return length;
}

/* ALLOC_ARRAY_SEGMENTS: defines one far segment for each started 64K of the array type
   node and returns the first one. *result is used only as scratch for the padding. */

extern unsigned int far pascal DEFINE_FAR_SEGMENT(void);
unsigned int far pascal ALLOC_ARRAY_SEGMENTS(unsigned int node)
{
    long length;
    unsigned int result;
    length=ARRAY_DATA_LENGTH(node,&result);
    result=DEFINE_FAR_SEGMENT();
    while(length>0x10000L) {
        DEFINE_FAR_SEGMENT();
        length-=0x10000L;
    }
    return result;
}

/* RESERVE_ARRAY_STORAGE: emits uninitialised storage for the huge array variable
   "node" (a C symbol, CSYM): the padding first, then the symbol's label, then the bytes
   in 64K pieces, selecting the next segment (STREAM_HOOK) for each piece starting from
   the symbol's CSYM_SEGMENT. A full 64K piece is reserved as two 0x8000 calls because
   the hook takes a 16-bit count. */

extern void (far pascal *DEFINE_SYMBOL_HERE_HOOK)(unsigned int);
extern int (far pascal *STREAM_HOOK)(unsigned int);
extern void (far pascal *RESERVE_BYTES_HOOK)(unsigned int);
void far pascal RESERVE_ARRAY_STORAGE(unsigned int node)
{
    long remaining;
    unsigned int adjustment;
    long chunk;
    register unsigned int segment;
    REGISTER_NOT_TC unsigned int record=node;
    remaining=ARRAY_DATA_LENGTH(CSYM_W(record,CSYM_TYPE),&adjustment);
    if(adjustment) {
        RESERVE_BYTES_HOOK(adjustment);
        chunk=0x10000L-adjustment;
        remaining-=adjustment;
    } else chunk=0x10000L;
    DEFINE_SYMBOL_HERE_HOOK(record);
    segment=CSYM_W(record,CSYM_SEGMENT);
    while(remaining) {
        STREAM_HOOK(segment);
        if(chunk>remaining) chunk=remaining;
        if(chunk==0x10000L) {
            RESERVE_BYTES_HOOK(0x8000);
            RESERVE_BYTES_HOOK(0x8000);
        } else RESERVE_BYTES_HOOK((unsigned int)chunk);
        remaining-=chunk;
        chunk=0x10000L;
        segment++;
    }
}

/* ADVANCE_IF_SEGMENT_FULL: when the current output segment holds exactly 64K, switches
   output to the next segment (STREAM_HOOK(0) probably returns the current one). */

extern long far pascal CURRENT_SEGMENT_SIZE(void);
void far pascal ADVANCE_IF_SEGMENT_FULL(void)
{
    int stream;
    if (CURRENT_SEGMENT_SIZE()==0x10000L) {
        stream=STREAM_HOOK(0);
        STREAM_HOOK(stream+1);
    }
}

/* RESERVE_ARRAY_REMAINDER: after an initializer has filled the first "offset" elements
   of the huge array type node, reserves the space of the remaining elements, filling the
   current segment first and moving on segment by segment. */

void far pascal RESERVE_ARRAY_REMAINDER(unsigned int node,unsigned int offset)
{
    long chunk;
    long remaining;
    unsigned int adjustment;
    register unsigned int type=node;
    remaining=ARRAY_DATA_LENGTH(TYPE_W(type,TYPE_TARGET),&adjustment);
    remaining-=adjustment;
    remaining*=TYPE_L(type,TYPE_C_SIZE)-offset;
    chunk=0x10000L-CURRENT_SEGMENT_SIZE();
    for(;;) {
        if(chunk>remaining) chunk=remaining;
        if(chunk==0x10000L) {
            RESERVE_BYTES_HOOK(0x8000);
            RESERVE_BYTES_HOOK(0x8000);
        } else RESERVE_BYTES_HOOK((unsigned int)chunk);
        remaining-=chunk;
        if(!remaining) break;
        chunk=0x10000L;
        ADVANCE_IF_SEGMENT_FULL();
    }
}

/* C_TYPE_ALIGNMENT: for a huge array returns its padding byte count
   (see ARRAY_DATA_LENGTH); otherwise the alignment of the innermost element kind from
   KIND_INFO_TABLE. */

int far pascal C_TYPE_ALIGNMENT(register unsigned int node)
{
    unsigned int result;
    if(TYPE_B(node,TYPE_C_KIND)==TK_ARRAY && TYPE_B(node,TYPE_C_BYTE9)!=0) {
        ARRAY_DATA_LENGTH(node,&result);
        return result;
    }
    while(TYPE_B(node,TYPE_C_KIND)==TK_ARRAY) node=TYPE_W(node,TYPE_TARGET);
    return KIND_INFO_TABLE[(unsigned int)TYPE_B(node,TYPE_C_KIND)*4+2];
}

/* C_FUNCTION_FLAGS, C_POINTER_MODE (identical), C_IS_BASED_POINTER, C_CALL_CONVENTION,
   C_TYPE_KIND: small accessors of the C layout, probably for code that cannot use the
   field macros; match: they load _BX first. */

int far pascal C_FUNCTION_FLAGS(unsigned int node)
{
    _BX=node;
    return *(signed char far *)MK_FP(TYPE_POOL,_BX+TYPE_C_FUNC_FLAGS);
}
/* C_IS_BASED_POINTER: 1 when node is a near pointer with a based-pointer base name (+5). */

int far pascal C_IS_BASED_POINTER(register unsigned int node)
{
    if(TYPE_B(node,TYPE_C_KIND)==TK_NEAR_PTR && TYPE_W(node,TYPE_C_PARAMS)!=0) return 1;
    else return 0;
}
/* C_CALL_CONVENTION: returns the calling convention of a function type (for a pointer the
   same byte holds its const and volatile bits). */

int far pascal C_CALL_CONVENTION(unsigned int node)
{
    _BX=node;
    return *(signed char far *)MK_FP(TYPE_POOL,_BX+TYPE_C_PTR_QUALS);
}
/* C_POINTER_MODE: same as C_FUNCTION_FLAGS, returns the signed byte. */

int far pascal C_POINTER_MODE(unsigned int node)
{
    _BX=node;
    return *(signed char far *)MK_FP(TYPE_POOL,_BX+TYPE_C_FUNC_FLAGS);
}
/* C_TYPE_KIND: returns the kind byte (TK_*) of node. */

unsigned char far pascal C_TYPE_KIND(REGISTER_20 unsigned int node)
{
    return *(unsigned char far *)MK_FP(TYPE_POOL,node);
}

/* C_COUNT_PARAMETERS: number of parameters of the C function type input, or 0x7FFF for a
   function without a prototype (any count accepted). One is added for the hidden
   return-slot pointer when the function returns a struct that is not 1, 2 or 4 bytes. */

#if defined(TC101) && defined(IDE)
int far pascal C_COUNT_PARAMETERS(register unsigned int node)
{
    unsigned int parameter;
    register int count;
#else
int far pascal C_COUNT_PARAMETERS(unsigned int input)
{
#ifdef TC101
#define node input
    register unsigned int parameter;
    register int count;
#else
    unsigned int node=input;
    unsigned int parameter;
    int count;
#endif
#endif
    if(TYPE_B(node,TYPE_C_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE) return 0x7FFF;
    count=0;
    parameter=TYPE_W(node,TYPE_C_PARAMS);
    while(parameter) {
#if !defined(IDE) && !defined(TC101)
        parameter=parameter;      /* match: does nothing, but keeps parameter in the register BCC.EXE has it in */
#endif
        parameter=*(unsigned int far *)MK_FP(C_PARAM_POOL_SEG,parameter+CPARM_NEXT);
        count++;
    }
    node=TYPE_W(node,TYPE_C_TARGET);
    if(TYPE_B(node,TYPE_C_KIND)==TK_STRUCT && (TYPE_W(node,TYPE_C_SIZE)>4 || TYPE_W(node,TYPE_C_SIZE)==3)) count++;
    return count;
}
#if defined(TC101) && !defined(IDE)
#undef node
#endif
