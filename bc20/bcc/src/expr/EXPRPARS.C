/* target: ovr128_C119UNIT */
/* Role: expressions: precedence parser (PARSE_EXPRESSION), unary operators, identifiers,
   subscripts, calls and arguments, assignment and pointer compatibility checks, conversions
   (STCVT*). Entry points: PARSE_EXPRESSION, PARSE_TYPE_NAME_PAREN, PARSE_CONSTANT_EXPR,
   STASSIGN, STCVT8, STCVTA, STCVTC, C_ADDRESS_OF (+6 more). Map of all sources:
   docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y -k- */
/* opts101: -a -mm -G -O -Z -p -Y -k- -y */
/* Overview: the expression parser of the C-mode front end (the STMTC.C side), which
   type-checks as it parses. There is no separate analysis pass here: every operator
   node is built through TYPECHECK_OPERATOR, which inserts the conversions and reports
   errors at once, and nodes come from the C-mode constructors (expr/EXPRMAKE.C, through
   NEW_EXPR_NODE_HOOK and friends). An error gives the error node STCVT8() (no operator,
   kind TK_UNDEFINED), which later checks pass through quietly.
   Structure: STEVALN is a precedence-climbing parser for binary operators (priorities
   from BINARY_PRIORITY_BY_TOKEN, operators from OPERATOR_BY_TOKEN); STUNARY parses
   prefix operators, primary expressions and the postfix chain ( [ ] ( ) . -> ++ -- ).
   PARSE_CONSTANT_EXPR wraps it for constant expressions in declarations, case labels
   and #if, leaving the value in TOKEN_CONST_VALUE. The rest are helpers: implicit
   function declarations, subscripts, calls and argument checks, the assignment
   conversion STASSIGN, struct member access, comparisons.
   Things to know:
   - The parser works on TOKEN_TYPE (the current token here) with one pushed-back token
     (TOKEN_PUSHED_BACK); the NEXT macro reads the next token. The value of a constant
     or identifier token is in TOKEN_CONST_VALUE (LOW/HIGH words), its kind in
     TOKEN_AUX. Token codes are those of TOKEN.H; 10 is the end of the text. - Operators
     are those of EXPROP.H; an EOP_LIST node is a cell of an argument list.
   - The names STCVT* and STBIN* say little; the comment above each says what it does.
   - LANGUAGE_MODE is the language mode (1 = strict ANSI); MACRO_MODE is set while
     parsing a #if expression. */
#include "VERSION.H"
#include <dos.h>
#include "BUILD.H"
#include "DATA.H"
#include "SYMCLASS.H"
#include "TOKEN.H"
#include "KIND.H"
#include "EXPROP.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"


static unsigned int near pascal STEVALN(int minimum,unsigned int unary,int mode,int previous,unsigned int context);
/* PARSE_EXPRESSION: parses a whole expression (including commas unless mode stops
   them); unary is an identifier already read by the caller, or 0. See STEVALN. */
unsigned int far pascal PARSE_EXPRESSION(unsigned int unary,int mode)
{
    return STEVALN(0,unary,mode,0,2);
}


static unsigned int near pascal STUNARY(unsigned int name,unsigned int context);
unsigned int far pascal TYPECHECK_OPERATOR(int op,unsigned int left,unsigned int right);
extern int TOKEN_TYPE;
extern unsigned int EXPR_POOL_SEG;
extern unsigned char TOKEN_PUSHED_BACK;
extern int far pascal LEX_NEXT_TOKEN(void);
extern void far cdecl REPORT_FATAL(unsigned int);
extern void far cdecl REPORT_WARNING();
extern void far cdecl REPORT_AND_SKIP(unsigned int,char far *);
extern unsigned int (far pascal *NEW_EXPR_NODE_HOOK)(unsigned int,unsigned int,unsigned int,unsigned int);
#define NEXT() (TOKEN_PUSHED_BACK?(TOKEN_PUSHED_BACK=0,TOKEN_TYPE):LEX_NEXT_TOKEN())
/* STEVALN: precedence climbing. Parses a unary expression, then binary operators whose
   priority is at least "minimum" (equal priority only for right-associative levels,
   LEVEL_ASSOCIATIVITY), recursing for the right operand with the operator's priority.
   mode says which token ends the expression besides the normal ones: 1 argument list
   (commas build EOP_LIST cells), 2 stop at a comma, 3 stop at ':' (middle of ?:), 4
   stop at token 10 (the end of a #if line or of other text read as input). previous is
   the operator just left of this operand, for the "ambiguous operators need
   parentheses" warning given when different operators of priorities 7..13 (probably
   bitwise, shift and comparison levels) are mixed. context is passed to string literal
   handling. Returns the tree, or 0 after a syntax error. */
static unsigned int near pascal STEVALN(int minimum,unsigned int unary,int mode,int previous,unsigned int context)
{
    register unsigned int node;
    REGISTER_20 unsigned int item;
    unsigned int else_part;
    int associativity;
    unsigned int line;
#ifdef IDE
    unsigned int column;
#endif
    int op;
    REGISTER_101 int priority;
    if(_SP<STACK_FLOOR) REPORT_FATAL(MSG_OUT_MEMORY);
    item=STUNARY(unary,context);
    if(item==0) return 0;
    associativity=LEVEL_ASSOCIATIVITY[minimum];
    for(;;) {
        if(TOKEN_TYPE>TOK_GE) break;
        if(mode==4 && TOKEN_TYPE==10) break;
        if(mode==2 && TOKEN_TYPE==TOK_COMMA) break;
        if(mode==3 && TOKEN_TYPE==TOK_COLON) break;
        priority=BINARY_PRIORITY_BY_TOKEN[TOKEN_TYPE];
        if(priority==0) break;
        op=OPERATOR_BY_TOKEN[TOKEN_TYPE];
        line=CURRENT_LINE;
        LOGICAL_LINE=line;
#ifdef IDE
        SET_LOGICAL_COLUMN();
        column=LOGICAL_COLUMN;
#endif
        if(op!=previous && minimum>=7 && priority>=7) {
            if(minimum<=12 && priority<=12)
                REPORT_WARNING(MSG_AMBIGUOUS_OPERATORS);
            else if((minimum==13 && priority==12) || (minimum==12 && priority==13))
                REPORT_WARNING(MSG_AMBIGUOUS_OPERATORS);
        }
        if(minimum>priority) break;
        if(minimum==priority && associativity==1) break;
        /* ?: : parse the middle up to ':', then the right side at TERNARY_ELSE_LEVEL */
        if(op==EOP_QUESTION) {
            NEXT();
            node=STEVALN(0,0,3,0,context);
            if(node==0) return 0;
            if(TOKEN_TYPE!=TOK_COLON) {
                REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX,(char far *)0);
                return 0;
            }
            NEXT();
            else_part=STEVALN(TERNARY_ELSE_LEVEL,0,mode,0,context);
            if(else_part==0) return 0;
            LOGICAL_LINE=line;
#ifdef IDE
            LOGICAL_COLUMN=column;
#endif
            node=TYPECHECK_OPERATOR(EOP_COLON,node,else_part);
            item=TYPECHECK_OPERATOR(EOP_QUESTION,item,node);
        } else {
            NEXT();
            node=STEVALN(priority,0,mode,op,context);
            if(node==0) return 0;
            LOGICAL_LINE=line;
#ifdef IDE
            LOGICAL_COLUMN=column;
#endif
            /* the comma operator: in an argument list it builds a list cell instead */
            if(op==EOP_COMMA) {
                if(mode==1) item=NEW_EXPR_NODE_HOOK(EOP_LIST,PLAIN_INT_TYPE,item,node);
                else item=NEW_EXPR_NODE_HOOK(EOP_COMMA,(*((unsigned int far *)MK_FP(EXPR_POOL_SEG,node+EXPR_TYPE))),item,node);
            } else item=TYPECHECK_OPERATOR(op,item,node);
        }
    }
    return item;
}
#undef NEXT


