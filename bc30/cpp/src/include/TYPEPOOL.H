/* TYPEPOOL.H: the pointer types, which are kept together so that a second one of the same kind can be found */
#ifndef TYPEPOOL_H
#define TYPEPOOL_H

/* several records of the same length, which follow it */
struct TypeBlock {
    struct TypeBlock far *next;
    int size;                           /* how many there is room for */
    int used;
};

struct TypePool {
    int left;                           /* in the last block */
    char far *free;
    struct TypeBlock far *last, far *first;
};

#ifndef TYPEREC_C     /* defined in TYPEREC.C */
extern struct TypePool POINTER_TYPES;
#endif

TYPE far pascal FIND_POINTER_TYPE(struct Type far *wanted, int size);
#endif
