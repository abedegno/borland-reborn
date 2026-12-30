/* target: ovr156_C212UNIT */
/* Role: register variable allocation. Entry points: ASSIGN_REGISTER_VARIABLES,
   FIND_OR_ADD_VARIABLE, RELEASE_VARIABLE_TABLE. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: the code generator's variable table and the choice of register variables.
   The variable table (VARIABLE_TABLE_SEG, 29-byte entries from offset 2 up to
   VARIABLE_TABLE_END, fields VAR_*) has one entry per variable a function's code ops
   name: FIND_OR_ADD_VARIABLE creates it the first time a front-end symbol is used (the
   symbol remembers its entry through GET/SET_SYMBOL_VARIABLE_HOOK) or makes an unnamed
   temporary; RELEASE_VARIABLE_TABLE forgets all entries after the function. VAR_FLAGS
   bits: 1 (from flag 0x10 at creation), VARF_IN_REGISTER (VAR_REGISTER), VARF_IN_MEMORY, 8 probably declared 'register', 0x20 assigned, 0x40 read, 0x80 (from flag 2 at
   creation, probably volatile).
   ASSIGN_REGISTER_VARIABLES (called by GENERATE_FUNCTION_CODE) repeatedly picks the
   variable with the best score among those of the scope tree and gives it a register,
   until no candidate is left. Scores come from the loop-weighted counts of VARUSES.C;
   which registers a variable may take depends on its type and on how it is used. Scope
   entry blocks record the registers taken: CNODE_SCOPE_OWN_REGS for the scope's own
   variables, CNODE_SCOPE_REG_MASK for registers used in it or in nested scopes. */
#include "VERSION.H"
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "KIND.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "POOL.H"


static void near pascal FIND_BEST_REGISTER_VARIABLE(unsigned int root,unsigned int far *best, unsigned int far *variable,unsigned int far *scope, signed char far *reg);
static void near pascal MARK_BLOCK_TREE_REGISTERS(register unsigned int node, register unsigned int mask);
extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;
extern void (far pascal *REGVAR_ASSIGNED_HOOK)(unsigned int,int);
extern unsigned int far pascal FREE_REGISTER_MASK(void);

/* ASSIGN_REGISTER_VARIABLES: assigns registers to the best-scoring variables of the
   current function, one at a time, until no variable scores 2 or more; nothing is done
   when FREE_REGISTER_MASK leaves no register at all. For each winner: VARF_IN_REGISTER
   and VAR_REGISTER are set, the front end is told
   (REGVAR_ASSIGNED_HOOK), the register is added to FUNCTION_CLAIMED_REG_MASK, to the
   owning scope's CNODE_SCOPE_OWN_REGS, to CNODE_SCOPE_REG_MASK of that scope and all
   enclosing ones, and to every nested scope (MARK_BLOCK_TREE_REGISTERS), so no variable
   whose life overlaps can get it. */
void far pascal ASSIGN_REGISTER_VARIABLES(void)
{
    register unsigned int block,mask;
    unsigned int root,free,scope,variable,best;
    signed char reg;
    root=FUNCTION_OUTER_SCOPE_BLOCK;
    free=FREE_REGISTER_MASK();
    if (!free) return;
    for (;;) {
#ifdef TC101
        best=1;
        variable=0;
        scope=0;
#else
        scope=0;
        variable=0;
        best=1;
#endif
        reg=0;
        FIND_BEST_REGISTER_VARIABLE(root,&best,&variable,&scope,&reg);
        if (!variable) break;
        VAR_B(variable,VAR_FLAGS)|=VARF_IN_REGISTER;
        VAR_B(variable,VAR_REGISTER)=reg;
        if (VAR_W(variable,VAR_SYMBOL)) REGVAR_ASSIGNED_HOOK(VAR_W(variable,VAR_SYMBOL),reg);
        mask=1<<reg;
        FUNCTION_CLAIMED_REG_MASK|=mask;
        CNODE_W(scope,CNODE_SCOPE_OWN_REGS)|=mask;
        for (block=scope;block;block=CNODE_W(block,CNODE_SCOPE_PARENT)) {
            CNODE_W(block,CNODE_SCOPE_REG_MASK)|=mask;
        }
        MARK_BLOCK_TREE_REGISTERS(CNODE_W(scope,CNODE_SCOPE_CHILD),mask);
    }
}


static unsigned int near pascal REGISTER_VARIABLE_SCORE(register unsigned int variable,signed char far *reg, register unsigned int mask);
extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;

