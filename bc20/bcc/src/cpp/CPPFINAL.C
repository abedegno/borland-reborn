/* target: ovr069_C13UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: C++ classes: end-of-file processing: static initializer and destructor functions,
   virtual tables (with this-adjust thunks), pending inline and deferred definitions. Entry
   points: FLUSH_PENDING_INITIALIZERS, PROCESS_DEFERRED_DECLS. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: what the C++ compiler still has to emit when the source file has been
   read. PROCESS_DEFERRED_DECLS is the driver, run once at the end of the file (only
   while code generation is on). It
   - compiles the functions queued on PENDING_DEFINITION_LIST (QUEUE_DEFERRED_SYMBOL):
     out-of-line copies of inline functions and the bodies of compiler-declared special
     members (COMPILE_PENDING_DEFINITIONS, COMPILE_SPECIAL_MEMBER);
   - builds the static constructor function _STCON_ from the initializations queued on
     FILE_INIT_EXPR_QUEUE (BUILD_STATIC_CONSTRUCTORS) and the static destructor function
     _STDES_ from TEMP_DESTRUCTOR_LIST (BUILD_STATIC_DESTRUCTORS), registered in the
     start-up and exit tables;
   - emits the virtual tables of the classes on VTABLE_CLASS_LIST (EMIT_USED_VTABLES), and
     repeats until no new function was queued (emitting a table can queue functions);
   - writes the initial data of temporaries left on PENDING_INIT_LIST
     (FLUSH_PENDING_INITIALIZERS, also called from elsewhere).
   Virtual tables: one table symbol per class (TAG_VTABLE_SYMBOL) holds the parts for
   the class and for each base subobject that needs its own pointer, in the order
   BUILD_VPTR_INITS in CPPCTOR.C assumes. For each part COLLECT_INHERITED_VIRTUALS
   collects the virtual functions by slot (sorted 6-byte records key/symbol/offset in
   VTABLE_SLOT_POOL, made by FIND_VTABLE_SLOT), APPLY_OVERRIDERS and
   OVERRIDE_ALONG_PATHS find the final overrider of each slot along the derivation path,
   and EMIT_VTABLE_SLOTS writes the entries: the function's address,
   NEAR/FAR_PURE_ERROR_SYMBOL for a pure virtual function (SYMF_PURE_VIRTUAL), or a
   this-adjusting thunk (NEW_THUNK_SYMBOL, emitted by EMIT_THUNKS) when the overrider
   lives at another offset. Path records (BASE_PATH_POOL_SEG, 8 bytes: 0 parent, 2
   child, 4 class type, 6 offset) form the chain from the complete class down to the
   subobject being filled. A class with dynamically dispatched (DDVT) functions
   (TAGF_DDVT_CLASS, SYMF_DDVT) gets a header first (EMIT_DDVT_HEADER).
   VTABLE_MODE is the virtual table mode: 1 (VTABLES_EXTERNAL) emits no tables, 2
   (VTABLES_PUBLIC) emits every table, 3 puts tables, thunks and inline copies in segments
   of their own named after the mangled name; probably the -V option (external, public,
   smart virtual tables).
   The local macros read a field of a record: SW a symbol, TW a type, LW a tag body, MW
   a member, PW a base class, DW a CONS cell, XW an expression node; a B in place of the
   W reads a byte. QW(n,10) and QW(n,12) are the link and the tree of a packed
   expression; FW(n,0), (n,2), (n,4) the next, symbol and packed tree of a
   PENDING_INIT_LIST record. */
#include <dos.h>
#include "CPPFINAL.H"
#include "TOKEN.H"
#include "POOL.H"
#include "SYMCLASS.H"
#include "OMF.H"
#include "VERSION.H"

#define DEF_POSITION (*(long *)&FUNCTION_DEF_POSITION)   /* a long: the position in the file */
#ifdef TC101
/* 1.01 keeps the function flags in a byte. */
#define FUNC_FLAGS_OF(s) SYM_B(s,SYM_FUNC_FLAGS)
#define REGISTER_101 register           /* a variable that only 1.01 keeps in a register */
#else
#define FUNC_FLAGS_OF(s) SYM_W(s,SYM_FUNC_FLAGS)
#define REGISTER_101
#endif

#define TW(n,o) AT_W(TYPE_POOL,(unsigned int)(n)+(o))
#define TB(n,o) AT_B(TYPE_POOL,(unsigned int)(n)+(o))
#define SW(n,o) AT_W(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define SB(n,o) AT_B(SYMBOL_POOL_SEG,(unsigned int)(n)+(o))
#define LW(n,o) AT_W(TAG_BODY_POOL_SEG,(unsigned int)(n)+(o))
#define MW(n,o) AT_W(MEMBER_SEGMENT,(unsigned int)(n)+(o))
#define MB(n,o) AT_B(MEMBER_SEGMENT,(unsigned int)(n)+(o))
#define PW(n,o) AT_W(BASE_LIST_SEG,(unsigned int)(n)+(o))
#define PB(n,o) AT_B(BASE_LIST_SEG,(unsigned int)(n)+(o))
#define CW(n,o) AT_W(BASE_PATH_POOL_SEG,(unsigned int)(n)+(o))
#define QW(n,o) AT_W(PACKED_EXPR_POOL_SEG,(unsigned int)(n)+(o))
#define DW(n,o) AT_W(CONS_CELL_POOL_SEG,(unsigned int)(n)+(o))
#define FW(n,o) AT_W(INIT_RECORD_POOL_SEG,(unsigned int)(n)+(o))
#define XW(n,o) AT_W(EXPR_POOL_SEG,(unsigned int)(n)+(o))
#define SLOT(base,i) (*(struct VtableSlot far *)MK_FP(VTABLE_SLOT_POOL.segment,\
    (unsigned int)(base)+(int)(i)*(int)sizeof(struct VtableSlot)))
#define BW(n,o) AT_W(THUNK_POOL.segment,(unsigned int)(n)+(o))

/* BEGIN_STARTUP_FUNCTION: declares a static function void name(void) (one of the start-up and exit
   functions), marks it defined and used, opens its body with no source position and
   returns its prepared storage record. */
