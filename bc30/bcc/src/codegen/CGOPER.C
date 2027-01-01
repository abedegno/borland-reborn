/* in BCC: 2 at 154C */
/* in the IDE: 147 at 0000 */
/* opts: -d */
/* CGOPER.C: the code of the plain operators. GENERATE_EXPRESSION (CGEXPR.C) makes the special forms itself and sends the others
   here. GENERATE_OPERATOR makes the operands, the one that needs more registers first, and then finds a rule in a table by the
   operator and the kind of the value; GENERATE_CONVERSION does the same for a conversion. */
#include "OUTPUT.H"
#include "RTL.H"
#include "OPTIONS.H"
#include "MSG.H"
#include "SYMCLASS.H"

/* the rules: how the code for an operator is made */
#define R_NONE        0
#define R_CAST        1      /* GENERATE_CONVERSION does it */
#define R_VAR         2      /* a variable */
#define R_VAR2        3      /* a variable of two words */
#define R_REG         4      /* a pseudo-variable: _AX, _FLAGS */
#define R_ADDR        5      /* the far address of a name */
#define R_CONST       6
#define R_CONST2      7
#define R_REAL        8      /* a real constant */
#define R_STACK       9      /* the far address of something on the stack */
#define R_OP         10      /* one operation */
#define R_ADD2       11      /* with two words; so are all with a 2 */
#define R_FPU        12      /* on the 8087 */
#define R_FPUSET     13      /* the same, into the left operand */
#define R_FARADD     14      /* a far pointer and a number */
#define R_HUGE       15      /* a huge pointer and a number */
#define R_SUB2       16
#define R_MUL        17
#define R_MULCALL    18      /* a helper multiplies longs */
#define R_BDIV       19      /* char: CBW, then the operation */
#define R_UBDIV      20      /* unsigned char */
#define R_IDIV       21      /* int: CWD first */
#define R_UDIV       22      /* unsigned: DX is 0 */
#define R_UMOD       23
#define R_SHCALL     24      /* a helper shifts longs */
#define R_SAR        25      /* >> with a sign */
#define R_BITS2      26      /* & | ^ */
#define R_SET        27      /* = and the like, in place */
#define R_SET2       28      /* = with two words */
#define R_SETFPU     29
#define R_ADDTO2     30      /* += */
#define R_BITSTO2    31      /* &= |= ^= */
#define R_FARTO      32      /* += and -= with a far pointer */
#define R_HUGETO     33      /* the same with a huge one */
#define R_SUBFR2     34      /* -= */
#define R_BMULTO     35      /* *= with char */
#define R_MULTO      36      /* with int */
#define R_BDIVTO     37      /* /= with char */
#define R_BMODTO     38      /* %= */
#define R_UBDIVTO    39      /* with unsigned char */
#define R_UBMODTO    40
#define R_SARTO      41      /* >>= with a sign */
#define R_LEFT       42      /* the value of the left operand */
#define R_RIGHT      43
#define R_DIFF       44      /* pointer - pointer */
#define R_DIFF2      45      /* as a long */
#define R_MAKEFP     46      /* a segment and an offset */
#define R_UNARY      47
#define R_NEG2       48
#define R_FNEG       49
#define R_COMPL2     50
#define R_NOT        51      /* ! */
#define R_STRUCT     52      /* a copy of a structure */
#define R_ERROR      53      /* no such expression */

/* the rule for an operator and the kind of its value, 0 to TK_STRUCT: in the first line of a row the integers, in the second the
   real types, void, the pointers, arrays, functions and structures */
#define KINDS   20
#define ALL_KINDS(rule) rule, rule, rule, rule, rule, rule, rule, rule, rule, rule, \
                        rule, rule, rule, rule, rule, rule, rule, rule, rule, rule
