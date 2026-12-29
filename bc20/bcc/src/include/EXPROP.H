/* EXPROP.H: expression operators (EXPR_OP of a node).  Each name is the token
   BCC prints for the operator, from its table OPERATOR_TOKENS (DS:0BD5, operator
   -> token, used by CPPCALL for diagnostics); where two operators print the same
   token the unary one says so.  The names in the second list are not
   in that table; they come from the code that makes and reads the nodes. */
#ifndef EXPROP_H
#define EXPROP_H
#define EOP_CONST 0x02        /* constant (the folder looks for it as a constant operand) */
#define EOP_ADD 0x08          /* + */
#define EOP_SUB 0x09          /* - */
#define EOP_MUL 0x0A          /* * */
#define EOP_DIV 0x0B          /* / */
#define EOP_MOD 0x0C          /* % */
#define EOP_SHL 0x0D          /* << */
#define EOP_SHR 0x0E          /* >> */
#define EOP_AND 0x0F          /* & */
#define EOP_OR 0x10           /* | */
#define EOP_XOR 0x11          /* ^ */
#define EOP_ASSIGN 0x12       /* = */
#define EOP_ADD_ASSIGN 0x13   /* += */
#define EOP_SUB_ASSIGN 0x14   /* -= */
#define EOP_MUL_ASSIGN 0x15   /* *= */
#define EOP_DIV_ASSIGN 0x16   /* /= */
#define EOP_MOD_ASSIGN 0x17   /* %= */
#define EOP_SHL_ASSIGN 0x18   /* <<= */
#define EOP_SHR_ASSIGN 0x19   /* >>= */
#define EOP_AND_ASSIGN 0x1A   /* &= */
#define EOP_OR_ASSIGN 0x1B    /* |= */
#define EOP_XOR_ASSIGN 0x1C   /* ^= */
#define EOP_EQ 0x1D           /* == */
#define EOP_NE 0x1E           /* != */
#define EOP_GT 0x1F           /* > */
#define EOP_LT 0x20           /* < */
#define EOP_GE 0x21           /* >= */
#define EOP_LE 0x22           /* <= */
#define EOP_POSTINC 0x23      /* x++ (GENERATE_POST_INCREMENT; helper STR_PINA; C mode turns it into +=) */
#define EOP_POSTDEC 0x24      /* x-- (GENERATE_POST_DECREMENT; helper STR_PDEA; C mode turns it into -=) */
#define EOP_QUESTION 0x25     /* ? */
#define EOP_COLON 0x26        /* : */
#define EOP_ANDAND 0x27       /* && */
#define EOP_OROR 0x28         /* || */
#define EOP_COMMA 0x2A        /* , */
#define EOP_NEG 0x2E          /* - (unary) */
#define EOP_COMPL 0x2F        /* ~ */
#define EOP_NOT 0x30          /* ! */
#define EOP_DEREF 0x31        /* * (unary) */
#define EOP_ADDR 0x32         /* & (unary) */
#define EOP_INDEX 0x3A        /* [] */
#define EOP_DOT 0x3B          /* . */
#define EOP_DOT_STAR 0x3C     /* .* */
#define EOP_ARROW 0x3D        /* -> */
#define EOP_ARROW_STAR 0x3E   /* ->* */
#define EOP_INC 0x3F          /* ++ */
#define EOP_DEC 0x40          /* -- */
#define EOP_NEW 0x41          /* new */
#define EOP_DELETE 0x43       /* delete */
#define EOP_SIZEOF 0x44       /* sizeof */
/* not in the table of tokens */
#define EOP_SYMBOL 0x01 /* a symbol: EXPR_LEFT is the symbol */
#define EOP_REAL_CONST 0x03 /* floating constant, 10 bytes from EXPR_LEFT on */
#define EOP_REGISTER 0x04 /* a pseudo-register, _AX and the others (storage class 7) */
#define EOP_LOCAL 0x05 /* a symbol on the stack or in a register (storage class 5 or 6) */
#define EOP_ELLIPSIS 0x07 /* "..." in a function with a variable number of arguments: where they start */
#define EOP_POST_UPDATE 0x29 /* the value of the left operand, after which the right one is evaluated */
#define EOP_LIST 0x2B /* one cell of an argument list */
#define EOP_PTR_DIFF 0x2C /* pointer - pointer */
#define EOP_FAR_ADDR 0x2D /* segment : offset */
#define EOP_BITFIELD 0x33 /* bit-field access; its width and shift are in EXPR_BIT_WIDTH and EXPR_BIT_SHIFT */
#define EOP_C_INIT 0x34 /* initialization in C; the code generator makes it a plain = */
#define EOP_CAST 0x35 /* cast to the type of the node */
#define EOP_CALL 0x36 /* function call */
#define EOP_TEMP_OBJECT 0x37 /* temporary object of a class, type(arguments) */
#define EOP_MEMBER_NAME 0x38 /* name after . or ->, not yet looked up */
#define EOP_MEMBER 0x39 /* class member */
#define EOP_REF_DEREF 0x42 /* dereferences a reference (probably) */
#define EOP_IF 0x45 /* a ? : that the compiler made for an if; its value is not used */
#define EOP_RETURN_VALUE 0x46 /* value of a return statement */
#define EOP_INIT 0x47 /* initialization, object = value in a declaration */
#define EOP_MEMBER_PTR 0x48 /* member pointer constant */
#define EOP_POS 0x49 /* + (unary) */
#define EOP_FIELD_REF 0x4A /* reference to a field */
/* the bits of EXPR_OP_FLAGS[operator] */
#define OPF_SIDE_EFFECT 1 /* assigns, calls or allocates */
#define OPF_COMMUTES 2    /* a op b is b op a */
#define OPF_LEAF 4        /* its operand words are data, not nodes */
#endif