static void near pascal STDEFARG(unsigned int name);
unsigned int far pascal PARSE_TYPE_NAME_PAREN(void);
static unsigned int near pascal RESOLVE_IDENTIFIER(register unsigned int name);
static unsigned int near pascal BUILD_SUBSCRIPT(register unsigned int left,register unsigned int right);
static void near pascal REPORT_INCOMPATIBLE_TYPE(void);
static unsigned int near pascal BUILD_FUNCTION_CALL(register unsigned int expression,unsigned int value);
static unsigned int near pascal STCVT6(register unsigned int node);
unsigned int far pascal STCVT8(void);
static unsigned int near pascal STCVT9(register unsigned int node,unsigned int left,unsigned int right);
static int near pascal STCVTB(unsigned int node,unsigned int mask);
int far pascal IS_ADDRESSABLE_EXPR(register unsigned int node);
extern unsigned int EXPR_POOL_SEG; extern unsigned int DIAG_NAME_BUFFER;
extern unsigned char LANGUAGE_MODE; extern unsigned char TOKEN_PUSHED_BACK;
extern signed char TOKEN_AUX;
extern unsigned long TOKEN_CONST_VALUE;
extern unsigned int (far pascal *MODE_HOOK)(unsigned int);
extern unsigned int (far pascal *NEW_CONST_NODE_HOOK)(unsigned int,unsigned long);
extern unsigned int (far pascal *NEW_SYMBOL_NODE_HOOK)(unsigned int,unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int (far pascal *DECAY_TO_POINTER_HOOK)(unsigned int,unsigned int,int);
extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern void far cdecl REPORT_ERROR();
extern char far * far pascal NAME_TEXT_COPY(unsigned int);
extern void far pascal BCC_LEX_RESTORE(unsigned int);
extern int far pascal TOKEN_STARTS_TYPE(unsigned int);
extern unsigned int far pascal NEW_REAL_CONSTANT_NODE(void far *,unsigned int);
extern unsigned int far pascal NEW_EXPR_LEAF(signed char,unsigned int,unsigned int);
extern unsigned int far pascal CONVERT_EXPRESSION_TYPE(unsigned int,unsigned int);
extern unsigned int far pascal PTR_TYPE_FOR_MODIFIER(unsigned int,unsigned char,unsigned int,unsigned char);
extern unsigned int far pascal NEW_ARRAY_TYPE(unsigned long,unsigned int,unsigned int);
extern unsigned int far pascal NEW_POINTER_TYPE(unsigned int,unsigned char,int,unsigned int,int);
extern unsigned int far pascal MERGE_DUPLICATE_BYTES(unsigned int);
extern unsigned int far pascal BYTE_POOL_LENGTH(void);
extern void far pascal APPEND_POOL_BYTE(unsigned char);
#define LOW (((unsigned int near *)&TOKEN_CONST_VALUE)[0])
#define HIGH (((unsigned int near *)&TOKEN_CONST_VALUE)[1])
#define NEXT() (TOKEN_PUSHED_BACK?(TOKEN_PUSHED_BACK=0,TOKEN_TYPE):LEX_NEXT_TOKEN())
#define READ_UNARY NEXT(); node=STUNARY(0,context); if(node==0) return 0
/* STUNARY: parses a unary expression: a prefix operator applied to a unary expression,
   sizeof, a cast, a parenthesised expression, a constant, a string literal, an
   identifier (or, with name nonzero, the identifier the caller already read), followed
   by any postfix operators. context nonzero means string literals are emitted into the
   data being built (probably in initialisers). Returns the node or 0 after a syntax
   error. */
static unsigned int near pascal STUNARY(unsigned int name,unsigned int context)
{
    unsigned int node,one;
    unsigned int mode,count,type;

    MARK_LOGICAL_LINE();
    if(name==0) {
        switch(TOKEN_TYPE) {
        /* prefix * & - + ! ~ ++ --: ++x and --x are built as x += 1 and x -= 1 */
        case TOK_STAR:
            READ_UNARY;
            node=TYPECHECK_OPERATOR(EOP_DEREF,node,0);
            break;
        case TOK_AMPERSAND:
            READ_UNARY;
            node=TYPECHECK_OPERATOR(EOP_ADDR,node,0);
            break;
        case TOK_MINUS:
            READ_UNARY;
            node=TYPECHECK_OPERATOR(EOP_NEG,node,0);
            break;
        case TOK_PLUS:
            READ_UNARY;
            if(EXPR_W(node,EXPR_KIND)!=TK_UNDEFINED) {
                if(STCVTB(node,0x10)) node=STCVT8();
                else {
                    node=STCVT6(node);
                    (void)0;    /* match: the original keeps this assignment's own store */
                }
            }
            break;
        case TOK_NOT:
            READ_UNARY;
            node=TYPECHECK_OPERATOR(EOP_NOT,node,0);
            break;
        case TOK_TILDE:
            READ_UNARY;
            node=TYPECHECK_OPERATOR(EOP_COMPL,node,0);
            break;
        case TOK_INC:
            READ_UNARY;
            one=NEW_CONST_NODE_HOOK(PLAIN_INT_TYPE,1L);
            node=TYPECHECK_OPERATOR(EOP_ADD_ASSIGN,node,one);
            break;
        case TOK_DEC:
            READ_UNARY;
            one=NEW_CONST_NODE_HOOK(PLAIN_INT_TYPE,1L);
            node=TYPECHECK_OPERATOR(EOP_SUB_ASSIGN,node,one);
            break;
        /* sizeof (type) or sizeof expr: a constant of the size, unsigned (or unsigned long,
           MODE_HOOK(8), for a huge array) */
        case TOK_SIZEOF:
            if(NEXT()==TOK_LPAREN) {
                if(TOKEN_STARTS_TYPE(NEXT())) {
                    type=PARSE_TYPE_NAME_PAREN();
                    if(type==0) return 0;
                    TOKEN_CONST_VALUE=(unsigned long)SIZE_OF_TYPE_CHECKED_HOOK(type);
                    if(TOKEN_CONST_VALUE==0L) REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
                    if(TYPE_B(type,TYPE_C_KIND)==TK_ARRAY && TYPE_B(type,TYPE_C_BYTE9)) mode=8;
                    else mode=6;
                    node=NEW_CONST_NODE_HOOK(MODE_HOOK(mode),TOKEN_CONST_VALUE);
                    break;
                }
                one=STEVALN(0,0,0,0,0);
                if(one==0) return 0;
                if(TOKEN_TYPE!=TOK_RPAREN) {
                    REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX,(char far *)0);
                    return 0;
                } else
                    NEXT();
            } else {
                one=STUNARY(0,context);
                if(one==0) return 0;
            }
            if(EXPR_W(one,EXPR_OP)==EOP_ADDR && (EXPR_W(EXPR_W(one,EXPR_LEFT),EXPR_KIND)==TK_ARRAY || EXPR_W(EXPR_W(one,EXPR_LEFT),EXPR_KIND)==TK_FUNCTION))
                type=EXPR_W(EXPR_W(one,EXPR_LEFT),EXPR_TYPE);
            else if(EXPR_W(one,EXPR_OP)==EOP_BITFIELD) {
                REPORT_ERROR(MSG_SIZEOF_MAY_NOT_APPLIED);
#ifndef TC101       /* 1.01 leaves type unset after this error */
                type=PLAIN_INT_TYPE;
#endif
            } else
                type=EXPR_W(one,EXPR_TYPE);
            if(TYPE_B(type,TYPE_C_KIND)==TK_FUNCTION) {
                REPORT_ERROR(MSG_SIZEOF_MAY_NOT_APPLIED_257);
                TOKEN_CONST_VALUE=1L;
            } else {
                TOKEN_CONST_VALUE=(unsigned long)SIZE_OF_TYPE_CHECKED_HOOK(type);
                if(TOKEN_CONST_VALUE==0L) REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
            }
            if(TYPE_B(type,TYPE_C_KIND)==TK_ARRAY && TYPE_B(type,TYPE_C_BYTE9)) mode=8;
            else mode=6;
            node=NEW_CONST_NODE_HOOK(MODE_HOOK(mode),TOKEN_CONST_VALUE);
            break;
        /* ( type ) cast, or a parenthesised expression */
        case TOK_LPAREN:
            if(TOKEN_STARTS_TYPE(NEXT())) {
                type=PARSE_TYPE_NAME_PAREN();
                if(type==0) return 0;
                node=STUNARY(0,context);
                if(node==0) return 0;
                one=CONVERT_EXPRESSION_TYPE(node,type);
                if(one==0) {
                    if(EXPR_W(node,EXPR_KIND)==TK_VOID) REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
                    else REPORT_INCOMPATIBLE_TYPE();
                } else
                    node=one;
            } else {
                node=STEVALN(0,0,0,0,context);
                if(node==0) return 0;
                if(TOKEN_TYPE!=TOK_RPAREN) {
                    REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX,(char far *)0);
                    return 0;
                }
                NEXT();
            }
            break;
        /* the "..." token inside a variadic function: the address of the unnamed arguments */
        case TOK_ELLIPSIS:
            if(LANGUAGE_MODE==LANG_ANSI || C_DECL_SCOPE==C_GLOBAL_SCOPE ||
                (TYPE_B(CSYM_W(C_CURRENT_FUNCTION_SYMBOL,CSYM_TYPE),TYPE_C_FUNC_FLAGS)&FUNCF_ELLIPSIS)==0)
                REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
            node=NEW_EXPR_LEAF(7,PLAIN_INT_TYPE,0);
            node=TYPECHECK_OPERATOR(EOP_ADDR,node,0);
            NEXT();
            break;
        case TOK_IDENT:
            name=LOW;
            NEXT();
            STDEFARG(name);
            node=RESOLVE_IDENTIFIER(name);
            break;
        case TOK_INT_CONST: case TOK_CHAR_CONST:
            node=NEW_CONST_NODE_HOOK(MODE_HOOK(TOKEN_AUX),TOKEN_CONST_VALUE);
            NEXT();
            break;
        case TOK_FLOAT_CONST:
            if(MACRO_MODE && LANGUAGE_MODE==LANG_ANSI) {
                REPORT_AND_SKIP(MSG_ILLEGAL_USE_FLOATING,(char far *)0);
                return 0;
            }
            node=NEW_REAL_CONSTANT_NODE(&TOKEN_CONST_VALUE,MODE_HOOK(TOKEN_AUX));
            NEXT();
            break;
        /* adjacent string literals are concatenated into the byte pool; the literal is an
           array of char at an offset in C_STRING_LITERAL_SYMBOL, decayed to a pointer */
        case TOK_STRING:
            mode=BYTE_POOL_LENGTH();
            count=0;
            do {
                BCC_LEX_RESTORE(context);
                count+=LOW;
            } while(NEXT()==TOK_STRING);
            if(context) {
                APPEND_POOL_BYTE(0);
                if(OPTION_MERGE_STRINGS) mode=MERGE_DUPLICATE_BYTES(mode);
            }
            type=NEW_ARRAY_TYPE((unsigned long)(count+1),STRING_CHAR_TYPE,0);
            node=NEW_SYMBOL_NODE_HOOK(EOP_SYMBOL,type,C_STRING_LITERAL_SYMBOL,mode,4);
            node=DECAY_TO_POINTER_HOOK(TYPE_W(type,TYPE_TARGET),node,0);
            break;
        default:
            REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX,(char far *)0);
            return 0;
        }
    } else {
        STDEFARG(name);
        node=RESOLVE_IDENTIFIER(name);
    }
    /* postfix operators, as long as they follow */
    for(;;) {
        switch(TOKEN_TYPE) {
        case TOK_INC:
            node=TYPECHECK_OPERATOR(EOP_POSTINC,node,0);
            break;
        case TOK_DEC:
            node=TYPECHECK_OPERATOR(EOP_POSTDEC,node,0);
            break;
        case TOK_LBRACKET:
            NEXT();
            one=STEVALN(0,0,0,0,context);
            if(one==0) return 0;
            if(TOKEN_TYPE!=TOK_RBRACKET) {
                REPORT_AND_SKIP(MSG_MISSING,(char far *)STR_SUBSCRIPTING_2);
                return 0;
            }
            node=BUILD_SUBSCRIPT(node,one);
            break;
        case TOK_LPAREN:
            if(NEXT()==TOK_RPAREN) one=0;
            else {
                one=STEVALN(0,0,1,0,context);
                if(one==0) return 0;
                if(TOKEN_TYPE!=TOK_RPAREN) {
                    REPORT_AND_SKIP(MSG_FUNCTION_CALL_MISSING,(char far *)0);
                    return 0;
                }
            }
            MARK_LOGICAL_LINE();
            node=BUILD_FUNCTION_CALL(node,one);
            break;
        /* object.member: the object must be a struct; its address is taken (a temporary
           address for a non-lvalue such as a function result) and handled as p->member */
        case TOK_DOT:
            if(NEXT()!=TOK_IDENT) {
                REPORT_AND_SKIP(MSG_INVALID_USE_DOT,(char far *)0);
                return 0;
            }
            MARK_LOGICAL_LINE();
            if(EXPR_W(node,EXPR_KIND)==TK_UNDEFINED) break;
            if(EXPR_W(node,EXPR_KIND)!=TK_STRUCT) {
                REPORT_ERROR(MSG_ILLEGAL_STRUCTURE);
                node=STCVT8();
                break;
            }
            if(!IS_ADDRESSABLE_EXPR(node)) {
                if(EXPR_W(node,EXPR_OP)==EOP_COMMA) {
                    EXPR_W(node,EXPR_RIGHT)=NEW_EXPR_NODE_HOOK(EOP_ADDR,PTR_TYPE_FOR_MODIFIER(EXPR_W(node,EXPR_TYPE),0,0,0),
                        EXPR_W(node,EXPR_RIGHT),0);
                    EXPR_W(node,EXPR_KIND)=EXPR_W(EXPR_W(node,EXPR_RIGHT),EXPR_KIND);
                    EXPR_W(node,EXPR_TYPE)=EXPR_W(EXPR_W(node,EXPR_RIGHT),EXPR_TYPE);
                } else {
                    node=NEW_EXPR_NODE_HOOK(EOP_ADDR,NEW_POINTER_TYPE(EXPR_W(node,EXPR_TYPE),TK_NEAR_PTR,0,0,3),node,0);
                    (void)0;    /* match: the original keeps this assignment's own store */
                }
            } else
                node=TYPECHECK_OPERATOR(EOP_ADDR,node,0);
            node=STCVT9(node,LOW,C_DECL_SCOPE);
            if(node==0) {
                DIAG_NAME_BUFFER=0;
                REPORT_ERROR(MSG_UNDEFINED_SYMBOL,NAME_TEXT_COPY(LOW));
                node=STCVT8();
            }
            break;
        case TOK_ARROW:
            if(NEXT()!=TOK_IDENT) {
                REPORT_AND_SKIP(MSG_FIELD_IDENTIFIER,(char far *)0);
                return 0;
            }
            MARK_LOGICAL_LINE();
            if(EXPR_W(node,EXPR_KIND)==TK_UNDEFINED) break;
            if(!((unsigned int)EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&POINTER_KIND) ||
                TYPE_B(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_C_TARGET),TYPE_C_KIND)!=TK_STRUCT) {
                REPORT_ERROR(MSG_POINTER_REQUIRED_LEFT);
                node=STCVT8();
                break;
            }
            node=STCVT9(node,LOW,C_DECL_SCOPE);
            if(node==0) {
                DIAG_NAME_BUFFER=0;
                REPORT_ERROR(MSG_UNDEFINED_SYMBOL,NAME_TEXT_COPY(LOW));
                node=STCVT8();
            }
            break;
        default:
            return node;
        }
        NEXT();
    }
}
#undef LOW
#undef HIGH
#undef NEXT
#undef READ_UNARY