static byte OPERATOR_RULES[] = {
    ALL_KINDS(R_NONE),    /* EOP_ERROR */
    R_NONE, R_VAR, R_VAR, R_VAR, R_VAR, R_VAR, R_VAR, R_VAR2, R_VAR2,    /* EOP_SYMBOL */
        R_VAR, R_VAR, R_VAR, R_ERROR, R_VAR, R_VAR, R_VAR2, R_VAR2, R_VAR, R_VAR, R_ADDR,
    R_NONE, R_CONST, R_CONST, R_CONST, R_CONST, R_CONST, R_CONST, R_CONST2, R_CONST2,    /* EOP_CONST */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_CONST, R_CONST, R_CONST2, R_CONST2, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_REAL_CONST */
        R_REAL, R_REAL, R_REAL, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_MEMBER_PTR_CONST */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    ALL_KINDS(R_REG),    /* EOP_REGISTER */
    R_NONE, R_VAR, R_VAR, R_VAR, R_VAR, R_VAR, R_VAR, R_VAR2, R_VAR2,    /* EOP_PARAM */
        R_VAR, R_VAR, R_VAR, R_ERROR, R_VAR, R_VAR, R_VAR2, R_VAR2, R_VAR, R_ERROR, R_STACK,
    R_NONE, R_VAR, R_VAR, R_VAR, R_VAR, R_VAR, R_VAR, R_VAR2, R_VAR2,    /* EOP_AUTO */
        R_VAR, R_VAR, R_VAR, R_ERROR, R_VAR, R_VAR, R_VAR2, R_VAR2, R_ERROR, R_ERROR, R_STACK,
    ALL_KINDS(R_ERROR),    /* EOP_ELLIPSIS */
    R_NONE, R_OP, R_OP, R_OP, R_OP, R_OP, R_OP, R_ADD2, R_ADD2,    /* EOP_ADD */
        R_FPU, R_FPU, R_FPU, R_ERROR, R_OP, R_ERROR, R_FARADD, R_HUGE, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_OP, R_OP, R_OP, R_OP, R_OP, R_OP, R_SUB2, R_SUB2,    /* EOP_SUB */
        R_FPU, R_FPU, R_FPU, R_ERROR, R_OP, R_ERROR, R_FARADD, R_HUGE, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_BDIV, R_UBDIV, R_MUL, R_MUL, R_MUL, R_MUL, R_MULCALL, R_MULCALL,    /* EOP_MUL */
        R_FPU, R_FPU, R_FPU, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_BDIV, R_UBDIV, R_IDIV, R_UDIV, R_IDIV, R_UDIV, R_ERROR, R_ERROR,    /* EOP_DIV */
        R_FPU, R_FPU, R_FPU, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_BDIV, R_UBDIV, R_IDIV, R_UMOD, R_IDIV, R_UMOD, R_ERROR, R_ERROR,    /* EOP_MOD */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_OP, R_OP, R_OP, R_OP, R_OP, R_OP, R_SHCALL, R_SHCALL,    /* EOP_SHL */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_SAR, R_OP, R_SAR, R_OP, R_SAR, R_OP, R_SHCALL, R_SHCALL,    /* EOP_SHR */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_OP, R_OP, R_OP, R_OP, R_OP, R_OP, R_BITS2, R_BITS2,    /* EOP_AND */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_OP, R_OP, R_OP, R_OP, R_OP, R_OP, R_BITS2, R_BITS2,    /* EOP_OR */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_OP, R_OP, R_OP, R_OP, R_OP, R_OP, R_BITS2, R_BITS2,    /* EOP_XOR */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_SET, R_SET, R_SET, R_SET, R_SET, R_SET, R_SET2, R_SET2,    /* EOP_ASSIGN */
        R_SETFPU, R_SETFPU, R_SETFPU, R_ERROR, R_SET, R_SET, R_SET2, R_SET2, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_SET, R_SET, R_SET, R_SET, R_SET, R_SET, R_ADDTO2, R_ADDTO2,    /* EOP_ADD_ASSIGN */
        R_FPUSET, R_FPUSET, R_FPUSET, R_ERROR, R_SET, R_ERROR, R_FARTO, R_HUGETO, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_SET, R_SET, R_SET, R_SET, R_SET, R_SET, R_SUBFR2, R_SUBFR2,    /* EOP_SUB_ASSIGN */
        R_FPUSET, R_FPUSET, R_FPUSET, R_ERROR, R_SET, R_ERROR, R_FARTO, R_HUGETO, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_BMULTO, R_BMULTO, R_MULTO, R_MULTO, R_MULTO, R_MULTO, R_ERROR, R_ERROR,    /* EOP_MUL_ASSIGN */
        R_FPUSET, R_FPUSET, R_FPUSET, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_BDIVTO, R_UBDIVTO, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_DIV_ASSIGN */
        R_FPUSET, R_FPUSET, R_FPUSET, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_BMODTO, R_UBMODTO, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_MOD_ASSIGN */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_SET, R_SET, R_SET, R_SET, R_SET, R_SET, R_ERROR, R_ERROR,    /* EOP_SHL_ASSIGN */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_SARTO, R_SET, R_SARTO, R_SET, R_SARTO, R_SET, R_ERROR, R_ERROR,    /* EOP_SHR_ASSIGN */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_SET, R_SET, R_SET, R_SET, R_SET, R_SET, R_BITSTO2, R_BITSTO2,    /* EOP_AND_ASSIGN */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_SET, R_SET, R_SET, R_SET, R_SET, R_SET, R_BITSTO2, R_BITSTO2,    /* EOP_OR_ASSIGN */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_SET, R_SET, R_SET, R_SET, R_SET, R_SET, R_BITSTO2, R_BITSTO2,    /* EOP_XOR_ASSIGN */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    ALL_KINDS(R_ERROR),    /* EOP_EQ */
    ALL_KINDS(R_ERROR),    /* EOP_NE */
    ALL_KINDS(R_ERROR),    /* EOP_GT */
    ALL_KINDS(R_ERROR),    /* EOP_LT */
    ALL_KINDS(R_ERROR),    /* EOP_GE */
    ALL_KINDS(R_ERROR),    /* EOP_LE */
    ALL_KINDS(R_ERROR),    /* EOP_POSTINC */
    ALL_KINDS(R_ERROR),    /* EOP_POSTDEC */
    ALL_KINDS(R_ERROR),    /* EOP_QUESTION */
    ALL_KINDS(R_ERROR),    /* EOP_COLON */
    ALL_KINDS(R_ERROR),    /* EOP_ANDAND */
    ALL_KINDS(R_ERROR),    /* EOP_OROR */
    ALL_KINDS(R_LEFT),    /* EOP_POST_UPDATE */
    ALL_KINDS(R_RIGHT),    /* EOP_COMMA */
    ALL_KINDS(R_ERROR),    /* EOP_LIST */
    R_NONE, R_ERROR, R_ERROR, R_DIFF, R_ERROR, R_DIFF, R_ERROR, R_DIFF2, R_ERROR,    /* EOP_PTR_DIFF */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_FAR_ADDR */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_MAKEFP, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_DOT_STAR */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_ARROW_STAR */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_PLUS */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_UNARY, R_UNARY, R_UNARY, R_UNARY, R_UNARY, R_UNARY, R_NEG2, R_NEG2,    /* EOP_NEG */
        R_FNEG, R_FNEG, R_FNEG, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_UNARY, R_UNARY, R_UNARY, R_UNARY, R_UNARY, R_UNARY, R_COMPL2, R_COMPL2,    /* EOP_COMPL */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_NOT, R_NOT, R_NOT, R_NOT, R_NOT, R_NOT, R_ERROR, R_ERROR,    /* EOP_NOT */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    ALL_KINDS(R_ERROR),    /* EOP_DEREF */
    ALL_KINDS(R_ERROR),    /* EOP_ADDR */
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* 37h */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_ARROW */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_INDEX */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* 3Ah */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_STRUCT, R_ERROR, R_ERROR,
    ALL_KINDS(R_CAST),    /* EOP_CAST */
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_CALL */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* 3Dh */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,
    ALL_KINDS(R_ERROR),    /* 3Eh */
    R_NONE, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR,    /* EOP_BITFIELD */
        R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR, R_ERROR
};

