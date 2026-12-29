/* INITTYPE.H: the declarations and record layouts of driver/INITTYPE.C. */
/* INITTYPE.H: the declarations and record layouts of driver/INITTYPE.C. */
#ifndef INITTYPE_H
#define INITTYPE_H
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"

/* The head of a pool: its segment and how much of it is in use. */
struct PoolBank {
    unsigned int segment,spare,used,limit;
};

extern unsigned int far pascal POOL_INIT(unsigned int far *,unsigned int);

extern unsigned int SCOPE_POOL_SEG;
extern unsigned char OPTION_BLOCK;
extern unsigned char LANGUAGE_MODE;
extern unsigned char UNSIGNED_CHAR;
extern unsigned char OPTION_FLAGS;
extern unsigned char OPTION_ENUMS_AS_INT;
extern unsigned int DIAG_NAME_BUFFER;
extern unsigned int NAME_POOL_SEG;

extern unsigned int near SCALAR_TYPE_GRID[2][2][13];
extern unsigned int far *BCC_TYPE_PTR;
struct PseudoRegister {
    char near *name;
    unsigned int flags;
    signed char type;
    unsigned char reserved[2];
};
struct Intrinsic {
    char near *name;
    signed char result;
    unsigned char reserved3;
    signed char count;
    unsigned char reserved5;
    signed char parameters[4];
};
struct NameToken { unsigned int name,token; };

#endif
