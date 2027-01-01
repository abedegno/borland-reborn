/* FUNCSTAT.H: the function that the compiler is working on. CPP.EXE only clears this. */
#ifndef FUNCSTAT_H
#define FUNCSTAT_H
struct FunctionState {
    SYMBOL symbol;
    char far *name;                     /* 4h */
    int blocks;                         /* 8h: what INIT_FUNCTION_STATE returned */
    TYPE result;                        /* Ah */
    byte returns_value;                 /* Eh: 1 a return without a value has been seen, 2 one with a value */
    int returns_no_value;               /* Fh: #pragma warn -rvl for this one */
    int scope_block;                    /* 11h */
    SYMBOL result_pointer;              /* 13h: the hidden parameter for a result in memory */
    unsigned weight;                    /* 17h: of the code that is being read, higher in loops */
    int file;                           /* 19h: where its declaration begins, for the debugger */
    int line;
    unsigned long position;
    SYMBOL this_symbol;                 /* 21h: of a member function */
    char w25[4];
    void far *destructions;             /* 29h: what has to be destroyed at the end of the scope */
    byte in_constructor;                /* 2Dh: a return gives back this */
    byte in_destructor;
    char w2F;
    byte made_by_compiler;              /* 30h: it is not in the source, and messages do not name it */
    char w31[4];
    unsigned initialized;               /* 35h: how many variables with a value came so far: a jump must not go past one */
};
#ifndef PARSVARS_C     /* defined in PARSVARS.C */
extern struct FunctionState FUNCTION_STATE;
#endif
#endif