extern unsigned int DIAG_NAME_BUFFER; extern unsigned int CODE_SEGMENT_ID;
extern unsigned char OPTION_CALLING_CONVENTION; extern unsigned char MODEL_FAR_CODE;
extern int far pascal LOOKUP_SYMBOL(unsigned int,unsigned int,unsigned char);
extern void far pascal DECLARE_SYMBOL(unsigned int,unsigned int,unsigned char,unsigned int,unsigned int,unsigned int,unsigned int);

/* STDEFARG: when an undeclared identifier is called (followed by '('), declares it as
   an extern function of IMPLICIT_FUNCTION_TYPE (int f()) with the default calling
   convention and code model, warning "No declaration for function" unless
   WARN_PRO_FLAG is set. */
static void near pascal STDEFARG(unsigned int name)
{
    register unsigned int flags;
    if(TOKEN_TYPE!=TOK_LPAREN)
        return;
    if(LOOKUP_SYMBOL(name,C_DECL_SCOPE,0))
        return;
    if(WARN_PRO_FLAG==0) {
        DIAG_NAME_BUFFER=0;
        REPORT_WARNING(MSG_NO_DECLARATION,NAME_TEXT_COPY(name));
    }
    flags=0;
    if(OPTION_CALLING_CONVENTION==1) flags=0x400;
    else if(OPTION_CALLING_CONVENTION==2) flags=0x2000;
    if(MODEL_FAR_CODE) flags|=0x10;
    DECLARE_SYMBOL(name,C_DECL_SCOPE,0,SC_EXTERN,IMPLICIT_FUNCTION_TYPE,
        MODEL_FAR_CODE?0xFFFF:CODE_SEGMENT_ID,flags);
}


extern unsigned int  C_DECL_STORAGE_CLASS;
extern unsigned int far pascal BCC_STMT_BUILD(void);
extern unsigned int far pascal PARSE_ABSTRACT_DECLARATOR(void);
extern unsigned int far pascal BCC_STMT_BIND_TYPE(unsigned int,unsigned int);

#define NEXT() (TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN())
/* PARSE_TYPE_NAME_PAREN: parses "type-name )" after a '(' (in casts and sizeof) and
   returns the type; a storage class is an error. */
unsigned int far pascal PARSE_TYPE_NAME_PAREN(void)
{
    register unsigned int stmt;
    register unsigned int type;
    stmt=BCC_STMT_BUILD();
    if(C_DECL_STORAGE_CLASS) REPORT_ERROR(MSG_STORAGE_CLASS_NOT_258,(char far *)STORAGE_CLASS_NAMES[C_DECL_STORAGE_CLASS]);
    if(stmt==0) return 0;
    type=PARSE_ABSTRACT_DECLARATOR();
    if(type==0) return 0;
    if(TOKEN_TYPE!=TOK_RPAREN) {REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX,(char far *)0);return 0;}
    NEXT();
    return BCC_STMT_BIND_TYPE(type,stmt);
}
#undef NEXT


extern void (far pascal *RESET_EXPR_POOL_HOOK)(void);
extern unsigned int far pascal EXPR_POOL_IS_RESET(void);
extern unsigned int far pascal FOLD_EXPRESSION(unsigned int);
/* PARSE_CONSTANT_EXPR: parses a constant expression for the C declaration and
   statement parsers and stores its value in TOKEN_CONST_VALUE (0 after an error). mode
   says where it stands and which token must follow: 1 array bound (then ]), 2 bitfield
   width or initializer (, or ;), 4 enumerator value (, or }), 5 #if line, 3 case label
   (:). Returns 0 after a syntax error, else 1. Frees the expression nodes when the pool
   was empty on entry. */
unsigned int far pascal PARSE_CONSTANT_EXPR(unsigned int mode)
{
    unsigned int active;
    register unsigned int node;
    active=EXPR_POOL_IS_RESET();
    switch(mode) {
    case 1:
        node=STEVALN(0,0,0,0,2);
        if(TOKEN_TYPE!=TOK_RBRACKET) {
            REPORT_AND_SKIP(MSG_MISSING,(char far *)MK_FP(_DS,(unsigned)(STR_ARRAY_BOUNDS_2)));
            return 0;
        }
        _AX=TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN();
        break;
    case 2:
        node=STEVALN(0,0,2,0,2);
        if(TOKEN_TYPE!=TOK_COMMA && TOKEN_TYPE!=TOK_SEMICOLON) {
            REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX,(char far *)0);
            return 0;
        }
        break;
    case 4:
        node=STEVALN(0,0,2,0,2);
        if(TOKEN_TYPE!=TOK_COMMA && TOKEN_TYPE!=TOK_RBRACE) {
            REPORT_AND_SKIP(MSG_ENUM_SYNTAX_ERROR,(char far *)0);
            return 0;
        }
        break;
    case 5:
        MACRO_MODE=1;
        _AX=TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_TYPE) : LEX_NEXT_TOKEN();
        node=STEVALN(0,0,4,0,2);
        MACRO_MODE=0;
        if(TOKEN_TYPE!=10) {
            REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
            TOKEN_CONST_VALUE=0L;
            return 0;
        }
        break;
    case 3:
        node=STEVALN(0,0,3,0,2);
        if(TOKEN_TYPE!=TOK_COLON) {
            REPORT_ERROR(MSG_CASE_STATEMENT_MISSING);
            TOKEN_CONST_VALUE=0L;
            return 1;
        }
    }
    node=FOLD_EXPRESSION(node);
    if(EXPR_W(node,EXPR_KIND)==TK_UNDEFINED) TOKEN_CONST_VALUE=0L;
    else {
        if(EXPR_W(node,EXPR_OP)==EOP_CONST) TOKEN_CONST_VALUE=*((long far *)MK_FP(EXPR_POOL_SEG,node+EXPR_LEFT));
        else {
            REPORT_ERROR(MSG_CONSTANT_EXPRESSION);
            TOKEN_CONST_VALUE=0L;
        }
    }
    if(active) RESET_EXPR_POOL_HOOK();
    return 1;
}


unsigned int far pascal STCVTC(register unsigned int node);
extern unsigned int DIAG_NAME_BUFFER;
extern unsigned int far pascal BUILD_SYMBOL_OPERAND(unsigned int,unsigned int,unsigned int);

/* RESOLVE_IDENTIFIER: the expression for a name: a symbol leaf (arrays and functions
   decayed by STCVTC). An undefined name is 0 inside #if; otherwise it is reported and
   entered as a class-9 symbol of MODE_HOOK(0) type, probably so it is reported once. */
static unsigned int near pascal RESOLVE_IDENTIFIER(register unsigned int name)
{
    register unsigned int found;
    found=BUILD_SYMBOL_OPERAND(name,C_DECL_SCOPE,0);
    if(found==0) {
        if(MACRO_MODE) return NEW_CONST_NODE_HOOK(PLAIN_INT_TYPE,0L);
        DIAG_NAME_BUFFER=0;
        REPORT_ERROR(MSG_UNDEFINED_SYMBOL,NAME_TEXT_COPY(name));
        DECLARE_SYMBOL(name,C_DECL_SCOPE,0,SC_ENUM_CONST,MODE_HOOK(TK_UNDEFINED),0,0);
        return STCVT8();
    }
    return STCVTC(found);
}


static unsigned int near pascal SCALE_INDEX(unsigned int left,unsigned int right);
/* BUILD_SUBSCRIPT: a[i] (either operand may be the pointer) as *(a + i * element size).
   _seg pointers go through the + case of TYPECHECK_OPERATOR. */
static unsigned int near pascal BUILD_SUBSCRIPT(register unsigned int left,register unsigned int right)
{
    if(EXPR_W(left,EXPR_TYPE)==0) return left;
    if(EXPR_W(right,EXPR_TYPE)==0) return right;
    if(EXPR_W(left,EXPR_KIND)==TK_SEG_PTR || EXPR_W(right,EXPR_KIND)==TK_SEG_PTR) {
        right=TYPECHECK_OPERATOR(EOP_ADD,left,right);
    } else if(EXPR_FLAGS[EXPR_W(left,EXPR_KIND)]&POINTER_KIND) {
        right=SCALE_INDEX(right,left);
        right=NEW_EXPR_NODE_HOOK(EOP_ADD,EXPR_W(left,EXPR_TYPE),left,right);
    } else {
        left=SCALE_INDEX(left,right);
        right=NEW_EXPR_NODE_HOOK(EOP_ADD,EXPR_W(right,EXPR_TYPE),right,left);
    }
    right=TYPECHECK_OPERATOR(EOP_DEREF,right,0);
    return right;
}


unsigned int far pascal STASSIGN(register unsigned int expression,unsigned int target);
static unsigned int near pascal STCVT5(register unsigned int node);
/* SCALE_INDEX: converts the index left to int (long for a huge pointer right) and
   multiplies it by the element size of right (EOP_MUL). */
