/* TOKEN.H: the tokens of a program. The text after each number is the compiler's own, from its table of names. */
#ifndef TOKEN_H
#define TOKEN_H
#define TOK_EOF               0x00    /* *EOF* */
#define TOK_LPAREN            0x01    /* ( */
#define TOK_RPAREN            0x02    /* ) */
#define TOK_LBRACKET          0x03    /* [ */
#define TOK_RBRACKET          0x04    /* ] */
#define TOK_LBRACE            0x05    /* { */
#define TOK_RBRACE            0x06    /* } */
#define TOK_SEMICOLON         0x07    /* ; */
#define TOK_COMMA             0x08    /* , */
#define TOK_ELLIPSIS          0x09    /* ... */
#define TOK_END_OF_LINE       0x0A    /* *EOL* */
#define TOK_ASSIGN            0x0B    /* = */
#define TOK_ADD_ASSIGN        0x0C    /* += */
#define TOK_SUB_ASSIGN        0x0D    /* -= */
#define TOK_MUL_ASSIGN        0x0E    /* *= */
#define TOK_DIV_ASSIGN        0x0F    /* /= */
#define TOK_MOD_ASSIGN        0x10    /* %= */
#define TOK_AND_ASSIGN        0x11    /* &= */
#define TOK_OR_ASSIGN         0x12    /* |= */
#define TOK_XOR_ASSIGN        0x13    /* ^= */
#define TOK_SHL_ASSIGN        0x14    /* <<= */
#define TOK_SHR_ASSIGN        0x15    /* >>= */
#define TOK_PLUS              0x16    /* + */
#define TOK_MINUS             0x17    /* - */
#define TOK_STAR              0x18    /* * */
#define TOK_DIVIDE            0x19    /* / */
#define TOK_MODULO            0x1A    /* % */
#define TOK_AMPERSAND         0x1B    /* & */
#define TOK_OR                0x1C    /* | */
#define TOK_XOR               0x1D    /* ^ */
#define TOK_SHL               0x1E    /* << */
#define TOK_SHR               0x1F    /* >> */
#define TOK_QUESTION          0x20    /* ? */
#define TOK_COLON             0x21    /* : */
#define TOK_OROR              0x22    /* || */
#define TOK_ANDAND            0x23    /* && */
#define TOK_DOT_STAR          0x24    /* .* */
#define TOK_ARROW_STAR        0x25    /* ->* */
#define TOK_EQ                0x26    /* == */
#define TOK_NE                0x27    /* != */
#define TOK_LT                0x28    /* < */
#define TOK_GT                0x29    /* > */
#define TOK_LE                0x2A    /* <= */
#define TOK_GE                0x2B    /* >= */
#define TOK_NOT               0x2C    /* ! */
#define TOK_TILDE             0x2D    /* ~ */
#define TOK_SIZEOF            0x2E    /* sizeof */
#define TOK_INC               0x2F    /* ++ */
#define TOK_DEC               0x30    /* -- */
#define TOK_DOT               0x31    /* . */
#define TOK_ARROW             0x32    /* -> */
#define TOK_IDENT             0x33    /* ident */
#define TOK_QUALIFIED_IDENT   0x34    /* qual-ident */
#define TOK_CHAR_CONST        0x35    /* char constant */
#define TOK_INT_CONST         0x36    /* icon */
#define TOK_FLOAT_CONST       0x37    /* fcon */
#define TOK_STRING            0x38    /* string */
#define TOK_STATIC            0x39    /* static */
#define TOK_EXTERN            0x3A    /* extern */
#define TOK_TYPEDEF           0x3B    /* typedef */
#define TOK_REGISTER          0x3C    /* register */
#define TOK_AUTO              0x3D    /* auto */
#define TOK_CHAR              0x3E    /* char */
#define TOK_SHORT             0x3F    /* short */
#define TOK_INT               0x40    /* int */
#define TOK_UNSIGNED          0x41    /* unsigned */
#define TOK_SIGNED            0x42    /* signed */
#define TOK_LONG              0x43    /* long */
#define TOK_FLOAT             0x44    /* float */
#define TOK_DOUBLE            0x45    /* double */
#define TOK_STRUCT            0x46    /* struct */
#define TOK_UNION             0x47    /* union */
#define TOK_ENUM              0x48    /* enum */
#define TOK_VOID              0x49    /* void */
#define TOK_INTERRUPT         0x4A    /* interrupt */
#define TOK_PASCAL            0x4B    /* pascal */
#define TOK_CDECL             0x4C    /* cdecl */
#define TOK_FASTCALL          0x4D    /* _fastcall */
#define TOK_CONST             0x4E    /* const */
#define TOK_VOLATILE          0x4F    /* volatile */
#define TOK_LOADDS            0x50    /* _loadds */
#define TOK_SAVEREGS          0x51    /* _saveregs */
#define TOK_EXPORT            0x52    /* _export */
#define TOK_NEAR              0x53    /* near */
#define TOK_FAR               0x54    /* far */
#define TOK_SEG               0x55    /* _seg */
#define TOK_CS                0x56    /* _cs */
#define TOK_DS                0x57    /* _ds */
#define TOK_ES                0x58    /* _es */
#define TOK_SS                0x59    /* _ss */
#define TOK_HUGE              0x5A    /* huge */
#define TOK_ASM               0x5B    /* asm */
#define TOK_GOTO              0x5C    /* goto */
#define TOK_IF                0x5D    /* if */
#define TOK_ELSE              0x5E    /* else */
#define TOK_FOR               0x5F    /* for */
#define TOK_WHILE             0x60    /* while */
#define TOK_DO                0x61    /* do */
#define TOK_SWITCH            0x62    /* switch */
#define TOK_RETURN            0x63    /* return */
#define TOK_BREAK             0x64    /* break */
#define TOK_CONTINUE          0x65    /* continue */
#define TOK_DEFAULT           0x66    /* default */
#define TOK_CASE              0x67    /* case */
#define TOK_SCOPE             0x68    /* :: */
#define TOK_CLASS             0x69    /* class */
#define TOK_DELETE            0x6A    /* delete */
#define TOK_FRIEND            0x6B    /* friend */
#define TOK_INLINE            0x6C    /* inline */
#define TOK_NEW               0x6D    /* new */
#define TOK_OPERATOR          0x6E    /* operator */
#define TOK_OVERLOAD          0x6F    /* overload */
#define TOK_PRIVATE           0x70    /* private */
#define TOK_PROTECTED         0x71    /* protected */
#define TOK_PUBLIC            0x72    /* public */
#define TOK_THIS              0x73    /* this */
#define TOK_VIRTUAL           0x74    /* virtual */
#define TOK_TEMPLATE          0x75    /* template */
#define TOK_ASM_INSTRUCTION   0x76    /* asm instruction */
#define TOK_ASM_CALL          0x77    /* asm call instruction */
#define TOK_ASM_REP           0x78    /* asm rep prefix */
#define TOK_ASM_STRING        0x79    /* asm string function */
#define TOK_ASM_JUMP          0x7A    /* asm jump instruction */
#define TOK_ASM_SIZE          0x7B    /* asm size operator */
#define TOK_ASM_REGISTER      0x7C    /* asm register name */
#define TOK_ASM_PUNCTUATION   0x7D    /* asm punctuation text */
#define TOK_ASM_END           0x7E    /* asm end of statement */
#define TOK_ASM_LOCK          0x7F    /* asm lock prefix */
#define TOK_ASM_DISTANCE      0x80    /* asm distance operator */
#define TOK_ASM_DISTANCE2     0x81    /* asm distance operator */
#define TOK_ASM_DISTANCE3     0x82    /* asm distance operator */
#define TOK_ASM_PTR           0x83    /* asm ptr modifier */
#define TOK_NONE              0x84    /* *NOTOKEN* */
#define TOK_STREAM_END        0x85    /* *TOKEN STREAM: END* */
#define TOK_STREAM_LINE       0x86    /* *TOKEN STREAM: LINE-ADD* */
#define TOK_STREAM_FILE       0x87    /* *TOKEN STREAM: FILE_NEW* */

