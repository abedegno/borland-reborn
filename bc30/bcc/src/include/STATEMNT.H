/* STATEMNT.H: what the parser of the statements (segments 25 and 26) and the destruction of objects at the end of a scope share. */
#ifndef STATEMNT_H
#define STATEMNT_H
#include "COMPILER.H"

/* an object that has to be destroyed when its scope ends; the last one comes first. struct Temporary in CPPEXPR.H is the same
   record, and the same lists */
struct Destruction {
    struct Destruction far *next;
    TYPE type;                          /* 4h: of SYMBOL, or its class when it is an array */
    SYMBOL symbol;                      /* 8h */
    SYMBOL flag;                        /* Ch: of a static one in a function: 0 when it was made (INIT_ONCE_FLAG), or 0 */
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

/* a loop or a switch around the present statement; it stands on the stack of PARSE_STATEMENT */
struct EnclosingStatement {
    struct EnclosingStatement far *outer;       /* the next one around it */
    struct EnclosingStatement far *outer_switch;        /* 4h: of a switch: the switch around it */
    unsigned break_label;               /* 8h */
    struct Destruction far *break_destructions; /* Ah: what there was where it begins */
    unsigned continue_label;            /* Eh: of a switch, that of the loop around it; 0 for none */
    struct Destruction far *continue_destructions;      /* 10h */
    byte kind;                          /* 14h: TOK_... */
    byte broken;                        /* 15h: the program can come to its end */
    int cases;                          /* 16h: of a switch in C++, as the next one: case and default so far */
    unsigned initialized;               /* 18h: FUNCTION_STATE.initialized where it begins */
    int selector_kind;                  /* 1Ah: TK_... */
};

/* what the parser knows about the present statement */
struct StatementState {
    struct EnclosingStatement far *enclosing;   /* for break and continue */
    struct EnclosingStatement far *enclosing_switch;    /* 4h */
    struct SwitchCase far *cases;       /* 8h: of it, by value */
    unsigned default_label;             /* Ch: 0 while there is none */
    byte labelled;                      /* Eh: a label has been seen */
    byte has_scope;                     /* Fh: the present block has a scope already */
};
extern struct ForwardGoto far *FORWARD_GOTOS;   /* 6024 */
extern SYMBOL LABELS;                   /* 6020: of the function, by NEXT_LABEL */
extern struct StatementState STATEMENT_STATE;   /* 6010 */
extern int REACHABLE;                   /* 600E: whether the program can come here */

/* a label is a symbol; its value is the block */
#define NEXT_LABEL(label)               ((label)->next)
#define LABEL_INITIALIZED(label)        ((label)->more_flags)           /* FUNCTION_STATE.initialized where it stands */
#define LABEL_DESTRUCTIONS(label)       (*(struct Destruction far *far *) ((char far *) (label) + 0x26))
#define SYMF_LABEL_DEFINED 0x40         /* its place has been seen, and not only a goto */
#define SYMF_LABEL_BYPASSES 0x400       /* in a block that has ended, after a variable with a value */

/* messages */
#define MSG_MISPLACED_BREAK 0x22
#define MSG_MISPLACED_CONTINUE 0x24
#define MSG_INCORRECT_DEFAULT 0x2A
#define MSG_ELSE_WITHOUT_IF 0x33
#define MSG_CASE_BYPASSES 0x61
#define MSG_CASE_NEEDS_COLON 0x62
#define MSG_CASE_OUTSIDE_SWITCH 0x63
#define MSG_BLOCK_NEEDS_BRACE 0x67
#define MSG_DECLARATION_NOT_ALLOWED 0x6D
#define MSG_TWO_DEFAULTS 0x7B
#define MSG_DEFAULT_OUTSIDE_SWITCH 0x7C
#define MSG_DUPLICATE_CASE 0x8B
#define MSG_GOTO_BYPASSES 0xA0
#define MSG_LINKAGE_NOT_ALLOWED 0xAA
#define MSG_TEMPLATE_NOT_AT_FILE 0xAC
#define MSG_GOTO_NEEDS_LABEL 0xD3
#define MSG_RETURN_NEEDS_VALUE 0xE5
#define MSG_DO_NEEDS_WHILE 0xF6
#define MSG_NEEDS_LEFT_PARENTHESIS 0x117                /* %s statement missing ( */
#define MSG_NEEDS_RIGHT_PARENTHESIS 0x118
#define MSG_NEEDS_SEMICOLON 0x119
#define MSG_STATEMENT_NEEDS_SEMICOLON 0x11A
#define MSG_SELECTOR_NOT_INTEGRAL 0x11F
#define MSG_CANNOT_RETURN_VALUE 0x13F
#define MSG_UNREACHABLE_CODE 0x168
#define MSG_VOID_RETURNS_VALUE 0x175

int far pascal ARE_TOKENS_A_DECLARATION(void);                  /* 26:0000 */
void far pascal CHECK_GOTOS_TO_LABEL(SYMBOL label);             /* 26:004B */
void far pascal DESTROY_BEFORE_GOTO(SYMBOL label);              /* 26:0101 */
void far pascal ADD_GOTO_FORWARD(SYMBOL label, int block);      /* 26:0153 */
void far pascal START_CASE(void);                               /* 26:01C2 */
void far pascal DESTROY_DOWN_TO(struct Destruction far *last);  /* 26:0248 */
struct Destruction far *far pascal FORGET_DESTRUCTIONS(struct Destruction far *first, struct Destruction far *last);    /* 17:0077 */
EXPR far pascal DESTROY_OBJECTS(struct Destruction far *first, struct Destruction far *last, int as_expression);        /* 17:01B7 */
EXPR far pascal PARSE_RETURN(int as_expression);                 /* 25:1D6D: as_expression: of a function that is expanded inline */
#endif