#ifdef TC101       /* 1.01 keeps the scaled type in a register, the index in memory */
static unsigned int near pascal SCALE_INDEX(register unsigned int left,unsigned int right)
{
    register unsigned int type;
#else
static unsigned int near pascal SCALE_INDEX(register unsigned int left,register unsigned int right)
{
    unsigned int type;
#endif
        type=MODE_HOOK(EXPR_W(right,EXPR_KIND)==TK_HUGE_PTR?7:5);
    left=STASSIGN(left,type);
    left=NEW_EXPR_NODE_HOOK(EOP_MUL,type,left,STCVT5(right));
    return left;
}


/* PROMOTE_CALL_ARGS: default argument promotions for a call without a prototype, over
   the argument list: float to double, small integers and enums to int (STCVT6);
   a struct argument gets the "structure passed by value" warning. */
static unsigned int near pascal PROMOTE_CALL_ARGS(register unsigned int expression)
{
    register unsigned int argument;
    if(!expression) return 0;
    if(EXPR_W(expression,EXPR_OP)==EOP_LIST) {
        EXPR_W(expression,EXPR_LEFT)=PROMOTE_CALL_ARGS(EXPR_W(expression,EXPR_LEFT));
        argument=EXPR_W(expression,EXPR_RIGHT);
    } else argument=expression;
    if(EXPR_W(argument,EXPR_KIND)==TK_STRUCT) {
        REPORT_WARNING(MSG_STRUCTURE_PASSED_VALUE);
        return expression;
    }
    if(EXPR_W(argument,EXPR_KIND)==TK_FLOAT) argument=CONVERT_EXPRESSION_TYPE(argument,MODE_HOOK(TK_DOUBLE));
    else argument=STCVT6(argument);
    if(EXPR_W(expression,EXPR_OP)==EOP_LIST) EXPR_W(expression,EXPR_RIGHT)=argument;
    else expression=argument;
    return expression;
}


static int near pascal POINTER_TARGETS_COMPATIBLE(register unsigned int left,register unsigned int right,int mode);
static int near pascal POINTER_KIND_COMPATIBLE(register unsigned int left,register unsigned int right);
extern unsigned int far pascal NARROW_FAR_POINTER(unsigned int);
extern int far pascal TYPE_RECORDS_COMPATIBLE(unsigned int,unsigned int,unsigned char);
/* STASSIGN: converts expression to type target as assignment does, with C's warnings:
   integer to pointer ("nonportable pointer conversion", an error for long to a short
   pointer), pointers losing const/volatile or to different types ("suspicious pointer
   conversion", or "mixing pointers to signed and unsigned char"), long to int
   ("conversion may lose significant digits"); arrays, functions and structs as targets
   are "incompatible type". The literal 0 converts to any pointer silently. */
unsigned int far pascal STASSIGN(register unsigned int expression,unsigned int target)
{
    unsigned int oldType;
    int oldKind,oldFlags,oldBit,newFlags,newBit;
    register int kind;
    if(EXPR_W(expression,EXPR_OP)==0) return expression;
    oldType=EXPR_W(expression,EXPR_TYPE);
    if(oldType==target) return expression;
    expression=FOLD_EXPRESSION(expression);
    oldKind=EXPR_W(expression,EXPR_KIND);
    kind=TYPE_B(target,TYPE_C_KIND);
    switch(kind) {
    case TK_VOID:
        /* match: does nothing, but keeps this call apart from the one at the end */
        expression=expression;
        return CONVERT_EXPRESSION_TYPE(expression,target);
    case TK_ARRAY: case TK_FUNCTION: case TK_STRUCT:
        REPORT_INCOMPATIBLE_TYPE();
        return expression;
    case TK_NEAR_PTR: case TK_SEG_PTR: case TK_FAR_PTR: case TK_HUGE_PTR:
        expression=NARROW_FAR_POINTER(expression);
        oldKind=EXPR_W(expression,EXPR_KIND);
        oldType=EXPR_W(expression,EXPR_TYPE);
        if(EXPR_W(expression,EXPR_OP)==EOP_CONST && *((unsigned long far *)MK_FP(EXPR_POOL_SEG,expression+EXPR_LEFT))==0L &&
           (oldKind!=TK_NEAR_PTR || (kind!=TK_FAR_PTR && kind!=TK_HUGE_PTR))) {
            EXPR_W(expression,EXPR_TYPE)=target;
            EXPR_W(expression,EXPR_KIND)=kind;
            return expression;
        }
        if(EXPR_FLAGS[oldKind]&INTEGER_KIND) {
            if(kind!=TK_FAR_PTR && (oldKind==TK_LONG || oldKind==TK_ULONG)) REPORT_ERROR(MSG_NONPORTABLE_POINTER);
            else {
                REPORT_WARNING(MSG_NONPORTABLE_POINTER_375);
                /* match: does nothing, but keeps this call of REPORT_WARNING apart from the
                   others */
                expression=expression;
            }
        } else if(EXPR_FLAGS[oldKind]&POINTER_KIND) {
            oldFlags=(signed char)TYPE_B(oldType,TYPE_C_PTR_QUALS);
            newFlags=(signed char)TYPE_B(target,TYPE_C_PTR_QUALS);
            oldBit=oldFlags&1;
            newBit=newFlags&1;
            oldFlags&=2;
            newFlags&=2;
            if(newFlags<oldFlags || newBit<oldBit) REPORT_WARNING(MSG_SUSPICIOUS_POINTER);
            else if(!POINTER_TARGETS_COMPATIBLE(oldType,target,1)) {
                if(TYPE_B(TYPE_W(oldType,TYPE_C_TARGET),TYPE_C_KIND)<=TK_UCHAR && (_BX=target,_BX=TYPE_W(_BX,TYPE_C_TARGET),TYPE_B(_BX,TYPE_C_KIND))<=TK_UCHAR && POINTER_KIND_COMPATIBLE(oldType,target))
                    REPORT_WARNING(MSG_MIXING_POINTERS_SIGNED);
                else REPORT_WARNING(MSG_SUSPICIOUS_POINTER);
            }
        }
        if(EXPR_W(expression,EXPR_OP)==EOP_ADDR && oldKind==kind) {
            if(TYPE_RECORDS_COMPATIBLE(TYPE_W(oldType,TYPE_C_TARGET),(TYPE_W(target,TYPE_C_TARGET)),1)) {
                EXPR_W(expression,EXPR_TYPE)=target;
                return expression;
            }
        }
    }
    switch(oldKind) {
    case TK_LONG: case TK_ULONG:
        if(kind==TK_INT || kind==TK_UINT) REPORT_WARNING(MSG_CONVERSION_MAY_LOSE);
        break;
    case TK_NEAR_PTR: case TK_SEG_PTR: case TK_FAR_PTR: case TK_HUGE_PTR:
        if(EXPR_FLAGS[kind]&REAL_KIND) REPORT_INCOMPATIBLE_TYPE();
        if(EXPR_FLAGS[kind]&INTEGER_KIND) {
            if(oldKind==TK_FAR_PTR) {
                if(kind==TK_LONG || kind==TK_ULONG) REPORT_WARNING(MSG_NONPORTABLE_POINTER_375);
                else REPORT_ERROR(MSG_NONPORTABLE_POINTER);
            } else {
                if(kind==TK_LONG || kind==TK_ULONG) REPORT_ERROR(MSG_NONPORTABLE_POINTER);
                else REPORT_WARNING(MSG_NONPORTABLE_POINTER_375);
            }
        }
        break;
    case TK_FLOAT: case TK_DOUBLE:
        if(EXPR_FLAGS[kind]&POINTER_KIND) REPORT_INCOMPATIBLE_TYPE();
        break;
    case TK_VOID:
        REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
        break;
    case TK_STRUCT:
        REPORT_INCOMPATIBLE_TYPE();
        return expression;
    }
    return CONVERT_EXPRESSION_TYPE(expression,target);
}


/* POINTER_TARGETS_COMPATIBLE: 1 when two C pointer types have compatible kinds and
   compatible targets (void * matches anything); mode goes to TYPE_RECORDS_COMPATIBLE. */
static int near pascal POINTER_TARGETS_COMPATIBLE(register unsigned int left,register unsigned int right,int mode)
{
    if(!POINTER_KIND_COMPATIBLE(left,right)) return 0;
    if(TYPE_B(TYPE_W(left,TYPE_C_TARGET),TYPE_C_KIND)==TK_VOID || TYPE_B(TYPE_W(right,TYPE_C_TARGET),TYPE_C_KIND)==TK_VOID) return 1;
    return TYPE_RECORDS_COMPATIBLE(TYPE_W(left,TYPE_C_TARGET),TYPE_W(right,TYPE_C_TARGET),(unsigned char)mode);
}


/* POINTER_KIND_COMPATIBLE: 1 when a pointer of type right may be used as left as far as
   the pointer kinds go: anything converts to huge, far to anything but huge, _seg only
   to _seg, near only to near with the same segment mode. */
static int near pascal POINTER_KIND_COMPATIBLE(register unsigned int left,register unsigned int right)
{
    switch((int)TYPE_B(right,TYPE_C_KIND)) {
    case TK_SEG_PTR:
        if(TYPE_B(left,TYPE_C_KIND)==TK_SEG_PTR)
            return 1;
        else
            return 0;
    case TK_HUGE_PTR:
        return 1;
    case TK_FAR_PTR:
        if(TYPE_B(left,TYPE_C_KIND)==TK_HUGE_PTR) return 0;
        return 1;
    case TK_NEAR_PTR:
        if(TYPE_B(left,TYPE_C_KIND)==TK_NEAR_PTR && TYPE_B(left,TYPE_C_FUNC_FLAGS)==TYPE_B(right,TYPE_C_FUNC_FLAGS))
            return 1;
        else
            return 0;
    }
    return 0;
}


/* REPORT_INCOMPATIBLE_TYPE: reports MSG_INCOMPATIBLE_TYPE. */
static void near pascal REPORT_INCOMPATIBLE_TYPE(void)
{
    REPORT_ERROR(MSG_INCOMPATIBLE_TYPE);
}


static unsigned int near pascal ADD_HIDDEN_RETURN_ARG(unsigned int type,register unsigned int expression,unsigned int value);
static unsigned int near pascal STCVT3(unsigned char flags,unsigned int status,register unsigned int left,register unsigned int right);
extern unsigned int EXPR_POOL_SEG; extern unsigned int CODE_SEGMENT_ID; extern unsigned int DIAG_NAME_BUFFER;
extern unsigned int (far pascal *NEW_TEMPORARY_HOOK)(unsigned int);

extern void far pascal CHECK_EMIT_ARGUMENTS(unsigned int,unsigned int);
/* BUILD_FUNCTION_CALL: builds the call of "expression" (a function or pointer to
   function) with the argument list arguments. For a direct call: an intrinsic
   (SC_INTRINSIC) checks its arguments with CHECK_EMIT_ARGUMENTS; a far function outside
   the current code segment gets flag 0x100 of CSYM_FLAGS. With a prototype the
   arguments are checked and converted (STCVT3); without one they get the default
   promotions and a "call to function with no prototype" warning. A struct result that
   is not 1, 2 or 4 bytes is returned through a temporary whose address is passed as a
   hidden first argument; the call then reads (call, temp). */
static unsigned int near pascal BUILD_FUNCTION_CALL(register unsigned int expression,unsigned int arguments)
{
    unsigned int status,parameters,special=0,size,temporary;
    register unsigned int type;
    if(EXPR_W(expression,EXPR_KIND)==TK_UNDEFINED) return expression;
    type=EXPR_W(expression,EXPR_TYPE);
    if((EXPR_FLAGS[TYPE_B(type,TYPE_C_KIND)]&POINTER_KIND) && TYPE_B(TYPE_W(type,TYPE_C_TARGET),TYPE_C_KIND)==TK_FUNCTION) {
        type=TYPE_W(type,TYPE_C_TARGET);
        if(EXPR_W(expression,EXPR_OP)==EOP_ADDR && EXPR_W(EXPR_W(expression,EXPR_LEFT),EXPR_OP)==EOP_SYMBOL) {
            register unsigned int record;
            expression=EXPR_W(expression,EXPR_LEFT);
            record=EXPR_W(expression,EXPR_LEFT);
            status=CSYM_W(record,CSYM_NAME);
            if(CSYM_B(record,CSYM_CLASS)==SC_INTRINSIC) special=1;
            else if(TYPE_B(type,TYPE_C_FUNC_FLAGS)&FUNCF_FAR) {
                if(CSYM_W(record,CSYM_SEGMENT)!=CODE_SEGMENT_ID) CSYM_W(record,CSYM_FLAGS)|=256;
            }
        } else {
            expression=NEW_EXPR_NODE_HOOK(EOP_DEREF,type,expression,0);
            status=0;
        }
    } else {
        REPORT_ERROR(MSG_CALL_NONFUNCTION);
        return STCVT8();
    }
    parameters=TYPE_W(type,TYPE_C_PARAMS);
    CALL_ARGUMENT_NUMBER=1;CALL_FUNCTION_EXPR=expression;
    arguments=FOLD_EXPRESSION(arguments);
    if((TYPE_B(type,TYPE_C_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE)==0) arguments=STCVT3(TYPE_B(type,TYPE_C_FUNC_FLAGS)&FUNCF_ELLIPSIS,parameters,PROMOTE_CALL_ARGS(arguments),status);
    else if(!special) {
        arguments=PROMOTE_CALL_ARGS(arguments);
        if(EXPR_W(expression,EXPR_OP)==EOP_SYMBOL) {
            DIAG_NAME_BUFFER=0;
            REPORT_WARNING(MSG_CALL_FUNCTION_NO,NAME_TEXT_COPY(status));
        } else REPORT_WARNING(MSG_CALL_FUNCTION_NO_360);
    } else {
        arguments=FOLD_EXPRESSION(arguments);
        CHECK_EMIT_ARGUMENTS(CSYM_W(EXPR_W(expression,EXPR_LEFT),CSYM_OFFSET),arguments);
    }
    type=TYPE_W(type,TYPE_C_TARGET);
    if(TYPE_B(type,TYPE_C_KIND)==TK_ENUM) {
        if(TYPE_W(type,TYPE_C_SIZE)==1) type=MODE_HOOK(TK_CHAR);
        else type=PLAIN_INT_TYPE;
    } else if(TYPE_B(type,TYPE_C_KIND)==TK_STRUCT) {
        size=TYPE_W(type,TYPE_C_SIZE);
        if(size!=1 && size!=2 && size!=4) {
            temporary=NEW_TEMPORARY_HOOK(type);
            arguments=ADD_HIDDEN_RETURN_ARG(type,arguments,temporary);
            expression=NEW_EXPR_NODE_HOOK(EOP_CALL,PLAIN_INT_TYPE,expression,arguments);
            arguments=NEW_SYMBOL_NODE_HOOK(EOP_LOCAL,type,temporary,0,0);
            return NEW_EXPR_NODE_HOOK(EOP_COMMA,type,expression,arguments);
        }
    }
    return NEW_EXPR_NODE_HOOK(EOP_CALL,type,expression,arguments);
}


/* ADD_HIDDEN_RETURN_ARG: puts the far address of the temporary (of struct type) in
   front of the argument list (EOP_LIST cells). */
static unsigned int near pascal ADD_HIDDEN_RETURN_ARG(unsigned int type,register unsigned int arguments,unsigned int temporary)
{
    unsigned int address;
    register unsigned int cell;
    address=NEW_SYMBOL_NODE_HOOK(EOP_LOCAL,type,temporary,0,0);
    address=NEW_EXPR_NODE_HOOK(EOP_ADDR,NEW_POINTER_TYPE(type,TK_FAR_PTR,0,0,0),address,0);
    if(!arguments) arguments=address;
    else {
        if(EXPR_W(arguments,EXPR_OP)!=EOP_LIST) arguments=NEW_EXPR_NODE_HOOK(EOP_LIST,type,address,arguments);
        else {
            cell=arguments;
            while(EXPR_W(EXPR_W(cell,EXPR_LEFT),EXPR_OP)==EOP_LIST)
                cell=EXPR_W(cell,EXPR_LEFT);
            EXPR_W(cell,EXPR_LEFT)=NEW_EXPR_NODE_HOOK(EOP_LIST,type,address,EXPR_W(cell,EXPR_LEFT));
        }
    }
    return arguments;
}


static unsigned int near pascal STCVT4(unsigned char mode,unsigned int far *list,unsigned int node,unsigned int which);
/* STCVT3: checks and converts the arguments left against the parameter list status of
   the function named right (0 if called through a pointer); parameters left over give
   "too few parameters in call". flags is the function's FUNCF_ELLIPSIS bit. */
static unsigned int near pascal STCVT3(unsigned char flags,unsigned int status,register unsigned int left,register unsigned int right)
{
    left=STCVT4(flags,&status,left,right);
    if(status!=0) {
        DIAG_NAME_BUFFER=0;
        REPORT_ERROR(right!=0 ? MSG_TOO_FEW_PARAMETERS_46 : MSG_TOO_FEW_PARAMETERS,NAME_TEXT_COPY(right));
    }
    return left;
}


static int near pascal STCVT7(register unsigned int node,unsigned int type);
extern unsigned int EXPR_POOL_SEG; extern unsigned int DIAG_NAME_BUFFER;

/* STCVT4: walks the argument tree node (list cells nest through both operands) and
   pairs each argument, left to right, with the next parameter in *list: compatible
   arguments (STCVT7) are converted with STASSIGN, others give "type mismatch in
   parameter" (77..80, named or numbered by CALL_ARGUMENT_NUMBER). An argument with no
   parameter left is an "extra parameter" unless mode is FUNCF_ELLIPSIS. which is the
   function's name record, or 0. */
static unsigned int near pascal STCVT4(unsigned char mode,unsigned int far *list,register unsigned int node,unsigned int which)
{
    register unsigned int param;
    unsigned int type;
    if (node==0) return 0;
    if(EXPR_W(node,EXPR_OP)==EOP_LIST) {
        *((unsigned int far *)MK_FP(EXPR_POOL_SEG,node+EXPR_LEFT))=STCVT4(mode,list,EXPR_W(node,EXPR_LEFT),which);
        *((unsigned int far *)MK_FP(EXPR_POOL_SEG,node+EXPR_RIGHT))=STCVT4(mode,list,EXPR_W(node,EXPR_RIGHT),which);
        return node;
    }
    param=*list;
    if (param) {
        *list=CPARM_W(param,CPARM_NEXT);
        type=CPARM_W(param,CPARM_TYPE);
        if (TYPE_B(type,TYPE_C_KIND)==TK_ENUM) {
            if (TYPE_W(type,TYPE_C_SIZE)==1) type=MODE_HOOK(TK_CHAR);
            else type=PLAIN_INT_TYPE;
        }
        if (STCVT7(node,type)) {
            node=STASSIGN(node,type);
        } else {
            if (CPARM_W(param,CPARM_NAME)) {
                DIAG_NAME_BUFFER=0;
                REPORT_ERROR(which?MSG_TYPE_MISMATCH_78:MSG_TYPE_MISMATCH_80,
                    NAME_TEXT_COPY((CPARM_W(param,CPARM_NAME))),NAME_TEXT_COPY(which));
            } else {
                DIAG_NAME_BUFFER=0;
                REPORT_ERROR(which?MSG_TYPE_MISMATCH_77:MSG_TYPE_MISMATCH_79,(long)(int)CALL_ARGUMENT_NUMBER,NAME_TEXT_COPY(which));
            }
        }
        ++CALL_ARGUMENT_NUMBER;
    } else if (mode!=FUNCF_ELLIPSIS) {
        DIAG_NAME_BUFFER=0;
        REPORT_ERROR(which?MSG_EXTRA_PARAMETER_CALL_97:MSG_EXTRA_PARAMETER_CALL,NAME_TEXT_COPY(which));
    }
    return node;
}


extern unsigned int far pascal PTR_SCALE_TYPE(unsigned int);
/* STCVT5: the element size of a pointer node (or the size of a non-pointer node's type)
   as a constant of PTR_SCALE_TYPE; an unknown size is an error. */
static unsigned int near pascal STCVT5(register unsigned int node)
{
    register unsigned int converted;
    if(EXPR_FLAGS[EXPR_W(node,EXPR_KIND)]&POINTER_KIND)
        converted=SIZE_OF_TYPE_CHECKED_HOOK(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_C_TARGET));
    else
        converted=SIZE_OF_TYPE_CHECKED_HOOK(EXPR_W(node,EXPR_TYPE));
    if(converted==0) REPORT_ERROR(MSG_SIZE_TYPE_UNKNOWN_ZERO);
    return NEW_CONST_NODE_HOOK(PTR_SCALE_TYPE(node),(long)converted);
}


/* STCVT6: integral promotion of node: kinds listed in INTEGRAL_PROMOTION_KIND are
   converted to the kind given there (char/short to int); an enum gets its int or char
   type in place. */
static unsigned int near pascal STCVT6(register unsigned int node)
{
    register unsigned int kind;
    kind=EXPR_W(node,EXPR_KIND);
    if(INTEGRAL_PROMOTION_KIND[kind]!=0) {
        node=CONVERT_EXPRESSION_TYPE(node,MODE_HOOK(INTEGRAL_PROMOTION_KIND[kind]));
    } else if(kind==TK_ENUM) {
        if(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_C_TARGET)==1)
            EXPR_W(node,EXPR_TYPE)=MODE_HOOK(TK_CHAR);
        else
            EXPR_W(node,EXPR_TYPE)=PLAIN_INT_TYPE;
        EXPR_W(node,EXPR_KIND)=TYPE_B(EXPR_W(node,EXPR_TYPE),TYPE_C_KIND);
    }
    return node;
}


