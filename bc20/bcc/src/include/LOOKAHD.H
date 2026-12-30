/* LOOKAHD.H: the declarations and record layouts of parser/LOOKAHD.C. */
#ifndef LOOKAHD_H
#define LOOKAHD_H
#include "VERSION.H"
#include "DATA.H"
#include "OVL.H"
struct TokenRecord {
    unsigned int kind;
    unsigned char flags;
    unsigned int location[3];
    unsigned int name;
    unsigned char payload[8];
};
extern struct TokenRecord CURRENT_TOKEN_RECORD,TOKEN_TYPE;
extern unsigned char far pascal TOKEN_IS_TYPE_START(struct TokenRecord far *);
#endif
