/* TOPLEVEL.INC: the part of PREPFILE.C that reads the declarations of a file. In CPP.EXE PROCESS_FILE only writes the tokens. */

/* What a precompiled header has to keep besides the records themselves (PCH.C): every variable that points to such a record. */
#define SAVE(variable) (void far *far *) &(variable)
void far *far *VARIABLES_TO_SAVE[SAVED_VARIABLES] = {
    SAVE(STRING_SYMBOL), SAVE(ALL_SYMBOLS), SAVE(GLOBAL_SCOPE),
    SAVE(POINTER_TYPES.first), SAVE(POINTER_TYPES.last), SAVE(POINTER_TYPES.free),
    SAVE(IMPLICIT_FUNCTION_TYPE), SAVE(HELPER_TYPE), SAVE(UNDECLARED_TYPE),
    /* only in C++: C_VARIABLES are before this */
    SAVE(VOID_POINTER), SAVE(VOID_NEAR_POINTER), SAVE(VOID_FAR_POINTER),
    SAVE(CHAR_NEAR_POINTER), SAVE(CHAR_FAR_POINTER),
    SAVE(FAR_TO_FAR_POINTER), SAVE(NEAR_TO_FAR_POINTER), SAVE(FAR_TO_NEAR_POINTER), SAVE(NEAR_TO_NEAR_POINTER),
    SAVE(MEMBER_PTR_LAYOUTS[1][0]), SAVE(MEMBER_PTR_LAYOUTS[1][1]), SAVE(MEMBER_PTR_LAYOUTS[1][2]),
    SAVE(MEMBER_PTR_LAYOUTS[0][0]), SAVE(MEMBER_PTR_LAYOUTS[0][1]), SAVE(MEMBER_PTR_LAYOUTS[0][2]),
    SAVE(DISPATCH_NEAR), SAVE(DISPATCH_FAR),
    SAVE(OPERATOR_NEW), SAVE(FAR_OPERATOR_NEW), SAVE(VECTOR_NEW), SAVE(FAR_VECTOR_NEW), SAVE(VECTOR_VNEW), SAVE(FAR_VECTOR_VNEW),
    SAVE(OPERATOR_DELETE), SAVE(FAR_OPERATOR_DELETE), SAVE(VECTOR_DELETE), SAVE(FAR_VECTOR_DELETE),
    SAVE(CAST_MEMBER_PTR), SAVE(NEAR_PURE_TYPE), SAVE(FAR_PURE_TYPE), SAVE(VECTOR_APPLY), SAVE(VECTOR_VAPPLY),
    SAVE(NEAR_PURE_ERROR), SAVE(FAR_PURE_ERROR),
    SAVE(NEEDED_FUNCTIONS.first), SAVE(NEEDED_FUNCTIONS.last), SAVE(WAITING_TABLES), SAVE(THUNKS),
    SAVE(FILE_DESTRUCTORS), SAVE(DEFAULT_CONSTRUCTORS), SAVE(FILE_INITIALIZERS.first), SAVE(FILE_INITIALIZERS.last),
    SAVE(FRIEND_FUNCTIONS), SAVE(EMPTY_STRUCT), SAVE(WAITING_EXPANSIONS.first), SAVE(WAITING_EXPANSIONS.last)
};
#undef SAVE

/* after extern: the string with the language */
static void near pascal PUSH_LINKAGE(void)
{
    struct Linkage far *entry;
    char language[7];
    char _ss *p;
    int c;

    entry = HEAP_ALLOC(sizeof(struct Linkage));
    entry->language = CURRENT_LINKAGE;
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
    CURRENT_LINKAGE = entry->language;
    HEAP_FREE(entry);
}

void far pascal BEGIN_FILE(void)
{
    COMMON_SEGMENTS = 1;
#ifdef IDE
    if (COMPILER_USE != USE_EXPRESSION)
#endif
    {
        NEXT_TOKEN();
        BEGIN_OUTPUT();
    }
    INIT_DECLARATIONS();
    RESET_MESSAGES();
    if (OPTION_DEBUG)
        BEGIN_DEBUG_INFO();
    if (CPLUSPLUS)
        INIT_CPP_TYPES();
}

static void near pascal END_FILE(void)
{
    FREE_DECLARATIONS();
}

#ifdef IDE
void far pascal SET_CODE_SEGMENT_LAST_LINE(int line);    /* in the segment's record, for the IDE */
#endif

/* compiles the file */
void far pascal PROCESS_FILE(void)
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
            } else {
                if (TOKEN.kind != TOK_LBRACE && TOKEN.kind != TOK_EOF) {    /* for one declaration, which is still extern */
                    UNREAD_TOKEN();
                    TOKEN.kind = TOK_EXTERN;
                    PARSE_EXTERNAL_DECLARATION();
                }
                POP_LINKAGE();
                continue;
            }
        } else if (TOKEN.kind == TOK_RBRACE) {
            POP_LINKAGE();
            NEXT_TOKEN();
        } else
            PARSE_EXTERNAL_DECLARATION();
    }
#ifdef IDE
    SET_CODE_SEGMENT_LAST_LINE(CURRENT_LINE - 1);
#endif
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
    SET_MESSAGE_COLUMN();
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
                SET_MESSAGE_COLUMN();
                if (TOKEN.kind == TOK_EOF)
                    return;
                if (TOKEN.kind == TOK_RBRACE) {
                    if ((unsigned) --depth == 0)    /* match: without the cast the compiler makes two instructions less */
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
        SET_MESSAGE_COLUMN();
    }
}