extern unsigned char OPTION_WINDOWS_MODE;
#define POOL_BYTE(r) (*((unsigned char far *)MK_FP(TYPE_POOL,(r))))
/* STCVT7: 1 when an argument node may be passed for a parameter of type "type" at all
   (the conversion then follows): not to arrays, functions or structs; pointers to
   non-pointers only in Windows mode for integer kinds; near and _seg pointers do not
   mix; a function pointer needs a compatible function type (mode 3); integers and
   floats convert among themselves and to enums, and the literal 0 to pointers. */
static int near pascal STCVT7(register unsigned int node,unsigned int type)
{
    int oldtype;
    register int kind;
    if(EXPR_W(node,EXPR_TYPE)==type) return 1;
    oldtype=EXPR_W(node,EXPR_KIND);
    kind=POOL_BYTE(type);
    switch(kind) {
    case TK_ARRAY: case TK_FUNCTION: case TK_STRUCT: return 0;
    }
    switch(oldtype) {
    case TK_NEAR_PTR: case TK_SEG_PTR: case TK_FAR_PTR: case TK_HUGE_PTR:
        if (!((unsigned int)EXPR_FLAGS[kind]&POINTER_KIND)) {
#ifndef TC101       /* 1.01 has no Windows mode */
            if(OPTION_WINDOWS_MODE && kind<=TK_ULONG) return 1;
#endif
            return 0;
        }
        if(oldtype==TK_SEG_PTR && kind==TK_NEAR_PTR) return 0;
        if(oldtype==TK_NEAR_PTR && kind==TK_SEG_PTR) return 0;
        if(POOL_BYTE(TYPE_W(type,TYPE_C_TARGET))==TK_FUNCTION) {
            if(!TYPE_RECORDS_COMPATIBLE(TYPE_W(type,TYPE_C_TARGET),TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_C_TARGET),3)) return 0;
        }
        break;
    case TK_CHAR: case TK_UCHAR: case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT:
    case TK_LONG: case TK_ULONG: case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE: case TK_ENUM:
        if(EXPR_W(node,EXPR_OP)==EOP_CONST && !*((long far *)MK_FP(EXPR_POOL_SEG,node+EXPR_LEFT)) &&
           (EXPR_FLAGS[kind]&POINTER_KIND)) return 1;
#ifndef TC101
        if(OPTION_WINDOWS_MODE && oldtype<=TK_ULONG && (EXPR_FLAGS[kind]&POINTER_KIND)) return 1;
#endif
        if(kind>TK_LDOUBLE && kind!=TK_ENUM)
            return 0;
        break;
    case TK_STRUCT: return 0;
    }
    return 1;
}
#undef POOL_BYTE


/* STCVT8: the error node (no operator, no type). */
unsigned int far pascal STCVT8(void)
{
    return NEW_EXPR_NODE_HOOK(0,0,0,0);
}


unsigned int far pascal STCVTA(unsigned int node,unsigned int member);
extern unsigned int far pascal LOOKUP_MEMBER(unsigned int,unsigned int,unsigned int);
/* STCVT9: member access p->name: finds the member with LOOKUP_MEMBER in the struct p
   points to (left = name, right = scope) and builds the access (STCVTA), or 0. */
static unsigned int near pascal STCVT9(register unsigned int node,unsigned int left,unsigned int right)
{
    register unsigned int result;
    result=LOOKUP_MEMBER(left,right,TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_C_TARGET));
    if(result==0) return 0;
    return STCVTA(node,result);
}


extern unsigned int (far pascal *NEW_BITFIELD_NODE_HOOK)(unsigned int,unsigned int,unsigned char,unsigned char);
/* STCVTA: builds *(member-type *)(p + offset) for the struct pointer node and member
   record (C layout read with C++ field names: MEMB_FLAGS at offset 4 is the C offset
   MEMB_C_OFFSET, MEMB_VALUE byte 6 is the bit offset MEMB_C_BIT_OFFSET). The pointer
   keeps its kind, qualifiers and base (huge becomes far); a _seg pointer plus offset
   becomes a far pointer (EOP_FAR_ADDR). A bitfield member is wrapped in a bitfield
   node. */