/* the rules for conversions: in the names c char, u unsigned char, w int, n unsigned, l long, p pointer, s segment, f real */
#define C_NONE        0
#define C_SAME        1      /* nothing to do */
#define C_REAL        2      /* a real type with fewer digits */
#define C_CW          3      /* char to int */
#define C_CL          4      /* char to long */
#define C_CF          5      /* char to real */
#define C_UW          6      /* unsigned char to int */
#define C_UL          7      /* to long */
#define C_UF          8      /* to real */
#define C_LOW         9      /* the low word */
#define C_WL         10      /* int to long */
#define C_WF         11      /* int to real */
#define C_SF         12      /* a segment to real */
#define C_NL         13      /* unsigned to long */
#define C_NF         14      /* unsigned to real */
#define C_BYTE       15      /* the low byte */
#define C_SEG        16      /* the segment */
#define C_LF         17      /* long to real */
#define C_NLF        18      /* unsigned long or a far pointer to real */
#define C_FAR        19      /* a near pointer to a far one */
#define C_PF         20      /* a near pointer to real */
#define C_SP         21      /* a segment to a far pointer */
#define C_FW         22      /* real to int */
#define C_FS         23      /* real to a segment */
#define C_FL         24      /* real to long */
#define C_ERROR      25      /* no such conversion */

/* the rule for a conversion: a row for the kind that there is, in it the kinds that are wanted, both 0 to TK_HUGE_PTR */
#define CONVERTED_KINDS 17
#define ALL_CONVERSIONS(rule) rule, rule, rule, rule, rule, rule, rule, rule, rule, \
                              rule, rule, rule, rule, rule, rule, rule, rule
static byte CONVERSION_RULES[] = {
    ALL_CONVERSIONS(C_NONE),    /* - */
    C_NONE, C_SAME, C_SAME, C_CW, C_CW, C_CW, C_CW, C_CL, C_CL,    /* char */
        C_CF, C_CF, C_CF, C_SAME, C_CW, C_CW, C_CL, C_CL,
    C_NONE, C_SAME, C_SAME, C_UW, C_UW, C_UW, C_UW, C_UL, C_UL,    /* uchar */
        C_UF, C_UF, C_UF, C_SAME, C_UW, C_UW, C_UL, C_UL,
    C_NONE, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_WL, C_WL,    /* short */
        C_WF, C_WF, C_WF, C_SAME, C_SAME, C_SAME, C_WL, C_WL,
    C_NONE, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_NL, C_NL,    /* ushort */
        C_NF, C_NF, C_NF, C_SAME, C_SAME, C_SAME, C_NL, C_NL,
    C_NONE, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_WL, C_WL,    /* int */
        C_WF, C_WF, C_WF, C_SAME, C_SAME, C_SAME, C_WL, C_WL,
    C_NONE, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_NL, C_NL,    /* uint */
        C_NF, C_NF, C_NF, C_SAME, C_SAME, C_SAME, C_NL, C_NL,
    C_NONE, C_BYTE, C_BYTE, C_LOW, C_LOW, C_LOW, C_LOW, C_SAME, C_SAME,    /* long */
        C_LF, C_LF, C_LF, C_SAME, C_LOW, C_SEG, C_SAME, C_SAME,
    C_NONE, C_BYTE, C_BYTE, C_LOW, C_LOW, C_LOW, C_LOW, C_SAME, C_SAME,    /* ulong */
        C_NLF, C_NLF, C_NLF, C_SAME, C_LOW, C_SEG, C_SAME, C_SAME,
    C_NONE, C_FW, C_FW, C_FW, C_FW, C_FW, C_FW, C_FL, C_FL,    /* float */
        C_SAME, C_SAME, C_SAME, C_SAME, C_FW, C_FS, C_FL, C_FL,
    C_NONE, C_FW, C_FW, C_FW, C_FW, C_FW, C_FW, C_FL, C_FL,    /* double */
        C_REAL, C_SAME, C_SAME, C_SAME, C_FW, C_FS, C_FL, C_FL,
    C_NONE, C_FW, C_FW, C_FW, C_FW, C_FW, C_FW, C_FL, C_FL,    /* ldouble */
        C_REAL, C_REAL, C_SAME, C_SAME, C_FW, C_FS, C_FL, C_FL,
    ALL_CONVERSIONS(C_ERROR),    /* void */
    C_NONE, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_FAR, C_FAR,    /* near */
        C_PF, C_PF, C_PF, C_SAME, C_SAME, C_SAME, C_FAR, C_FAR,
    C_NONE, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_SAME, C_SP, C_SP,    /* _seg */
        C_SF, C_SF, C_SF, C_SAME, C_SAME, C_SAME, C_SP, C_SP,
    C_NONE, C_BYTE, C_BYTE, C_LOW, C_LOW, C_LOW, C_LOW, C_SAME, C_SAME,    /* far */
        C_NLF, C_NLF, C_NLF, C_SAME, C_LOW, C_SEG, C_SAME, C_SAME,
    C_NONE, C_BYTE, C_BYTE, C_LOW, C_LOW, C_LOW, C_LOW, C_SAME, C_SAME,    /* huge */
        C_NLF, C_NLF, C_NLF, C_SAME, C_LOW, C_SEG, C_SAME, C_SAME
};