static unsigned int near pascal BEGIN_STARTUP_FUNCTION(char far *name)
{
    register unsigned int symbol;
    symbol=DECLARE_GLOBAL_SYMBOL(name,VOID_NOARG_FUNC_TYPE,0,0);
    SB(symbol,SYM_STORAGE_CLASS)=(SB(symbol,SYM_STORAGE_CLASS)&7)|0x18;
    SB(symbol,SYM_FLAGS)|=(SFLAG_INITIALIZED|SFLAG_USED);
    FUNC_FLAGS_OF(symbol)|=SYMF_ADDRESS_TAKEN;
    CURRENT_TOKEN_FILE=0;
    CURRENT_TOKEN_LINE=0;
    CURRENT_SOURCE_FILE=0;
    FUNCTION_DEF_LINE=0;
    DEF_POSITION=0;
    BEGIN_FUNCTION_BODY(symbol,VOID_NOARG_FUNC_TYPE);
    return PREPARE_SYMBOL(symbol);
}

/* BUILD_STATIC_CONSTRUCTORS: builds _STCON_, the function that runs the file's static
   initializations, from the packed-expression list head (newest first, so it is
   reversed into source order first). Registered as a start-up entry with priority
   0x20. Nothing is made when the list is empty. */
static void near pascal BUILD_STATIC_CONSTRUCTORS(unsigned int head)
{
    register unsigned int reversed;
    register unsigned int node;
    reversed=0;
    while(head) {
        node=head;
        head=QW(node,10);
        QW(node,10)=reversed;
        reversed=node;
    }
    STARTUP_BODY_ACTIVE=1;
    if(reversed) {
        CODE_SEGMENT_ID=DEFAULT_CODE_SEGMENT_ID;
        ADD_STARTUP_ENTRY(BEGIN_STARTUP_FUNCTION(STR__STCON_),0x20);
        while(reversed) {
            APPEND_ANALYZED_EXPRESSION(UNPACK_EXPR_TREE(QW(reversed,12)));
            reversed=QW(reversed,10);
        }
        END_FUNCTION_BODY();
        STARTUP_BODY_ACTIVE=0;
    }
}

/* BUILD_STATIC_DESTRUCTORS: builds _STDES_, the exit function that destroys the file's static
   objects, from the TDTOR list node (newest first, so destruction runs in reverse
   order of construction). */
static void near pascal BUILD_STATIC_DESTRUCTORS(register unsigned int node)
{
    if(node) {
        CODE_SEGMENT_ID=DEFAULT_CODE_SEGMENT_ID;
        STARTUP_BODY_ACTIVE=1;
        ADD_EXIT_ENTRY(BEGIN_STARTUP_FUNCTION(STR__STDES_),0x20);
        while(node) {
            APPEND_ANALYZED_EXPRESSION(UNPACK_EXPR_TREE(AT_W(TEMP_ENTRY_POOL_SEG,node+TDTOR_EXPR)));
            node=AT_W(TEMP_ENTRY_POOL_SEG,node);
        }
        END_FUNCTION_BODY();
        STARTUP_BODY_ACTIVE=0;
    }
}

/* COMPILE_SPECIAL_MEMBER: compiles the body of a special member that the compiler
   declared for a class (default or copy constructor, assignment, destructor; see
   IMPLMEMB.C): the expression comes from BUILD_SPECIAL_MEMBER_BODY. A function
   returning a value gets a return statement (node built with TOK_RETURN): a constructor
   returns this, an assignment returns *this (the dereferenced expression). Warnings are
   suppressed. */
static void near pascal COMPILE_SPECIAL_MEMBER(register unsigned int symbol)
{
    unsigned int result_type;
    unsigned char member;
    register unsigned int expression;
    ++SUPPRESS_WARNINGS_DEPTH;
    member=SW(symbol,SYM_FUNC_KIND)==FK_CONSTRUCTOR;
    CURRENT_SOURCE_FILE=0;
    FUNCTION_DEF_LINE=0;
    DEF_POSITION=0;
    if(SB(symbol,SYM_FLAGS)&SFLAG_MEMBER)
        CURRENT_CLASS_TYPE=SW(SW(symbol,SYM_OWNER_CLASS),SYM_TYPE);
    BEGIN_FUNCTION_BODY(symbol,SW(symbol,SYM_TYPE));
    CTOR_THIS_SYMBOL=LOOKUP_NAME(THIS_NAME);
    result_type=TW(CURRENT_FUNCTION_TYPE,TYPE_TARGET);
    expression=BUILD_SPECIAL_MEMBER_BODY(symbol);
    if(result_type==VOID_TYPE)
        APPEND_ANALYZED_EXPRESSION(expression);
    else {
        expression=member ? JOIN_COMMA_EXPR(expression,BUILD_THIS_NODE(CTOR_THIS_SYMBOL))
            : MAKE_UNARY_NODE(TOK_STAR,expression);
        expression=MAKE_BINARY_NODE(TOK_RETURN,0,expression);
        XW(expression,EXPR_TYPE)=result_type;
#ifndef TC101
        expression=SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(expression,VOID_TYPE),0);
#endif
        APPEND_RETURN_JUMP_BLOCK(expression,NO_SOURCE_LOCATION);
    }
    END_FUNCTION_BODY();
    CURRENT_CLASS_TYPE=0;
    --SUPPRESS_WARNINGS_DEPTH;
}

/* COMPILE_PENDING_DEFINITIONS: empties PENDING_DEFINITION_LIST in the order the
   functions were queued, compiling each: a recorded inline body (inline kind 1) with
   COMPILE_INLINE_BODY, otherwise a special member with COMPILE_SPECIAL_MEMBER. */
static void near pascal COMPILE_PENDING_DEFINITIONS(void)
{
    register unsigned int reversed=PENDING_DEFINITION_LIST;
    register unsigned int node;
    for(reversed=0;PENDING_DEFINITION_LIST;) {
        node=PENDING_DEFINITION_LIST;
        PENDING_DEFINITION_LIST=DW(PENDING_DEFINITION_LIST,CONS_NEXT);
        DW(node,CONS_NEXT)=reversed;
        reversed=node;
    }
    ++SUPPRESS_WARNINGS_DEPTH;
    while(reversed) {
        if(NO_ERRORS_YET) {
            if((SB(DW(reversed,CONS_VALUE),SYM_INLINE_ACCESS)&3)==1)
                COMPILE_INLINE_BODY(DW(reversed,CONS_VALUE),1);
            else
                COMPILE_SPECIAL_MEMBER(DW(reversed,CONS_VALUE));
        }
        node=reversed;
        reversed=DW(reversed,CONS_NEXT);
        LIST_CELL_FREE(node);
    }
    --SUPPRESS_WARNINGS_DEPTH;
}