unsigned int far pascal STCVTA(register unsigned int node,register unsigned int member)
{
    unsigned int type, saved, kind, owner;
            owner=MEMBER_W(member,MEMB_C_TYPE);
    kind=EXPR_W(node,EXPR_KIND);
    type=EXPR_W(node,EXPR_TYPE);
    if(kind==TK_HUGE_PTR) kind=TK_FAR_PTR;
    type=NEW_POINTER_TYPE(owner,(unsigned char)kind,
        (TYPE_SC(type,TYPE_C_PTR_QUALS)),TYPE_W(type,TYPE_C_PTR_BASE),TYPE_SC(type,TYPE_C_FUNC_FLAGS));
    node=CONVERT_EXPRESSION_TYPE(node,type);
    if(MEMBER_W(member,MEMB_C_OFFSET)) {
        saved=NEW_CONST_NODE_HOOK(MODE_HOOK(TK_INT),
            ((unsigned long)MEMBER_W(member,MEMB_C_OFFSET)));
        if(kind==TK_SEG_PTR) {
            type=NEW_POINTER_TYPE(owner,TK_FAR_PTR,
                (TYPE_SC(type,TYPE_C_PTR_QUALS)),0,0);
            _AX=0x2D;
            node=NEW_EXPR_NODE_HOOK(_AX,type,node,saved);
        } else {
            _AX=8;
            node=NEW_EXPR_NODE_HOOK(_AX,type,node,saved);
        }
        node=FOLD_EXPRESSION(node);
    }
    node=TYPECHECK_OPERATOR(EOP_DEREF,node,0);
    if(MEMBER_B(member,MEMB_C_BIT_WIDTH)) {
        node=NEW_BITFIELD_NODE_HOOK(node,owner,MEMBER_B(member,MEMB_C_BIT_WIDTH),MEMBER_B(member,MEMB_C_BIT_OFFSET));
    }
    return node;
}


/* STCVTB: rejects an operand kind (floating and up) that the operator's flag mask does
   not allow, with the message from OPERAND_KIND_MESSAGE. Returns 1 after an error. */
static int near pascal STCVTB(unsigned int node,unsigned int mask)
{
    register unsigned int kind;
    kind=EXPR_W(node,EXPR_KIND);
    if((int)kind<TK_FLOAT || OPERAND_KIND_MASK[kind]==0) return 0;
    if((mask & (unsigned int)OPERAND_KIND_MASK[kind])==0) {
        REPORT_ERROR(OPERAND_KIND_MESSAGE[kind]);return 1;
    }
    return 0;
}


/* STCVTC: an array value decays to a pointer to its first element (and its symbol is
   marked "address taken", flag 0x100 of CSYM_FLAGS); a function value to a function
   pointer. */
unsigned int far pascal STCVTC(register unsigned int node)
{
    if(EXPR_W(node,EXPR_KIND)==TK_ARRAY) {
        CSYM_W(EXPR_W(node,EXPR_LEFT),CSYM_FLAGS)|=CFLAG_ADDRESS_TAKEN;
        node=DECAY_TO_POINTER_HOOK(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_TARGET),node,
                        (int)TYPE_SC(EXPR_W(node,EXPR_TYPE),TYPE_PARAMS));
    }
    if(EXPR_W(node,EXPR_KIND)==TK_FUNCTION) node=DECAY_TO_POINTER_HOOK(EXPR_W(node,EXPR_TYPE),node,0);
    return node;
}


unsigned int far pascal C_ADDRESS_OF(unsigned int type,register unsigned int node,unsigned int force);
/* C_ADDRESS_OF: builds &node, choosing the pointer modifier for PTR_TYPE_FOR_MODIFIER: force
   gives 10 (huge), a far symbol (flag 0x10 of CSYM_FLAGS) 9 (far), a local or parameter
   when DS may differ from SS and data is near gives 3 (an SS-based near pointer,
   probably). */
unsigned int far pascal C_ADDRESS_OF(unsigned int type,register unsigned int node,unsigned int force)
{
    unsigned int mode;
    mode=0;
    if(force!=0) mode=10;
    else if(EXPR_W(node,EXPR_OP)==EOP_SYMBOL &&
            (CSYM_W(EXPR_W(node,EXPR_LEFT),CSYM_FLAGS)&0x10)) mode=9;
    else if((EXPR_W(node,EXPR_OP)==EOP_LOCAL || EXPR_W(node,EXPR_OP)==6 ||
             EXPR_W(node,EXPR_OP)==EOP_ELLIPSIS) &&
            MODEL_FAR_DATA==0 && OPTION_DS_NOT_SS!=0) mode=3;
    return NEW_EXPR_NODE_HOOK(EOP_ADDR,PTR_TYPE_FOR_MODIFIER(type,(unsigned char)(EXPR_B(node,EXPR_QUAL_FLAGS)&3),0,(unsigned char)mode),node,0);
}


/* match: -y (line numbers) for this function only: it keeps the compiler from joining equal
   ends of statements. */
#pragma option -y
extern signed char KIND_INFO_TABLE[];
extern unsigned int (far pascal *EXPAND_COMPOUND_ASSIGN_HOOK)(unsigned int);
extern int far pascal IS_ADDRESSABLE_NODE(unsigned int);
extern unsigned int far pascal MIRROR_COMPARE_OP(unsigned int);
/* unit functions defined later in this overlay */
static int near pascal STBIN2(unsigned int node);
unsigned int far pascal STBIN3(unsigned int node);
static void near pascal STBIN4(int opcode,unsigned int node,int type);
static unsigned int near pascal STBIN5(unsigned int node,unsigned int type);
static int near pascal STBIN7(unsigned int type,unsigned int mask);
unsigned int far pascal APPLY_BASED_POINTER_C(unsigned int node);
/* expression nodes (EXPR_POOL_SEG), types (TYPE_POOL), statement records */
#define KIND(n) (*(int far *)MK_FP(EXPR_POOL_SEG,(n)+2))
#define FLAGS(n) EXPR_FLAGS[EXPR_W(n,EXPR_KIND)]
#define RANK(n) KIND_INFO_TABLE[EXPR_W(n,EXPR_KIND)*4]
/* TYPECHECK_OPERATOR: type-check operator op applied to left and right (right == 0 for
   a unary operator, in which case other aliases node): insert the conversions, build
   the result node with NEW_EXPR_NODE_HOOK and return it; on an error return STCVT8(),
   the error node. TYPECHECK_OP_FLAGS[op] holds per-operator flag bits. The op meanings
   in the case comments below are inferred from the code. match: some cases end in
   `return result;`, others in `break;`, which reaches the same: the choice decides
   which ends the compiler joins. `goto general` jumps to the shared tail that applies
   the usual arithmetic conversions (the default case). */