/* FIND_BEST_REGISTER_VARIABLE: walks the scope tree from scope entry block 'root'
   (children and siblings, recursively) and, for each variable owned by a scope, computes
   REGISTER_VARIABLE_SCORE over the registers still free in that scope. The best so far
   is kept in *best (score), *variable (variable entry), *scope (its scope) and *reg (the
   register chosen). A variable must score more than *best has on entry. */
#ifdef TC101
static void near pascal FIND_BEST_REGISTER_VARIABLE(REGISTER_TC unsigned int root,unsigned int far *best,
                                    unsigned int far *variable,unsigned int far *scope,
                                    signed char far *reg)
#else
static void near pascal FIND_BEST_REGISTER_VARIABLE(register unsigned int root,unsigned int far *best,
                                    unsigned int far *variable,unsigned int far *scope,
                                    signed char far *reg)
#endif
{
    #ifdef TC101
    unsigned int score;
    signed char selected;
    unsigned int mask;
#else
    unsigned int mask;
    signed char selected;
    unsigned int score;
#endif
    register unsigned int entry;
    mask=~(CNODE_W(root,CNODE_SCOPE_REG_MASK)|CODEGEN_USED_REG_MASK);
    if (mask) {
        for (entry=2;entry<VARIABLE_TABLE_END;entry+=VAR_SIZE) {
            if (VAR_W(entry,VAR_SCOPE_BLOCK)!=root)
                continue;
            score=REGISTER_VARIABLE_SCORE(entry,&selected,mask);
#ifdef TC101
            if (*best<=score) {          /* the last of equal ones wins */
#else
            if (*best<score) {
#endif
                *variable=entry;
                *scope=root;
                *best=score;
                *reg=selected;
            }
        }
    }
    root=CNODE_W(root,CNODE_SCOPE_CHILD);
    while (root) {
        FIND_BEST_REGISTER_VARIABLE(root,best,variable,scope,reg);
        root=CNODE_W(root,CNODE_SCOPE_SIBLING);
    }
}


/* -Z: ES is kept across far stores into the same segment. */


extern unsigned int FLOW_BLOCK_POOL_SEG;

/* MARK_BLOCK_TREE_REGISTERS: ORs register mask 'mask' into CNODE_SCOPE_REG_MASK and
   CNODE_SCOPE_OWN_REGS of scope 'node', of its siblings and of all their nested scopes. */
static void near pascal MARK_BLOCK_TREE_REGISTERS(register unsigned int node, register unsigned int mask)
{
    while (node) {
        ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_SCOPE_REG_MASK/2] |= mask;
        ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_SCOPE_OWN_REGS/2] |= mask;
        MARK_BLOCK_TREE_REGISTERS(((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_SCOPE_CHILD/2], mask);
        node = ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_SCOPE_SIBLING/2];
    }
}


/* LOWEST_SET_BIT_INDEX: number of the lowest set bit of 'value' (which must not be 0),
   i.e. the first register in a register mask. */
static int near pascal LOWEST_SET_BIT_INDEX(unsigned int value)
{
    unsigned int mask;
    signed char index;
    for (index = 0, mask = 1; (mask & value) == 0; mask <<= 1, index++) ;
    return index;
}


extern unsigned int VARIABLE_TABLE_SEG;
extern unsigned int far pascal BYTE_REGISTERS_MASK(void);

/* REGISTER_VARIABLE_SCORE: the benefit of keeping variable entry 'variable' in one of the
   registers in 'mask'; 0 means 'not a candidate'. Sets *reg to the register chosen.
   Not candidates: entries already in a register, forced to memory or flagged 0x80, an
   entry with flag 1 that repeats the previous entry's symbol (probably the second word of
   a split variable), and types other than char, short, int, near or _seg pointer, enum.
   Chars need a byte register (BYTE_REGISTERS_MASK) and prefer CX when used as a shift
   count. Word variables prefer BX/SI/DI when used as addresses, the ES class when used
   more often as a segment, and never take the ES class otherwise. The score is the use
   count plus the weights that fit the register chosen, +0x8000 for a variable declared
   'register' (VAR_FLAGS 8), else +2 when its preferred register (VAR_PREFERRED_REG) is in
   'mask' (that register is then chosen). A variable that is not a parameter loses 1; a
   parameter loses nothing, or 2 when its VAR_PREFERRED_REG is 0. */