/* FLUSH_PENDING_INITIALIZERS: writes the initial data of each temporary on
   PENDING_INIT_LIST (queued by MAKE_INITIALIZED_TEMP and LOWEREXP.C) into its symbol's
   segment and removes it from the list. With partial set only symbols of storage class
   SC_BLOCK_STATIC are done (probably those whose storage is ready now); the others stay
   queued. */
void far pascal FLUSH_PENDING_INITIALIZERS(unsigned char partial)
{
    REGISTER_101 unsigned int expression;
    register unsigned int node=PENDING_INIT_LIST;
    REGISTER_20 unsigned int previous=0;
    unsigned int saved;
    for(previous=0,node=PENDING_INIT_LIST;node;node=FW(node,MINIT_NEXT)) {
        if(partial && (SB(FW(node,MINIT_TARGET),SYM_STORAGE_CLASS)>>3)!=SC_BLOCK_STATIC) {
            previous=node;
            continue;
        }
        saved=SELECT_SYMBOL_STREAM(FW(node,MINIT_TARGET));
        for(expression=FW(node,MINIT_EXPR);expression;expression=QW(expression,10))
            EMIT_CONST_INIT_VALUE(UNPACK_EXPR_TREE(QW(expression,12)));
        SET_STREAM(saved);
        if(!previous)
            PENDING_INIT_LIST=FW(node,MINIT_NEXT);
        else
            FW(previous,MINIT_NEXT)=FW(node,MINIT_NEXT);
    }
}

/* NEW_THUNK_SYMBOL: makes the thunk symbol for a virtual table entry that must adjust this by
   offset before jumping to function symbol: a temporary symbol (far when the function
   is far), recorded with offset and function in a 6-byte entry of THUNK_POOL for
   EMIT_THUNKS. The function is queued (QUEUE_DEFERRED_SYMBOL) since its address is
   now needed. */
static unsigned int near pascal NEW_THUNK_SYMBOL(unsigned int offset,unsigned int symbol)
{
    unsigned int prepared;
    register unsigned int entry;
    register unsigned int binding;
    binding=CREATE_TEMP_SYMBOL(INT_TYPE,1);
    prepared=PREPARE_SYMBOL(binding);
    SET_SYMBOL_SEGMENT_HOOK(prepared,0xFFFF);
    if(TB(SW(symbol,SYM_TYPE),TYPE_FUNC_FLAGS)&FUNCF_FAR) {
        SB(binding,SYM_FLAGS)|=SFLAG_FAR;
        CLEAR_PREPARED_FLAGS(prepared,4);
        SET_PREPARED_FLAGS(prepared,PREPF_FAR_DATA);
    }
    entry=POOL_ALLOC(&THUNK_POOL.segment,6);
    BW(entry,0)=offset;
    BW(entry,2)=symbol;
    QUEUE_DEFERRED_SYMBOL(symbol);
    BW(entry,4)=binding;
    return binding;
}

#ifdef TC101     /* 1.01 builds the slots in an array of EMIT_VTABLE, not in a pool */
/* EMIT_VTABLE_SLOTS: writes the count+1 entries of the slot table as constant data into
   the current stream; *size gets the bytes written. An offset above 0 is not used. */
static void near pascal EMIT_VTABLE_SLOTS(int count,struct VtableSlot far *table,unsigned int far *size)
{
    unsigned int expression;
    register unsigned int symbol;
    register int index;
    *size=0;
    for(index=0;index<=count;++index) {
        if((int)table[index].offset>0)
            table[index].offset=0;
        symbol=table[index].symbol;
        if(FUNC_FLAGS_OF(symbol)&SYMF_PURE_VIRTUAL)
            symbol=(TB(SW(symbol,SYM_TYPE),TYPE_FUNC_FLAGS)&FUNCF_FAR)?FAR_PURE_ERROR_SYMBOL:NEAR_PURE_ERROR_SYMBOL;
        else if(table[index].offset)
            symbol=NEW_THUNK_SYMBOL(table[index].offset,symbol);
        expression=BUILD_SYMBOL_EXPR(symbol);
        *size+=(unsigned int)TYPE_SIZE(XW(expression,EXPR_TYPE));
        EMIT_CONST_INIT_VALUE(expression);
    }
}

/* FIND_VTABLE_SLOT: finds or inserts the slot with virtual index key in the sorted table
   (binary search over *count+1 slots, *count being the last index); a new slot has no
   function yet and *count grows. */
static struct VtableSlot far * near pascal FIND_VTABLE_SLOT(unsigned int key,
    struct VtableSlot far *table,int far *count)
{
    int low;
    struct VtableSlot far *position;
    struct VtableSlot far *end;
    register int middle;
    int high;
    high=*count;
    low=0;
    middle=0;
    while(low<=high) {
        middle=(low+high)/2;
        position=&table[middle];
        if(position->key==key)
            return position;
        if(position->key>key)
            high=middle-1;
        else
            low=middle+1;
    }
    position=&table[high+1];
    ++*count;
    for(end=&table[*count];end>position;--end)
        *end=end[-1];
    position->key=key;
    position->symbol=0;
    return position;
}

/* COLLECT_VIRTUALS: enters every virtual function of class type, which lies at offset,
   into its slot, unless the slot already has a function: classes are visited most
   derived first, so the overriding function wins. */
