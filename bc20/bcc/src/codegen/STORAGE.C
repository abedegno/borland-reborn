/* target: ovr057_C76UNIT */
/* opts: -mm -y -G -O -Z -p -Y -rd */
/* Role: code generation: queries and setters for symbol storage records and type classes,
   runtime helper symbol declaration, parameter counts; probably called through back-end
   hooks. Entry points: CPP_SYMBOL_OFFSET, CPP_SYMBOL_SEGMENT, CPP_SYMBOL_CLASS,
   CPP_TYPE_KIND, CPP_SYMBOL_ELEMENT_KIND, CPP_SYMBOL_VAR_ENTRY, CPP_MARK_HAS_FRAME,
   CPP_SET_SYMBOL_OFFSET (+17 more). Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: small services the back end asks of the front end, outside the back-end
   overlays (C76UNIT); the existing comments give each function's offset in the original
   module. Most take a 'storage' handle: the prepared storage record of a symbol, made by
   PREPARE_SYMBOL (cpp/CPPSCOPE.C). Records of autos and parameters live in
   STORAGE_POOL_SEG and the handle is the record offset with bit 0 set; all others live in
   CSYM_POOL_SEG and the handle is the plain offset (hence the repeated 'storage&1' test).
   The 10-byte record is {head, value, extra, symbol, flags} at offsets 0, 2, 4, 6, 8:
   'value' is the segment id, 'extra' the intrinsic number of an intrinsic function (read
   here as CPP_SYMBOL_OFFSET), 'symbol' the front-end symbol, 'flags' a flag word.
   The rest are type queries (class byte, near-pointer mode, function flags, size),
   declaration of run-time helper symbols, the parameter count of a function type, an
   address-of node builder and a temporary allocator. Probably all reached through the
   back-end hook table rather than called directly. */
#include <dos.h>
#include "STORAGE.H"
#include "TOKEN.H"
#include "EXPROP.H"
#include "POOL.H"
#include "IDE.H"

/* The number of the intrinsic function that storage stands for. In this file storage with bit 0
   set is a record in STORAGE_POOL_SEG, without it a record of the C symbol table. */
unsigned int far pascal CPP_SYMBOL_OFFSET(register unsigned int storage)
{
    if(storage&1) return AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+4);
    else return AT_W(CSYM_POOL_SEG,storage+4);
}

/* The segment of a storage record. */
unsigned int far pascal CPP_SYMBOL_SEGMENT(register unsigned int storage)
{
    if(storage&1) return AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+2);
    else return AT_W(CSYM_POOL_SEG,storage+2);
}

/* CPP_SYMBOL_CLASS: returns the storage class of the record's symbol (SYM_STORAGE_CLASS
   shifted right by 3). */
unsigned int far pascal CPP_SYMBOL_CLASS(unsigned int storage)
{
    return (int)SYM_B(GET_PREPARED_SYMBOL(storage),SYM_STORAGE_CLASS)>>3;
}

/* CPP_TYPE_KIND: returns the type kind the back end works with for 'type': the kind
   itself, the base kind for an enum, and 0x13 for a near pointer of mode 0x0B (member
   pointer) to a function when CPP_MODE is set. */
unsigned char far pascal CPP_TYPE_KIND(register unsigned int type)
{
    if(CPP_MODE && TYPE_W(type,TYPE_KIND)==TK_NEAR_PTR && TYPE_B(type,TYPE_PTR_MODE)==0x0B &&
       (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&0x14) && TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_KIND)==TK_FUNCTION)
        return 0x13;
    return TYPE_W(type,TYPE_KIND)==TK_ENUM ? TYPE_B(TAG_W(TYPE_W(type,TYPE_TAG_BODY),TAG_ENUM_BASE),TYPE_KIND) : TYPE_B(type,TYPE_KIND);
}

/* CPP_SYMBOL_ELEMENT_KIND: the same classification for the type TYPE_HOOK gives for
   'storage', after stripping array levels to the element type. */
unsigned char far pascal CPP_SYMBOL_ELEMENT_KIND(unsigned int storage)
{
    register unsigned int type;
    type=TYPE_HOOK(storage);
    while(TYPE_W(type,TYPE_KIND)==TK_ARRAY) type=TYPE_W(type,TYPE_TARGET);
    if(CPP_MODE && TYPE_W(type,TYPE_KIND)==TK_NEAR_PTR && TYPE_B(type,TYPE_PTR_MODE)==0x0B &&
       (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&0x14) && TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_KIND)==TK_FUNCTION)
        return 0x13;
    return TYPE_W(type,TYPE_KIND)==TK_ENUM ? TYPE_B(TAG_W(TYPE_W(type,TYPE_TAG_BODY),TAG_ENUM_BASE),TYPE_KIND) : TYPE_B(type,TYPE_KIND);
}

/* The first word of a storage record. */
unsigned int far pascal CPP_SYMBOL_VAR_ENTRY(register unsigned int storage)
{
    if(storage&1) return AT_W(STORAGE_POOL_SEG,storage&0xFFFE);
    else return AT_W(CSYM_POOL_SEG,storage);
}

