/* STORAGE.H: the declarations and record layouts of codegen/STORAGE.C. */
#ifndef STORAGE_H
#define STORAGE_H
#include "DATA.H"
#include "OVL.H"
/* The segment word of the expression pool. */
extern unsigned int EXPR_POOL_SEG;
extern unsigned int far *BCC_TYPE_PTR;

typedef unsigned char (far pascal *TypeKindHook)(unsigned int);
typedef unsigned int (far pascal *TypeOfHook)(unsigned int);
extern TypeKindHook GET_TYPE_KIND_HOOK;
extern TypeOfHook TYPE_HOOK;

#endif
