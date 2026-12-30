/* target: ovr166_C116UNIT */
/* Role: C++ expressions: reference binding and dereference, derived-to-base and
   base-to-derived pointer conversion, virtual base pointers, base offsets, temporary
   objects. Entry points: MAKE_REFERENCE, DEREF_REFERENCE_EXPR, CONVERT_DERIVED_TO_BASE,
   CONVERT_BASE_TO_DERIVED, ADJUST_MEMBER_FUNC_PTR_BASE, ADJUST_NODE_BASE_OFFSET,
   GET_BASE_OFFSET, CONSTRUCT_TEMP_OBJECT (+2 more). Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: expression rewrites the C++ front end needs for references, class
   hierarchies and temporaries. Called from expression analysis (expr/UNARYOP.C,
   EXPRCHK.C, CONVERT.C), CPPEXPCK.C, CPPCALL.C and the constructor builders.
   - References are pointer types with TYPEF_REFERENCE. MAKE_REFERENCE retypes a
     pointer-valued node as a reference, STRIP_REFERENCE does the reverse,
     DEREF_REFERENCE_EXPR turns a reference-valued node into the object it refers to.
   - Base class conversion: ACCUMULATE_BASE_OFFSET finds the path from a derived class
     down to a base and adds up the subobject offsets; each virtual base on the path
     cannot be reached by a constant, so it adds a read of the virtual base pointer
     (MAKE_VBASE_POINTER_EXPR) to a chain, built inside out by BUILD_BASE_ADJUST_EXPR.
     CONVERT_DERIVED_TO_BASE and CONVERT_BASE_TO_DERIVED use that to convert pointers
     (with a null test so a null pointer stays null) and references. GET_BASE_OFFSET
     gives a constant offset. ADJUST_MEMBER_FUNC_PTR_BASE and ADJUST_NODE_BASE_OFFSET
     move pointers to members between classes.
   - CONSTRUCT_TEMP_OBJECT builds an object with a constructor in a temporary and
     registers its destructor on the current scope.
   - IS_OBJECT_RVALUE and REWRITE_FOR_REFERENCE_BIND deal with C++ expressions whose
     result is an object (assignments, prefix ++/--, and comma or ?: built from them)
     although IS_LVALUE does not treat them as lvalues; they are rewritten so their
     address can be taken.
   Pointer offsets are added as (char *)p + n in nodes made from token codes (see
   CPPCTOR.C). EOP_MEMBER_PTR is a pointer-to-member constant (see MEMBPTR.C).
   Several functions use register pseudo-variables (_SI, _DI) for locals, and
   CONVERT_DERIVED_TO_BASE and CONVERT_BASE_TO_DERIVED contain a match: statement. */
/* opts: -mm -O -Z -p -Y */
#include <dos.h>
#include "DATA.H"
#include "TOKEN.H"
#include "EXPROP.H"
#include "MSG.H"
#include "POOL.H"
#include "SYMCLASS.H"
#include "VERSION.H"


static unsigned int near pascal STRIP_REFERENCE(register unsigned int value);
extern unsigned int EXPR_POOL_SEG;
extern unsigned int far pascal MAKE_POINTER_TYPE(unsigned int first,
                                        unsigned int second,
                                        unsigned char third);

#define NODE_TYPE(v) (*((unsigned int far *)MK_FP(EXPR_POOL_SEG, (v) + 8)))

/* STRIP_REFERENCE: if node has a reference type, retypes it in place as the matching
   pointer type (same target and kind, no reference bit). Returns node. */
static unsigned int near pascal STRIP_REFERENCE(register unsigned int node)
{
    if (EXPR_FLAGS[TYPE_W(NODE_TYPE(node), TYPE_KIND)] & POINTER_KIND) {
        if (TYPE_B(NODE_TYPE(node), TYPE_ATTRS) & TYPEF_REFERENCE) {
            NODE_TYPE(node) =
                MAKE_POINTER_TYPE(TYPE_W(NODE_TYPE(node), TYPE_TARGET),
                        TYPE_W(NODE_TYPE(node), TYPE_KIND),
                        0);
        }
    }
    return node;
}
#undef NODE_TYPE