/* CPP_MARK_HAS_FRAME: sets bit 0x20 in the record's flag word. */
void far pascal CPP_MARK_HAS_FRAME(register unsigned int storage)
{
    if(storage&1) AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+8)|=0x20;
    else AT_W(CSYM_POOL_SEG,storage+8)|=0x20;
}

/* CPP_SET_SYMBOL_OFFSET: stores 'value' in word 4 of the record (see CPP_SYMBOL_OFFSET). */
void far pascal CPP_SET_SYMBOL_OFFSET(register unsigned int storage,register unsigned int value)
{
    if(storage&1) AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+4)=value;
    else AT_W(CSYM_POOL_SEG,storage+4)=value;
}

/* CPP_SET_SYMBOL_SEGMENT: sets the record's segment id. */
void far pascal CPP_SET_SYMBOL_SEGMENT(register unsigned int storage,register unsigned int segment)
{
    if(storage&1) AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+2)=segment;
    else AT_W(CSYM_POOL_SEG,storage+2)=segment;
}

/* CPP_SET_SYMBOL_REGISTER: sets bit 8 in the flag word and the segment id. */
void far pascal CPP_SET_SYMBOL_REGISTER(register unsigned int storage,register unsigned int segment)
{
    if(storage&1) {
        AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+8)|=8;
        AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+2)=segment;
    } else {
        AT_W(CSYM_POOL_SEG,storage+8)|=8;
        AT_W(CSYM_POOL_SEG,storage+2)=segment;
    }
}

/* CPP_SET_SYMBOL_VAR_ENTRY: sets word 0 of the record. */
void far pascal CPP_SET_SYMBOL_VAR_ENTRY(register unsigned int storage,register unsigned int value)
{
    if(storage&1) AT_W(STORAGE_POOL_SEG,storage&0xFFFE)=value;
    else AT_W(CSYM_POOL_SEG,storage)=value;
}

/* CPP_IS_BASED_POINTER: true for a near pointer with a base (TYPE_PTR_BASE set). */
int far pascal CPP_IS_BASED_POINTER(register unsigned int type)
{
    return TYPE_W(type,TYPE_KIND)==TK_NEAR_PTR && TYPE_W(type,TYPE_PTR_BASE)!=0;
}

/* CPP_POINTER_MODE: the pointer mode byte (TYPE_PTR_MODE) of a near pointer, else 0. */
int far pascal CPP_POINTER_MODE(register unsigned int type)
{
    return TYPE_W(type,TYPE_KIND)==TK_NEAR_PTR ? TYPE_SC(type,TYPE_PTR_MODE) : 0;
}

/* CPP_FUNCTION_FLAGS: the function flags byte of a function type (TYPE_FUNC_FLAGS). */
int far pascal CPP_FUNCTION_FLAGS(unsigned int type)
{
    return TYPE_B(type,TYPE_FUNC_FLAGS);
}

/* CPP_CALL_CONVENTION: the calling-convention byte of a function type (TYPE_CALL_CONV). */
int far pascal CPP_CALL_CONVENTION(unsigned int type)
{
    return TYPE_B(type,TYPE_CALL_CONV);
}

/* The size of a type in bytes. */
long far pascal CPP_SIZE_OF_TYPE(unsigned int type)
{
    return TYPE_SIZE(type);
}

/* The basic type of kind index. */
unsigned int far pascal CPP_BASIC_TYPE(unsigned char index)
{
    return BCC_TYPE_PTR[index];
}

/* CPP_SYMBOL_TYPE: the type of the record's symbol. */
unsigned int far pascal CPP_SYMBOL_TYPE(unsigned int storage)
{
    return SYM_W(GET_PREPARED_SYMBOL(storage),SYM_TYPE);
}

#ifdef IDE
/* Four more reads of a type record, only in the IDE. */
/* TYPE_TARGET_OF: the pointed-to or element type, or a function's result type. */
unsigned int far pascal TYPE_TARGET_OF(unsigned int type)
{
    return TYPE_W(type,TYPE_TARGET);
}

/* ARRAY_COUNT_OF: the number of elements of an array type. */
unsigned long far pascal ARRAY_COUNT_OF(unsigned int type)
{
    return TYPE_L(type,TYPE_ARRAY_COUNT);
}

/* ELEMENT_TYPE_OF: the same as TYPE_TARGET_OF, probably meant for arrays. */
unsigned int far pascal ELEMENT_TYPE_OF(unsigned int type)
{
    return TYPE_W(type,TYPE_TARGET);
}

/* TYPE_KIND_OF: the kind of a type, as a byte. */
unsigned char far pascal TYPE_KIND_OF(register unsigned int type)
{
    return TYPE_B(type,TYPE_KIND);
}
#endif

#ifndef IDE     /* from here on in segment 13E8 there */
/* CPP_DECLARE_RUNTIME_SYMBOL: returns the storage record for the run-time helper named
   'text', declaring it as a global function of type RUNTIME_HELPER_FUNC_TYPE the first
   time. The symbol gets SYM_FLAGS 4; on first declaration flag 0x40 follows 'mark', and
   with CPP_MODE the linkage is set to 2 (as for main). */
