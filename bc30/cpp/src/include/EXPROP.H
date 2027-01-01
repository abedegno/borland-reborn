/* EXPROP.H: the operators of expression nodes (Expr.op) */
#ifndef EXPROP_H
#define EXPROP_H
#define EOP_ERROR       0x00            /* a mistake, already reported */
#define EOP_SYMBOL      0x01
#define EOP_CONST       0x02
#define EOP_REAL_CONST  0x03
#define EOP_REGISTER    0x05            /* a pseudo-register, _AX and the others */
#define EOP_PARAM       0x06
#define EOP_AUTO        0x07
#define EOP_ADD         0x09
#define EOP_SUB         0x0A
#define EOP_MUL         0x0B
#define EOP_DIV         0x0C
#define EOP_MOD         0x0D
#define EOP_SHL         0x0E
#define EOP_SHR         0x0F
#define EOP_AND         0x10
#define EOP_OR          0x11
#define EOP_XOR         0x12
#define EOP_ASSIGN      0x13
#define EOP_ADD_ASSIGN  0x14
#define EOP_SUB_ASSIGN  0x15
#define EOP_EQ          0x1E
#define EOP_NE          0x1F
#define EOP_LE          0x23
#define EOP_POSTINC     0x24
#define EOP_POSTDEC     0x25
#define EOP_QUESTION    0x26
#define EOP_COLON       0x27
#define EOP_ANDAND      0x28
#define EOP_OROR        0x29
#define EOP_COMMA       0x2B
#define EOP_ADDR        0x36
#define EOP_CAST        0x3B
#define EOP_BITFIELD    0x3F
#endif
