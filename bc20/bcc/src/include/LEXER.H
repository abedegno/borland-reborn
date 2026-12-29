/* LEXER.H: numbers shared by the lexer and the preprocessor: classes of characters, the
   marker bytes in the text of a macro, the kinds of input and the codes of directives. */
#ifndef LEXER_H
#define LEXER_H

#define CHAR_EOF          26     /* Ctrl-Z: the end of a file or of a text */

/* bits of _CTYPE */
#define CT_DIGIT          0x02
#define CT_LOWER          0x08
#define CT_LETTER         0x0C
#define CT_ALNUM          0x0E
#define CT_HEX_DIGIT      0x12

/* Classes in CHAR_CLASS. A class above 0 is the token itself; from 0 to -8 it is minus the
   index in the three tables of operators. */
#define CHC_SLASH         (-5)
#define CHC_BLANK         (-9)
#define CHC_LETTER        (-10)  /* a letter or '_' */
#define CHC_DIGIT         (-11)
#define CHC_QUOTE         (-12)  /* '"' */
#define CHC_APOSTROPHE    (-14)
#define CHC_MINUS         (-15)
#define CHC_DOT           (-16)
#define CHC_LESS          (-17)
#define CHC_ILLEGAL       (-18)
#define CHC_GREATER       (-19)
#define CHC_LINE_END      (-20)
#define CHC_BACKSLASH     (-22)
#define CHC_END_OF_INPUT  (-25)
#define CHC_COLON         (-34)
/* classes only in the two tables for reading text */
#define CHC_TEXT          (-26)  /* copied */
#define CHC_TEXT_LITERAL  (-27)  /* a quote or apostrophe; an open literal is an error */
#define CHC_TEXT_BACKSLASH (-28)
#define CHC_TEXT_HASH     (-29)
#define CHC_TEXT_SLASH    (-30)
#define CHC_TEXT_LITERAL_OPEN (-31) /* the same, without the error */
#define CHC_TEXT_ESCAPE   (-32)
#define CHC_TEXT_BLANK    (-33)

/* CHAR_CLASS_PTR: the table in use, as its distance from CHAR_CLASS */
#define CLASSES_NORMAL    0x001
#define CLASSES_DEFINE    0x101  /* text, macros are not expanded */
#define CLASSES_EXPAND    0x201  /* text, macros are expanded */

/* marker bytes in the text of a macro */
#define MARK_PARAMETER    0x80   /* and the number of the parameter */
#define MARK_END          0xFB   /* the end of the body, so that a token ends there */
#define MARK_NO_EXPAND    0xFC   /* the name that follows is not expanded again */
#define MARK_STRINGIZE    0xFD   /* the operator # */
#define MARK_PASTE        0xFE   /* the operator ## */
#define MARK_LITERAL      0xFF   /* the next byte is no marker */

/* CTX_KIND of an input that is not a file */
#define CTX_IS_STRING     201
#define CTX_IS_MACRO      202
#define CTX_IS_EXPRESSION 203    /* an expression of the IDE's debugger */

/* sizes of the records of the input stack; a file's has its buffer behind it */
#define CTX_STRING_SIZE   12
#define CTX_MACRO_SIZE    18
#define CTX_FILE_SIZE     22
#define INPUT_BUFFER_SIZE 4096

/* DIRECTIVE_MODE: the codes in DIRECTIVE_TABLE */
#define DIR_IFDEF         4
#define DIR_IFNDEF        5
#define DIR_ENDIF         6
#define DIR_IF            7
#define DIR_ELSE          8
#define DIR_ELIF          10
/* the state of an open #if, in LINE_POOL */
#define COND_TAKEN        1      /* the lines of a branch are being compiled */
#define COND_ELSE         2      /* the #else has been seen */

/* what NAME_VALIDATE returns for a predefined name */
#define PREDEF_ONE        1      /* __STDC__ or __cplusplus */
#define PREDEF_FILE       2
#define PREDEF_LINE       3
#define PREDEF_DATE       4
#define PREDEF_TIME       5

/* PDIR_KIND: a directive in the preamble of a precompiled header */
#define PDIR_INCLUDE_ANGLE 0     /* #include <name> */
#define PDIR_INCLUDE_QUOTE 1     /* #include "name" */
#define PDIR_DEFINE       2
#define PDIR_IF           3
#define PDIR_IFDEF        4
#define PDIR_IFNDEF       5
#define PDIR_ENDIF        6
#define PDIR_LINKAGE      7      /* extern "C" { */
#define PDIR_LINKAGE_END  8      /* its closing brace */

/* the file of precompiled headers */
#define PCH_MAGIC         0xD03C /* at the start of the file */
#define PCH_STATE_MAGIC   0xEDFE /* at the start of each saved state */
#define PCH_STATE_VERSION 6
#define PCH_OPTION_COUNT  11     /* bytes of options that a state depends on */
#define POOL_BANK_COUNT   37     /* pools in POOL_BANK_TABLE */

#endif