unsigned int far pascal MAKE_REFERENCE(unsigned int value);
extern unsigned int far pascal MAKE_POINTER_TYPE(unsigned int,unsigned int,unsigned char);
/* MAKE_REFERENCE: if node has a (non-reference) pointer type, retypes it in place as a
   reference to the same target, keeping the pointer mode and word 9. */
unsigned int far pascal MAKE_REFERENCE(register unsigned int node)
{
    register unsigned int type;
    if (EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) {
        if (!(TYPE_B(EXPR_W(node,EXPR_TYPE),TYPE_ATTRS)&TYPEF_REFERENCE)) {
            type=EXPR_W(node,EXPR_TYPE);
            EXPR_W(node,EXPR_TYPE)=MAKE_POINTER_TYPE(TYPE_W(type,TYPE_TARGET),TYPE_W(type,TYPE_KIND),1);
            TYPE_B(EXPR_W(node,EXPR_TYPE),TYPE_PTR_MODE)=TYPE_B(type,TYPE_PTR_MODE);
            TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_PARAMS)=TYPE_W(type,TYPE_PARAMS);
        }
    }
    return node;
}


unsigned int far pascal DEREF_REFERENCE_EXPR(unsigned int value);
extern unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int,unsigned int);
extern void far pascal FREE_EXPR_NODE(unsigned int);
extern unsigned int far pascal MAKE_DEREF_NODE(unsigned int);
/* DEREF_REFERENCE_EXPR: turns a reference-valued expression into the referred object:
   &x typed as a reference to x's type gives back x itself, anything else gets a
   dereference node (MAKE_DEREF_NODE). A reference to a function is left alone. A member
   alias (SC_MEMBER_ALIAS) is an error here (MSG_ILLEGAL_STRUCTURE). */
