/* CPPIFEXP.H: the declarations and record layouts of preproc/CPPIFEXP.C. */
#ifndef CPPIFEXP_H
#define CPPIFEXP_H
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"
/* A token: kind, flags, place in the source, and a value of ten bytes. */
struct TokenRecord {
    unsigned int kind;
    unsigned char flags;
    unsigned int location[3];
    unsigned int name;
    unsigned char payload[8];
};
extern struct TokenRecord CURRENT_TOKEN_RECORD,TOKEN_TYPE;
extern unsigned int EXPR_POOL_SEG;
extern long TOKEN_CONST_VALUE;
#endif