unsigned int far pascal TYPECHECK_OPERATOR(int op,unsigned int left,unsigned int right)
{
    register unsigned int node;
    register unsigned int other;
    unsigned int result,type,pointer_type,mask;
    int conversion;
    node=left;
    other=right;
    if(EXPR_W(node,EXPR_KIND)==TK_UNDEFINED)
        return node;
    else if(other && EXPR_W(other,EXPR_KIND)==TK_UNDEFINED) return other;
    if(other==0) other=node;
    result=node;
    if(op<EOP_ADD || op>EOP_BITFIELD) mask=0;
    else mask=TYPECHECK_OP_FLAGS[op];
    if(mask&0x8000) {
        if(!IS_ADDRESSABLE_EXPR(node)) {
            REPORT_ERROR(MSG_LVALUE_REQUIRED);
            return STCVT8();
        }
        if((EXPR_W(node,EXPR_QUAL_FLAGS)&1) || ((EXPR_W(node,EXPR_KIND)==TK_STRUCT || EXPR_W(node,EXPR_KIND)==TK_UNION) && STBIN7(EXPR_W(node,EXPR_TYPE),1))) {
            REPORT_ERROR(MSG_CANNOT_MODIFY_CONST);
            return STCVT8();
        }
    }
    if((FLAGS(node)&POINTER_KIND) || (FLAGS(other)&POINTER_KIND)) mask&=0xFFEF;
    if(STCVTB(node,mask) || STCVTB(other,mask)) return STCVT8();
    switch(op) {
    case EOP_DEREF:    /* unary * */
        if(!(FLAGS(node)&POINTER_KIND)) {
            REPORT_ERROR(MSG_INVALID_INDIRECTION);
            return STCVT8();
        }
        pointer_type=EXPR_W(node,EXPR_TYPE);
        if(TYPE_W(pointer_type,TYPE_C_PTR_BASE)) {
            node=APPLY_BASED_POINTER_C(node);
            pointer_type=EXPR_W(node,EXPR_TYPE);
        }
        type=TYPE_W(pointer_type,TYPE_C_TARGET);
        if(TYPE_B(type,TYPE_C_KIND)==TK_VOID) {
            REPORT_ERROR(MSG_NOT_ALLOWED_TYPE);
            return STCVT8();
        } else if(TYPE_B(type,TYPE_C_KIND)==TK_ARRAY) {
            node=NEW_EXPR_NODE_HOOK(EOP_DEREF,type,node,0);
            EXPR_W(node,EXPR_QUAL_FLAGS)=TYPE_SC(pointer_type,TYPE_C_PTR_QUALS);
            result=NEW_EXPR_NODE_HOOK(EOP_ADDR,NEW_POINTER_TYPE(TYPE_W(type,TYPE_TARGET),TYPE_B(pointer_type,TYPE_C_KIND),TYPE_SC(pointer_type,TYPE_C_PTR_QUALS),TYPE_W(pointer_type,TYPE_C_PTR_BASE),TYPE_SC(pointer_type,TYPE_C_FUNC_FLAGS)),node,0);
        } else if(TYPE_B(type,TYPE_C_KIND)==TK_FUNCTION) {
            node=NEW_EXPR_NODE_HOOK(EOP_DEREF,type,node,0);
            EXPR_W(node,EXPR_QUAL_FLAGS)=TYPE_SC(pointer_type,TYPE_C_PTR_QUALS);
            result=NEW_EXPR_NODE_HOOK(EOP_ADDR,pointer_type,node,0);
        } else {
            if(EXPR_W(node,EXPR_OP)==EOP_ADDR && IS_ADDRESSABLE_NODE(EXPR_W(node,EXPR_LEFT))) {
                node=EXPR_W(node,EXPR_LEFT);
                EXPR_W(node,EXPR_TYPE)=type;
                EXPR_W(node,EXPR_KIND)=TYPE_B(type,TYPE_C_KIND);
#ifdef TC101
                EXPR_W(node,EXPR_QUAL_FLAGS)=EXPR_W(node,EXPR_QUAL_FLAGS)&0xFFFC;
#else
                EXPR_W(node,EXPR_QUAL_FLAGS)&=0xFFFC;
#endif
                EXPR_W(node,EXPR_QUAL_FLAGS)|=TYPE_SC(pointer_type,TYPE_C_PTR_QUALS);
                return node;
            }
            result=NEW_EXPR_NODE_HOOK(op,type,node,0);
            EXPR_W(result,EXPR_QUAL_FLAGS)=TYPE_SC(pointer_type,TYPE_C_PTR_QUALS);
        }
        return result;
    case EOP_ADDR:    /* inferred: unary & */
        if(EXPR_W(node,EXPR_OP)==EOP_ADDR) {
            if(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_C_TARGET)!=EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_TYPE)) {
                type=EXPR_W(node,EXPR_TYPE);
                EXPR_W(node,EXPR_TYPE)=NEW_POINTER_TYPE(EXPR_W(EXPR_W(node,EXPR_LEFT),EXPR_TYPE),EXPR_B(node,EXPR_KIND),TYPE_SC(type,TYPE_C_PTR_QUALS),TYPE_W(type,TYPE_C_PTR_BASE),TYPE_SC(type,TYPE_C_FUNC_FLAGS));
                return node;
            }
            REPORT_WARNING(MSG_SUPERFLUOUS_FUNCTION);
            return node;
        } else if(STBIN2(node) || EXPR_W(node,EXPR_OP)==EOP_BITFIELD || !IS_ADDRESSABLE_EXPR(node)) {
            REPORT_ERROR(MSG_MUST_TAKE_ADDRESS);
            return STCVT8();
        } else if(EXPR_W(node,EXPR_OP)==EOP_DEREF) {
            result=EXPR_W(node,EXPR_LEFT);
            type=EXPR_W(result,EXPR_TYPE);
            type=NEW_POINTER_TYPE(EXPR_W(node,EXPR_TYPE),EXPR_B(result,EXPR_KIND),TYPE_SC(type,TYPE_C_PTR_QUALS),TYPE_W(type,TYPE_C_PTR_BASE),TYPE_SC(type,TYPE_C_FUNC_FLAGS));
            EXPR_W(result,EXPR_TYPE)=type;
            EXPR_W(result,EXPR_KIND)=TYPE_B(type,TYPE_C_KIND);
            return result;
        } else if(EXPR_W(node,EXPR_OP)==EOP_QUESTION) {
            unsigned int list,address;
            list=EXPR_W(node,EXPR_RIGHT);
            address=EXPR_W(list,EXPR_LEFT)=TYPECHECK_OPERATOR(EOP_ADDR,EXPR_W(list,EXPR_LEFT),0);
            EXPR_W(list,EXPR_RIGHT)=TYPECHECK_OPERATOR(EOP_ADDR,EXPR_W(list,EXPR_RIGHT),0);
            EXPR_W(node,EXPR_KIND)=EXPR_W(list,EXPR_KIND)=EXPR_W(address,EXPR_KIND);
            EXPR_W(node,EXPR_TYPE)=EXPR_W(list,EXPR_TYPE)=EXPR_W(address,EXPR_TYPE);
            return node;
        } else {
            if(EXPR_W(node,EXPR_OP)==EOP_SYMBOL || EXPR_W(node,EXPR_OP)==EOP_LOCAL) CSYM_W(EXPR_W(node,EXPR_LEFT),CSYM_FLAGS)|=CFLAG_ADDRESS_TAKEN;
            return DECAY_TO_POINTER_HOOK(EXPR_W(node,EXPR_TYPE),node,0);
        }
    case EOP_NOT:    /* ! gives an int; - and ~ follow */
        node=STCVT6(node);
        return NEW_EXPR_NODE_HOOK(EOP_NOT,PLAIN_INT_TYPE,node,0);
    case EOP_NEG:
    case EOP_COMPL:
        node=STCVT6(node);
        return NEW_EXPR_NODE_HOOK(op,EXPR_W(node,EXPR_TYPE),node,0);
    case EOP_POSTINC:    /* postfix ++ / -- (EOP_POSTINC/EOP_POSTDEC); prefix ++x is built as x += 1 */
    case EOP_POSTDEC:
        if(FLAGS(node)&POINTER_KIND)
            result=STCVT5(node);
        else
            result=STASSIGN(NEW_CONST_NODE_HOOK(PLAIN_INT_TYPE,1L),EXPR_W(node,EXPR_TYPE));
        return NEW_EXPR_NODE_HOOK(op,EXPR_W(node,EXPR_TYPE),node,result);
    case EOP_ADD:       /* inferred: binary + */
        if(FLAGS(node)&POINTER_KIND) {
            type=EXPR_W(node,EXPR_TYPE);
            if(EXPR_W(node,EXPR_KIND)==TK_SEG_PTR) {
                if(EXPR_W(other,EXPR_KIND)==TK_SEG_PTR || EXPR_W(other,EXPR_KIND)==TK_FAR_PTR) {
                    REPORT_ERROR(MSG_INVALID_POINTER);
                    return STCVT8();
                }
                if(EXPR_W(other,EXPR_KIND)!=TK_NEAR_PTR) other=SCALE_INDEX(other,node);
                else if(TYPE_B(TYPE_W(type,TYPE_C_TARGET),TYPE_C_KIND)!=TK_VOID && TYPE_B(TYPE_W(EXPR_W(other,EXPR_TYPE),TYPE_C_TARGET),TYPE_C_KIND)!=TK_VOID
                        && !TYPE_RECORDS_COMPATIBLE(TYPE_W(type,TYPE_C_TARGET),TYPE_W(EXPR_W(other,EXPR_TYPE),TYPE_C_TARGET),0)) {
                    REPORT_ERROR(MSG_ILLEGAL_USE_POINTER);
                    return STCVT8();
                }
                if(TYPE_B(TYPE_W(type,TYPE_C_TARGET),TYPE_C_KIND)==TK_VOID) type=EXPR_W(other,EXPR_TYPE);
                return NEW_EXPR_NODE_HOOK(EOP_FAR_ADDR,NEW_POINTER_TYPE(TYPE_W(type,TYPE_C_TARGET),TK_FAR_PTR,0,0,0),node,other);
            } else if(EXPR_W(other,EXPR_KIND)==TK_SEG_PTR) {
                if(EXPR_W(node,EXPR_KIND)==TK_FAR_PTR) {
                    REPORT_ERROR(MSG_INVALID_POINTER);
                    return STCVT8();
                } else if(TYPE_B(TYPE_W(type,TYPE_C_TARGET),TYPE_C_KIND)!=TK_VOID && TYPE_B(TYPE_W(EXPR_W(other,EXPR_TYPE),TYPE_C_TARGET),TYPE_C_KIND)!=TK_VOID
                        && !TYPE_RECORDS_COMPATIBLE(TYPE_W(type,TYPE_C_TARGET),TYPE_W(EXPR_W(other,EXPR_TYPE),TYPE_C_TARGET),0)) {
                    REPORT_ERROR(MSG_ILLEGAL_USE_POINTER);
                    return STCVT8();
                }
                if(TYPE_B(TYPE_W(type,TYPE_C_TARGET),TYPE_C_KIND)==TK_VOID) type=EXPR_W(other,EXPR_TYPE);
                return NEW_EXPR_NODE_HOOK(EOP_FAR_ADDR,NEW_POINTER_TYPE(TYPE_W(type,TYPE_C_TARGET),TK_FAR_PTR,0,0,0),other,node);
            } else if(FLAGS(other)&POINTER_KIND) {
                REPORT_ERROR(MSG_INVALID_POINTER);
                return STCVT8();
            }
            other=SCALE_INDEX(other,node);
            result=NEW_EXPR_NODE_HOOK(EOP_ADD,type,node,other);
        } else if(FLAGS(other)&POINTER_KIND) {
            if(EXPR_W(other,EXPR_KIND)==TK_SEG_PTR) {
                node=SCALE_INDEX(node,other);
                return NEW_EXPR_NODE_HOOK(EOP_FAR_ADDR,NEW_POINTER_TYPE(TYPE_W(EXPR_W(other,EXPR_TYPE),TYPE_C_TARGET),TK_FAR_PTR,0,0,0),other,node);
            }
            node=SCALE_INDEX(node,other);
            result=NEW_EXPR_NODE_HOOK(EOP_ADD,EXPR_W(other,EXPR_TYPE),other,node);
        } else
            break;
        return result;
    case EOP_ADD_ASSIGN:    /* inferred: += */
        if(FLAGS(node)&POINTER_KIND) {
            if(FLAGS(other)&POINTER_KIND) {
                REPORT_ERROR(MSG_INVALID_POINTER);
                return STCVT8();
            }
            other=SCALE_INDEX(other,node);
            return NEW_EXPR_NODE_HOOK(op,EXPR_W(node,EXPR_TYPE),node,other);
        } else if(FLAGS(other)&POINTER_KIND) {
            REPORT_ERROR(MSG_ILLEGAL_USE_POINTER);
            return STCVT8();
        } else
            break;
    case EOP_SUB:       /* - and -= */
    case EOP_SUB_ASSIGN:
        if(FLAGS(node)&POINTER_KIND) {
            if(FLAGS(other)&POINTER_KIND) {
                unsigned int common,scale;
                if(op==EOP_SUB_ASSIGN) {
                    REPORT_ERROR(MSG_ILLEGAL_POINTER);
                    return STCVT8();
                }
                other=STASSIGN(other,EXPR_W(node,EXPR_TYPE));
                scale=STCVT5(node);
                type=MODE_HOOK((EXPR_W(other,EXPR_KIND)==TK_FAR_PTR || EXPR_W(other,EXPR_KIND)==TK_HUGE_PTR) ? 7 : 5);
                if(TYPE_B(type,TYPE_C_KIND)==TK_LONG && EXPR_W(other,EXPR_KIND)==TK_FAR_PTR) {
                    common=MODE_HOOK(TK_UINT);
                    node=CONVERT_EXPRESSION_TYPE(node,common);
                    other=CONVERT_EXPRESSION_TYPE(other,common);
                }
                result=NEW_EXPR_NODE_HOOK(EOP_PTR_DIFF,type,node,other);
                scale=CONVERT_EXPRESSION_TYPE(scale,type);
                result=NEW_EXPR_NODE_HOOK(EOP_DIV,EXPR_W(result,EXPR_TYPE),result,scale);
            } else {
                other=SCALE_INDEX(other,node);
                result=NEW_EXPR_NODE_HOOK(op,EXPR_W(node,EXPR_TYPE),node,other);
            }
        } else if(FLAGS(other)&POINTER_KIND) {
            REPORT_ERROR(MSG_ILLEGAL_POINTER);
            return STCVT8();
        } else
            break;
        return result;
    case EOP_QUESTION:    /* ?: (other is the EOP_COLON node) */
        if(EXPR_W(node,EXPR_OP)!=EOP_CONST) node=STBIN3(node);
        if(EXPR_W(other,EXPR_OP)!=EOP_COLON) REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
        result=NEW_EXPR_NODE_HOOK(EOP_QUESTION,EXPR_W(other,EXPR_TYPE),node,other);
        return result;
    case EOP_ASSIGN:    /* = (EOP_ASSIGN): struct assignment is checked here, other types take the general path */
        if(EXPR_W(node,EXPR_KIND)==TK_STRUCT || EXPR_W(other,EXPR_KIND)==TK_STRUCT) {
            if(!TYPE_RECORDS_COMPATIBLE(EXPR_W(node,EXPR_TYPE),EXPR_W(other,EXPR_TYPE),1)) {
                REPORT_ERROR(MSG_ILLEGAL_STRUCTURE);
                return STCVT8();
            }
            result=NEW_EXPR_NODE_HOOK(EOP_ASSIGN,EXPR_W(node,EXPR_TYPE),node,other);
            return result;
        }
        break;
    case EOP_EQ:    /* inferred: relational and equality operators */
    case EOP_NE:
    case EOP_GT:
    case EOP_LT:
    case EOP_GE:
    case EOP_LE:
        if(!(FLAGS(node)&POINTER_KIND) && !(FLAGS(other)&POINTER_KIND)) {
            node=FOLD_EXPRESSION(node);
            other=FOLD_EXPRESSION(other);
            if(EXPR_W(other,EXPR_OP)!=EOP_CONST) /* bug (seen by running): this is the operator of the left operand (result
               still holds left here), not op: C code gets no warning for `u >= 0` with an unsigned char u, and one for
               `(a <= b) == 32767`. C++ code gets the first (SIMPLIFY.C). */
            STBIN4(MIRROR_COMPARE_OP(EXPR_W(result,EXPR_OP)),node,EXPR_W(other,EXPR_KIND));
            else if(EXPR_W(node,EXPR_OP)!=EOP_CONST) STBIN4(EXPR_W(result,EXPR_OP),other,EXPR_W(node,EXPR_KIND));
        }
        if((FLAGS(node)&POINTER_KIND) && (FLAGS(other)&POINTER_KIND)) {
            if(EXPR_W(other,EXPR_KIND)==TK_FAR_PTR && EXPR_W(node,EXPR_KIND)!=TK_FAR_PTR)
                node=STBIN5(node,EXPR_W(other,EXPR_TYPE));
            else
                other=STBIN5(other,EXPR_W(node,EXPR_TYPE));
        }
        break;
    case EOP_ANDAND:    /* && and || */
    case EOP_OROR:
        node=STBIN3(node);
        other=STBIN3(other);
        return NEW_EXPR_NODE_HOOK(op,PLAIN_INT_TYPE,node,other);
    case EOP_COLON:    /* the : of ?: takes the general path */
        break;
    }
    if(mask&0x2000) {
        other=STCVT6(other);
        node=STCVT6(node);
    }
    conversion=mask&3;
    if(conversion==3) {
        other=CONVERT_EXPRESSION_TYPE(other,MODE_HOOK(TK_UCHAR));
    } else {
        if(conversion==1) {
            unsigned int child;
#ifdef TC101       /* 1.01 does this for every compound operator, and compares the kinds */
            if(op!=EOP_ASSIGN && KIND(other)>KIND(node)) {
#else
            if(op>=EOP_ADD_ASSIGN && op<=EOP_MOD_ASSIGN && RANK(other)>RANK(node)) {
#endif
                result=NEW_EXPR_NODE_HOOK(op,EXPR_W(other,EXPR_TYPE),node,other);
                result=EXPAND_COMPOUND_ASSIGN_HOOK(result);
                child=EXPR_W(result,EXPR_RIGHT);
                EXPR_W(child,EXPR_LEFT)=STASSIGN(EXPR_W(child,EXPR_LEFT),EXPR_W(other,EXPR_TYPE));
                EXPR_W(result,EXPR_RIGHT)=STASSIGN(child,EXPR_W(node,EXPR_TYPE));
                EXPR_W(result,EXPR_KIND)=EXPR_W(node,EXPR_KIND);
                EXPR_W(result,EXPR_TYPE)=EXPR_W(node,EXPR_TYPE);
                return result;
            } else
                other=STASSIGN(other,EXPR_W(node,EXPR_TYPE));
        } else if(conversion==2) {
            other=STASSIGN(other,MODE_HOOK(TK_UCHAR));
        } else if((FLAGS(node)&POINTER_KIND) && EXPR_W(other,EXPR_OP)==EOP_CONST && EXPR_L(other,EXPR_VALUE)==0) {
            other=CONVERT_EXPRESSION_TYPE(other,EXPR_W(node,EXPR_TYPE));
        } else if((FLAGS(other)&POINTER_KIND) && EXPR_W(node,EXPR_OP)==EOP_CONST && EXPR_L(node,EXPR_VALUE)==0) {
            node=CONVERT_EXPRESSION_TYPE(node,EXPR_W(other,EXPR_TYPE));
        } else if(KIND(other)<KIND(node)) {
            other=STASSIGN(other,EXPR_W(node,EXPR_TYPE));
        }
        if(!(mask&4) && KIND(node)<KIND(other)) node=STASSIGN(node,EXPR_W(other,EXPR_TYPE));
    }
    if(mask&8)
        type=PLAIN_INT_TYPE;
    else
        type=EXPR_W(node,EXPR_TYPE);
    result=NEW_EXPR_NODE_HOOK(op,type,node,other);
    return result;
}
#undef KIND
#undef FLAGS
#undef RANK
#pragma option -y-

