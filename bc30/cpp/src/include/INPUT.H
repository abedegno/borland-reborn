/* INPUT.H: the text that the program is read from, and the functions that read it. The functions marked "register" are those of
   the hand-written part, which take their argument in a register. */
#ifndef INPUT_H
#define INPUT_H
#include "TOKEN.H"

#define CHAR_EOF        0x1A
#define CHAR_LITERAL    0xFF            /* the next character is not a mark */
#define CHAR_NO_EXPAND  0xFC            /* the next name is not a macro */
#define CHAR_SEPARATOR  0xFB            /* ends a token at the end of a macro */

/* an open #if */
struct Condition {
    struct Condition far *outer;        /* 0h */
    int line;                           /* 4h */
    byte state;                         /* 6h */
};
#define COND_TAKEN      1
#define COND_ELSE       2               /* after #else */

/* what is being read: a file, or a text. The innermost one is INPUT. */
struct Input {
    int kind;                           /* 0h: INPUT_..., or the handle of a file (-1: closed for now) */
    unsigned length;                    /* 2h: of the text in the buffer */
    unsigned position;                  /* 4h: where reading goes on, when this is not the innermost one */
    byte far *buffer;                   /* 6h */
    struct Input far *outer;            /* Ah */
    /* from here on only in files */
    char far *outer_name;               /* Eh: name, line and number of the file around this one */
    int outer_line;                     /* 12h */
    int outer_file;                     /* 14h */
    long file_position;                 /* 16h: of the buffer */
    struct Condition far *outer_conditions;     /* 1Ah */
    byte data[0x1000];                  /* 1Eh */
};
#define INPUT_TEXT      200
#define INPUT_MACRO     201
#define TEXT_INPUT_SIZE 14
#define INPUT_EXPRESSION 202            /* only in the IDE: an expression for the debugger */
#define EXPRESSION_INPUT_SIZE 0x1E

#ifndef LEXER_C     /* defined in LEXER.C */
extern struct Input far *INPUT;
extern struct Input far *FILE_INPUT;    /* the innermost file */
extern struct Condition far *CONDITIONS;
extern byte far *INPUT_POINTER;         /* the next character */
extern unsigned INPUT_LIMIT;            /* the offset after the last one */
extern int DIRECTIVE;                   /* DIR_... */
extern char near *TEXT_POINTER;         /* where the next character is read */
#endif
#ifndef GLOBALS_C     /* defined in GLOBALS.C */
extern int CURRENT_LINE;
extern int CURRENT_FILE;                /* its number */
#endif

int far pascal REFILL_INPUT(void);

#define GET_CHAR()      (INPUT_LIMIT <= (unsigned) INPUT_POINTER ? REFILL_INPUT() : *INPUT_POINTER++)
#define UNGET_CHAR()    (INPUT_POINTER--)

/* what only the IDE has: the column of a message, and the window that shows how far the compiler is */
#ifdef IDE
extern int STATUS_FILE_CHANGED;         /* the window has to show another name */
extern byte COMPILER_USE;               /* what the compiler is running for */
#define USE_NONE        0
#define USE_COMPILE     1
#define USE_EXPRESSION  3               /* one expression for the debugger */
void far pascal STOP_COMPILING(int);    /* asks for Ctrl-Break, and brings the window up to date */
extern unsigned MESSAGE_COLUMN;
void far pascal SET_MESSAGE_COLUMN(void);
long far pascal INPUT_POSITION(void);   /* in the source file */
#define SHOW_NEW_FILE() (STATUS_FILE_CHANGED = 1, STOP_COMPILING(0))
#else
#define SET_MESSAGE_COLUMN()
#define SHOW_NEW_FILE()
#endif

/* INPUT.C */
void far pascal INIT_INPUT(void);
void far pascal EMIT_CHAR(int c);
int far pascal POP_INPUT(int quiet);
void far pascal READ_TEXT(char far *text);
int far pascal CLOSE_OUTER_FILE(void);
void far pascal REOPEN_INPUT(void);
int far pascal OPEN_INPUT_FILE(char far *name);
char far *far pascal READ_BASE_NAME(void);

/* the hand-written part. These functions change SI and DI; a caller whose variables have to live through a call says so, and then
   they are kept on the stack. */
#define SI_DI_CHANGE()  _SI; _DI
void far pascal INIT_SCANNER(void);
void far _fastcall END_LINE(int c);     /* register: counts a line, and begins the next line of the output */
int far pascal READ_WORD_AGAIN(void);   /* the word that begins one character back, into NAME_BUFFER; the character behind it */
int far _fastcall SKIP_BLANKS(int c);   /* register: the first character from c on that is not blank */
void far _fastcall READ_DIRECTIVE(char run);    /* register: what follows #; the number of the directive goes to DIRECTIVE */
void far _fastcall SKIP_LINE(int c);    /* register: the rest of the line from c on */
void far _fastcall CHECK_LINE_END(int c);       /* register: the same, but there should be nothing */
char near *far pascal TRIM_TEXT(void);  /* the text in the buffer, without blanks around it */
int far pascal EXPAND_NAME(void);        /* for the word in the buffer: a character to go on with, or 0 */
NAME far pascal FIND_NAME(void);        /* SI is the address of its text */
void far pascal READ_LINE_TEXT(void);   /* BL is 1 to expand the macros in it */
void far pascal PUSH_INPUT(void);       /* ES:DI is the new one */
#define DIR_IF          2
#define DIR_IFDEF       3
#define DIR_IFNDEF      4
#define DIR_ENDIF       5
#define DIR_ELSE        6
#define DIR_ELIF        7

/* text that is being put together */
#define TEXT_SIZE       0x1000

/* what a character is */
extern byte CHAR_TYPES[];
#define CT_SPACE        0x01
#define CT_DIGIT        0x02
#define CT_LOWER        0x08
#define CT_LETTER       0x0C
#define CT_ALNUM        0x0E
#define CT_HEX_DIGIT    0x12
extern signed char CHAR_CLASSES[];      /* for the scanner */
#define CHC_LETTER      (-20)
#define CHC_BLANK       (-18)
#define CHC_DIGIT       (-22)
#endif
