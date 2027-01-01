/* in BCC: 16 at 0156 */
/* in the IDE: 163 at 1282 */
/* TOKCONV.C: a block of kept tokens for KEEPCONV.C: the names and types in it are addresses. TOKSTRM.C says what a block looks like. */
#include "TREES.H"
#include "CPP.H"
#include "TOKEN.H"
#include "COMPILER.H"
#include "STREAM.H"

/* behind a number of one, two or six bytes */
static byte far *near pascal SKIP_NUMBER(byte far *data)
{
    unsigned value;

    value = *data;
    data++;
    if (value < 0x80)
        return data;
    value = (value & 0x7F) << 8 | *data;
    data++;
    if (value < 0x7FFF)
        return data;
    return data + 2;
}

int far pascal CONVERT_TOKENS(char far *record, void (far pascal *convert)(void far *far *pointer))
{
    int size;
    struct StreamBlock far *block;
    byte far *data;

    size = *(int far *) record;
    record += 2;
    block = (struct StreamBlock far *) record;
    convert((void far *far *) &block->next);
    data = block->data;
    for (;;) {
        switch (*data++) {
        case TOK_IDENT:
            convert((void far *far *) data);
            data += 4;
            break;
        case TOK_QUALIFIED_IDENT:
            convert((void far *far *) data);
            data += 4;
            convert((void far *far *) data);
            data += 4;
            convert((void far *far *) data);
            data += 4;
            data += 2;
            data += 2;
            break;
        case TOK_CHAR_CONST:
        case TOK_INT_CONST:
            data = SKIP_NUMBER(data);
            data++;                     /* the type */
            break;
        case TOK_FLOAT_CONST:
            data += 11;
            break;
        case TOK_STRING:
            data += 2;
            data += *(int far *) data + 2;
            break;
        case TOK_STREAM_NEXT_PART:
            data += *(int far *) data + 2;
            break;
        case TOK_STREAM_ADD_LINE:
        case TOK_STREAM_NEW_FILE:
            data = SKIP_NUMBER(data);
            break;
        case TOK_STREAM_NEXT_BLOCK:
            return size;
        case TOK_STREAM_DECLARATION:
            data = SKIP_NUMBER(data);
            data = SKIP_NUMBER(data);
            data = SKIP_NUMBER(data);
            break;
        default:
            break;
        }
    }
}