unsigned int far pascal DEREF_REFERENCE_EXPR(unsigned int node)
{
    unsigned int next;
    if (!node)
        return node;
    if (EXPR_W(node,EXPR_OP)==EOP_SYMBOL && (SYM_B(EXPR_W(node,EXPR_LEFT),SYM_STORAGE_CLASS)>>3)==SC_MEMBER_ALIAS)
        return REPORT_EXPR_ERROR_PLAIN(MSG_ILLEGAL_STRUCTURE,node);
#ifdef TC101
    /* 1.01 dereferences a reference to a function, too, and does not compare the types */
    if ((EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
            (TYPE_B(EXPR_W(node,EXPR_TYPE),TYPE_ATTRS)&TYPEF_REFERENCE)) {
        if (EXPR_W(node,EXPR_OP)==EOP_ADDR) {
#else
    if ((EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
            (TYPE_B(EXPR_W(node,EXPR_TYPE),TYPE_ATTRS)&TYPEF_REFERENCE) &&
            !((EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
              TYPE_W(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_TARGET),TYPE_KIND)==TK_FUNCTION)) {
        if (EXPR_W(node,EXPR_OP)==EOP_ADDR &&
                TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_TARGET)==EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_TYPE)) {
#endif
            next=EXPR_W(node,EXPR_LEFT);
            FREE_EXPR_NODE(node);
            node=next;
        } else
            node=MAKE_DEREF_NODE(node);
    }
    return node;
}


static unsigned int far pascal MAKE_VBASE_POINTER_EXPR(unsigned int value);
extern unsigned int far pascal MAKE_UNARY_NODE(unsigned int,unsigned int);
extern unsigned int far pascal MAKE_CAST_NODE(unsigned int, unsigned int);

/* MAKE_VBASE_POINTER_EXPR: *(type **)<hole>: reads a virtual base pointer of class
   type. The cast's operand is left 0; BUILD_BASE_ADJUST_EXPR fills it in. */
static unsigned int far pascal MAKE_VBASE_POINTER_EXPR(unsigned int type)
{
    unsigned int intermediate;

    intermediate = MAKE_POINTER_TYPE(MAKE_POINTER_TYPE(type,0, 0),0, 0);
    return MAKE_UNARY_NODE(TOK_STAR, MAKE_CAST_NODE(intermediate, 0));
}


static unsigned int far pascal BUILD_BASE_ADJUST_EXPR(register unsigned int node, int value, register unsigned int third);
extern unsigned int far pascal MAKE_BINARY_NODE(unsigned int, unsigned int, unsigned int);
extern unsigned int far pascal MAKE_INT_CONSTANT(unsigned int, long);

/* BUILD_BASE_ADJUST_EXPR: makes (char *)pointer + offset (no addition when offset is
   0). If node, a chain of virtual base pointer reads, is given, the result is stored in
   the chain's innermost empty cast (an EOP_CAST with EXPR_LEFT 0) and the chain is
   returned, so the new expression becomes the address the deepest read starts from. */
static unsigned int far pascal BUILD_BASE_ADJUST_EXPR(register unsigned int node, int offset,
                                        register unsigned int pointer)
{
    unsigned int chain;

    pointer = MAKE_CAST_NODE(CHAR_POINTER_TYPE, pointer);
    if (offset)
        pointer = MAKE_BINARY_NODE(TOK_PLUS, pointer, MAKE_INT_CONSTANT(INT_TYPE, (long)offset));
    if (node == 0)
        return pointer;
    chain = node;
    while (((unsigned int far *)MK_FP(EXPR_POOL_SEG, node))[0] != 0x35 ||
           ((unsigned int far *)MK_FP(EXPR_POOL_SEG, node))[5] != 0)
        node = ((unsigned int far *)MK_FP(EXPR_POOL_SEG, node))[5];
    ((unsigned int far *)MK_FP(EXPR_POOL_SEG, node))[5] = pointer;
    return chain;
}


static void far pascal ACCUMULATE_BASE_OFFSET(register unsigned int left,unsigned int right, int far *delta,unsigned int far *out, unsigned char far *state);
/* ACCUMULATE_BASE_OFFSET: finds base class left inside class right (depth first, the
   first path found) and accumulates how to get there: *delta collects constant
   offsets; at a virtual base the offset so far and a virtual base pointer read are
   folded into the expression chain *out and *delta restarts at 0. *state is 1 when
   left was found (or is right itself), 0 otherwise. Record 2 of BASE_LIST_SEG is set
   so that the null record 0 reads as a base of type left: the search loop always
   stops (sentinel). */
static void far pascal ACCUMULATE_BASE_OFFSET(register unsigned int left,unsigned int right,
                               int far *delta,unsigned int far *out,
                               unsigned char far *state)
{
    register unsigned int cursor;
#ifdef TC101                    /* the class types without const and volatile */
    right=TYPE_W(right,TYPE_TAG_BODY);
    left=TYPE_W(left,TYPE_TAG_BODY);
#endif
    *state=0;
    if(right==left) {
        *state=1;
        return;
    }
    cursor=*((unsigned int far *)MK_FP(TAG_BODY_POOL_SEG,CLASS_BODY(right)+TAG_BASES));
    BASE_W(2,BASE_NEXT)=left;
    while(CLASS_BODY(BASE_W(cursor,BASE_TYPE))!=CLASS_BODY(left)) {
        ACCUMULATE_BASE_OFFSET(left,BASE_W(cursor,BASE_TYPE),delta,out,state);
        if(*state!=0) break;
        cursor=BASE_W(cursor,BASE_NEXT);
    }
    if(cursor==0) {
        *state=0;
        return;
    }
    if(BASE_B(cursor,BASE_VIRTUAL)!=0) {
        *out=BUILD_BASE_ADJUST_EXPR(*out,*delta,MAKE_VBASE_POINTER_EXPR(BASE_W(cursor,BASE_TYPE)));
        *delta=0;
    }
    *delta=*delta+*((int far *)MK_FP(BASE_LIST_SEG,cursor+BASE_OFFSET));
    *state=1;
}


unsigned int far pascal CONVERT_DERIVED_TO_BASE(unsigned int node,unsigned int target, unsigned int middle,unsigned int type, unsigned char flag,unsigned char extra);
extern void far pascal SAVE_EXPR_IN_TEMP(unsigned int far *,unsigned int far *);
extern unsigned int far pascal COPY_EXPR_TREE(unsigned int);
extern unsigned int far pascal MAKE_CONDITIONAL_NODE(unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal JOIN_COMMA_EXPR(unsigned int,unsigned int);
extern unsigned int far pascal CHECK_CAST(unsigned int);
extern unsigned int far pascal ANALYZE_EXPRESSION(unsigned int,unsigned int,unsigned int);
/* CONVERT_DERIVED_TO_BASE: converts node, a pointer to class target, to a pointer to
   base class type, going through class middle first when it is not 0. With to_reference
   the value is a reference: the result is retyped as a reference and no null test is
   made. Otherwise, when null_test is set and the conversion is not a no-op, the pointer
   is saved in a temporary and tested: p ? adjusted : (char *)p. Without any offset the
   conversion is just a checked cast. */
unsigned int far pascal CONVERT_DERIVED_TO_BASE(unsigned int node,unsigned int target,
                                 REGISTER_20 unsigned int middle,register unsigned int type,
                                 unsigned char to_reference,unsigned char null_test)
{
    unsigned int offset,virtual_base;
    unsigned char state;
    unsigned int result,save;
#ifdef TC101                    /* the class types without const and volatile */
    type=TYPE_W(type,TYPE_TAG_BODY);
    target=TYPE_W(target,TYPE_TAG_BODY);
    middle=TYPE_W(middle,TYPE_TAG_BODY);
#endif
            if (type==target)
        return node;
    if (to_reference) null_test=0;
    offset=0;
    virtual_base=0;
    ACCUMULATE_BASE_OFFSET(type,middle==0?target:middle,&offset,&virtual_base,&state);
    if (middle) ACCUMULATE_BASE_OFFSET(middle,target,&offset,&virtual_base,&state);
    if (offset || virtual_base) {
        node=STRIP_REFERENCE(node);
        save=0;
        if (null_test) SAVE_EXPR_IN_TEMP(&node,&save);
        result=BUILD_BASE_ADJUST_EXPR(virtual_base,offset,node);
        if (null_test) {
            result=MAKE_CONDITIONAL_NODE(TOK_QUESTION,COPY_EXPR_TREE(node),result,
                MAKE_CAST_NODE(CHAR_POINTER_TYPE,COPY_EXPR_TREE(node)));
        }
        node=JOIN_COMMA_EXPR(save,MAKE_CAST_NODE(MAKE_POINTER_TYPE(type,0,0),result));
        node=ANALYZE_EXPRESSION(node,0,0);
        /* Keep the conversion result in the argument slot at the join. */
        if (to_reference) { node=MAKE_REFERENCE(node); middle=middle; }    /* match: does nothing */
    } else {
        node=CHECK_CAST(MAKE_CAST_NODE(MAKE_POINTER_TYPE(type,0,to_reference),node));
    }
    return node;
}


unsigned int far pascal CONVERT_BASE_TO_DERIVED(unsigned int node,unsigned int target, unsigned int type,unsigned char flag);
/* CONVERT_BASE_TO_DERIVED: converts node, a pointer to base class target, to a pointer
   to derived class type by subtracting the base's constant offset (a virtual base
   cannot be converted this way; only the constant part is used). A pointer gets the
   null test; a reference (to_reference set) is retyped as a reference. */
unsigned int far pascal CONVERT_BASE_TO_DERIVED(unsigned int node,unsigned int target,
                                 register unsigned int type,unsigned char to_reference)
{
    register unsigned int result;
    unsigned int offset,virtual_base;
    unsigned char state;
    unsigned int save;
        offset=0;
    virtual_base=0;
    ACCUMULATE_BASE_OFFSET(target,type,&offset,&virtual_base,&state);
    if (offset) {
        node=STRIP_REFERENCE(node);
        SAVE_EXPR_IN_TEMP(&node,&save);
        result=BUILD_BASE_ADJUST_EXPR(0,-offset,node);
        if (!to_reference) {
            result=MAKE_CONDITIONAL_NODE(TOK_QUESTION,COPY_EXPR_TREE(node),result,
                MAKE_CAST_NODE(CHAR_POINTER_TYPE,COPY_EXPR_TREE(node)));
        }
        node=JOIN_COMMA_EXPR(save,MAKE_CAST_NODE(MAKE_POINTER_TYPE(type,0,0),result));
        node=ANALYZE_EXPRESSION(node,0,0);
        if (to_reference) { node=MAKE_REFERENCE(node); type=type; }    /* match: does nothing */
    } else {
        node=CHECK_CAST(MAKE_CAST_NODE(MAKE_POINTER_TYPE(type,0,to_reference),node));
    }
    return node;
}


#ifdef TC101                    /* 1.01 has no parameter for a temporary to use */
#define ADJUST_MEMBER_FUNC_PTR_BASE(node,left,right,temp) ADJUST_MEMBER_FUNC_PTR_BASE(node,left,right)
#endif
unsigned int far pascal ADJUST_MEMBER_FUNC_PTR_BASE(unsigned int node,unsigned int left, unsigned int right,unsigned int temp);
extern unsigned char far pascal IS_BASE_CLASS(unsigned int,unsigned int,unsigned char);
extern unsigned char far pascal IS_SIDE_EFFECT_FREE(unsigned int);
extern unsigned int far pascal CREATE_LOCAL_TEMP(unsigned int);
extern unsigned int far pascal MAKE_SYMBOL_NODE(unsigned int);
extern unsigned int far pascal MAKE_FIELD_REF_NODE(unsigned int);
/* ADJUST_MEMBER_FUNC_PTR_BASE: converts a pointer to member function between classes
   left and right. node is the conversion node (it is freed; its operand is used and the
   result gets the node's type). The offset between the classes is added to the
   pointer's this-adjust part: directly for an EOP_MEMBER_PTR constant, otherwise
   through a temporary: (tmp = value, tmp.delta += tmp ? offset : 0, tmp), where delta
   is the member MEMBER_PTR_DELTA_MEMBER of the struct MEMBER_PTR_CLASS_TYPE
   (TOK_ADD_ASSIGN is probably '+='). temp is a side-effect-free place to use, or 0 to
   make a new local. */
unsigned int far pascal ADJUST_MEMBER_FUNC_PTR_BASE(register unsigned int node,unsigned int left,
                                 unsigned int right,unsigned int temp)
#ifdef TC101
{
    unsigned int temp;
    unsigned int saved;
    int delta;
    unsigned int unused;
    unsigned char state;
    unsigned int result;
    register unsigned int aux;
    delta=0;
    unused=0;
    state=0;
    ACCUMULATE_BASE_OFFSET(left,right,&delta,&unused,&state);
    if (delta) {
        if (EXPR_W(node,EXPR_OP)==EOP_MEMBER_PTR)
            EXPR_W(node,EXPR_LEFT)+=delta;
        else {
            saved=EXPR_W(node,EXPR_TYPE);
            temp=CREATE_LOCAL_TEMP(saved);
            node=MAKE_BINARY_NODE(TOK_LBRACE,MAKE_SYMBOL_NODE(temp),node);
            aux=ANALYZE_EXPRESSION(MAKE_SYMBOL_NODE(temp),0,0);
            EXPR_W(aux,EXPR_TYPE)=MEMBER_PTR_CLASS_TYPE;
            aux=MAKE_BINARY_NODE(TOK_DOT,aux,MAKE_FIELD_REF_NODE(MEMBER_PTR_DELTA_MEMBER));
            result=MAKE_CONDITIONAL_NODE(TOK_QUESTION,MAKE_SYMBOL_NODE(temp),
                MAKE_INT_CONSTANT(INT_TYPE,(long)delta),MAKE_INT_CONSTANT(INT_TYPE,0L));
            aux=MAKE_BINARY_NODE(TOK_ADD_ASSIGN,aux,result);
            node=JOIN_COMMA_EXPR(node,aux);
            node=ANALYZE_EXPRESSION(JOIN_COMMA_EXPR(node,MAKE_SYMBOL_NODE(temp)),0,0);
            EXPR_W(node,EXPR_TYPE)=saved;
        }
    }
    return node;
#else
{
    unsigned int saved;
    int delta;
    unsigned int unused;
    unsigned char state;
    unsigned int result;
    register unsigned int aux;
    delta=0;
    unused=0;
    state=0;
    saved=EXPR_W(node,EXPR_TYPE);
    aux=node;
    node=EXPR_W(aux,EXPR_LEFT);
    FREE_EXPR_NODE(aux);
    if (IS_BASE_CLASS(left,right,0)) {
        ACCUMULATE_BASE_OFFSET(left,right,&delta,&unused,&state);
    } else {
        ACCUMULATE_BASE_OFFSET(right,left,&delta,&unused,&state);
        delta=-delta;
    }
    if (!delta) {
        EXPR_W(node,EXPR_TYPE)=saved;
        return node;
    }
    if (EXPR_W(node,EXPR_OP)==EOP_MEMBER_PTR) {
        EXPR_W(node,EXPR_LEFT)+=delta;
        EXPR_W(node,EXPR_TYPE)=saved;
        return node;
    }
    if (!temp || !IS_SIDE_EFFECT_FREE(temp))
        temp=ANALYZE_EXPRESSION(MAKE_SYMBOL_NODE(CREATE_LOCAL_TEMP(saved)),0,0);
    aux=COPY_EXPR_TREE(temp);
    EXPR_W(aux,EXPR_TYPE)=EXPR_W(node,EXPR_TYPE);
    node=MAKE_BINARY_NODE(TOK_ASSIGN,aux,node);
    aux=COPY_EXPR_TREE(temp);
    EXPR_W(aux,EXPR_TYPE)=MEMBER_PTR_CLASS_TYPE;
    aux=MAKE_BINARY_NODE(TOK_DOT,aux,MAKE_FIELD_REF_NODE(MEMBER_PTR_DELTA_MEMBER));
    result=MAKE_CONDITIONAL_NODE(TOK_QUESTION,COPY_EXPR_TREE(temp),
        MAKE_INT_CONSTANT(INT_TYPE,(long)delta),MAKE_INT_CONSTANT(INT_TYPE,0L));
    aux=MAKE_BINARY_NODE(TOK_ADD_ASSIGN,aux,result);
    node=JOIN_COMMA_EXPR(node,aux);
    node=ANALYZE_EXPRESSION(JOIN_COMMA_EXPR(node,COPY_EXPR_TREE(temp)),0,0);
    EXPR_W(node,EXPR_TYPE)=saved;
    return node;
#endif
}


#ifndef TC101
unsigned int far pascal ADJUST_NODE_BASE_OFFSET(unsigned int node,unsigned int left,unsigned int right);
/* ADJUST_NODE_BASE_OFFSET: the same for a pointer to data member, which is an offset:
   adds the difference between classes left and right to a constant, or builds
   (type)((int)value + offset). node is the conversion node and is freed. */
unsigned int far pascal ADJUST_NODE_BASE_OFFSET(register unsigned int node,unsigned int left,unsigned int right)
{
    int delta;
    unsigned int unused;
    unsigned char state;
    unsigned int saved;
    register unsigned int type;
    delta=0;
    unused=0;
    state=0;
    type=EXPR_W(node,EXPR_TYPE);
    saved=node;
    node=EXPR_W(saved,EXPR_LEFT);
    FREE_EXPR_NODE(saved);
    if (IS_BASE_CLASS(left,right,0)) {
        ACCUMULATE_BASE_OFFSET(left,right,&delta,&unused,&state);
    } else {
        ACCUMULATE_BASE_OFFSET(right,left,&delta,&unused,&state);
        delta=-delta;
    }
    if (delta==0) {
        EXPR_W(node,EXPR_TYPE)=type;
        return node;
    }
    if (EXPR_W(node,EXPR_OP)==EOP_CONST) {
        *((long far *)MK_FP(EXPR_POOL_SEG,node+EXPR_LEFT))+=delta;
        EXPR_W(node,EXPR_TYPE)=type;
        return node;
    }
    node=MAKE_CAST_NODE(INT_TYPE,node);
    node=MAKE_BINARY_NODE(TOK_PLUS,node,MAKE_INT_CONSTANT(INT_TYPE,(long)delta));
    node=MAKE_CAST_NODE(type,node);
    return ANALYZE_EXPRESSION(node,type,0);
}
#endif


unsigned int far pascal GET_BASE_OFFSET(unsigned int left,unsigned int right);
extern void far pascal FREE_EXPR_TREE(unsigned int);
extern unsigned int far pascal COLLECT_VBASES(unsigned int);
extern void far pascal FREE_PARAM_ITEM(unsigned int);
/* GET_BASE_OFFSET: the offset of base class left inside class right as a constant: 0
   when left is not a base of right; when the path goes through a virtual base, the
   offset of left in COLLECT_VBASES(right) (right taken as a complete object; 0 if left
   is not itself one of the virtual bases). */
unsigned int far pascal GET_BASE_OFFSET(unsigned int left,unsigned int right)
{
    unsigned int offset,virtual_base;
    unsigned char state;
    unsigned int result;
    register unsigned int cursor;
    register unsigned int entry;
    offset=0;
    virtual_base=0;
    state=0;
    ACCUMULATE_BASE_OFFSET(left,right,&offset,&virtual_base,&state);
    if (!state) return 0;
    if (virtual_base==0) return offset;
    FREE_EXPR_TREE(virtual_base);
    cursor=COLLECT_VBASES(right);
    result=0;
    while (cursor) {
        if (CLASS_BODY(BASE_W(cursor,BASE_TYPE))==CLASS_BODY(left))
            result=BASE_W(cursor,BASE_OFFSET);
        entry=cursor;
        cursor=BASE_W(cursor,BASE_NEXT);
        FREE_PARAM_ITEM(entry);
    }
    return result;
}


unsigned int far pascal CONSTRUCT_TEMP_OBJECT(unsigned int type,unsigned int value,register unsigned int node);
extern unsigned int EXPR_POOL_SEG; extern unsigned int SCOPE_POOL_SEG;
extern unsigned char far pascal TYPES_COMPATIBLE(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal BUILD_CONSTRUCTOR_CALL(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal REGISTER_TEMP_DESTRUCTOR(unsigned int,unsigned int,unsigned int);
#define CURRENT_WORD(n) (*((unsigned int far *)MK_FP(SCOPE_POOL_SEG,CURRENT_SCOPE+(n))))
/* CONSTRUCT_TEMP_OBJECT: constructs an object of type with argument list arguments.
   When node is an object of the same type without side effects, it is constructed in
   place: (node.type(arguments), node). Otherwise a new local temporary is used, giving
   *(tmp.type(arguments), &tmp), and the temporary's destructor is put on the current
   scope's SCOPE_TEMPS list (scope word 16). Returns the analyzed tree. */
unsigned int far pascal CONSTRUCT_TEMP_OBJECT(unsigned int type,unsigned int arguments,register unsigned int node)
{
    unsigned int object;
    register unsigned int result;
    if (node) {
        if (!TYPES_COMPATIBLE(EXPR_W(node,EXPR_TYPE),type,1) || !IS_SIDE_EFFECT_FREE(node)) node=0;
    }
    object=node==0 ? MAKE_SYMBOL_NODE(CREATE_LOCAL_TEMP(type)) : COPY_EXPR_TREE(node);
    result=COPY_EXPR_TREE(object);
    if (node==0) result=MAKE_UNARY_NODE(TOK_XOR,result);
    result=JOIN_COMMA_EXPR(BUILD_CONSTRUCTOR_CALL(object,type,arguments),result);
    if (node==0) {
        result=MAKE_UNARY_NODE(TOK_STAR,result);
        CURRENT_WORD(16)=REGISTER_TEMP_DESTRUCTOR(COPY_EXPR_TREE(object),type,CURRENT_WORD(16));
    }
    return ANALYZE_EXPRESSION(result,0,0);
}
#undef CURRENT_WORD


unsigned char far pascal IS_OBJECT_RVALUE(register unsigned int node);
extern unsigned char far pascal IS_LVALUE(unsigned int);
/* IS_OBJECT_RVALUE: tells whether node is an expression that yields an object in C++
   although it is not a plain lvalue: an assignment or compound assignment, a ++ or --
   without NODEF_POSTFIX, a comma whose right side is such an object, or a ?: whose two
   arms both are. Other side effects (calls, postfix ++) give 0. */
unsigned char far pascal IS_OBJECT_RVALUE(register unsigned int node)
{
    register unsigned int child;
    switch(EXPR_W(node,EXPR_OP)) {
    case EOP_INC: case EOP_DEC:
        return !(*((unsigned char far *)MK_FP(EXPR_POOL_SEG,node+EXPR_NODE_FLAGS))&NODEF_POSTFIX);
    case EOP_COMMA:
        return IS_LVALUE(EXPR_W(node,EXPR_RIGHT)) || IS_OBJECT_RVALUE(EXPR_W(node,EXPR_RIGHT));
    case EOP_QUESTION:
        child=EXPR_W(node,EXPR_RIGHT);
        return (IS_LVALUE(EXPR_W(child,EXPR_LEFT)) || IS_OBJECT_RVALUE(EXPR_W(child,EXPR_LEFT))) &&
               (IS_LVALUE(EXPR_W(child,EXPR_RIGHT)) || IS_OBJECT_RVALUE(EXPR_W(child,EXPR_RIGHT)));
    case EOP_ASSIGN: case EOP_ADD_ASSIGN: case EOP_SUB_ASSIGN: case EOP_MUL_ASSIGN: case EOP_DIV_ASSIGN: case EOP_MOD_ASSIGN:
    case EOP_SHL_ASSIGN: case EOP_SHR_ASSIGN: case EOP_AND_ASSIGN: case EOP_OR_ASSIGN: case EOP_XOR_ASSIGN:
        return 1;
    default:
        return 0;
    }
}


unsigned int far pascal REWRITE_FOR_REFERENCE_BIND(unsigned int node);
extern unsigned int far pascal MAKE_ADDRESS_OF(unsigned int);
/* REWRITE_FOR_REFERENCE_BIND: makes an object-yielding expression (see
   IS_OBJECT_RVALUE) addressable, before & is applied or a reference is bound: x op= y
   becomes *(save, x op= y, &x) with x's address kept in a temporary when needed; for
   comma and ?: the parts are rewritten and their addresses taken. Lvalues, references
   and other expressions are returned as they are. */
unsigned int far pascal REWRITE_FOR_REFERENCE_BIND(register unsigned int node)
{
    unsigned int kind,target,save;
    register unsigned int child;
    kind=EXPR_W(node,EXPR_OP);
    if (((EXPR_FLAGS[TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_KIND)]&POINTER_KIND) &&
         (TYPE_B(EXPR_W(node,EXPR_TYPE),TYPE_ATTRS)&TYPEF_REFERENCE)) || IS_LVALUE(node) || !IS_OBJECT_RVALUE(node))
        return node;
    if (kind==EOP_COMMA) {
        EXPR_W(node,EXPR_RIGHT)=MAKE_ADDRESS_OF(REWRITE_FOR_REFERENCE_BIND(EXPR_W(node,EXPR_RIGHT)));
    } else if (kind==EOP_QUESTION) {
        child=EXPR_W(node,EXPR_RIGHT);
        EXPR_W(child,EXPR_LEFT)=MAKE_ADDRESS_OF(REWRITE_FOR_REFERENCE_BIND(EXPR_W(child,EXPR_LEFT)));
        EXPR_W(child,EXPR_RIGHT)=MAKE_ADDRESS_OF(REWRITE_FOR_REFERENCE_BIND(EXPR_W(child,EXPR_RIGHT)));
    } else {
        target=EXPR_W(node,EXPR_LEFT);
        save=0;
        SAVE_EXPR_IN_TEMP(&target,&save);
        target=ANALYZE_EXPRESSION(target,0,0);
        EXPR_W(node,EXPR_LEFT)=target;
        node=JOIN_COMMA_EXPR(JOIN_COMMA_EXPR(save,node),MAKE_ADDRESS_OF(COPY_EXPR_TREE(target)));
    }
    *((unsigned char far *)MK_FP(EXPR_POOL_SEG,node+EXPR_NODE_FLAGS))&=~NODEF_ANALYSED;
    return ANALYZE_EXPRESSION(MAKE_UNARY_NODE(TOK_STAR,node),0,0);
}
