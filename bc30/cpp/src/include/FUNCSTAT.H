/* FUNCSTAT.H: the function that the compiler is working on. CPP.EXE only clears this. */
#ifndef FUNCSTAT_H
#define FUNCSTAT_H
struct FunctionState {
    SYMBOL symbol;
    char far *name;                     /* 4h */
    char w8[7];
    int returns_no_value;               /* Fh: #pragma warn -rvl for this one */
    char w11[8];
    int file;                           /* 19h: where its declaration begins, for the debugger */
    int line;
    unsigned long position;
    SYMBOL this_symbol;                 /* 21h: of a member function */
    char w25[11];
    byte made_by_compiler;              /* 30h: it is not in the source, and messages do not name it */
    char w31[6];
};
#ifndef PARSVARS_C     /* defined in PARSVARS.C */
extern struct FunctionState FUNCTION_STATE;
#endif
#endif