static unsigned int near pascal REGISTER_VARIABLE_SCORE(register unsigned int variable,signed char far *reg,
                                     register unsigned int mask)
{
    unsigned int total,adjustment,byte_regs;
    if (!variable) return 0;
    if (VAR_B(variable,VAR_FLAGS)&(VARF_IN_REGISTER|VARF_IN_MEMORY|0x80)) return 0;
#ifndef TC101
    if ((VAR_B(variable,VAR_FLAGS)&1) && variable>2 && VAR_W(variable,VAR_SYMBOL)==VAR_W(variable,-VAR_SIZE)) return 0;
#endif
    mask&=~VAR_W(variable,VAR_EXCLUDED_REGS);
    if (!mask) return 0;
    switch (VAR_B(variable,VAR_TYPE_KIND)) {
    case TK_CHAR: case TK_UCHAR:
        byte_regs=BYTE_REGISTERS_MASK();
        if ((byte_regs&mask)==0) return 0;
        if (VAR_W(variable,VAR_SHIFT_COUNT_USES) && (REG_MASK_CX&mask)) mask&=REG_MASK_CX;
        *reg=LOWEST_SET_BIT_INDEX(mask);
        break;
    case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_NEAR_PTR: case TK_SEG_PTR: case TK_ENUM:
        if (VAR_W(variable,VAR_INDEX_WEIGHT) && (REG_MASK_BX_SI_DI&mask)) {
            if (VAR_W(variable,VAR_ES_CLASS_WEIGHT)>VAR_W(variable,VAR_INDEX_WEIGHT) && (REG_MASK_ES&mask))
                mask&=REG_MASK_ES;
            else mask&=REG_MASK_BX_SI_DI;
        } else {
            if (VAR_W(variable,VAR_ES_CLASS_WEIGHT) && (REG_MASK_ES&mask)) mask&=REG_MASK_ES;
        }
        if (VAR_W(variable,VAR_ES_CLASS_WEIGHT)==0) mask&=~REG_MASK_ES;
        if (!mask) return 0;
        *reg=LOWEST_SET_BIT_INDEX(mask);
        break;
    default:
        return 0;
    }
    if (VAR_B(variable,VAR_FLAGS)&8) total=0x8000;
    else {
        if ((1<<VAR_B(variable,VAR_PREFERRED_REG))&mask) {
            total=2;
            *reg=VAR_B(variable,VAR_PREFERRED_REG);
        } else total=0;
    }
    total+=VAR_W(variable,VAR_USE_COUNT);
    if (REG_MASK_BX_SI_DI&(1<<*reg)) total+=VAR_W(variable,VAR_INDEX_WEIGHT);
    if (REG_MASK_ES&(1<<*reg)) total+=VAR_W(variable,VAR_ES_CLASS_WEIGHT);
    if (REG_MASK_CX&(1<<*reg)) total+=VAR_W(variable,VAR_SHIFT_COUNT_USES);
#ifdef TC101
    adjustment=VAR_B(variable,VAR_SYMBOL_KIND)==SC_PARAM ? 2 : 1;
#else
    if (VAR_B(variable,VAR_SYMBOL_KIND)==SC_PARAM) {
        if (VAR_B(variable,VAR_PREFERRED_REG)) adjustment=0;
        else adjustment=2;
    } else adjustment=1;
#endif
    if (total<adjustment) return 0;
    return total-adjustment;
}


extern unsigned int (far pascal *GET_SYMBOL_VARIABLE_HOOK)(unsigned int);
extern void (far pascal *SET_SYMBOL_VARIABLE_HOOK)(unsigned int, unsigned int);
extern unsigned int (far pascal *TYPE_HOOK)(unsigned int);
extern unsigned char (far pascal *GET_TYPE_KIND_HOOK)(unsigned int);
extern unsigned int (far pascal *GET_SYMBOL_SEGMENT_HOOK)(unsigned int);
extern int (far pascal *GET_SYMBOL_KIND_HOOK)(unsigned int);
extern unsigned int far pascal POOL_ALLOC(unsigned int far *, unsigned int);

#ifdef TC101
/* REAL_VARIABLE_SCORE: the same for a variable of a real type and the registers of the
   8087. Only 1.01 has it; nothing calls it. */
static unsigned int near pascal REAL_VARIABLE_SCORE(register unsigned int variable,signed char far *reg,
                                     unsigned int mask)
{
    unsigned int adjustment;
    register unsigned int total;
    if (!variable) return 0;
    if (VAR_B(variable,VAR_FLAGS)&(VARF_IN_REGISTER|VARF_IN_MEMORY)) return 0;
    if (!mask) return 0;
    if (!(EXPR_FLAGS[VAR_B(variable,VAR_TYPE_KIND)]&REAL_KIND)) return 0;
    if (!(signed char)OPTION_FAST_FLOAT && VAR_B(variable,VAR_TYPE_KIND)!=TK_LDOUBLE) return 0;
    *reg=LOWEST_SET_BIT_INDEX(mask);
    if (VAR_B(variable,VAR_FLAGS)&8) total=0x8000;
    else total=0;
    total+=VAR_W(variable,VAR_USE_COUNT);
    adjustment=VAR_B(variable,VAR_SYMBOL_KIND)==SC_PARAM ? 5 : 3;
    if (total<adjustment) return 0;
    return total-adjustment;
}
#endif


