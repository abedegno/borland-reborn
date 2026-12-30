/* target: ovr134_STOVR95 */
/* opts: -mm -y -G -O -Z -p */
/* Role: types: builds the pointer type for a near, far, huge or _seg modifier, defaulting
   by memory model and function type. Entry points: PTR_TYPE_FOR_MODIFIER. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: one function, PTR_TYPE_FOR_MODIFIER, that makes "pointer to <node>" for a
   given pointer modifier. Declarators (parser/CDECL.C, e.g. decaying a function or
   array parameter) and the expression parser (expr/EXPRPARS.C, taking an address) call
   it with modifier 0, meaning "whatever the memory model says". It only chooses the
   pointer kind (TK_NEAR_PTR, TK_SEG_PTR, TK_FAR_PTR, TK_HUGE_PTR) and the near-pointer
   mode stored in TYPE_PTR_MODE (2 code, 4 data, other small numbers for the segment a
   near pointer is based on), then lets NEW_POINTER_TYPE (types/TYPEREC.C) find or build
   the type record. Pointers to functions default to the code model (MODEL_FAR_CODE, or
   a function type flagged far in TYPE_C_FUNC_FLAGS bit 0); pointers to data default to
   the data model in MODEL_FAR_DATA. */
#include <dos.h>
#include "DATA.H"
#include "POOL.H"
#include "KIND.H"
#ifdef TC101
#undef TYPE_C_FUNC_FLAGS
#define TYPE_C_FUNC_FLAGS 0x09
#endif
extern unsigned char MODEL_FAR_CODE;
extern unsigned int far pascal NEW_POINTER_TYPE(unsigned int,unsigned char,int,unsigned int,int);
/* PTR_TYPE_FOR_MODIFIER: node is the pointed-to type, qualifier the const/volatile bits
   of the pointer, base the name of the variable or type a based pointer is relative to
   (0 for none), and modifier: 0 none (model default), 1..6 a near pointer with that
   segment mode (probably the _cs/_ds/_es/_ss style based pointers), 7 _seg, 8 near
   (mode by target kind), 9 far, 10 huge. Returns the pointer type record. */
unsigned int far pascal PTR_TYPE_FOR_MODIFIER(register unsigned int node,signed char qualifier,unsigned int base,signed char modifier)
{
    unsigned int kind;
#ifdef TC101       /* 1.01 holds the function flags in DX */
#define flags _DX
#else
    int flags;
#endif
    register int mode=0;
    switch(modifier) {
    case 1:case 2:case 3:case 4:case 5:case 6:
        mode=modifier;
        kind=TK_NEAR_PTR;
        break;
    case 9:kind=TK_FAR_PTR;break;
    case 7:kind=TK_SEG_PTR;break;
    case 10:kind=TK_HUGE_PTR;break;
    case 8:
        if(TYPE_SC(node,TYPE_C_KIND)==TK_FUNCTION) mode=2;
        else mode=4;
        kind=TK_NEAR_PTR;
        break;
    case 0:
        if(TYPE_SC(node,TYPE_C_KIND)==TK_FUNCTION) {
            flags=TYPE_SC(node,TYPE_C_FUNC_FLAGS);
            if(MODEL_FAR_CODE || (flags&FUNCF_FAR)) kind=TK_FAR_PTR;
            else {mode=2;kind=TK_NEAR_PTR;(void)0;}    /* match: keeps this store out of the tail merge */
        } else {
            if(MODEL_FAR_DATA) kind=TK_FAR_PTR;
            else {mode=4;kind=TK_NEAR_PTR;}
        }
    }
    return NEW_POINTER_TYPE(node,(unsigned char)kind,qualifier,base,mode);
}