#define MSG_IRREDUCIBLE_EXPRESSION 5

static struct Value near pascal GENERATE_CONVERSION(EXPR node);

/* notes that the program needs the library for real numbers, when a pointer goes to one */
#define NOTE_REAL_POINTER(pointer_kind, other_kind) \
        if (node->kind == pointer_kind || node->kind == other_kind) { \
            TYPE type = SYMBOL_TYPE(node->left.symbol); \
            register int kind = KIND_OF_TYPE(type); \
\
            if (KIND_FLAGS[kind] & KF_REAL) \
                CODE_OUTPUT_FLAGS |= CODEF_FLOAT_USED; \
            else if (KIND_FLAGS[kind] & KF_POINTER || kind == TK_ARRAY) { \
                if (KIND_FLAGS[KIND_OF_TYPE(TARGET_TYPE(type))] & KF_REAL) \
                    CODE_OUTPUT_FLAGS |= CODEF_FLOAT_USED; \
            } \
        }
/* a name that is read through its offset and segment: one in a far segment, or any when DS has the segment of the object */
#ifdef IDE
#define NEEDS_SEGMENT(node) ((node)->flags & 0x10)
#else
#define NEEDS_SEGMENT(node) \
    ((node)->flags & 0x10 || THIS_IN_REGISTER && (node)->op == EOP_SYMBOL && IS_MEMBER(CODE_FUNCTION.symbol) && \
                             !IS_STATIC_MEMBER(CODE_FUNCTION.symbol))
#endif

#define ADDRESS_OF(node) \
    NEW_VARIABLE_OPERATION(OP_VAR_ADDRESS, (node)->left.symbol, (node)->right.offset, (node)->flags)
#define SEGMENT_OF(node) \
    NEW_VARIABLE_OPERATION(OP_VAR_SEGMENT, (node)->left.symbol, 0, (node)->flags)
/* how far to shift the carry into the segment of a huge pointer: the library has it as the address of a symbol */
#define HUGE_SHIFT() \
    NEW_VARIABLE_OPERATION(OP_VAR_ADDRESS, DECLARE_NAMED_GLOBAL("__AHSHIFT", 1), 0, 0x10)
#define RESULT_IN_AX_DX() \
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_AX, 0L); \
        result.high = NEW_CONSTANT_OPERATION(OP_FROM_DX, 0L)
/* the left operand was copied into a register, and now it has changed */
#define LEFT_HAS_CHANGED() \
        OP_FLAGS(left.low * 2) &= ~COPF_WRITTEN; \
        OP_FLAGS(left.low * 2) |= COPF_COPIED

struct Value far pascal GENERATE_OPERATOR(EXPR node)
{
    EXPR item, child;
    struct Value left, right;
    unsigned first;
    struct Value result;
    register unsigned carry;
    register unsigned second;

