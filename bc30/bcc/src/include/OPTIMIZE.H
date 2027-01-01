/* OPTIMIZE.H: what the optimizations of a whole function share (segments 66 to 69). GENERATE_FUNCTION calls them one after the other:
   FIND_LOOPS (67)                      which blocks follow which, the loops, and loops that become a string instruction
   REPLACE_INDUCTION_VARIABLES (68)     a product of a loop's counter becomes a variable that grows
   TEST_LOOPS_AT_THEIR_END (68)         while becomes if and do
   ELIMINATE_SUBEXPRESSIONS (66)        a value that is known already is not computed again; what does not change leaves the loop
   FIND_LIVE_VARIABLES (69)             where the value of a variable is still needed, and stores that nobody needs
   Names with (probably) come from a first reading. */
#ifndef OPTIMIZE_H
#define OPTIMIZE_H
#include "CODE.H"

/* -- the flow graph: made by FIND_LOOPS and used until the code of the function is done. Only blocks of code, switches and asm count */
/* BlockInfo.edges: a list of the blocks that lead to a block, the last one of the code first */
struct FlowEdge {
    unsigned next;
    unsigned block;                     /* 2h: where the edge comes from */
    unsigned count;                     /* 4h: how many ways lead from there, as of the cases of a switch */
    unsigned flags;                     /* 6h: EDGE_... */
};
#define EDGE_BACK       1               /* to the head of a loop, from a block of the loop */
#define EDGE_NEXT       2               /* from the block in front of it */
#define EDGE_CASE       4               /* of a switch */
#define EDGE_JUMP       8
/* BlockInfo.loop_blocks: the blocks of the loop whose head it is, which comes first. While FIND_LOOPS works, a place in LOOP_SET */
struct LoopBlock {
    unsigned next;
    unsigned block;                     /* 2h */
};
extern struct Table FLOW_EDGES;         /* 83CE: struct FlowEdge */
extern struct Table LOOP_BLOCKS;        /* 83D6: struct LoopBlock */
#define EDGE(edge, field)       FIELD(FLOW_EDGES, FlowEdge, edge, field)
#define LOOP_BLOCK(entry, field) FIELD(LOOP_BLOCKS, LoopBlock, entry, field)

/* sets of blocks, a bit for each; the number of a block is BlockData.references, which has no other use in this time */
extern struct Table DOMINATORS;         /* 83FE: a set for every block: those that every way to it goes through */
extern struct Table LOOP_SET;           /* 83F6: a set for every loop: its blocks */
extern struct Table NUMBERED_BLOCKS;    /* 83EE: the place of a block by its number; SUBEXPR.C has sets of expressions in this table and the two above */

#define BLOCKF_LOOP_HEAD        0x0001  /* Block.flags: BlockInfo.loop_blocks and loop_entry belong to it */
#define BLOCKF_LEAVES_LOOP      0x0020  /* a way from it leads out of the loop in work */
#define BLOCKF_IN_LOOP          0x0040  /* it is in the loop in work */
#define BLOCKF_LOOP_DONE        0x0080  /* the loop has been worked on, inner loops first */
/* with INDUCTION_VARIABLES 0x0010 means something else here than BLOCKF_REGS_UNKNOWN; it is taken away afterwards */