unsigned int far pascal CPP_DECLARE_RUNTIME_SYMBOL(register char near *text,unsigned int mark)
{
    register unsigned int symbol;

    symbol=FIND_NAME_IN_LIST(BCC_SYMBOL_CREATE((char far *)text,0),GLOBAL_SCOPE_NAMES);
    if(symbol) {
        SYM_B(symbol,SYM_FLAGS)|=4;
        return PREPARE_SYMBOL(symbol);
    }
    symbol=DECLARE_GLOBAL_SYMBOL((char far *)text,RUNTIME_HELPER_FUNC_TYPE,0,0);
    SYM_B(symbol,SYM_FLAGS)|=4;
    if(mark) SYM_B(symbol,SYM_FLAGS)|=0x40;
    else SYM_B(symbol,SYM_FLAGS)&=0xBF;
    if(CPP_MODE) SYM_W(symbol,SYM_LINKAGE)=2;
    KEEP_POOL_RECORDS((unsigned char)0);
    return PREPARE_SYMBOL(symbol);
}

/* Whether storage is that of a string literal. Nothing is known to call it. */
int far pascal CPP_IS_STRING_LITERAL(unsigned int storage)
{
    return PREPARE_SYMBOL(STRING_LITERAL_SYMBOL)==storage;
}

/* CPP_LITERAL_SYMBOL: the storage record of STRING_LITERAL_SYMBOL. */
unsigned int far pascal CPP_LITERAL_SYMBOL(void)
{
    return PREPARE_SYMBOL(STRING_LITERAL_SYMBOL);
}

/* CPP_COUNT_PARAMETERS: number of parameters of function type 'type' (or of the function a
   pointer type points to). Returns 0x7FFF when TYPE_FUNC_FLAGS has 8 (no prototype).
   One is added for a hidden parameter when the function returns a struct (EXPR_FLAGS bit
   0x40) that is not returned in registers: size above 4 or exactly 3, or a class with a
   constructor (TYPE_ATTRS 4). */
unsigned int far pascal CPP_COUNT_PARAMETERS(register unsigned int type)
{
    unsigned int parameter;
    unsigned int result_type;
    unsigned int size;
    register unsigned int count;

    if(EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&0x14) type=TYPE_W(type,TYPE_TARGET);
    if(TYPE_B(type,TYPE_FUNC_FLAGS)&8) return 0x7FFF;
    count=0;
    parameter=TYPE_W(type,TYPE_PARAMS);
    while(parameter) {
        parameter=FORMAL_W(parameter,FORMAL_NEXT);
        ++count;
    }
    result_type=TYPE_W(type,TYPE_TARGET);
    size=(unsigned int)TYPE_SIZE(result_type);
    if((EXPR_FLAGS[TYPE_W(result_type,TYPE_KIND)]&0x40) &&
       (size>4 || size==3 || (TYPE_B(result_type,TYPE_ATTRS)&4)))
        ++count;
    return count;
}

/* CPP_ADDRESS_OF: builds '&expression' (token 0x1B is '&') whose type is a pointer
   to 'type': pointer mode 0x10 with 'force', 0x0F when the expression is a symbol whose
   storage flags have 0x10, else 0. Taking the address of an auto, parameter or register
   variable (ops 4, 5, 7) when DS is not SS (OPTION_DS_NOT_SS, MODEL_FAR_DATA clear) gives
   pointer mode 3, probably an SS-relative pointer. Returns the new node. */
unsigned int far pascal CPP_ADDRESS_OF(unsigned int type,register unsigned int expression,
    unsigned int force)
{
    unsigned int mode;
    register unsigned int node;

    mode=0;
    node=MAKE_UNARY_NODE(TOK_AMPERSAND,expression);
    EXPR_B(node,EXPR_NODE_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS2)=0;
    if(EXPR_W(expression,EXPR_OP)==EOP_SYMBOL && (GET_PREPARED_FLAGS(EXPR_W(expression,EXPR_LEFT))&0x10))
        mode=0x0F;
    EXPR_W(node,EXPR_TYPE)=MAKE_POINTER_TYPE(type,force?0x10:mode,(unsigned char)0);
    if((EXPR_W(expression,EXPR_OP)==EOP_LOCAL || EXPR_W(expression,EXPR_OP)==4 || EXPR_W(expression,EXPR_OP)==7) &&
       MODEL_FAR_DATA==0 && OPTION_DS_NOT_SS)
        TYPE_B(EXPR_W(node,EXPR_TYPE),TYPE_PTR_MODE)=3;
    EXPR_W(node,EXPR_KIND)=(unsigned int)GET_TYPE_KIND_HOOK(EXPR_W(node,EXPR_TYPE));
    return node;
}

/* CPP_NEW_TEMPORARY: creates a local temporary of 'type' and returns its storage
   record. */
unsigned int far pascal CPP_NEW_TEMPORARY(unsigned int type)
{
    return PREPARE_SYMBOL(CREATE_LOCAL_TEMP(type));
}

/* Returns its argument. */
unsigned int far pascal STORAGE_IDENTITY(unsigned int value)
{
    return value;
}
#endif
