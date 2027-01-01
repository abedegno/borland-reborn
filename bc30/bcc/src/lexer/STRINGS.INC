/* STRINGS.INC: the part of LEXER.C that gives the characters of strings to the output. CPP.EXE does not have it. */

/* the character that the \ at *position stands for; afterwards *position is at its last character */
static byte far pascal UNESCAPE(char far *far *position)
{
    byte far *p;
    int c, value, count;

    p = *position = *position + 1;
    c = *p;
    switch (c) {
    case 'a':
        return 7;
    case 't':
        return 9;
    case 'n':
        return 10;
    case 'b':
        return 8;
    case 'r':
        return 13;
    case 'f':
        return 12;
    case 'v':
        return 11;
    case 'x':
        c = *p++;                       /* bug (only read in the code), as in version 2.0: this is the x again, so \x gives an x */
        if (!(CHAR_TYPES[c] & CT_HEX_DIGIT))
            return 'x';
        value = 0;
        for (count = 1;; count++, p++) {
            value <<= 4;
            if (CHAR_TYPES[c] & CT_DIGIT)
                value += c - '0';
            else
                value += TOLOWER(c) - ('a' - 10);
            if (value > KIND_RANGE(TK_UCHAR).maximum) {
                MESSAGE_LINE = TOKEN.line;
                SET_MESSAGE_COLUMN();
                REPORT_ERROR(MSG_CONSTANT_TOO_LARGE);
                value = 0;
            }
            c = *p;
            if (!(CHAR_TYPES[c] & CT_HEX_DIGIT)) {
                *position = p - 1;
                if (count > 2)
                    REPORT_WARNING(MSG_HEX_TOO_LONG);
                return value;
            }
        }
    case '0':
    case '1':
    case '2':
    case '3':
    case '4':
    case '5':
    case '6':
    case '7':
        p++;
        value = 0;
        for (count = 0; count < 3; count++) {
            value = value * 8 + c - '0';
            if (value > KIND_RANGE(TK_UCHAR).maximum) {
                MESSAGE_LINE = TOKEN.line;
                SET_MESSAGE_COLUMN();
                REPORT_ERROR(MSG_CONSTANT_TOO_LARGE);
                value = 0;
            }
            c = *p;
            if (c < '0' || c > '7')
                break;
            *position = p;
            p++;
        }
        return value;
    default:
        return c;
    }
}

#define STRING_OUTPUT   1
#define STRING_KEEP     2

/* gives the characters of the string that is being read away, and counts them in TOKEN.value */
void far pascal WRITE_STRING(int how)
{
    int c;
    char far *text;
    int quote;

    *(int *) &TOKEN.value.number = 0;
    if (LITERAL_SOURCE) {
        quote = 0;
        for (text = LITERAL_SOURCE; *text; text++) {
            c = (byte) *text;
            if (c == CHAR_NO_EXPAND || c == CHAR_SEPARATOR)
                continue;
            if (c == CHAR_LITERAL) {
                text++;
                c = (byte) *text;
            } else if (c == CHAR_EOF)
                break;
            else if (c == '\\') {
                if (quote == 0)
                    c = (byte) UNESCAPE(&text);
                else if ((byte) text[1] == quote) {
                    if (how == STRING_KEEP)
                        KEEP_STRING_BYTE('\\');
                    else if (how == STRING_OUTPUT)
                        EMIT_BYTE('\\');
                    text++;
                    c = (byte) *text;
                }
            } else if (c == '"' || c == '\'') {
                if (quote == 0)
                    quote = c;
                else if (quote == c)
                    quote = 0;
            }
            (*(int *) &TOKEN.value.number)++;
            if (how == STRING_KEEP)
                KEEP_STRING_BYTE(c);
            else if (how == STRING_OUTPUT)
                EMIT_BYTE(c);
        }
        LITERAL_SOURCE = 0;
        return;
    }
    for (;;) {
        c = READING_STREAM ? READ_STREAM_CHAR() : READ_LITERAL_CHAR('"');
        if (c == -1)
            break;
        (*(int *) &TOKEN.value.number)++;
        if (how == STRING_KEEP)
            KEEP_STRING_BYTE(c);
        else if (how == STRING_OUTPUT)
            EMIT_BYTE(c);
    }
}
