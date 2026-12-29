/* TOKADV.H: the declarations and record layouts of lexer/TOKADV.C. */
#ifndef TOKADV_H
#define TOKADV_H
#include "DATA.H"
#include "OVL.H"
/* The current token; only its kind is read here. */
struct TokenRecord { unsigned int kind; unsigned char rest[17]; };
extern struct TokenRecord CURRENT_TOKEN_RECORD,TOKEN_TYPE;
#endif