    if (node->op == EOP_CAST)
        return GENERATE_CONVERSION(node);
    if (node->op > EOP_ELLIPSIS && node->op <= EOP_FAR_ADDR) {
        if (NEEDED_REGISTERS(node) < 0) {
            left = GENERATE_EXPRESSION(node->left.expr, 1);
            right = GENERATE_EXPRESSION(node->right.expr, 1);
        } else {
            right = GENERATE_EXPRESSION(node->right.expr, 1);
            left = GENERATE_EXPRESSION(node->left.expr, 1);
        }
    } else if (node->op > EOP_FAR_ADDR && node->op <= EOP_ADDR)
        left = GENERATE_EXPRESSION(node->left.expr, 1);
    result.low = result.high = 0;
    switch (OPERATOR_RULES[node->op * KINDS + node->kind]) {
    default:
        REPORT_FATAL(MSG_IRREDUCIBLE_EXPRESSION);
        /* fall through */
    case R_VAR:
        NOTE_REAL_POINTER(TK_NEAR_PTR, TK_SEG_PTR)
        if (NEEDS_SEGMENT(node)) {
            first = ADDRESS_OF(node);
            second = SEGMENT_OF(node);
            result.low = NEW_OPERATION(LEAF_OPCODE_KIND_OFFSET[node->kind] + OP_MEM_B, 0, first, second);
        } else
            result.low = NEW_VARIABLE_OPERATION(CODE_OP_FOR_NODE(node), node->left.symbol, node->right.offset, node->flags);
        break;
    case R_VAR2:
        NOTE_REAL_POINTER(TK_HUGE_PTR, TK_FAR_PTR)
        if (NEEDS_SEGMENT(node)) {
            first = ADDRESS_OF(node);
            second = SEGMENT_OF(node);
            result.high = NEW_OPERATION(OP_MEM_HIGH, 0, first, second);
            result.low = NEW_OPERATION(OP_MEM_LOW, 0, first, second);
        } else {
            result.high = NEW_VARIABLE_OPERATION(OP_VAR_W_HIGH, node->left.symbol, node->right.offset + 2, node->flags);
            result.low = NEW_KNOWN_VARIABLE_OPERATION(OP_VAR_W, LEFT(result.high * 2), node->right.offset);
        }
        break;
    case R_REG:
        first = SYMBOL_OFFSET(node->left.symbol);
        USED_REGISTERS |= 1 << first;
        if (first == 0xFFFF)            /* _FLAGS */
            result.low = NEW_OPERATION(OP_PUSHF, 0, 0, 0);
        else if (node->kind <= TK_UCHAR)
            result.low = NEW_OPERATION(OP_REG_B, 0, first, 0);
        else
            result.low = NEW_OPERATION(OP_REG_W, 0, first, 0);
        break;
    case R_ADDR:
        result.low = ADDRESS_OF(node);
        result.high = SEGMENT_OF(node);
        break;
    case R_CONST:
        result.low = NEW_CONSTANT_OPERATION(CODE_OP_FOR_NODE(node), node->left.number);
        break;
    case R_CONST2:
        result.high = NEW_CONSTANT_OPERATION(OP_CONST_W, ((int far *) &node->left.number)[1]);
        result.low = NEW_CONSTANT_OPERATION(OP_CONST_W, node->left.number);
        break;
    case R_REAL:
        result.low = EMIT_FLOAT_CONSTANT(node);
        break;
    case R_STACK:
        result.low = ADDRESS_OF(node);
        result.high = NEW_OPERATION(OP_REG_W, 0, REG_SS, 0);
        break;
    case R_OP:
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), 0, left.low, right.low);
        break;
    case R_ADD2:
        result.low = NEW_OPERATION(OP_ADD_W_CARRY, COPF_PAIR_FIRST, left.low, right.low);
        result.high = NEW_OPERATION(OP_ADC_W, COPF_PAIR_SECOND, left.high, right.high);
        break;
    case R_FPU:
        result.low = GEN_FPU_BINARY_OP(node, left.low, right.low);
        break;
    case R_FPUSET:
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_ASSIGN, left.low, right.low);
        break;
    case R_FARADD:
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), 0, left.low, right.low);
        if (left.high)
            result.high = left.high;
        else
            result.high = right.high;
        break;
    case R_HUGE: {
        struct Value pointer, number;

        if (node->left.expr->kind == TK_HUGE_PTR) {
            pointer = left;
            number = right;
        } else {
            NEEDED_REGISTERS(node) = -NEEDED_REGISTERS(node);
            pointer = right;
            number = left;
        }
        if (HUGE_POINTER_CALLS) {
            first = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
            if (node->op == EOP_ADD) {
                result.low = NEW_OPERATION(OP_ADD_W_CARRY, COPF_PAIR_FIRST, number.low, pointer.low);
                carry = NEW_OPERATION(OP_ADC_W, COPF_PAIR_SECOND, number.high, first);
                second = HUGE_SHIFT();
                carry = NEW_OPERATION(OP_SHL_W, 0, carry, second);
                result.high = NEW_OPERATION(OP_ADD_W, 0, carry, pointer.high);
            } else {
                result.low = NEW_OPERATION(OP_SUB_W_CARRY, COPF_PAIR_FIRST, pointer.low, number.low);
                carry = NEW_OPERATION(OP_ADC_W, COPF_PAIR_SECOND, number.high, first);
                second = HUGE_SHIFT();
                carry = NEW_OPERATION(OP_SHL_W, 0, carry, second);
                result.high = NEW_OPERATION(OP_SUB_W, 0, pointer.high, carry);
            }
            break;
        }
        if (NEEDED_REGISTERS(node) < 0) {
            NEW_OPERATION(OP_TO_BX_CX, 0, number.low, number.high);
            NEW_OPERATION(OP_TO_AX_DX, 0, pointer.low, pointer.high);
        } else {
            NEW_OPERATION(OP_TO_AX_DX, 0, pointer.low, pointer.high);
            NEW_OPERATION(OP_TO_BX_CX, 0, number.low, number.high);
        }
        if (node->op == EOP_ADD)
            EMIT_HELPER_CALL("padd@", REGS_CALL);
        else
            EMIT_HELPER_CALL("psub@", REGS_CALL);
        RESULT_IN_AX_DX();
        break;
    }
    case R_SUB2:
        result.low = NEW_OPERATION(OP_SUB_W_CARRY, COPF_PAIR_FIRST, left.low, right.low);
        result.high = NEW_OPERATION(OP_SBB_W, COPF_PAIR_SECOND, left.high, right.high);
        break;
    case R_MUL:
        if (TARGET_CPU == 0 && NEEDED_REGISTERS(node) > 0) {    /* the right one was made first */
            first = left.low;
            left.low = right.low;
            right.low = first;
        }
        result.low = NEW_OPERATION(OP_IMUL_W, 0, left.low, right.low);
        break;
    case R_MULCALL:
        if (NEEDED_REGISTERS(node) < 0) {
            NEW_OPERATION(OP_TO_AX_DX, 0, right.low, right.high);
            NEW_OPERATION(OP_TO_BX_CX, 0, left.low, left.high);
        } else {
            NEW_OPERATION(OP_TO_AX_DX, 0, left.low, left.high);
            NEW_OPERATION(OP_TO_BX_CX, 0, right.low, right.high);
        }
        EMIT_OPERATOR_HELPER(node);
        RESULT_IN_AX_DX();
        break;
    case R_BDIV:
        NEW_OPERATION(OP_CBW, COPF_PAIR_FIRST, left.low, 0);
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_PAIR_SECOND, left.low, right.low);
        break;
    case R_UBDIV:
        first = NEW_OPERATION(OP_ZERO_EXTEND, COPF_PAIR_FIRST, left.low, 0);
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_PAIR_SECOND, first, right.low);
        break;
    case R_IDIV:
        NEW_OPERATION(OP_CWD, COPF_PAIR_FIRST, left.low, 0);
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_PAIR_SECOND, left.low, right.low);
        break;
    case R_UDIV:
        NEW_OPERATION(OP_TO_AX_DX, COPF_PAIR_FIRST, 0, NEW_CONSTANT_OPERATION(OP_CONST_W, 0L));
        result.low = NEW_OPERATION(OP_DIV_W, COPF_PAIR_SECOND, left.low, right.low);
        break;
    case R_UMOD:
        NEW_OPERATION(OP_TO_AX_DX, COPF_PAIR_FIRST, 0, NEW_CONSTANT_OPERATION(OP_CONST_W, 0L));
        result.low = NEW_OPERATION(OP_MOD_W, COPF_PAIR_SECOND, left.low, right.low);
        break;
    case R_SHCALL:
        if (NEEDED_REGISTERS(node) < 0) {
            NEW_OPERATION(OP_TO_AX_DX, 0, left.low, left.high);
            NEW_OPERATION(OP_TO_CL, 0, right.low, 0);
        } else {
            NEW_OPERATION(OP_TO_CL, 0, right.low, 0);
            NEW_OPERATION(OP_TO_AX_DX, 0, left.low, left.high);
        }
        EMIT_OPERATOR_HELPER(node);
        RESULT_IN_AX_DX();
        break;
    case R_SAR:
        result.low = NEW_OPERATION(OPER_OPCODE_KIND_OFFSET[node->kind] + OP_SAR_B, 0, left.low, right.low);
        break;
    case R_BITS2:
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), 0, left.low, right.low);
        result.high = NEW_OPERATION(CODE_OP_FOR_NODE(node), 0, left.high, right.high);
        break;
    case R_SET:
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_ASSIGN, left.low, right.low);
        break;
    case R_SET2:
        result.high = NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, left.high, right.high);
        result.low = NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, left.low, right.low);
        break;
    case R_SETFPU:
        result.low = GEN_FPU_STORE(left.low, right.low);
        break;
    case R_ADDTO2:
        result.low = NEW_OPERATION(OP_ADD_W_CARRY, COPF_ASSIGN | COPF_PAIR_FIRST, left.low, right.low);
        result.high = NEW_OPERATION(OP_ADC_W, COPF_ASSIGN | COPF_PAIR_SECOND, left.high, right.high);
        break;
    case R_BITSTO2:
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_ASSIGN, left.low, right.low);
        result.high = NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_ASSIGN, left.high, right.high);
        break;
    case R_FARTO:
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_ASSIGN, left.low, right.low);
        result.high = left.high;
        break;
    case R_HUGETO:
        if (HUGE_POINTER_CALLS) {
            first = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
            if (node->op == EOP_ADD_ASSIGN) {
                result.low = NEW_OPERATION(OP_ADD_W_CARRY, COPF_ASSIGN | COPF_PAIR_FIRST, left.low, right.low);
                carry = NEW_OPERATION(OP_ADC_W, COPF_PAIR_SECOND, first, right.high);
            } else {
                result.low = NEW_OPERATION(OP_SUB_W_CARRY, COPF_ASSIGN | COPF_PAIR_FIRST, left.low, right.low);
                carry = NEW_OPERATION(OP_SBB_W, COPF_PAIR_SECOND, first, right.high);
            }
            second = HUGE_SHIFT();
            carry = NEW_OPERATION(OP_SHL_W, 0, carry, second);
            result.high = NEW_OPERATION(OP_ADD_W, COPF_ASSIGN, left.high, carry);
            break;
        }
        if (left.high == 0)
            left.high = NEW_OPERATION(OP_REG_W, 0, REG_DS, 0);
        if (NEEDED_REGISTERS(node) < 0) {
            NEW_OPERATION(OP_TO_BX_CX, 0, right.low, right.high);
            NEW_OPERATION(OP_TO_AX_DX, 0, left.low, left.high);
        } else {
            NEW_OPERATION(OP_TO_AX_DX, 0, left.low, left.high);
            NEW_OPERATION(OP_TO_BX_CX, 0, right.low, right.high);
        }
        if (node->op == EOP_SUB_ASSIGN)
            EMIT_HELPER_CALL("psba@", REGS_CALL);
        else
            EMIT_HELPER_CALL("pada@", REGS_CALL);
        RESULT_IN_AX_DX();
        break;
    case R_SUBFR2:
        result.low = NEW_OPERATION(OP_SUB_W_CARRY, COPF_ASSIGN | COPF_PAIR_FIRST, left.low, right.low);
        result.high = NEW_OPERATION(OP_SBB_W, COPF_ASSIGN | COPF_PAIR_SECOND, left.high, right.high);
        break;
    /* in a register, and then back */
    case R_BMULTO:
        first = NEW_OPERATION(OP_COPY_B, 0, left.low, 0);
        right.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), 0, first, right.low);
        result.low = NEW_OPERATION(OP_MOV_B, COPF_ASSIGN, left.low, right.low);
        LEFT_HAS_CHANGED();
        break;
    case R_MULTO:
        first = NEW_OPERATION(OP_COPY_W, 0, left.low, 0);
        OP_FLAGS(left.low * 2) |= COPF_COPIED;
        right.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), 0, first, right.low);
        result.low = NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, left.low, right.low);
        LEFT_HAS_CHANGED();
        break;
    case R_BDIVTO:
        first = NEW_OPERATION(OP_COPY_B, 0, left.low, 0);
        first = NEW_OPERATION(OP_CBW, COPF_PAIR_FIRST, first, 0);
        right.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_PAIR_SECOND, first, right.low);
        result.low = NEW_OPERATION(OP_MOV_B, COPF_ASSIGN, left.low, right.low);
        LEFT_HAS_CHANGED();
        break;
    case R_BMODTO:
        first = NEW_OPERATION(OP_COPY_B, 0, left.low, 0);
        first = NEW_OPERATION(OP_CBW, COPF_PAIR_FIRST, first, 0);
        right.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), COPF_PAIR_FIRST | COPF_PAIR_SECOND, first, right.low);
        right.low = NEW_OPERATION(OP_REG_B, 0, REG_AX + 1, 0);
        result.low = NEW_OPERATION(OP_MOV_B, COPF_ASSIGN, left.low, right.low);
        LEFT_HAS_CHANGED();
        break;
    case R_UBDIVTO:
        first = NEW_OPERATION(OP_COPY_B, 0, left.low, 0);
        first = NEW_OPERATION(OP_ZERO_EXTEND, 0, first, 0);
        right.low = NEW_OPERATION(OP_DIV_B, 0, first, right.low);
        result.low = NEW_OPERATION(OP_MOV_B, COPF_ASSIGN, left.low, right.low);
        LEFT_HAS_CHANGED();
        break;
    case R_UBMODTO:
        first = NEW_OPERATION(OP_COPY_B, 0, left.low, 0);
        first = NEW_OPERATION(OP_ZERO_EXTEND, 0, first, 0);
        right.low = NEW_OPERATION(OP_DIV_B, 0, first, right.low);
        right.low = NEW_OPERATION(OP_REG_B, 0, REG_AX + 1, 0);
        result.low = NEW_OPERATION(OP_MOV_B, COPF_ASSIGN, left.low, right.low);
        LEFT_HAS_CHANGED();
        break;
    case R_SARTO:
        result.low = NEW_OPERATION(OPER_OPCODE_KIND_OFFSET[node->kind] + OP_SAR_B, COPF_ASSIGN, left.low, right.low);
        break;
    case R_LEFT:
        result = left;
        break;
    case R_RIGHT:
        result = right;
        break;
    case R_DIFF:
        result.low = NEW_OPERATION(OP_SUB_W, 0, left.low, right.low);
        break;
    case R_DIFF2:
        if (node->left.expr->kind == TK_HUGE_PTR) {
            if (NEEDED_REGISTERS(node) < 0) {
                NEW_OPERATION(OP_TO_AX_DX, 0, left.low, left.high);
                NEW_OPERATION(OP_TO_BX_CX, 0, right.low, right.high);
            } else {
                NEW_OPERATION(OP_TO_BX_CX, 0, right.low, right.high);
                NEW_OPERATION(OP_TO_AX_DX, 0, left.low, left.high);
            }
            if (HUGE_POINTER_CALLS)
                EMIT_HELPER_CALL("psbh@", REGS_CALL);
            else
                EMIT_HELPER_CALL("psbp@", REGS_CALL);
            RESULT_IN_AX_DX();
        } else {                        /* the difference of the offsets, with a high word for its sign */
            first = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
            carry = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
            result.low = NEW_OPERATION(OP_SUB_W_CARRY, COPF_PAIR_FIRST, left.low, right.low);
            result.high = NEW_OPERATION(OP_SBB_W, COPF_PAIR_SECOND, first, carry);
        }
        break;
    case R_MAKEFP:
        result.high = left.low;
        result.low = right.low;
        break;
    case R_UNARY:
        result.low = NEW_OPERATION(CODE_OP_FOR_NODE(node), 0, left.low, 0);
        break;
    case R_NEG2:
        second = NEW_OPERATION(OP_NEG_W, 0, left.high, 0);
        result.low = NEW_OPERATION(OP_NEG_W, COPF_PAIR_FIRST, left.low, 0);
        carry = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
        result.high = NEW_OPERATION(OP_SBB_W, COPF_PAIR_SECOND, second, carry);
        break;
    case R_FNEG:
        result.low = NEW_OPERATION(OP_FCHS, 0, left.low, 0);
        break;
    case R_COMPL2:
        result.low = NEW_OPERATION(OP_NOT_W, 0, left.low, 0);
        result.high = NEW_OPERATION(OP_NOT_W, 0, left.high, 0);
        break;
    /* NEG sets the carry unless the value is 0, SBB makes -1 or 0 of it, and INC 0 or 1 */
    case R_NOT:
        first = left.low;
        if (node->left.expr->kind <= TK_UCHAR)
            first = NEW_OPERATION(OP_CBW, 0, first, 0);
        first = NEW_OPERATION(OP_NEG_W, COPF_PAIR_FIRST, left.low, 0);  /* match: of left.low, so the CBW is lost */
        first = NEW_OPERATION(OP_SBB_W, COPF_PAIR_SECOND, first, first);
        result.low = NEW_OPERATION(OP_INC_W, 0, first, 0);
        break;
    /* from a name in the data to one on the stack */
    case R_STRUCT:
        item = node->left.expr;
        NEW_OPERATION(OP_PUSH_W, 0, NEW_OPERATION(OP_REG_W, 0, REG_SS, 0), 0);
        child = item->left.expr;
        left.low = ADDRESS_OF(child);
        NEW_OPERATION(OP_PUSH_W, 0, left.low, 0);
        NEW_OPERATION(OP_PUSH_W, 0, NEW_OPERATION(OP_REG_W, 0, REG_DS, 0), 0);
        item = item->right.expr;
        right.low = ADDRESS_OF(item);
        NEW_OPERATION(OP_PUSH_W, 0, right.low, 0);
        first = NEW_CONSTANT_OPERATION(OP_CONST_W, node->right.expr->left.number);
        NEW_OPERATION(OP_TO_BX_CX, 0, 0, first);
        EMIT_HELPER_CALL("scopy@", REGS_CX_ES);
        NEW_CONSTANT_OPERATION(OP_ARGS_DROPPED, 8L);
        break;
    case R_ERROR:
        REPORT_FATAL(MSG_IRREDUCIBLE_EXPRESSION);
        break;
    }
    return result;
}

