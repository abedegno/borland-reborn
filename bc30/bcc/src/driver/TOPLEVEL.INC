/* TOPLEVEL.INC: the part of PREPFILE.C that reads the declarations of a file. In CPP.EXE PREPROCESS_FILE only writes the tokens. */

/* extern "C" { } around declarations: what was valid outside of it */
struct Linkage {
    struct Linkage far *outer;
    byte saved;
};

/* after extern: the string with the language */
static void near pascal PUSH_LINKAGE(void)
{
    struct Linkage far *entry;
    char language[7];
    char _ss *p;
    int c;

    entry = HEAP_ALLOC(sizeof(struct Linkage));
    entry->saved = CURRENT_LINKAGE;
    entry->outer = LINKAGE_STACK;
    LINKAGE_STACK = entry;
    p = (char _ss *) language;
    while ((c = READ_STREAM_CHAR()) != -1)
        if (p < &language[6])
            *p++ = c;
    *p = 0;
    if (!STRING_COMPARE((char far *) language, (char far *) "C"))
        CURRENT_LINKAGE = LINKAGE_C;
    else if (!STRING_COMPARE((char far *) language, (char far *) "C++"))
        CURRENT_LINKAGE = LINKAGE_CPP;
    else {
        REPORT_ERROR(MSG_UNKNOWN_LANGUAGE);
        CURRENT_LINKAGE = LINKAGE_CPP;
    }
    NEXT_TOKEN();
}

static void near pascal POP_LINKAGE(void)
{
    struct Linkage far *entry;

    if (LINKAGE_STACK == 0) {
        REPORT_ERROR(MSG_UNEXPECTED_BRACE);
        return;
    }
    entry = LINKAGE_STACK;
    LINKAGE_STACK = entry->outer;
    CURRENT_LINKAGE = entry->saved;
    HEAP_FREE(entry);
}

void far pascal BEGIN_FILE(void)
{
    AT_FILE_LEVEL = 1;
    NEXT_TOKEN();
    BEGIN_OUTPUT();
    INIT_DECLARATIONS();
    RESET_MESSAGES();
    if (OPTION_DEBUG)
        BEGIN_DEBUG_LINES();
    if (CPLUSPLUS)
        INIT_CPP_TYPES();
}

static void near pascal END_FILE(void)
{
    FREE_DECLARATIONS();
}

/* compiles the file */
void far pascal PREPROCESS_FILE(void)
{
    BEGIN_FILE();
    if (TOKEN.kind == TOK_EOF && LANGUAGE == LANG_ANSI)
        REPORT_ERROR(MSG_FILE_WITHOUT_DECLARATION);
    for (;;) {
        if (TOKEN.kind == TOK_EOF)
            break;
        CHECK_CTRL_BREAK();
        if (TOKEN.kind == TOK_SEMICOLON) {
            NEXT_TOKEN();
            continue;
        }
        if (TOKEN.kind == TOK_ASM) {
            PARSE_ASM();
            NEXT_TOKEN();
            continue;
        }
        if (CPLUSPLUS && TOKEN.kind == TOK_EXTERN && PEEK_KIND() == TOK_STRING) {
            NEXT_TOKEN();
            PUSH_LINKAGE();
            if (TOKEN.kind == TOK_LBRACE) {
                NEXT_TOKEN();
                continue;
            }
            if (TOKEN.kind != TOK_LBRACE && TOKEN.kind != TOK_EOF) {    /* for one declaration, which is still extern */
                UNREAD_TOKEN();
                TOKEN.kind = TOK_EXTERN;
                PARSE_EXTERNAL_DECLARATION();
            }
            POP_LINKAGE();
            continue;
        }
        if (TOKEN.kind == TOK_RBRACE) {
            POP_LINKAGE();
            NEXT_TOKEN();
            continue;
        }
        PARSE_EXTERNAL_DECLARATION();
    }
    if (CPLUSPLUS)
        FINISH_CPP_FILE();
    END_FILE();
}

/* reports an error, unless message is 0, and goes on to the next ; or }, or in a directive to the end of the line. What stands
   between braces is left out, and a string is read to its end. */
void far cdecl REPORT_AND_SKIP(int message)
{
    int depth;

    MESSAGE_LINE = TOKEN.line;
    if (message)
        REPORT_ERROR(message);
    if (IN_DIRECTIVE) {
        while (TOKEN.kind != TOK_EOF && TOKEN.kind != TOK_END_OF_LINE)
            NEXT_TOKEN();
        return;
    }
    if (TOKEN.kind == TOK_RBRACE)
        return;
    while (TOKEN.kind != TOK_EOF && TOKEN.kind != TOK_SEMICOLON && TOKEN.kind != TOK_RBRACE) {
        if (TOKEN.kind == TOK_LBRACE) {
            depth = 1;
            for (;;) {
                NEXT_TOKEN();
                MESSAGE_LINE = TOKEN.line;
                if (TOKEN.kind == TOK_EOF)
                    return;
                if (TOKEN.kind == TOK_RBRACE) {
                    if ((depth = depth - 1) == 0)   /* match: with --depth the compiler makes two instructions less */
                        break;
                } else if (TOKEN.kind == TOK_LBRACE)
                    depth++;
                else if (TOKEN.kind == TOK_STRING)
                    WRITE_STRING(0);
            }
        } else if (TOKEN.kind == TOK_STRING)
            WRITE_STRING(0);
        NEXT_TOKEN();
        MESSAGE_LINE = TOKEN.line;
    }
}
