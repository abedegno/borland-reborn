/* DEBUGTAB.H: the program that is being debugged, as the compiler in the IDE sees it when it works out an expression: its registers,
   and its debug information, which has the records of Turbo Debugger. Only the IDE has this. Most names are from version 2.0. */
#ifndef DEBUGTAB_H
#define DEBUGTAB_H

struct DebuggedRegisters {
    unsigned ax, bx, cx, dx, bp, si, di, ds, es;
    unsigned ip, cs, flags, sp, ss;
};

extern struct DebuggedRegisters SAVED_REGISTERS;                /* the evaluator's own copy */
extern struct DebuggedRegisters far *PROGRAM_REGISTERS;
extern struct DebuggedRegisters far *REGISTERS_FOR_PROGRAM;     /* room for a copy, at an address that the program itself can use */
void far pascal STORE_IN_PROGRAM(void far *to, void far *from, unsigned size);

/* a symbol of the program */
struct DebugSymbol {
    unsigned name, type, offset, segment;
    unsigned storage: 3;
    unsigned has_return: 1;        /* return_words is valid */
    unsigned return_words: 3;      /* words between the place of BP and the return address */
};
struct DebugModule { unsigned words[8]; };

/* where the program stands */
extern struct DebugPlace {
    unsigned module;                    /* the offset of its struct DebugModule */
    unsigned scope;
    unsigned function;                  /* its symbol, 0 when there is none */
    unsigned has_module: 1, in_frame: 1;
} DEBUG_PLACE;

unsigned far pascal WHICH_FUNCTION(char far *address, int is_function, struct DebugSymbol far *found);
unsigned far *far pascal FIND_DEBUG_SEGMENT(char far *address);         /* its record, or 0; the number of its module comes first */
unsigned far pascal BLOCK_WITH_OFFSET(unsigned far *segment, unsigned offset, unsigned outer);          /* the scope */
void far pascal FIRST_FRAME(void);      /* begins with the place where the program stopped */
int far pascal NEXT_FRAME(void);        /* goes to the next function on the stack */
#endif
