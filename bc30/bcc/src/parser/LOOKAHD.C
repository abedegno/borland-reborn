/* in BCC: 45 at 0000 */
/* in the IDE: 174 at 0000 */
/* LOOKAHD.C: reading ahead to see whether a declaration comes or an expression. In C++ "T (x);" and "(T)(x)" can be either. The functions
   read on and say whether the tokens have the form of a declaration; the tokens are recorded, and then read again. */
#include "TREES.H"
#include "CPP.H"
#include "TOKEN.H"
#include "DECL.H"
#include "INPUT.H"
#include "CLASSES.H"

int far pascal PEEK_TOKEN(void);
int far pascal PEEK_KIND(void);

/* what SCAN_DECLARATOR accepts */
#define NAME_NEEDED     1               /* a statement */
#define NAME_ALLOWED    0               /* a parameter */
#define NO_NAME         -1              /* a cast */

/* Goes behind the sign CLOSING; OPENING is the present token. USES: TU_..., what may stand between them. */
static int near pascal SKIP_BALANCED_TOKENS(int uses, int opening, int closing)
{
    unsigned depth;
    depth = 1;
    for (;;) {
        if (NEXT_TOKEN() == closing) {
            if (!--depth) {
                NEXT_TOKEN();
                return 1;
            }
            continue;
        }
        if (TOKEN.kind == opening) {
            depth++;
            continue;
        }
        if (!TOKEN.kind) break;
        if (!(uses & TOKEN_USES[TOKEN.kind])) break;
    }
    return 0;
}

/* goes behind the words for a type; 0: it is not a declaration */
int far pascal SCAN_TYPE_SPECIFIERS(void)
{
    int has_type, next;
    SYMBOL symbol;
    has_type = 0;
    for (;; NEXT_TOKEN()) {
        if (TOKEN_FLAGS[TOKEN.kind] & TF_BASIC_TYPE) has_type = 1;
        else if (TOKEN_FLAGS[TOKEN.kind] & (TF_QUALIFIER | TF_STORAGE | TF_TYPE)) {
            if (TOKEN.kind == TOK_STRUCT || TOKEN.kind == TOK_UNION || TOKEN.kind == TOK_CLASS || TOKEN.kind == TOK_ENUM) {
                if (has_type) return 1;
                has_type = 1;
                if (NEXT_TOKEN() == TOK_IDENT) {
                    if (PEEK_TOKEN() == TOK_LBRACE) {
                        NEXT_TOKEN();
                        return SKIP_BALANCED_TOKENS(TU_ANY, TOK_LBRACE, TOK_RBRACE);
                    }
                }
                else return 0;
            }
        }
        else if (TOKEN.kind == TOK_IDENT || TOKEN.kind == TOK_QUALIFIED_IDENT) {
            if (has_type) return 1;
            next = PEEK_TOKEN();
            if (TOKEN.kind == TOK_QUALIFIED_IDENT || next == TOK_SCOPE || next == TOK_LT) {
                PARSE_QUALIFIED_NAME(0);
                if (TOKEN.value.qualified.kind != TOK_IDENT) return 1;
                symbol = TOKEN.value.qualified.symbol;
                if (!symbol || symbol->storage != SC_TAG && symbol->storage != SC_TYPEDEF) return 0;
            }
            has_type = 1;
        }
        else break;
    }
    return 1;
}

static int near pascal SCAN_PARAMETER_LIST(void);

/* goes behind a declarator; 0: it is none */
int far pascal SCAN_DECLARATOR(int name)
{
    int has_name, is_nested, next;
    if (TOKEN.kind == TOK_IDENT && PEEK_TOKEN() == TOK_SCOPE) {
        NEXT_TOKEN();
        NEXT_TOKEN();
    }
    while (TOKEN_FLAGS[TOKEN.kind] & TF_MODIFIER) NEXT_TOKEN();
    while (TOKEN.kind == TOK_STAR || TOKEN.kind == TOK_AMPERSAND) {
        NEXT_TOKEN();
        while (TOKEN_FLAGS[TOKEN.kind] & TF_MODIFIER || TOKEN.kind == TOK_CONST || TOKEN.kind == TOK_VOLATILE) NEXT_TOKEN();
    }
    has_name = TOKEN.kind == TOK_IDENT;
    is_nested = 0;
    if (has_name) NEXT_TOKEN();
    else if (TOKEN.kind == TOK_LPAREN) {
        next = PEEK_KIND();
        if (next == TOK_IDENT || TOKEN_USES[next] & TU_DECLARATOR) {
            NEXT_TOKEN();
            if (TOKEN.kind == TOK_IDENT && PEEK_TOKEN() == TOK_SCOPE) {
                NEXT_TOKEN();
                NEXT_TOKEN();
            }
            if (TOKEN.kind == TOK_IDENT) return 0;
            is_nested = 1;
            if (!SCAN_DECLARATOR(name)) return 0;
            if (TOKEN.kind != TOK_RPAREN) return 0;
            NEXT_TOKEN();
        }
    }
    while (TOKEN.kind == TOK_LBRACKET || TOKEN.kind == TOK_LPAREN) {
        if (has_name || is_nested || name <= 0) {
            if (TOKEN.kind == TOK_LBRACKET) {
                if (!SKIP_BALANCED_TOKENS(TU_EXPRESSION, TOK_LBRACKET, TOK_RBRACKET)) return 0;
            }
            else if (name > 0) {
                if (!SKIP_BALANCED_TOKENS(TU_EXPRESSION | TU_DECLARATION, TOK_LPAREN, TOK_RPAREN)) return 0;
            }
            else if (has_name || is_nested || name != 0) {
                if (!SCAN_PARAMETER_LIST()) return 0;
                NEXT_TOKEN();
                while (TOKEN.kind == TOK_CONST || TOKEN.kind == TOK_VOLATILE) NEXT_TOKEN();
            }
            else return 0;
        }
        else return 0;
    }
    if (name > 0) return has_name || is_nested;
    if (name < 0) return !has_name;
    return 1;
}

