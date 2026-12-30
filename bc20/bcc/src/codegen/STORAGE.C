/* target: ovr057_C76UNIT */
/* opts: -mm -y -G -O -Z -p -Y -rd */
/* Role: code generation: queries and setters for symbol storage records and type classes,
   runtime helper symbol declaration, parameter counts; the back end calls them through
   its hook variables. Entry points: CPP_SYMBOL_OFFSET, CPP_SYMBOL_SEGMENT, CPP_SYMBOL_CLASS,
   CPP_TYPE_KIND, CPP_SYMBOL_ELEMENT_KIND, CPP_SYMBOL_VAR_ENTRY, CPP_MARK_HAS_FRAME,
   CPP_SET_SYMBOL_OFFSET (+17 more). Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: small services the back end asks of the front end, outside the back-end
   overlays. Most take a 'storage' handle: the prepared storage record of a symbol, made by
   PREPARE_SYMBOL (cpp/CPPSCOPE.C). Records of autos and parameters live in
   STORAGE_POOL_SEG and the handle is the record offset with bit 0 set; all others live in
   CSYM_POOL_SEG and the handle is the plain offset (hence the repeated 'storage&1' test).
   The 10-byte record is {head, value, extra, symbol, flags} at offsets 0, 2, 4, 6, 8:
   'value' is the segment id (for a register variable the register, see
   CPP_SET_SYMBOL_REGISTER), 'extra' the intrinsic number of an intrinsic function (read
   here as CPP_SYMBOL_OFFSET), 'symbol' the front-end symbol, 'flags' a flag word.
   The rest are type queries (class byte, near-pointer mode, function flags, size),
   declaration of run-time helper symbols, the parameter count of a function type, an
   address-of node builder and a temporary allocator. The table of their addresses in the
   data segment stands in the order of the back end's hook variables (CPP_SYMBOL_SEGMENT
   for GET_SYMBOL_SEGMENT_HOOK, CPP_SET_SYMBOL_REGISTER for REGVAR_ASSIGNED_HOOK,
   CPP_SET_SYMBOL_VAR_ENTRY for SET_SYMBOL_VARIABLE_HOOK and so on). */
#include <dos.h>
#include "STORAGE.H"
#include "TOKEN.H"
#include "EXPROP.H"
#include "POOL.H"
#include "IDE.H"
#include "OMF.H"

/* CPP_SYMBOL_OFFSET: the number of the intrinsic function that storage stands for. In
   this file storage with bit 0 set is a record in STORAGE_POOL_SEG, without it a record
   of the C symbol table. */
unsigned int far pascal CPP_SYMBOL_OFFSET(register unsigned int storage)
{
    if(storage&1) return AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+4);
    else return AT_W(CSYM_POOL_SEG,storage+4);
}

/* CPP_SYMBOL_SEGMENT: the segment of a storage record. */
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
   itself, the base kind for an enum, and TK_STRUCT for a pointer to a member function
   (a near pointer of mode TO_MEMBER to a function) when CPP_MODE is set. */
unsigned char far pascal CPP_TYPE_KIND(register unsigned int type)
{
    if(CPP_MODE && TYPE_W(type,TYPE_KIND)==TK_NEAR_PTR && TYPE_B(type,TYPE_PTR_MODE)==TO_MEMBER &&
       (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&POINTER_KIND) && TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_KIND)==TK_FUNCTION)
        return TK_STRUCT;
    return TYPE_W(type,TYPE_KIND)==TK_ENUM ? TYPE_B(ENUM_BASE_TYPE(type),TYPE_KIND) : TYPE_B(type,TYPE_KIND);
}

/* CPP_SYMBOL_ELEMENT_KIND: the same classification for the type TYPE_HOOK gives for
   'storage', after stripping array levels to the element type. */
unsigned char far pascal CPP_SYMBOL_ELEMENT_KIND(unsigned int storage)
{
    register unsigned int type;
    type=TYPE_HOOK(storage);
    while(TYPE_W(type,TYPE_KIND)==TK_ARRAY) type=TYPE_W(type,TYPE_TARGET);
    if(CPP_MODE && TYPE_W(type,TYPE_KIND)==TK_NEAR_PTR && TYPE_B(type,TYPE_PTR_MODE)==TO_MEMBER &&
       (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&POINTER_KIND) && TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_KIND)==TK_FUNCTION)
        return TK_STRUCT;
    return TYPE_W(type,TYPE_KIND)==TK_ENUM ? TYPE_B(ENUM_BASE_TYPE(type),TYPE_KIND) : TYPE_B(type,TYPE_KIND);
}

