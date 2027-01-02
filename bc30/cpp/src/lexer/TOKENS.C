/* in the IDE: 76 at 50A8 */
/* segment: 19 at 0128 */
/* in BCC: 8 at 00D2 */
/* TOKENS.C: what a token can start, by TOK_... */
#include "TREES.H"
#include "TOKEN.H"

#define ANY     1                       /* every token has this; nothing tests it */

byte TOKEN_FLAGS[] = {
    ANY,                                                   /* 00 EOF */
    ANY,                                                   /* 01 LPAREN */
    ANY,                                                   /* 02 RPAREN */
    ANY,                                                   /* 03 LBRACKET */
    ANY,                                                   /* 04 RBRACKET */
    ANY,                                                   /* 05 LBRACE */
    ANY,                                                   /* 06 RBRACE */
    ANY,                                                   /* 07 SEMICOLON */
    ANY | TF_SIGN,                                         /* 08 COMMA */
    ANY,                                                   /* 09 ELLIPSIS */
    ANY,                                                   /* 0A END_OF_LINE */
    ANY | TF_SIGN,                                         /* 0B ASSIGN */
    ANY | TF_SIGN,                                         /* 0C ADD_ASSIGN */
    ANY | TF_SIGN,                                         /* 0D SUB_ASSIGN */
    ANY | TF_SIGN,                                         /* 0E MUL_ASSIGN */
    ANY | TF_SIGN,                                         /* 0F DIV_ASSIGN */
    ANY | TF_SIGN,                                         /* 10 MOD_ASSIGN */
    ANY | TF_SIGN,                                         /* 11 AND_ASSIGN */
    ANY | TF_SIGN,                                         /* 12 OR_ASSIGN */
    ANY | TF_SIGN,                                         /* 13 XOR_ASSIGN */
    ANY | TF_SIGN,                                         /* 14 SHL_ASSIGN */
    ANY | TF_SIGN,                                         /* 15 SHR_ASSIGN */
    ANY | TF_SIGN,                                         /* 16 PLUS */
    ANY | TF_SIGN,                                         /* 17 MINUS */
    ANY | TF_SIGN,                                         /* 18 STAR */
    ANY | TF_SIGN,                                         /* 19 DIVIDE */
    ANY | TF_SIGN,                                         /* 1A MODULO */
    ANY | TF_SIGN,                                         /* 1B AMPERSAND */
    ANY | TF_SIGN,                                         /* 1C OR */
    ANY | TF_SIGN,                                         /* 1D XOR */
    ANY | TF_SIGN,                                         /* 1E SHL */
    ANY | TF_SIGN,                                         /* 1F SHR */
    ANY | TF_SIGN,                                         /* 20 QUESTION */
    ANY | TF_SIGN,                                         /* 21 COLON */
    ANY | TF_SIGN,                                         /* 22 OROR */
    ANY | TF_SIGN,                                         /* 23 ANDAND */
    ANY | TF_SIGN,                                         /* 24 DOT_STAR */
    ANY | TF_SIGN,                                         /* 25 ARROW_STAR */
    ANY | TF_SIGN,                                         /* 26 EQ */
    ANY | TF_SIGN,                                         /* 27 NE */
    ANY | TF_SIGN,                                         /* 28 LT */
    ANY | TF_SIGN,                                         /* 29 GT */
    ANY | TF_SIGN,                                         /* 2A LE */
    ANY | TF_SIGN,                                         /* 2B GE */
    ANY | TF_SIGN,                                         /* 2C NOT */
    ANY | TF_SIGN,                                         /* 2D TILDE */
    ANY | TF_SIGN,                                         /* 2E SIZEOF */
    ANY | TF_SIGN,                                         /* 2F INC */
    ANY | TF_SIGN,                                         /* 30 DEC */
    ANY | TF_SIGN,                                         /* 31 DOT */
    ANY | TF_SIGN,                                         /* 32 ARROW */
    ANY,                                                   /* 33 IDENT */
    ANY,                                                   /* 34 QUALIFIED_IDENT */
    ANY,                                                   /* 35 CHAR_CONST */
    ANY,                                                   /* 36 INT_CONST */
    ANY,                                                   /* 37 FLOAT_CONST */
    ANY,                                                   /* 38 STRING */
    ANY | TF_STORAGE,                                      /* 39 STATIC */
    ANY | TF_STORAGE,                                      /* 3A EXTERN */
    ANY | TF_STORAGE,                                      /* 3B TYPEDEF */
    ANY | TF_STORAGE,                                      /* 3C REGISTER */
    ANY | TF_STORAGE,                                      /* 3D AUTO */
    ANY | TF_BASIC_TYPE | TF_TYPE,                         /* 3E CHAR */
    ANY | TF_BASIC_TYPE | TF_TYPE,                         /* 3F SHORT */
    ANY | TF_BASIC_TYPE | TF_TYPE,                         /* 40 INT */
    ANY | TF_BASIC_TYPE | TF_TYPE,                         /* 41 UNSIGNED */
    ANY | TF_BASIC_TYPE | TF_TYPE,                         /* 42 SIGNED */
    ANY | TF_BASIC_TYPE | TF_TYPE,                         /* 43 LONG */
    ANY | TF_BASIC_TYPE | TF_TYPE,                         /* 44 FLOAT */
    ANY | TF_BASIC_TYPE | TF_TYPE,                         /* 45 DOUBLE */
    ANY | TF_TYPE,                                         /* 46 STRUCT */
    ANY | TF_TYPE,                                         /* 47 UNION */
    ANY | TF_TYPE,                                         /* 48 ENUM */
    ANY | TF_BASIC_TYPE | TF_TYPE,                         /* 49 VOID */
    ANY | TF_CONVENTION,                                   /* 4A INTERRUPT */
    ANY | TF_CONVENTION,                                   /* 4B PASCAL */
    ANY | TF_CONVENTION,                                   /* 4C CDECL */
    ANY | TF_CONVENTION,                                   /* 4D FASTCALL */
    ANY | TF_QUALIFIER,                                    /* 4E CONST */
    ANY | TF_QUALIFIER,                                    /* 4F VOLATILE */
    ANY | TF_DISTANCE,                                     /* 50 LOADDS */
    ANY | TF_DISTANCE,                                     /* 51 SAVEREGS */
    ANY | TF_DISTANCE,                                     /* 52 EXPORT */
    ANY | TF_CONVENTION | TF_DISTANCE,                     /* 53 NEAR */
    ANY | TF_CONVENTION | TF_DISTANCE,                     /* 54 FAR */
    ANY | TF_DISTANCE,                                     /* 55 SEG */
    ANY | TF_DISTANCE,                                     /* 56 CS */
    ANY | TF_DISTANCE,                                     /* 57 DS */
    ANY | TF_DISTANCE,                                     /* 58 ES */
    ANY | TF_DISTANCE,                                     /* 59 SS */
    ANY | TF_CONVENTION | TF_DISTANCE,                     /* 5A HUGE */
    ANY,                                                   /* 5B ASM */
    ANY,                                                   /* 5C GOTO */
    ANY,                                                   /* 5D IF */
    ANY,                                                   /* 5E ELSE */
    ANY,                                                   /* 5F FOR */
    ANY,                                                   /* 60 WHILE */
    ANY,                                                   /* 61 DO */
    ANY,                                                   /* 62 SWITCH */
    ANY,                                                   /* 63 RETURN */
    ANY,                                                   /* 64 BREAK */
    ANY,                                                   /* 65 CONTINUE */
    ANY,                                                   /* 66 DEFAULT */
    ANY,                                                   /* 67 CASE */
    ANY | TF_SIGN,                                         /* 68 SCOPE */
    ANY | TF_TYPE,                                         /* 69 CLASS */
    ANY | TF_SIGN,                                         /* 6A DELETE */
    ANY | TF_STORAGE,                                      /* 6B FRIEND */
    ANY | TF_STORAGE,                                      /* 6C INLINE */
    ANY | TF_SIGN,                                         /* 6D NEW */
    ANY,                                                   /* 6E OPERATOR */
    ANY | TF_STORAGE,                                      /* 6F OVERLOAD */
    ANY,                                                   /* 70 PRIVATE */
    ANY,                                                   /* 71 PROTECTED */
    ANY,                                                   /* 72 PUBLIC */
    ANY,                                                   /* 73 THIS */
    ANY | TF_STORAGE,                                      /* 74 VIRTUAL */
    ANY,                                                   /* 75 TEMPLATE */
    ANY,                                                   /* 76 ASM_INSTRUCTION */
    ANY,                                                   /* 77 ASM_CALL */
    ANY,                                                   /* 78 ASM_REP */
    ANY,                                                   /* 79 ASM_STRING */
    ANY,                                                   /* 7A ASM_JUMP */
    ANY,                                                   /* 7B ASM_SIZE */
    ANY,                                                   /* 7C ASM_REGISTER */
    ANY,                                                   /* 7D ASM_PUNCTUATION */
    ANY,                                                   /* 7E ASM_END */
    ANY,                                                   /* 7F ASM_LOCK */
    ANY,                                                   /* 80 ASM_DISTANCE */
    ANY,                                                   /* 81 ASM_DISTANCE2 */
    ANY,                                                   /* 82 ASM_DISTANCE3 */
    ANY,                                                   /* 83 ASM_PTR */
    ANY                                                    /* 84 NONE */
};