/* -- common subexpressions (66) */
/* an expression, found by its hash: EXPRESSION_HEADS[hash % 123] */
struct Expression {
    unsigned next;                      /* with the same hash */
    unsigned operation;                 /* 2h: the number of the first one; of a copy: what it was stored into */
    unsigned copy;                      /* 4h: with PROPAGATE_COPIES: the place of the variable or constant that has the same value */
    unsigned stamp;                     /* 6h: when it was noted; 0 when its value is not known any more */
    unsigned flags;                     /* 8h: EXPR_... */
    unsigned number;                    /* Ah: in GLOBAL_EXPRESSIONS */
    unsigned next_in_order;             /* Ch: the next one with EXPR_REPEATED */
};
#define EXPR_REPEATED       1           /* it is there more than once */
#define EXPR_READS_MEMORY   2           /* what a pointer points to */
#define EXPR_READS_VARIABLE 4
#define EXPR_READS_EXPOSED  8           /* an auto variable or parameter with VAR_FLAGS 10h */
/* an expression of the whole function; its number is the bit in the sets */
struct GlobalExpression {
    unsigned operation;
    unsigned flags;                     /* 2h: as Expression.flags */
    unsigned uses;                      /* 4h: how many operations take the value from the variable */
    int moves;                          /* 6h: how many operations in the loop can take the value from before it; less than 0: none */
    unsigned variable;                  /* 8h: the new one that keeps the value */
    unsigned wA;
};
extern struct Table EXPRESSIONS;        /* struct Expression */
extern struct Table GLOBAL_EXPRESSIONS; /* struct GlobalExpression */
extern struct Table KNOWN_AFTER;        /* 83E6: a set for every block: the expressions that are known at its end */
extern struct Table COMPUTED_SETS;      /* 83DE: the ones that are computed in it */
#ifndef SUBEXPR_C
extern int VARIABLE_KINDS_BY_SIZE[];    /* 5D30: TK_... of a variable for a value, by Operation.result_size - 1 */
#endif

/* -- induction variables (68, LOOPVARS.C): in LOOP_DATA there are, one behind the other, a record for each variable, a word for each
   operation (the place of its value, or 0), and the values that can be replaced */
enum LoopState {                        /* an int; a byte in the IDE, where the code generator was compiled with -b- */
    LOOPV_UNCHANGED,
    LOOPV_COUNTS,                       /* one operation changes it, and adds always the same to it */
    LOOPV_COMPUTED,                     /* it gets a sum or product with a variable that counts */
    LOOPV_CHANGED,                      /* something writes to it */
    LOOPV_UNKNOWN                       /* changed twice, or in a way that is of no use */
};
struct LoopVariable {                   /* 18h bytes; number is Variable.number */
    enum LoopState state;
    unsigned block;                     /* 2h: where it is changed */
    unsigned operation;                 /* 4h: the number of the operation that does it */
    long step;                          /* 6h: what is added to it; 0 with step_is_variable */
    long start;                         /* Ah: its value before the loop, with has_start */
    struct LoopVariable far *source;    /* Eh: with LOOPV_COMPUTED: the variable that it is computed from */
    unsigned computation;               /* 12h: with LOOPV_COMPUTED: the number of the operation that has its value */
    unsigned step_operation;            /* 14h: with step_is_variable: the place of the operation that reads the step */
    byte step_is_variable;              /* 16h: a variable that the loop does not change is added */
    byte has_start;                     /* 17h */
};
/* a value variable * factor + something that the loop does not change */
struct LoopValue {                      /* Dh bytes */
    unsigned operation;                 /* the number of the first operation that computes it */
    long factor;                        /* 2h */
    unsigned variable;                  /* 6h: the one that counts */
    unsigned replacement;               /* 8h: the new variable that has this value, 0 for none */
    int uses;                           /* Ah */
    byte is_wanted;                     /* Ch: a variable for it is worth while */
};
#ifndef LOOPVARS_C
extern struct LoopVariable near *LOOP_VARIABLES;/* 9478: where the records of the variables begin */
extern unsigned LOOP_VARIABLE_COUNT;         /* 9470: FIND_LOOPS numbers the variables and sets it */
#endif
#define LOOP_VARIABLE(entry, field)     FIELD(LOOP_DATA, LoopVariable, entry, field)
#define LOOP_VALUE(entry, field)        FIELD(LOOP_DATA, LoopValue, entry, field)

int far pascal IS_UNCHANGED_IN_LOOP(OPERATION op);              /* 68:09CA: a variable that the loop does not change */
unsigned far pascal COPY_OPERATION(unsigned operation);         /* 68:1278: with its operands; gives the new number */
void far pascal DROP_OPERATION(unsigned operation);             /* 68:191F: COPF_DEAD for it and its operands */
void far pascal INSERT_BLOCK_AFTER(BLOCK_PLACE after, BLOCK_PLACE block, int with_jump);        /* 68:1717: with_jump: the jump of 'after' goes to it */
#endif