/* CPP_SYMBOL_VAR_ENTRY: the first word of a storage record: the code generator's
   variable-table entry of the symbol, 0 while it has none (see FIND_OR_ADD_VARIABLE). */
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
#ifdef TC101
void far pascal CPP_SET_SYMBOL_OFFSET(register unsigned int storage,unsigned int value)
#else
void far pascal CPP_SET_SYMBOL_OFFSET(register unsigned int storage,register unsigned int value)
#endif
{
    if(storage&1) AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+4)=value;
    else AT_W(CSYM_POOL_SEG,storage+4)=value;
}

/* CPP_SET_SYMBOL_SEGMENT: sets the record's segment id. */
#ifdef TC101
void far pascal CPP_SET_SYMBOL_SEGMENT(register unsigned int storage,unsigned int segment)
#else
void far pascal CPP_SET_SYMBOL_SEGMENT(register unsigned int storage,register unsigned int segment)
#endif
{
    if(storage&1) AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+2)=segment;
    else AT_W(CSYM_POOL_SEG,storage+2)=segment;
}

/* CPP_SET_SYMBOL_REGISTER: the symbol has become a register variable: sets bit 8 in the
   flag word and stores register 'reg' where other records have the segment id
   (ASSIGN_REGISTER_VARIABLES calls it with the register number). */
#ifdef TC101
void far pascal CPP_SET_SYMBOL_REGISTER(register unsigned int storage,unsigned int reg)
#else
void far pascal CPP_SET_SYMBOL_REGISTER(register unsigned int storage,register unsigned int reg)
#endif
{
    if(storage&1) {
        AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+8)|=8;
        AT_W(STORAGE_POOL_SEG,(storage&0xFFFE)+2)=reg;
    } else {
        AT_W(CSYM_POOL_SEG,storage+8)|=8;
        AT_W(CSYM_POOL_SEG,storage+2)=reg;
    }
}

/* CPP_SET_SYMBOL_VAR_ENTRY: sets word 0 of the record, the variable-table entry. */
#ifdef TC101
void far pascal CPP_SET_SYMBOL_VAR_ENTRY(register unsigned int storage,unsigned int value)
#else
void far pascal CPP_SET_SYMBOL_VAR_ENTRY(register unsigned int storage,register unsigned int value)
#endif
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

/* CPP_SIZE_OF_TYPE: the size of a type in bytes. */
long far pascal CPP_SIZE_OF_TYPE(unsigned int type)
{
    return TYPE_SIZE(type);
}

/* CPP_BASIC_TYPE: the basic type of kind index. */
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

#if !defined(TC101) || defined(IDE)
/* TYPE_KIND_OF: the kind of a type, as a byte. */
#ifdef TC101
unsigned char far pascal TYPE_KIND_OF(unsigned int type)
{
    _BX=type;
    return *(unsigned char far *)MK_FP(TYPE_POOL,_BX+TYPE_KIND);
}
#else
unsigned char far pascal TYPE_KIND_OF(register unsigned int type)
{
    return TYPE_B(type,TYPE_KIND);
}
#endif
#endif
#endif

#ifndef IDE     /* the IDE has the rest in another segment */
/* CPP_DECLARE_RUNTIME_SYMBOL: returns the storage record for the run-time helper named
   'name', declaring it as a global function of type RUNTIME_HELPER_FUNC_TYPE the first
   time. The symbol is marked SFLAG_USED; on first declaration SFLAG_PASCAL follows
   'is_pascal', and with CPP_MODE the linkage is set to 2 (as for main). */
