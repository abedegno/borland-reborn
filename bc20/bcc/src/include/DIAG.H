/* DIAG.H: the declarations and record layouts of diag/DIAG.C. */
#ifndef DIAG_H
#define DIAG_H
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"
struct NameBuffer { unsigned int count; char text[511]; };
struct TokenRecord {
    unsigned int kind;
    unsigned char flags;
    unsigned int location[3];
#define LOC_LINE 1          /* location[LOC_LINE]: the source line */
#define LOC_COLUMN 2        /* location[LOC_COLUMN]: the column */
    unsigned int name;
    unsigned char payload[8];
};
struct NameRecord {
    unsigned int next,offset;
    unsigned int near *segment;
};
extern struct NameBuffer DIAG_NAME_BUFFER;
extern unsigned int BCC_TREE_SPECIAL; extern unsigned int NAME_POOL_SEG;
extern char far *FUNCTION_NAME_TEXT;
extern struct TokenRecord CURRENT_TOKEN_RECORD;
static void near pascal APPEND_NAME_BYTE(unsigned char,struct NameBuffer far *);
static void near pascal APPEND_NAME_TEXT(char far *,struct NameBuffer far *);
void far pascal REPORT_TOKEN_DIAGNOSTIC(struct TokenRecord far *,int);
#endif