/* from the ( to the ) */
static int near pascal SCAN_PARAMETER_LIST(void)
{
    NEXT_TOKEN();
    while (TOKEN_IS_TYPE_START(TOKEN.kind)) {
        if (!SCAN_TYPE_SPECIFIERS()) return 0;
        if (!SCAN_DECLARATOR(NAME_ALLOWED)) return 0;
        if (TOKEN.kind == TOK_ASSIGN) {
            NEXT_TOKEN();
            while (TOKEN_USES[TOKEN.kind] & TU_EXPRESSION && TOKEN.kind != TOK_RPAREN && TOKEN.kind != TOK_COMMA) {
                if (TOKEN.kind == TOK_LPAREN) {
                    if (!SKIP_BALANCED_TOKENS(TU_EXPRESSION, TOK_LPAREN, TOK_RPAREN)) return 0;
                }
                else NEXT_TOKEN();
            }
        }
        if (TOKEN.kind == TOK_COMMA) NEXT_TOKEN();
        else if (TOKEN.kind != TOK_RPAREN && TOKEN.kind != TOK_ELLIPSIS) return 0;
    }
    if (TOKEN.kind == TOK_ELLIPSIS) NEXT_TOKEN();
    return TOKEN.kind == TOK_RPAREN;
}

int far pascal IS_PARAMETER_LIST(void)
{
    int stream, result;
    if (PEEK_KIND() == TOK_RPAREN) return 1;
    stream = NEW_TOKEN_STREAM(0);
    if (stream >= 0) {
        START_RECORDING(stream);
        result = SCAN_PARAMETER_LIST();
        READ_TOKENS_AGAIN();
        return result;
    }
    return 0;
}

int far pascal IS_TYPE_IN_PARENTHESES(void)
{
    int stream, result;
    result = 0;
    stream = NEW_TOKEN_STREAM(0);
    if (stream >= 0) {
        START_RECORDING(stream);
        if (SCAN_TYPE_SPECIFIERS() && SCAN_DECLARATOR(NO_NAME) && TOKEN.kind == TOK_RPAREN) result = 1;
        READ_TOKENS_AGAIN();
    }
    return result;
}

/* class T, or class T> */
int far pascal IS_TYPE_PARAMETER(void)
{
    int stream, result;
    result = 0;
    stream = NEW_TOKEN_STREAM(0);
    if (stream >= 0) {
        START_RECORDING(stream);
        NEXT_TOKEN();
        NEXT_TOKEN();
        if (TOKEN.kind == TOK_COMMA || TOKEN.kind == TOK_GT) result = 1;
        READ_TOKENS_AGAIN();
    }
    return result;
}

/* class X followed by { or : or ; */
int far pascal IS_CLASS_DECLARATION(void)
{
    int stream, result;
    result = 0;
    stream = NEW_TOKEN_STREAM(0);
    if (stream >= 0) {
        START_RECORDING(stream);
        NEXT_TOKEN();
        while (TOKEN.kind == TOK_EXPORT || TOKEN.kind == TOK_NEAR || TOKEN.kind == TOK_HUGE || TOKEN.kind == TOK_FAR) NEXT_TOKEN();
        if (TOKEN.kind == TOK_IDENT) {
            NEXT_TOKEN();
            if (TOKEN.kind == TOK_LBRACE || TOKEN.kind == TOK_SEMICOLON || TOKEN.kind == TOK_COLON) result = 1;
        }
        READ_TOKENS_AGAIN();
    }
    return result;
}