#ifdef TC101
unsigned int far pascal CPP_DECLARE_RUNTIME_SYMBOL(char near *name,unsigned int is_pascal)
#else
unsigned int far pascal CPP_DECLARE_RUNTIME_SYMBOL(register char near *name,unsigned int is_pascal)
#endif
{
    register unsigned int symbol;

    symbol=FIND_NAME_IN_LIST(BCC_SYMBOL_CREATE((char far *)name,0),GLOBAL_SCOPE_NAMES);
    if(symbol) {
        SYM_B(symbol,SYM_FLAGS)|=SFLAG_USED;
        return PREPARE_SYMBOL(symbol);
    }
    symbol=DECLARE_GLOBAL_SYMBOL((char far *)name,RUNTIME_HELPER_FUNC_TYPE,0,0);
    SYM_B(symbol,SYM_FLAGS)|=SFLAG_USED;
    if(is_pascal) SYM_B(symbol,SYM_FLAGS)|=SFLAG_PASCAL;
    else SYM_B(symbol,SYM_FLAGS)&=~SFLAG_PASCAL;
    if(CPP_MODE) SYM_W(symbol,SYM_LINKAGE)=2;
    KEEP_POOL_RECORDS((unsigned char)0);
    return PREPARE_SYMBOL(symbol);
}

/* CPP_IS_STRING_LITERAL: whether storage is that of a string literal. Nothing is known to call it. */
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
   pointer type points to). Returns 0x7FFF for a function without a prototype
   (FUNCF_NO_PROTOTYPE). One is added for a hidden parameter when the function returns a
   struct, union or class (TAG_KIND) that is not returned in registers: size above 4 or
   exactly 3, or a class with a constructor (TYPEF_CTOR). */
unsigned int far pascal CPP_COUNT_PARAMETERS(register unsigned int type)
{
#ifdef TC101
    unsigned int count;
    unsigned int parameter;
    unsigned int size;
    register unsigned int result_type;
#else
    unsigned int parameter;
    unsigned int result_type;
    unsigned int size;
    register unsigned int count;
#endif

    if(EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&POINTER_KIND) type=TYPE_W(type,TYPE_TARGET);
    if(TYPE_B(type,TYPE_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE) return 0x7FFF;
    count=0;
    parameter=TYPE_W(type,TYPE_PARAMS);
    while(parameter) {
        parameter=FORMAL_W(parameter,FORMAL_NEXT);
        ++count;
    }
    result_type=TYPE_W(type,TYPE_TARGET);
    size=(unsigned int)TYPE_SIZE(result_type);
    if((EXPR_FLAGS[TYPE_W(result_type,TYPE_KIND)]&TAG_KIND) &&
       (size>4 || size==3 || (TYPE_B(result_type,TYPE_ATTRS)&TYPEF_CTOR)))
        ++count;
    return count;
}

/* CPP_ADDRESS_OF: builds '&expression' whose type is a pointer to 'type': pointer mode
   0x10 with 'force', 0x0F when the expression is a symbol whose storage flags have
   PREPF_FAR_DATA, else 0. Taking the address of something on the stack (EOP_LOCAL,
   EOP_REGISTER, EOP_ELLIPSIS) when DS is not SS (OPTION_DS_NOT_SS, MODEL_FAR_DATA clear)
   gives pointer mode 3, probably an SS-relative pointer. Returns the new node. */
unsigned int far pascal CPP_ADDRESS_OF(unsigned int type,register unsigned int expression,
    unsigned int force)
{
    unsigned int mode;
    register unsigned int node;

    mode=0;
    node=MAKE_UNARY_NODE(TOK_AMPERSAND,expression);
    EXPR_B(node,EXPR_NODE_FLAGS)=0;
    EXPR_B(node,EXPR_NODE_FLAGS2)=0;
    if(EXPR_W(expression,EXPR_OP)==EOP_SYMBOL && (GET_PREPARED_FLAGS(EXPR_W(expression,EXPR_LEFT))&PREPF_FAR_DATA))
        mode=0x0F;
    EXPR_W(node,EXPR_TYPE)=MAKE_POINTER_TYPE(type,force?0x10:mode,(unsigned char)0);
    if((EXPR_W(expression,EXPR_OP)==EOP_LOCAL || EXPR_W(expression,EXPR_OP)==EOP_REGISTER || EXPR_W(expression,EXPR_OP)==EOP_ELLIPSIS) &&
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

/* STORAGE_IDENTITY: returns its argument. */
unsigned int far pascal STORAGE_IDENTITY(unsigned int value)
{
    return value;
}
#endif
