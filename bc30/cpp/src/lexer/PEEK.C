/* segment: 10 at 0096 */
/* in BCC: in TOKSTRM.C */
/* in the IDE: 163 at 037C */
/* opts: -B */
/* PEEK.C: looking at the token after the current one.
   The compiler can also read tokens that it has kept: TOKSTRM.C. */
#include "TREES.H"
#include "CPP.H"
#include "TOKEN.H"
#ifdef BCC
#include "DIAG.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "RTL.H"
#include "COMPILER.H"
#endif

#ifdef BCC
#define NOTE_NEXT_ONE()     NEXT_ONE_IS_KEPT = RECORDING_STREAM
#else
#define NOTE_NEXT_ONE()
#endif

/* copies a token */
#define COPY_WORDS()    _CX = sizeof(struct Token) / 2; asm rep movsw

void far pascal INIT_PEEK(void)
{
#ifdef BCC
    READING_STREAM = RECORDING_STREAM = STRING_LEFT = 0;
#endif
}

#ifdef BCC
/* the next character of the current string, wherever its token came from */
int far pascal READ_STREAM_CHAR(void)
{
    return READING_STREAM ? READ_KEPT_CHAR() : READ_STRING_CHAR();
}
#endif

/* stands in for READ_TOKEN while there is a token in NEXT_ONE */
int far pascal TAKE_NEXT_ONE(void)
{
    if (NEXT_ONE.kind != TOK_NONE) {
        _SI = (unsigned) &NEXT_ONE;
        _DI = (unsigned) &TOKEN;
        _ES = _AX = _DS;
        COPY_WORDS();
        NEXT_ONE.kind = TOK_NONE;
#ifdef BCC
        if (!(READING_STREAM | RECORDING_STREAM))
            NEXT_TOKEN = READ_TOKEN;
        if (RECORDING_STREAM && !NEXT_ONE_IS_KEPT && (!IN_DIRECTIVE || IN_ASM) && TOKEN.kind)
            RECORD_TOKEN();
        NEXT_ONE_IS_KEPT = 0;
#else
        NEXT_TOKEN = READ_TOKEN;
#endif
        return TOKEN.kind;
    }
#ifdef BCC
    if (READING_STREAM)
        READ_KEPT_TOKEN();
    else
        READ_TOKEN();
    if (RECORDING_STREAM && (!IN_DIRECTIVE || IN_ASM) && TOKEN.kind)
        RECORD_TOKEN();
#else
    READ_TOKEN();
#endif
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
    NOTE_NEXT_ONE();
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
    NOTE_NEXT_ONE();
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
