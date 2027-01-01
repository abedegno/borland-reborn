/* EXPROP.H: the operators of expression nodes (Expr.op) */
#ifndef EXPROP_H
#define EXPROP_H
#define EOP_ERROR       0x00            /* a mistake, already reported */
#define EOP_SYMBOL      0x01
#define EOP_CONST       0x02
#define EOP_REAL_CONST  0x03
#define EOP_MEMBER_PTR_CONST 0x04
#define EOP_REGISTER    0x05            /* a pseudo-register, _AX and the others */
#define EOP_PARAM       0x06
#define EOP_AUTO        0x07
#define EOP_ELLIPSIS    0x08            /* "...": where the arguments without a name start */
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
#define EOP_MUL_ASSIGN  0x16
#define EOP_DIV_ASSIGN  0x17
#define EOP_MOD_ASSIGN  0x18
#define EOP_SHL_ASSIGN  0x19
#define EOP_SHR_ASSIGN  0x1A
#define EOP_AND_ASSIGN  0x1B
#define EOP_OR_ASSIGN   0x1C
#define EOP_XOR_ASSIGN  0x1D
#define EOP_EQ          0x1E
#define EOP_NE          0x1F
#define EOP_GT          0x20
#define EOP_LT          0x21
#define EOP_GE          0x22
#define EOP_LE          0x23
#define EOP_POSTINC     0x24
#define EOP_POSTDEC     0x25
#define EOP_QUESTION    0x26
#define EOP_COLON       0x27
#define EOP_ANDAND      0x28
#define EOP_OROR        0x29
#define EOP_POST_UPDATE 0x2A            /* the value on the left; the right side is computed after it */
#define EOP_COMMA       0x2B
#define EOP_LIST        0x2C            /* a list of arguments: one on the left, the others on the right */
#define EOP_PTR_DIFF    0x2D            /* pointer - pointer, in bytes */
#define EOP_FAR_ADDR    0x2E            /* segment : offset */
#define EOP_DOT_STAR    0x2F
#define EOP_ARROW_STAR  0x30
#define EOP_PLUS        0x31            /* unary */
#define EOP_NEG         0x32
#define EOP_COMPL       0x33
#define EOP_NOT         0x34
#define EOP_DEREF       0x35
#define EOP_ADDR        0x36
#define EOP_CAST        0x3B
#define EOP_ARROW       0x38            /* C++: operator->, only when one is looked for */
#define EOP_INDEX       0x39            /* the same for operator[] */
#define EOP_CALL        0x3C
#define EOP_BITFIELD    0x3F
#define EOP_MEMBER_NAME 0x41            /* C++: a member named without an object, or with one that is not known yet */
#define EOP_BOUND_MEMBER 0x42           /* C++: a member function with its object, not called yet */
#define EOP_KEEP        0x45            /* stands around an operand: parentheses; in C++ also a pointer that is known not to be null */
#define EOP_OVERLOADED  0x46            /* C++: the name of overloaded functions */
#define EOP_OVERLOADED_MEMBER 0x47      /* C++: the same in a class, without an object */
#endif
