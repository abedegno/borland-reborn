/* TOKADV.H: the declarations and record layouts of lexer/TOKADV.C. */
#ifndef TOKADV_H
#define TOKADV_H
#include "DATA.H"
#include "OVL.H"
/* A token as the lexer returns it. */
struct TokenRecord {
    unsigned int kind;
    unsigned char flags;
    unsigned int location[3];
    unsigned int name;              /* the name record of an identifier */
    unsigned char payload[8];
};
extern struct TokenRecord CURRENT_TOKEN_RECORD,TOKEN_TYPE;
#endif