/* a token with what belongs to it; the records are packed */
struct Token {
    int kind;                           /* 0h: TOK_... */
    byte type;                          /* 2h: the kind of type of a constant, TK_... */
    int file;                           /* 3h: where it stands */
    int line;                           /* 5h */
    int column;                         /* 7h: of its last character; only the IDE sets it */
    union {                             /* 9h */
        NAME name;
        unsigned long number;
        unsigned length;                /* of a string */
        char real[10];
        char w0[17];
        struct {                        /* of TOK_QUALIFIED_IDENT */
            NAME name;
            TYPE owner;                 /* Dh: the class before ::, or 0 */
            SYMBOL symbol;              /* 11h */
            int kind;                   /* 15h: the token that stands after the last :: */
            int global;                 /* 17h: it begins with :: */
        } qualified;
    } value;
};

#ifndef LEXER_C     /* defined in LEXER.C */
extern struct Token TOKEN;              /* the one being looked at */
extern int (far pascal *NEXT_TOKEN)(void);
extern struct Token NEXT_ONE;           /* a token that was read too early; TOK_NONE when there is none */
#endif
#ifndef GLOBALS_C     /* defined in GLOBALS.C */
extern NAME KEYWORDS[];                 /* the words and signs of the language, by TOK_... */
extern char NUMBER_TEXT[];              /* a number as it was written; also the buffer for other text */
extern byte IN_DIRECTIVE;               /* the end of the line is a token */
extern byte IN_ASM;                     /* the compiler: also in an assembler statement */
#endif
int far pascal READ_TOKEN(void);
int far pascal TAKE_NEXT_ONE(void);
extern char near *TOKEN_TEXTS[];        /* the texts in the list above */

/* what a token can start, by TOK_... */
extern byte TOKEN_FLAGS[];
#define TF_QUALIFIER    0x02            /* const, volatile */
#define TF_SIGN         0x04            /* an operator */
#define TF_STORAGE      0x08            /* a storage class, or what stands with it */
#define TF_BASIC_TYPE   0x10            /* char to void */
#define TF_TYPE         0x20            /* a word for a type */
#define TF_CONVENTION   0x40            /* pascal and the like */
#define TF_DISTANCE     0x80            /* near, _export and the like */
#define TF_MODIFIER     (TF_CONVENTION | TF_DISTANCE)
#endif