/* FIND_OR_ADD_VARIABLE: returns the variable-table entry of front-end symbol 'symbol',
   creating it on first use, or a new unnamed temporary of type kind 'kind' when 'symbol' is
   0 (owned by the outermost scope, SC_AUTO). A new named entry records the
   symbol's type, type kind, segment, symbol kind (VAR_SYMBOL_KIND: 3/4 global, 5 auto,
   6 parameter) and the current scope. 'flags': 8 the variable was probably declared 'register', 2
   and 0x10 set VAR_FLAGS 0x80 and 1. Globals, and every non-'register' variable under
   OPTION_REGISTER_VARS 2 (probably -rd, declared register variables only), and the
   parameters of an interrupt function, are marked VARF_IN_MEMORY. Everything but an auto
   starts with VAR_FLAGS 0x20 (it has a value already). */
unsigned int far pascal FIND_OR_ADD_VARIABLE(register unsigned int symbol, unsigned char kind,
                                     unsigned char flags)
{
    register unsigned int variable;
    int category;
        if (symbol && (variable = GET_SYMBOL_VARIABLE_HOOK(symbol), variable))
        return variable;
    variable = POOL_ALLOC(&VARIABLE_TABLE_SEG, VAR_SIZE);
    RTL_MEMSET((void far *)MK_FP(VARIABLE_TABLE_SEG, variable), 0, VAR_SIZE);
    VAR_W(variable, VAR_SYMBOL) = symbol;
    VAR_B(variable, VAR_PREFERRED_REG) = REG_NONE;
    if (symbol) {
        SET_SYMBOL_VARIABLE_HOOK(symbol, variable);
        VAR_W(variable, VAR_TYPE) = TYPE_HOOK(symbol);
        _AL = GET_TYPE_KIND_HOOK(VAR_W(variable, VAR_TYPE));
        VAR_B(variable, VAR_TYPE_KIND) = _AL;
        VAR_W(variable, VAR_SEGMENT) = GET_SYMBOL_SEGMENT_HOOK(symbol);
        category = GET_SYMBOL_KIND_HOOK(symbol);
        VAR_B(variable, VAR_SYMBOL_KIND) = _AL;
        VAR_W(variable, VAR_SCOPE_BLOCK) = CURRENT_SCOPE_BLOCK;
        if (category == SC_PARAM && CODEGEN_CALL_CONV == CC_INTERRUPT)
            VAR_B(variable, VAR_FLAGS) = VARF_IN_MEMORY;
        else if (flags & 8)
            VAR_B(variable, VAR_FLAGS) = 8;
        else if (OPTION_REGISTER_VARS == 2)
            VAR_B(variable, VAR_FLAGS) = VARF_IN_MEMORY;
        else if (category != SC_PARAM && category != SC_AUTO)
            VAR_B(variable, VAR_FLAGS) = VARF_IN_MEMORY;
        if (flags & 2) {
            VAR_B(variable, VAR_FLAGS) |= 0x80;
        }
        if (flags & 0x10) {
            VAR_B(variable, VAR_FLAGS) |= 1;
        }
        if (category != SC_AUTO) {
            VAR_B(variable, VAR_FLAGS) |= 0x20;
        }
    } else {
        VAR_W(variable, VAR_SCOPE_BLOCK) = FUNCTION_OUTER_SCOPE_BLOCK;
        VAR_B(variable, VAR_TYPE_KIND) = kind;
        VAR_B(variable, VAR_SYMBOL_KIND) = SC_AUTO;
    }
    return variable;
}


extern void far pascal RESET_TEMP_POOL(void);

/* RELEASE_VARIABLE_TABLE: clears the symbol-to-entry links of all entries, empties the
   variable table and resets the temporary pool. Called at the end of
   GENERATE_FUNCTION_CODE. */
void far pascal RELEASE_VARIABLE_TABLE(void)
{
    register unsigned int entry;
    entry = 2;
    while (entry < VARIABLE_TABLE_END) {
        if (((unsigned int far *)MK_FP(VARIABLE_TABLE_SEG, entry))[0])
            SET_SYMBOL_VARIABLE_HOOK(((unsigned int far *)MK_FP(VARIABLE_TABLE_SEG, entry))[0], 0);
        entry += VAR_SIZE;
    }
    VARIABLE_TABLE_FREE_LIST = 0;
    VARIABLE_TABLE_END = 2;
    RESET_TEMP_POOL();
}