static void near pascal COLLECT_VIRTUALS(unsigned int type,unsigned int offset,int far *count,
    struct VtableSlot far *table)
{
    struct VtableSlot far *slot;
    register unsigned int symbol;
    register unsigned int member=LW(CLASS_BODY(type),TAG_MEMBERS);
    for(member=LW(CLASS_BODY(type),TAG_MEMBERS);member;member=MW(member,MEMB_NEXT)) {
        if((MB(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FUNCTION) {
            for(symbol=MW(member,MEMB_VALUE);symbol;symbol=SW(symbol,SYM_NEXT_OVERLOAD)) {
                if(SW(symbol,SYM_VIRTUAL_INDEX)>0) {
                    slot=FIND_VTABLE_SLOT(SW(symbol,SYM_VIRTUAL_INDEX),table,count);
                    if(!slot->symbol) {
                        slot->symbol=symbol;
                        slot->offset=offset;
                    }
                }
            }
        }
    }
}

/* COLLECT_INHERITED_VIRTUALS: fills the slot table for class type, which lies at offset,
   and the chain of bases that share its table pointer (BASE_USED); *count is the last
   slot index, -1 when the class has no virtual table. */
static void near pascal COLLECT_INHERITED_VIRTUALS(register unsigned int type,unsigned int offset,
    int far *count,struct VtableSlot far *table)
{
    register unsigned int base;
    *count=-1;
    if(LW(CLASS_BODY(type),TAG_VTABLE_SIZE)>0) {
        while(type) {
            COLLECT_VIRTUALS(type,offset,count,table);
            base=LW(CLASS_BODY(type),TAG_BASES);
            type=0;
            while(base) {
                if(PB(base,BASE_USED)) {
                    type=PW(base,BASE_TYPE);
                    offset=offset+PW(base,BASE_OFFSET);
                }
                base=PW(base,BASE_NEXT);
            }
        }
    }
}

/* APPLY_OVERRIDERS: path is the chain of classes from the complete object down to the
   subobject whose table is being filled, which lies at offset. For each slot it
   searches the classes from the top (most derived) down for a function with the same
   name and signature (SAME_SIGNATURE); the first found replaces the slot's function,
   and the slot's offset becomes the difference between that class's offset and the
   subobject's, the this adjustment a thunk must make. */
static void near pascal APPLY_OVERRIDERS(unsigned int path,unsigned int offset,int count,
    struct VtableSlot far *table)
{
    int index;
    unsigned int name;
    unsigned int type;
    unsigned int member;
    register unsigned int node;
    register unsigned int symbol;
    if(path) {
        for(index=0;index<=count;++index) {
            name=SW(table[index].symbol,SYM_NAME);
            type=SW(table[index].symbol,SYM_TYPE);
            node=path;
            while(CW(node,0))
                node=CW(node,0);
            while(node) {
                member=FIND_MEMBER_BY_NAME(name,CW(node,4));
                for(symbol=MW(member,MEMB_VALUE);symbol;symbol=SW(symbol,SYM_NEXT_OVERLOAD)) {
                    if(SAME_SIGNATURE(SW(symbol,SYM_TYPE),type)) {
                        table[index].symbol=symbol;
                        table[index].offset=CW(node,6)-offset;
                        break;
                    }
                }
                if(symbol)
                    break;
                node=CW(node,2);
            }
        }
    }
}

/* EMIT_BASE_VTABLES: emits the table parts of class type (at offset in the complete class)
   and recursively of its non-virtual bases. A base that shares its derived class's
   table pointer (indirect, BASE_USED) emits nothing itself. parent is the last entry of
   the path chain down to type, table room for the slots; *size adds up the bytes
   emitted. */
static void near pascal EMIT_BASE_VTABLES(unsigned int type,unsigned int offset,
    unsigned int parent,unsigned char indirect,struct VtableSlot far *table,unsigned int far *size)
{
    int count;
    unsigned int emitted;
    register unsigned int base;
    register unsigned int path;
    if(!indirect) {
        COLLECT_INHERITED_VIRTUALS(type,offset,&count,table);
        APPLY_OVERRIDERS(parent,offset,count,table);
        EMIT_VTABLE_SLOTS(count,table,&emitted);
        *size+=emitted;
    }
    base=LW(CLASS_BODY(type),TAG_BASES);
    if(base) {
        path=POOL_ALLOC_REUSE(&BASE_PATH_POOL_SEG,8);
        CW(path,0)=parent;
        CW(path,2)=0;
        CW(path,6)=offset;
        CW(path,4)=type;
        if(parent)
            CW(parent,2)=path;
        while(base) {
            if(!PB(base,BASE_VIRTUAL))
                EMIT_BASE_VTABLES(PW(base,BASE_TYPE),PW(base,BASE_OFFSET)+offset,path,PB(base,BASE_USED),table,size);
            base=PW(base,BASE_NEXT);
        }
        POOL_FREE_ITEM(&BASE_PATH_POOL_SEG,path);
        if(parent)
            CW(parent,2)=0;
    }
}

/* OVERRIDE_ALONG_PATHS: for a virtual base target, walks every derivation path from class type
   (at offset from target) down to it, extending the path chain (parent, linked both ways
   while the walk is inside), and runs APPLY_OVERRIDERS for each path that reaches
   target, so overriders declared in any branch that derives from the shared virtual
   base are found. */
static void near pascal OVERRIDE_ALONG_PATHS(unsigned int type,unsigned int offset,
    unsigned int target,unsigned int parent,int count,struct VtableSlot far *table)
{
    register unsigned int base;
    unsigned int path;
    path=POOL_ALLOC_REUSE(&BASE_PATH_POOL_SEG,8);
    CW(path,0)=parent;
    CW(path,2)=0;
    CW(path,6)=offset;
    CW(path,4)=type;
    if(parent)
        CW(parent,2)=path;
    base=LW(CLASS_BODY(type),TAG_BASES);
    while(base) {
        if(PB(base,BASE_VIRTUAL) && PW(base,BASE_TYPE)==target)
            APPLY_OVERRIDERS(path,0,count,table);
        else
            OVERRIDE_ALONG_PATHS(PW(base,BASE_TYPE),PW(base,BASE_OFFSET)+offset,target,path,count,table);
        base=PW(base,BASE_NEXT);
    }
    POOL_FREE_ITEM(&BASE_PATH_POOL_SEG,path);
    if(parent)
        CW(parent,2)=0;
}

/* EMIT_VIRTUAL_BASE_VTABLES: emits the table of each virtual base of type. */
static void near pascal EMIT_VIRTUAL_BASE_VTABLES(unsigned int type,struct VtableSlot far *table,
    unsigned int far *size)
{
    int count;
    unsigned int emitted;
    register unsigned int node;
    register unsigned int old;
    node=COLLECT_VBASES(type);
    while(node) {
        COLLECT_INHERITED_VIRTUALS(PW(node,BASE_TYPE),0,&count,table);
        OVERRIDE_ALONG_PATHS(type,-PW(node,BASE_OFFSET),PW(node,BASE_TYPE),0,count,table);
        EMIT_VTABLE_SLOTS(count,table,&emitted);
        *size+=emitted;
        old=node;
        node=PW(node,BASE_NEXT);
        POOL_FREE_ITEM(&BASE_LIST_SEG,old);
    }
}

#else
/* EMIT_VTABLE_SLOTS: writes the count+1 entries of the slot table (VTABLE_SLOT_POOL from offset
   0) as constant data into the current stream; *size gets the bytes written. */
static void near pascal EMIT_VTABLE_SLOTS(int count,unsigned int far *size)
{
    unsigned int expression;
    unsigned int base;
    unsigned int symbol;
    register int index;
    base=0;
    *size=0;
    for(index=0;index<=count;++index) {
        symbol=SLOT(base,index).symbol;
        if(FUNC_FLAGS_OF(symbol)&SYMF_PURE_VIRTUAL)
            symbol=(TB(SW(symbol,SYM_TYPE),TYPE_FUNC_FLAGS)&FUNCF_FAR)?FAR_PURE_ERROR_SYMBOL:NEAR_PURE_ERROR_SYMBOL;
        else if(SLOT(base,index).offset)
            symbol=NEW_THUNK_SYMBOL(SLOT(base,index).offset,symbol);
        expression=BUILD_SYMBOL_EXPR(symbol);
        *size+=(unsigned int)TYPE_SIZE(XW(expression,EXPR_TYPE));
        EMIT_CONST_INIT_VALUE(expression);
    }
}

/* FIND_VTABLE_SLOT: finds or inserts the slot record with virtual index key in the sorted table
   (binary search over *count+1 records, *count being the last index); a new record is
   cleared and *count grows. Returns the record's offset. */
static unsigned int near pascal FIND_VTABLE_SLOT(unsigned int key,int far *count)
{
    unsigned int base;
    int high;
    int low;
    int middle;
    register unsigned int position;
    register unsigned int end;
    base=0;
    high=*count;
    low=0;
    middle=0;
    while(low<=high) {
        middle=(low+high)/2;
        position=base+middle*6;
        if(SLOT(position,0).key==key)
            return position;
        if(SLOT(position,0).key>key)
            high=middle-1;
        else
            low=middle+1;
    }
    position=base+high*6+6;
    ++*count;
    end=POOL_ALLOC(&VTABLE_SLOT_POOL.segment,6);
    while(end>position) {
        SLOT(end,0)=SLOT(end,-1);
        end-=6;
    }
    SLOT(position,0).key=key;
    SLOT(position,0).symbol=0;
    SLOT(position,0).offset=0;
    return position;
}

/* COLLECT_VIRTUALS: enters every virtual function of class type (not the DDVT ones) into
   its slot, unless the slot already has a function: classes are visited most derived
   first, so the overriding function wins. */
static void near pascal COLLECT_VIRTUALS(unsigned int type,int far *count)
{
    unsigned int slot;
    unsigned int symbol;
    register unsigned int member=LW(CLASS_BODY(type),TAG_MEMBERS);
    for(member=LW(CLASS_BODY(type),TAG_MEMBERS);member;member=MW(member,MEMB_NEXT)) {
        if((MB(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FUNCTION) {
            for(symbol=MW(member,MEMB_VALUE);symbol;symbol=SW(symbol,SYM_NEXT_OVERLOAD)) {
                if(SW(symbol,SYM_VIRTUAL_INDEX)>0 && !(FUNC_FLAGS_OF(symbol)&SYMF_DDVT)) {
                    slot=FIND_VTABLE_SLOT(SW(symbol,SYM_VIRTUAL_INDEX),count);
                    if(!AT_W(VTABLE_SLOT_POOL.segment,slot+2)) {
                        AT_W(VTABLE_SLOT_POOL.segment,slot+2)=symbol;
                        AT_W(VTABLE_SLOT_POOL.segment,slot+4)=0;
                    }
                }
            }
        }
    }
}

/* COLLECT_INHERITED_VIRTUALS: fills the slot table for class type and the chain of bases that
   share its table pointer (BASE_USED); *count is the last slot index, -1 when the class
   has no virtual table. */
static void near pascal COLLECT_INHERITED_VIRTUALS(register unsigned int type,int far *count)
{
    register unsigned int base;
    *count=-1;
    if(LW(CLASS_BODY(type),TAG_VTABLE_SIZE)>0) {
        while(type) {
            COLLECT_VIRTUALS(type,count);
            base=LW(CLASS_BODY(type),TAG_BASES);
            type=0;
            while(base) {
                if(PB(base,BASE_USED))
                    type=PW(base,BASE_TYPE);
                base=PW(base,BASE_NEXT);
            }
        }
    }
}

/* APPLY_OVERRIDERS: path is the chain of classes from the complete object down to the
   subobject whose table is being filled, which lies at offset. For each slot it
   searches the classes from the top (most derived) down for a function with the same
   name and signature (SAME_SIGNATURE); the first found replaces the slot's function,
   and the slot's offset becomes the difference between that class's offset and the
   subobject's, the this adjustment a thunk must make. */
static void near pascal APPLY_OVERRIDERS(unsigned int path,unsigned int offset,int count)
{
    unsigned int table;
    unsigned int name;
    unsigned int type;
    unsigned int symbol;
    unsigned int member;
    register unsigned int node;
    register int index;
    table=0;
    if(path) {
        for(index=0;index<=count;++index) {
            name=SW(SLOT(table,index).symbol,SYM_NAME);
            type=SW(SLOT(table,index).symbol,SYM_TYPE);
            node=path;
            while(CW(node,0))
                node=CW(node,0);
            while(node) {
                member=FIND_MEMBER_BY_NAME(name,CW(node,4));
                for(symbol=MW(member,MEMB_VALUE);symbol;symbol=SW(symbol,SYM_NEXT_OVERLOAD)) {
                    if(SAME_SIGNATURE(SW(symbol,SYM_TYPE),type)) {
                        SLOT(table,index).symbol=symbol;
                        SLOT(table,index).offset=CW(node,6)-offset;
                        break;
                    }
                }
                if(symbol)
                    break;
                node=CW(node,2);
            }
        }
    }
}

/* VBASE_PATH_OFFSET: the offset of virtual base type in the COLLECT_VBASES list path, or 0. */
static unsigned int near pascal VBASE_PATH_OFFSET(register unsigned int path,
    register unsigned int type)
{
    while(path) {
        if(CLASS_BODY(PW(path,BASE_TYPE))==CLASS_BODY(type))
            return PW(path,BASE_OFFSET);
        path=PW(path,BASE_NEXT);
    }
    return 0;
}

/* OVERRIDE_ALONG_PATHS: for a virtual base target, walks every derivation path from class type
   (at offset) down to it, extending the path chain (parent, linked both ways while
   the walk is inside), and runs APPLY_OVERRIDERS for each path that reaches target, so
   overriders declared in any branch that derives from the shared virtual base are
   found. Virtual bases on the way are placed with VBASE_PATH_OFFSET. */
static void near pascal OVERRIDE_ALONG_PATHS(unsigned int type,unsigned int offset,
    unsigned int target,unsigned int bases,unsigned int parent,int count)
{
    unsigned int displacement;
    register unsigned int base;
    register unsigned int path;
    path=POOL_ALLOC_REUSE(&BASE_PATH_POOL_SEG,8);
    CW(path,0)=parent;
    CW(path,2)=0;
    CW(path,6)=offset;
    CW(path,4)=type;
    if(parent)
        CW(parent,2)=path;
    base=LW(CLASS_BODY(type),TAG_BASES);
    while(base) {
        displacement=PB(base,BASE_VIRTUAL) ? VBASE_PATH_OFFSET(bases,PW(base,BASE_TYPE)) : PW(base,BASE_OFFSET)+offset;
        if(CLASS_BODY(PW(base,BASE_TYPE))==CLASS_BODY(target))
            APPLY_OVERRIDERS(path,displacement,count);
        else
            OVERRIDE_ALONG_PATHS(PW(base,BASE_TYPE),displacement,target,bases,path,count);
        base=PW(base,BASE_NEXT);
    }
    POOL_FREE_ITEM(&BASE_PATH_POOL_SEG,path);
    if(parent)
        CW(parent,2)=0;
}

/* EMIT_BASE_VTABLES: emits the table parts of class type (at offset in the complete class root)
   and recursively of its non-virtual bases. A base that shares its derived class's
   table pointer (indirect, BASE_USED) emits nothing itself. bases is the virtual base
   list when the part belongs to a virtual base subobject (then OVERRIDE_ALONG_PATHS also looks in
   the other branches). *size adds up the bytes emitted. */
static void near pascal EMIT_BASE_VTABLES(unsigned int type,unsigned int root,
    unsigned int bases,unsigned int offset,unsigned int parent,
    unsigned char indirect,unsigned int far *size)
{
    int count;
    unsigned int emitted;
    register unsigned int base;
    register unsigned int path;
    if(!indirect) {
        COLLECT_INHERITED_VIRTUALS(type,&count);
        APPLY_OVERRIDERS(parent,offset,count);
        if(bases)
            OVERRIDE_ALONG_PATHS(root,0,type,bases,0,count);
        EMIT_VTABLE_SLOTS(count,&emitted);
        *size+=emitted;
    }
    base=LW(CLASS_BODY(type),TAG_BASES);
    if(base) {
        path=POOL_ALLOC_REUSE(&BASE_PATH_POOL_SEG,8);
        CW(path,0)=parent;
        CW(path,2)=0;
        CW(path,6)=offset;
        CW(path,4)=type;
        if(parent)
            CW(parent,2)=path;
        while(base) {
            if(!PB(base,BASE_VIRTUAL))
                EMIT_BASE_VTABLES(PW(base,BASE_TYPE),root,bases,PW(base,BASE_OFFSET)+offset,path,PB(base,BASE_USED),size);
            base=PW(base,BASE_NEXT);
        }
        POOL_FREE_ITEM(&BASE_PATH_POOL_SEG,path);
        if(parent)
            CW(parent,2)=0;
    }
}

/* EMIT_VIRTUAL_BASE_VTABLES: emits the table parts of each virtual base of type, at its offset in
   the complete object. */
static void near pascal EMIT_VIRTUAL_BASE_VTABLES(unsigned int type,unsigned int far *size)
{
    register unsigned int node;
    register unsigned int bases;
    bases=COLLECT_VBASES(type);
    node=bases;
    while(node) {
        EMIT_BASE_VTABLES(PW(node,BASE_TYPE),type,bases,PW(node,BASE_OFFSET),0,0,size);
        node=PW(node,BASE_NEXT);
    }
    while(bases) {
        node=bases;
        bases=PW(bases,BASE_NEXT);
        POOL_FREE_ITEM(&BASE_LIST_SEG,node);
    }
}

#endif
/* THUNK_SEGMENT: the code segment for the class's thunks: with VTABLE_MODE 3 a new
   segment named after the mangled table symbol plus STR_VSF (far thunks, special set)
   or STR_VSN (near), otherwise the current CODE_SEGMENT_ID. */
static unsigned int near pascal THUNK_SEGMENT(REGISTER_20 unsigned int type,
    unsigned char special)
{
    char far *name;
    register unsigned int segment;
    segment=DEFAULT_CODE_SEGMENT_ID;
#ifdef TC101                    /* 1.01 makes a segment of its own in every mode */
    if(special)
        segment=segment|0x8000;
#else
    if(VTABLE_MODE!=3)
        return CODE_SEGMENT_ID;
    if(special)
        segment|=0x8000;
#endif
    name=MANGLE_SYMBOL_NAME(LW(CLASS_BODY(type),TAG_VTABLE_SYMBOL));
    name=STRING_APPEND(name,special?STR_VSF:STR_VSN);
    return DEFINE_SEGMENT_FIXED_ID(OBJ_EXTERN_INDEX++ +0x4000,segment,2,
        BCC_INTERN_STRING(name));
}

/* THIS_STACK_OFFSET: extra stack distance to this for a thunk of function type type: when
   the function returns a class through a hidden pointer (a class with constructors,
   or one whose size is not 1, 2 or 4), KIND_SIZE_TABLE[60] (probably the size of that
   hidden pointer), else 0. */
static int near pascal THIS_STACK_OFFSET(unsigned int type)
{
    register unsigned int result_type;
    register unsigned int width;
    result_type=TW(type,TYPE_TARGET);
    width=(unsigned int)TYPE_SIZE(result_type);
    if((EXPR_FLAGS[TW(result_type,TYPE_KIND)]&TAG_KIND) &&
        ((TB(result_type,TYPE_ATTRS)&TYPEF_CTOR) || (width!=1 && width!=2 && width!=4)))
#ifdef TC101
        return KIND_SIZE_TABLE[56];     /* bug in 1.01: the size of a _seg pointer, 2 */
#else
        return KIND_SIZE_TABLE[60];
#endif
    return 0;
}

/* EMIT_THUNKS: emits each thunk recorded by NEW_THUNK_SYMBOL: puts the thunk symbol in a near
   or far thunk segment (THUNK_SEGMENT, made on first use) and lets
   EMIT_THIS_ADJUST_THUNK_HOOK write code that adds the offset to this and jumps to the
   function. */
static void near pascal EMIT_THUNKS(unsigned int type)
{
    unsigned int end;
    REGISTER_20 unsigned int normal_label;
    REGISTER_101 unsigned int special_label;
    unsigned int label;
    unsigned int saved;
    unsigned int special;
    register unsigned int position;
    normal_label=0;
    special_label=0;
    end=THUNK_POOL.used;
    for(position=0;position<end;position+=6) {
        special=(SB(BW(position,4),SYM_FLAGS)&SFLAG_FAR)!=0;
        if(special) {
            if(!special_label)
                special_label=THUNK_SEGMENT(type,1);
            label=special_label;
        } else {
            if(!normal_label)
                normal_label=THUNK_SEGMENT(type,0);
            label=normal_label;
        }
        SET_SYMBOL_SEGMENT_HOOK(PREPARE_SYMBOL(BW(position,4)),label);
        saved=SELECT_SYMBOL_STREAM(BW(position,4));
        EMIT_THIS_ADJUST_THUNK_HOOK(PREPARE_SYMBOL(BW(position,2)),BW(position,0),special,
            THIS_STACK_OFFSET(SW(BW(position,2),SYM_TYPE)));
        SET_STREAM(saved);
    }
}

#ifndef TC101
/* EMIT_DDVT_HEADER: the header in front of the table of a class with dynamically dispatched
   (DDVT) functions: the addresses of all its DDVT functions, their dispatch ids
   (SYM_VIRTUAL_INDEX) as shorts, their count (TAG_DDVT_COUNT), then a pointer into the
   first base's table symbol, just past that base's header, when that base also has
   DDVT functions, else 0. *size adds the header size. */
static void far pascal EMIT_DDVT_HEADER(register unsigned int type,
    unsigned int far *size)
{
    unsigned int symbol;
    unsigned int result_type;
    unsigned int expression;
    unsigned int displacement;
    register unsigned int member;
    result_type=MW(BCC_MEMBER_LOOKUP(type),MEMB_TYPE);
    for(member=LW(CLASS_BODY(type),TAG_MEMBERS);member;member=MW(member,MEMB_NEXT)) {
        if((MB(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FUNCTION) {
            for(symbol=MW(member,MEMB_VALUE);symbol;symbol=SW(symbol,SYM_NEXT_OVERLOAD))
                if(FUNC_FLAGS_OF(symbol)&SYMF_DDVT)
                    EMIT_CONST_INIT_VALUE(BUILD_SYMBOL_EXPR(symbol));
        }
    }
    for(member=LW(CLASS_BODY(type),TAG_MEMBERS);member;member=MW(member,MEMB_NEXT)) {
        if((MB(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FUNCTION) {
            for(symbol=MW(member,MEMB_VALUE);symbol;symbol=SW(symbol,SYM_NEXT_OVERLOAD))
                if(FUNC_FLAGS_OF(symbol)&SYMF_DDVT)
                    EMIT_CONST_INIT_VALUE(MAKE_INT_CONSTANT(SHORT_TYPE,(long)SW(symbol,SYM_VIRTUAL_INDEX)));
        }
    }
    EMIT_CONST_INIT_VALUE(MAKE_INT_CONSTANT(SHORT_TYPE,(long)LW(CLASS_BODY(type),TAG_DDVT_COUNT)));
    *size+=(unsigned int)TYPE_SIZE(SHORT_TYPE)+(unsigned int)TYPE_SIZE(result_type)+
        ((unsigned int)TYPE_SIZE(FAR_VOID_PTR_TYPE)+(unsigned int)TYPE_SIZE(SHORT_TYPE))*
        LW(CLASS_BODY(type),TAG_DDVT_COUNT);
    type=LW(CLASS_BODY(type),TAG_BASES)==0?0:PW(LW(CLASS_BODY(type),TAG_BASES),BASE_TYPE);
    if(!type || !(LW(CLASS_BODY(type),TAG_CLASS_FLAGS)&TAGF_DDVT_CLASS))
        EMIT_CONST_INIT_VALUE(MAKE_INT_CONSTANT(result_type,0L));
    else {
        displacement=(unsigned int)TYPE_SIZE(SHORT_TYPE)+(unsigned int)TYPE_SIZE(result_type)+
            ((unsigned int)TYPE_SIZE(FAR_VOID_PTR_TYPE)+(unsigned int)TYPE_SIZE(SHORT_TYPE))*
            LW(CLASS_BODY(type),TAG_DDVT_COUNT);
        expression=MAKE_BINARY_NODE(TOK_PLUS,BUILD_SYMBOL_EXPR(LW(CLASS_BODY(type),TAG_VTABLE_SYMBOL)),
            MAKE_INT_CONSTANT(INT_TYPE,(long)displacement));
        expression=MAKE_CAST_NODE(result_type,expression);
        EMIT_CONST_INIT_VALUE(SIMPLIFY_EXPRESSION(ANALYZE_AND_DECAY(expression,0),0));
    }
}

/* EMIT_VTABLE: emits the whole virtual table of class type: picks the table symbol's
   segment (its own named segment in mode 3, the code segment for a far table,
   SFLAG_FAR), selects that stream and writes the DDVT header, the parts of the class
   and its non-virtual bases, then those of the virtual bases, and finally the thunks.
   *size gets the table size. */
static void near pascal EMIT_VTABLE(register unsigned int type,
    unsigned int far *size)
{
    unsigned int saved;
    unsigned int prepared;
    unsigned int label;
    register unsigned int symbol;
    symbol=LW(CLASS_BODY(type),TAG_VTABLE_SYMBOL);
    VTABLE_SLOT_POOL.free_list=0;
    VTABLE_SLOT_POOL.used=0;
    THUNK_POOL.free_list=0;
    THUNK_POOL.used=0;
    if(VTABLE_MODE==3) {
        prepared=PREPARE_SYMBOL(symbol);
        if(GET_SYMBOL_SEGMENT_HOOK(prepared)==-1) {
            label=DEFINE_SEGMENT_FIXED_ID(OBJ_EXTERN_INDEX+0x4000,
                (SB(symbol,SYM_FLAGS)&SFLAG_FAR)?DEFAULT_CODE_SEGMENT_ID:DATA_SEGMENT_ID,2,
                BCC_INTERN_STRING(MANGLE_SYMBOL_NAME(symbol)));
            SET_SYMBOL_SEGMENT_HOOK(prepared,label);
            SET_SYMBOL_OFFSET_HOOK(prepared,OBJ_EXTERN_INDEX++);
            SET_PREPARED_FLAGS(prepared,PREPF_AT_NAME);
        }
    } else if(SB(symbol,SYM_FLAGS)&SFLAG_FAR)
        SET_SYMBOL_SEGMENT_HOOK(PREPARE_SYMBOL(LW(CLASS_BODY(type),TAG_VTABLE_SYMBOL)),CODE_SEGMENT_ID);
    saved=SELECT_SYMBOL_STREAM(LW(CLASS_BODY(type),TAG_VTABLE_SYMBOL));
    *size=0;
    if(LW(CLASS_BODY(type),TAG_CLASS_FLAGS)&TAGF_DDVT_CLASS)
        EMIT_DDVT_HEADER(type,size);
    EMIT_BASE_VTABLES(type,type,0,0,0,0,size);
    EMIT_VIRTUAL_BASE_VTABLES(type,size);
    SET_STREAM(saved);
    EMIT_THUNKS(type);
}

#else
/* EMIT_VTABLE: emits the whole virtual table of class type: gives the table symbol its own
   named segment in mode 3, selects its stream and writes the parts of the class and its
   non-virtual bases, then those of the virtual bases, and finally the thunks. *size gets
   the table size. A class may have at most 128 virtual functions here; nothing checks
   it. */
static void near pascal EMIT_VTABLE(unsigned int type,
    unsigned int far *size)
{
    unsigned int saved;
    unsigned int symbol;
    unsigned int label;
    struct VtableSlot table[128];
    register unsigned int prepared;
    THUNK_POOL.free_list=0;
    THUNK_POOL.used=0;
    if(VTABLE_MODE==3) {
        symbol=LW(CLASS_BODY(type),TAG_VTABLE_SYMBOL);
        prepared=PREPARE_SYMBOL(symbol);
        if(GET_SYMBOL_SEGMENT_HOOK(prepared)==0) {
            label=DEFINE_SEGMENT_FIXED_ID(OBJ_EXTERN_INDEX+0x4000,DATA_SEGMENT_ID,2,
                BCC_INTERN_STRING(MANGLE_SYMBOL_NAME(symbol)));
            SET_SYMBOL_SEGMENT_HOOK(prepared,label);
            SET_SYMBOL_OFFSET_HOOK(prepared,OBJ_EXTERN_INDEX++);
            SET_PREPARED_FLAGS(prepared,PREPF_AT_NAME);
        }
    }
    saved=SELECT_SYMBOL_STREAM(LW(CLASS_BODY(type),TAG_VTABLE_SYMBOL));
    *size=0;
    EMIT_BASE_VTABLES(type,0,0,0,table,size);
    EMIT_VIRTUAL_BASE_VTABLES(type,table,size);
    SET_STREAM(saved);
    EMIT_THUNKS(type);
}

#endif
/* EMIT_USED_VTABLES: emits the virtual table of each class on VTABLE_CLASS_LIST whose
   table symbol is used (SFLAG_USED) or always in mode 2 (VTABLES_PUBLIC), once
   (SFLAG_INITIALIZED marks it done), and stores the size in the table symbol's array
   type. */
static void near pascal EMIT_USED_VTABLES(void)
{
    unsigned int type;
    unsigned int size;
    register unsigned int symbol;
    register unsigned int node;
    for(node=VTABLE_CLASS_LIST;node;node=DW(node,CONS_NEXT)) {
        type=SW(DW(node,CONS_VALUE),SYM_TYPE);
        symbol=LW(CLASS_BODY(type),TAG_VTABLE_SYMBOL);
        if((SB(symbol,SYM_FLAGS)&SFLAG_USED) || VTABLES_PUBLIC) {
            if(!((unsigned int)SB(symbol,SYM_FLAGS)&SFLAG_INITIALIZED)) {
                SB(symbol,SYM_FLAGS)|=SFLAG_INITIALIZED;
                EMIT_VTABLE(type,&size);
                *(unsigned long far *)MK_FP(TYPE_POOL,
                    (unsigned int)SW(symbol,SYM_TYPE)+TYPE_ARRAY_COUNT)=size;
            }
        }
    }
}

/* PROCESS_DEFERRED_DECLS: the end-of-file driver (see the overview). Sets up the two
   scratch pools VTABLE_SLOT_POOL and THUNK_POOL first. */
void far pascal PROCESS_DEFERRED_DECLS(void)
{
    LEX_FILE_SERIAL_NODE=0xFFFF;
    if(NO_ERRORS_YET) {
#ifndef TC101
        VTABLE_SLOT_POOL.used=VTABLE_SLOT_POOL.capacity=0;
        VTABLE_SLOT_POOL.free_list=0;
        POOL_INIT(&VTABLE_SLOT_POOL.segment,0);
#endif
        THUNK_POOL.used=THUNK_POOL.capacity=0;
        THUNK_POOL.free_list=0;
        POOL_INIT(&THUNK_POOL.segment,0);
        ++SUPPRESS_WARNINGS_DEPTH;
        COMPILE_PENDING_DEFINITIONS();
        BUILD_STATIC_CONSTRUCTORS(FILE_INIT_EXPR_QUEUE);
        BUILD_STATIC_DESTRUCTORS(TEMP_DESTRUCTOR_LIST);
        /* Compiling functions and emitting tables can queue more functions:
           repeat until nothing is pending. */
        do {
            COMPILE_PENDING_DEFINITIONS();
            if(!VTABLES_EXTERNAL)
                EMIT_USED_VTABLES();
            FLUSH_PENDING_INITIALIZERS(0);
        } while(PENDING_DEFINITION_LIST);
        --SUPPRESS_WARNINGS_DEPTH;
    }
}