/* part of a variable in the memory where the 8087 gets integers from */
#define PUT_WORD(offset, value) \
        NEW_OPERATION(OP_MOV_W, COPF_ASSIGN, FLOAT_TEMP_NODE(TK_SHORT, offset), value)
#define PUT_ZERO(offset) \
        temporary = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L); \
        PUT_WORD(offset, temporary)
#define LOAD_WORD()     NEW_OPERATION(OP_FILD_W, 0, 0, FLOAT_TEMP_NODE(TK_SHORT, 0))
#define LOAD_LONG()     NEW_OPERATION(OP_FILD_D, 0, 0, FLOAT_TEMP_NODE(TK_LONG, 0))
#define LOAD_QUAD()     NEW_OPERATION(OP_FILD_Q, 0, 0, FLOAT_TEMP_NODE(TK_DOUBLE, 0))
/* the segment register that the type of a near pointer says */
#define SEGMENT_OF_POINTER(node) \
    NEW_OPERATION(OP_REG_W, 0, SEGMENT_REGISTER_CODE(POINTER_SEGMENT((node)->type)), 0)

static struct Value near pascal GENERATE_CONVERSION(EXPR node)
{
    int from, to;
    struct Value operand;
    struct Value result;
    register unsigned temporary;

    to = node->kind;
    from = node->left.expr->kind;
    operand = GENERATE_EXPRESSION(node->left.expr, 1);
    result.low = result.high = 0;
    switch (CONVERSION_RULES[from * CONVERTED_KINDS + to]) {
    default:
        REPORT_FATAL(MSG_IRREDUCIBLE_EXPRESSION);
        /* fall through */
    case C_SAME:
        result = operand;
        break;
    case C_REAL:
        if (FAST_FLOAT)
            result = operand;
        else {                          /* through the memory, so that it loses its digits */
            NEW_OPERATION(node->kind + (OP_FSTP_FLT - TK_FLOAT), COPF_ASSIGN, FLOAT_TEMP_NODE(node->kind, 0), operand.low);
            result.low = FLOAT_TEMP_NODE(node->kind, 0);
        }
        break;
    case C_CW:
        result.low = NEW_OPERATION(OP_CBW, 0, operand.low, 0);
        break;
    case C_CL:
        operand.low = NEW_OPERATION(OP_CBW, 0, operand.low, 0);
        result.low = NEW_OPERATION(OP_CWD, COPF_PAIR_FIRST, operand.low, 0);
        result.high = NEW_CONSTANT_OPERATION(OP_FROM_DX, 0L);
        break;
    case C_CF:
        operand.low = NEW_OPERATION(OP_CBW, 0, operand.low, 0);
        PUT_WORD(0, operand.low);
        result.low = LOAD_WORD();
        break;
    case C_UW:
        result.low = NEW_OPERATION(OP_ZERO_EXTEND, 0, operand.low, 0);
        break;
    case C_UL:
        operand.low = NEW_OPERATION(OP_ZERO_EXTEND, 0, operand.low, 0);
        result.high = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
        result.low = operand.low;
        break;
    case C_UF:
        operand.low = NEW_OPERATION(OP_ZERO_EXTEND, 0, operand.low, 0);
        PUT_WORD(0, operand.low);
        result.low = LOAD_WORD();
        break;
    case C_LOW:
        result.low = operand.low;
        break;
    case C_WL:
        result.low = NEW_OPERATION(OP_CWD, COPF_PAIR_FIRST, operand.low, 0);
        result.high = NEW_CONSTANT_OPERATION(OP_FROM_DX, 0L);
        break;
    case C_WF:
        PUT_WORD(0, operand.low);
        result.low = LOAD_WORD();
        break;
    case C_SF:
        PUT_WORD(2, operand.low);
        PUT_ZERO(0);
        result.low = LOAD_LONG();
        break;
    case C_NL:
        result.high = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
        result.low = operand.low;
        break;
    case C_NF:
        PUT_WORD(0, operand.low);
        PUT_ZERO(2);
        result.low = LOAD_LONG();
        break;
    case C_BYTE:
        result.low = operand.low;
        break;
    case C_SEG:
        result.low = operand.high;
        break;
    case C_LF:
        PUT_WORD(0, operand.low);
        PUT_WORD(2, operand.high);
        result.low = LOAD_LONG();
        break;
    case C_NLF:
        PUT_WORD(0, operand.low);
        PUT_WORD(2, operand.high);
        PUT_ZERO(4);
        PUT_ZERO(6);
        result.low = LOAD_QUAD();
        break;
    case C_FAR:
        result.high = SEGMENT_OF_POINTER(node->left.expr);
        result.low = operand.low;
        break;
    case C_PF:
        PUT_WORD(0, operand.low);
        temporary = SEGMENT_OF_POINTER(node->left.expr);
        PUT_WORD(2, temporary);
        PUT_ZERO(4);
        PUT_ZERO(6);
        result.low = LOAD_QUAD();
        break;
    case C_SP:
        result.low = NEW_CONSTANT_OPERATION(OP_CONST_W, 0L);
        result.high = operand.low;
        break;
    case C_FW:
        NEW_OPERATION(OP_TO_FPU_TOP, 0, operand.low, 0);
        EMIT_HELPER_CALL("ftol@", REGS_CALL);
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_AX, 0L);
        break;
    case C_FS:
        NEW_OPERATION(OP_TO_FPU_TOP, 0, operand.low, 0);
        EMIT_HELPER_CALL("ftol@", REGS_CALL);
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_DX, 0L);
        break;
    case C_FL:
        NEW_OPERATION(OP_TO_FPU_TOP, 0, operand.low, 0);
        EMIT_HELPER_CALL("ftol@", REGS_CALL);
        result.low = NEW_CONSTANT_OPERATION(OP_FROM_AX, 0L);
        result.high = NEW_CONSTANT_OPERATION(OP_FROM_DX, 0L);
        break;
    case C_ERROR:
        REPORT_FATAL(MSG_IRREDUCIBLE_EXPRESSION);
        break;
    }
    return result;
}
