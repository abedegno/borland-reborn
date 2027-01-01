/* STATEMNT.H: what the parser of the statements (segments 25 and 26) and the destruction of objects at the end of a scope share. */
#ifndef STATEMNT_H
#define STATEMNT_H
#include "COMPILER.H"

/* an object that has to be destroyed when its scope ends; the last one comes first */
struct Destruction {
    struct Destruction far *next;
    void far *w4;
    SYMBOL symbol;                      /* 8h */
    SYMBOL flag;                        /* Ch: whether it was made at all, or 0 (probably) */
};

/* a goto to a label that comes later */
struct ForwardGoto {
    struct ForwardGoto far *next;
    SYMBOL label;                       /* 4h */
    struct Destruction far *destructions;       /* 8h: what there was at the goto */
    int block;                          /* Ch: its jump */
    unsigned initialized;               /* Eh: FUNCTION_STATE.initialized at the goto */
    int line;                           /* 10h */
};

extern int REACHABLE;                   /* 600E: whether the program can come here */
extern struct ForwardGoto far *FORWARD_GOTOS;   /* 6024 */

int far pascal ARE_TOKENS_A_DECLARATION(void);                  /* 26:0000 */
void far pascal CHECK_GOTOS_TO_LABEL(SYMBOL label);             /* 26:004B */
int far pascal DESTROY_BEFORE_GOTO(SYMBOL label);               /* 26:0101 */
int far pascal ADD_GOTO_FORWARD(SYMBOL label, int block);       /* 26:0153 */
void far pascal START_CASE(void);                               /* 26:01C2 */
void far pascal DESTROY_DOWN_TO(struct Destruction far *last);  /* 26:0248 */
struct Destruction far *far pascal FORGET_DESTRUCTIONS(struct Destruction far *first, struct Destruction far *last);    /* 17:0077 */
EXPR far pascal DESTROY_OBJECTS(struct Destruction far *first, struct Destruction far *last, int as_expression);        /* 17:01B7 */
SYMBOL far pascal FIND_THIS_SYMBOL(SCOPE scope);                /* 43:0000 */
#endif