#ifdef BCC
byte TOKEN_USES[] = {                   /* TU_..., for looking ahead in C++ */
#else
/* CPP.EXE does not use this table of the compiler */
static byte UNUSED_FLAGS[] = {
#endif
    0x01, 0x27, 0x05, 0x27, 0x05, 0x01, 0x01, 0x01, 0x07, 0x05, 0x01, 0x07, 0x07, 0x07, 0x07, 0x07,
    0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x27, 0x07, 0x07, 0x27, 0x07, 0x07, 0x07, 0x07,
    0x05, 0x05, 0x07, 0x07, 0x01, 0x03, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x07, 0x05, 0x07,
    0x07, 0x05, 0x07, 0x25, 0x05, 0x0D, 0x05, 0x05, 0x05, 0x09, 0x09, 0x09, 0x09, 0x09, 0x05, 0x05,
    0x05, 0x05, 0x05, 0x05, 0x05, 0x05, 0x05, 0x05, 0x05, 0x05, 0x29, 0x29, 0x29, 0x29, 0x05, 0x05,
    0x29, 0x29, 0x29, 0x2D, 0x2D, 0x2D, 0x2D, 0x2D, 0x2D, 0x2D, 0x2D, 0x11, 0x11, 0x01, 0x01, 0x11,
    0x11, 0x11, 0x11, 0x01, 0x11, 0x11, 0x11, 0x11, 0x0D, 0x01, 0x07, 0x09, 0x09, 0x07, 0x25, 0x09,
    0x01, 0x01, 0x01, 0x05, 0x09, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01
#ifdef IDE
    , 0x01                              /* one more than there are tokens */
#endif
};

#ifndef BCC
static char unused_1E[0x1E];            /* unused_...: variables of the compiler */
byte WINDOWS_OPTION_GIVEN;
static char unused_15[0x15];
#endif