/* STBIN2: 1 for a register variable (an EOP_LOCAL whose symbol has flag 8, or an
   EOP_REGISTER), whose address cannot be taken. */
static int near pascal STBIN2(register unsigned int node)
{
    if(EXPR_W(node,EXPR_OP)==EOP_LOCAL)
        return CSYM_W(EXPR_W(node,EXPR_LEFT),CSYM_FLAGS)&8;
    else if(EXPR_W(node,EXPR_OP)==EOP_REGISTER)
        return 1;
    else
        return 0;
}


/* STBIN3: a condition operand: comparisons, && || and ! are used as they are; anything
   else becomes (x != 0). An assignment used as a condition gets "possibly incorrect
   assignment". */
unsigned int far pascal STBIN3(unsigned int node)
{
    if(EXPR_W(node,EXPR_OP)==EOP_ASSIGN) REPORT_WARNING(MSG_POSSIBLY_INCORRECT);
    if((EXPR_I(node,EXPR_OP)>=EOP_EQ && EXPR_I(node,EXPR_OP)<=EOP_LE) ||
        EXPR_W(node,EXPR_OP)==EOP_ANDAND || EXPR_W(node,EXPR_OP)==EOP_OROR || EXPR_W(node,EXPR_OP)==EOP_NOT)
        return node;
    return TYPECHECK_OPERATOR(EOP_NE,node,NEW_CONST_NODE_HOOK(PLAIN_INT_TYPE,0L));
}


struct Range { long minimum,maximum; };
extern struct Range TYPE_RANGE_TABLE[];
extern long (far pascal *TOKEN_CONVERT)(long,int);
#define L(r) (*((long far *)MK_FP(EXPR_POOL_SEG,(r)+10)))
/* STBIN4: for a comparison of a variable with the constant node, warns "constant out of
   range in comparison" when the constant cannot be a value of the variable's integer
   kind "type" (or the comparison is always true or false at the range ends); otherwise
   the constant is given that kind so the comparison can be done in it. */
static void near pascal STBIN4(int opcode,register unsigned int node,int type)
{
    if(EXPR_W(node,EXPR_OP)!=EOP_CONST || type>=7)
        return;
    if (EXPR_FLAGS[type]&UNSIGNED_KIND) {
        if ((unsigned long)L(node)>(unsigned long)TYPE_RANGE_TABLE[type].maximum) { REPORT_WARNING(MSG_CONSTANT_OUT_RANGE); return; }
        if (opcode==EOP_GE) {
            if (L(node)==0L) { REPORT_WARNING(MSG_CONSTANT_OUT_RANGE); return; }
        }
        if (opcode==EOP_LE) {
            if ((unsigned long)L(node)==(unsigned long)TYPE_RANGE_TABLE[type].maximum) { REPORT_WARNING(MSG_CONSTANT_OUT_RANGE); return; }
        }
    } else {
        if (L(node)<TYPE_RANGE_TABLE[type].minimum ||
            L(node)>TYPE_RANGE_TABLE[type].maximum) { REPORT_WARNING(MSG_CONSTANT_OUT_RANGE); return; }
        if (opcode==EOP_GE) {
            if (L(node)==TYPE_RANGE_TABLE[type].minimum) { REPORT_WARNING(MSG_CONSTANT_OUT_RANGE); return; }
        }
        if (opcode==EOP_LE) {
            if (L(node)==TYPE_RANGE_TABLE[type].maximum) { REPORT_WARNING(MSG_CONSTANT_OUT_RANGE); return; }
        }
    }
    L(node)=TOKEN_CONVERT(L(node),type);
    EXPR_W(node,EXPR_KIND)=type;
}
#undef L


#define KIND(t) (*((unsigned char far *)MK_FP(TYPE_POOL,*((unsigned int far *)MK_FP(TYPE_POOL,(t)+TYPE_C_TARGET)))))
/* STBIN5: converts the pointer node to the pointer type "type" for a comparison,
   warning when the targets are not compatible. */
static unsigned int near pascal STBIN5(unsigned int node,register unsigned int type)
{
    register unsigned int left;
    left=*((unsigned int far *)MK_FP(EXPR_POOL_SEG,node+EXPR_TYPE));
    if(!POINTER_TARGETS_COMPATIBLE(left,type,3))
        if(KIND(left)<=TK_UCHAR && KIND(type)<=TK_UCHAR && POINTER_KIND_COMPATIBLE(left,type))
            REPORT_WARNING(MSG_MIXING_POINTERS_SIGNED);
        else
            REPORT_WARNING(MSG_SUSPICIOUS_POINTER);
    return CONVERT_EXPRESSION_TYPE(node,type);
}
#undef KIND


/* IS_ADDRESSABLE_EXPR: 1 when node is an lvalue: a symbol leaf, *p or a bitfield (not of
   array type), or a ?: of struct type whose arms are both lvalues. */
int far pascal IS_ADDRESSABLE_EXPR(register unsigned int node)
{
    register unsigned int operand;
    switch((int)EXPR_W(node,EXPR_OP)) {
    case EOP_QUESTION:
        if(EXPR_W(node,EXPR_KIND)!=TK_STRUCT) return 0;
        operand=EXPR_W(node,EXPR_RIGHT);
        return IS_ADDRESSABLE_EXPR(EXPR_W(operand,EXPR_LEFT)) && IS_ADDRESSABLE_EXPR(EXPR_W(operand,EXPR_RIGHT));
    case EOP_SYMBOL:case EOP_REGISTER:case EOP_LOCAL:case 6:case EOP_ELLIPSIS:case EOP_DEREF:case EOP_BITFIELD:
        if(EXPR_W(node,EXPR_KIND)==TK_ARRAY) return 0;
        return 1;
    default:
        return 0;
    }
}

#ifdef IDE
#pragma option -rd      /* from here on only variables declared register are in registers */
#endif

/* STBIN7: 1 when a member of the struct type has a flag in mask (MEMB_C_FLAGS; 1 is
   probably "const"). */
static int near pascal STBIN7(unsigned int type,unsigned int mask)
{
    register unsigned int member;

    member=TYPE_W(type,TYPE_C_PARAMS);
    while(member!=0) {
        if(mask & (unsigned int)MEMBER_B(member,MEMB_C_FLAGS)) return 1;
        member=MEMBER_W(member,MEMB_NEXT);
    }
    return 0;
}


struct Token { unsigned char bytes[19]; };
extern void far pascal BCC_INPUT_STRING_PTR(unsigned int,unsigned int);
extern void far pascal POP_INPUT_CONTEXT(unsigned int);
#define TOKEN_WORD (*((unsigned int near *)&TOKEN_TYPE))
/* APPLY_BASED_POINTER_C: C-mode version of APPLY_BASED_POINTER (expr/CONVERT.C): parses
   the based pointer's base text (from the POOL_HASH pool) and returns base + pointer;
   on a syntax error the node is returned unchanged. */
unsigned int far pascal APPLY_BASED_POINTER_C(register unsigned int node)
{
    register unsigned int base;
    struct Token saved;
    saved=*(struct Token near *)&TOKEN_TYPE;
    BCC_INPUT_STRING_PTR((unsigned)&POOL_HASH,(TYPE_W(EXPR_W(node,EXPR_TYPE),TYPE_C_PTR_BASE)));
    _AX=TOKEN_PUSHED_BACK ? (TOKEN_PUSHED_BACK=0,TOKEN_WORD) : LEX_NEXT_TOKEN();
    base=PARSE_EXPRESSION(0,0);
    if (base==0) return node;
    if (TOKEN_WORD!=TOK_SEMICOLON) {
        REPORT_AND_SKIP(MSG_EXPRESSION_SYNTAX,(char far *)0);
        return node;
    }
    POP_INPUT_CONTEXT(1);
    *(struct Token near *)&TOKEN_TYPE=saved;
    return TYPECHECK_OPERATOR(EOP_ADD,base,node);
}
#undef TOKEN_WORD


int far pascal STBIN9(register unsigned int node);
/* STBIN9: 1 for a symbol leaf without bit 4 in EXPR_QUAL_FLAGS. FAR_POINTER_NARROW_MASK
   (expr/CONSTFLD.C) treats a leaf with bit 4 set as having a known segment, so bit 4
   probably marks a variable in the default data group. */
int far pascal STBIN9(register unsigned int node)
{
    if(EXPR_W(node,EXPR_OP)==EOP_SYMBOL && !(EXPR_W(node,EXPR_QUAL_FLAGS)&4))
        return 1;
    return 0;
}


int far pascal C_IS_STRING_LITERAL(unsigned int value);
/* C_IS_STRING_LITERAL: 1 when symbol is the string literal symbol C_STRING_LITERAL_SYMBOL. */
int far pascal C_IS_STRING_LITERAL(unsigned int symbol)
{
    return symbol==C_STRING_LITERAL_SYMBOL;
}
