/* segment: 10 at 0096 */
/* in BCC: 35 at 0161 */
/* opts: -B */
/* PEEK.C: looking at the token after the current one */
#include "TREES.H"
#include "CPP.H"
#include "TOKEN.H"

extern struct Token NEXT_ONE;           /* a token that was read too early; TOK_NONE when there is none */
int far pascal READ_TOKEN(void);

/* copies a token */
#define COPY_WORDS()    _CX = sizeof(struct Token) / 2; asm rep movsw

void far pascal INIT_PEEK(void)
{
}

/* stands in for READ_TOKEN while there is a token in NEXT_ONE */
int far pascal TAKE_NEXT_ONE(void)
{
    if (NEXT_ONE.kind != TOK_NONE) {
        _SI = (unsigned) &NEXT_ONE;
        _DI = (unsigned) &TOKEN;
        _ES = _AX = _DS;
        COPY_WORDS();
        NEXT_ONE.kind = TOK_NONE;
        NEXT_TOKEN = READ_TOKEN;
        return TOKEN.kind;
    }
    READ_TOKEN();
    return TOKEN.kind;
}

/* the kind of the next token. Of the current one only the kind is kept. */
int far pascal PEEK_KIND(void)
{
    int kind;

    if (NEXT_ONE.kind != TOK_NONE)
        return NEXT_ONE.kind;
    kind = TOKEN.kind;
    NEXT_TOKEN();
    if (NEXT_ONE.kind != TOK_NONE)
        return NEXT_ONE.kind;
    NEXT_TOKEN = TAKE_NEXT_ONE;
    _ES = _AX = _DS;
    _SI = (unsigned) &TOKEN;
    _DI = (unsigned) &NEXT_ONE;
    COPY_WORDS();
    TOKEN.kind = kind;
    return NEXT_ONE.kind;
}

/* the same, and the current token stays whole */
int far pascal PEEK_TOKEN(void)
{
    struct Token current;

    if (NEXT_ONE.kind != TOK_NONE)
        return NEXT_ONE.kind;
    _SI = (unsigned) &TOKEN;
    _DI = (unsigned) &current;
    _ES = _AX = _SS;
    COPY_WORDS();
    NEXT_TOKEN();
    NEXT_TOKEN = TAKE_NEXT_ONE;
    _ES = _AX = _DS;
    _SI = (unsigned) &TOKEN;
    _DI = (unsigned) &NEXT_ONE;
    COPY_WORDS();
    _SI = (unsigned) &current;          /* ES is still DS */
    _DI = (unsigned) &TOKEN;
    COPY_WORDS();
    return NEXT_ONE.kind;
}

/* the current token will be read once more */
void far pascal UNREAD_TOKEN(void)
{
    NEXT_ONE = TOKEN;
    NEXT_TOKEN = TAKE_NEXT_ONE;
}
