/* in BCC: 53 at 1B16 */
/* in the IDE: 134 at 0000 */
/* opts in the IDE: -K -b- */
/* INITDATA.C: the value of a variable as bytes of its segment */
#include "CODE.H"
#include "OUTPUT.H"
#include "MSG.H"

/* DBLCONV, in assembler (2:346D and 2:3538) */
void far pascal RTL_LDOUBLE_TO_FLOAT(void far *real, void far *number);
void far pascal RTL_LDOUBLE_TO_DOUBLE(void far *real, void far *number);

#define VALUE_IS_STRING 2               /* the bytes go to the strings of the program */
#define KEEP_EXPRESSIONS 4              /* the memory of the expressions is still needed */

/* 'value' is a constant or an address that the linker knows. 'flags': the two above; bit 0 is not looked at. */
void far pascal EMIT_INITIALIZER_VALUE(EXPR value, int flags)
{
    void (far pascal *put)(byte c);

    if (flags & VALUE_IS_STRING)
        put = KEEP_STRING_BYTE;
    else
        put = EMIT_BYTE;
    if (value->op == EOP_CONST) {
        switch (value->kind) {
        case TK_CHAR:
        case TK_UCHAR:
            put(value->left.number);
            break;
        case TK_SHORT:
        case TK_USHORT:
        case TK_INT:
        case TK_UINT:
        case TK_NEAR_PTR:
        case TK_SEG_PTR:
        case TK_ENUM:
            put(value->left.number);
            put(value->left.number >> 8);
            break;
        case TK_LONG:
        case TK_ULONG:
        case TK_FAR_PTR:
        case TK_HUGE_PTR:
            put(value->left.number);
            put(value->left.number >> 8);
            put(value->left.number >> 16);
            put(value->left.number >> 24);
            break;
        default:
            break;
        }
    } else if (value->op == EOP_REAL_CONST) {
        float as_float;
        double as_double;
        long double real;
        register int i;

        switch (value->kind) {
        case TK_FLOAT:
            RTL_MEMMOVE(&real, REAL_VALUE(value), sizeof real);
            RTL_LDOUBLE_TO_FLOAT(&real, &as_float);
            for (i = 0; i < sizeof as_float; i++)
                put(((char *) &as_float)[i]);
            break;
        case TK_DOUBLE:
            RTL_MEMMOVE(&real, REAL_VALUE(value), sizeof real);
            RTL_LDOUBLE_TO_DOUBLE(&real, &as_double);
            for (i = 0; i < sizeof as_double; i++)
                put(((char *) &as_double)[i]);
            break;
        case TK_LDOUBLE:
            for (i = 0; i < sizeof real; i++)
                put(((char far *) REAL_VALUE(value))[i]);
            break;
        }
    } else {
        EXPR address;
        int segment_only;

        for (address = value; address->op == EOP_CAST; address = address->left.expr)
            ;
        if (address->op != EOP_ADDR || address->left.expr->op != EOP_SYMBOL)
            REPORT_ERROR(MSG_ILLEGAL_INITIALIZATION);
        else {
            segment_only = address->kind == TK_SEG_PTR;
            address = address->left.expr;
            switch (value->kind) {
            case TK_SEG_PTR:
                REPORT_FATAL(MSG_ILLEGAL_INITIALIZATION);
            case TK_SHORT:
            case TK_USHORT:
            case TK_INT:
            case TK_UINT:
            case TK_NEAR_PTR:
            case TK_ENUM:
                EMIT_NEAR_ADDRESS(address->left.symbol, address->right.offset, segment_only);
                break;
            case TK_LONG:
            case TK_ULONG:
            case TK_FAR_PTR:
            case TK_HUGE_PTR:
                EMIT_FAR_ADDRESS(address->left.symbol, address->right.offset);
                break;
            default:
                REPORT_ERROR(MSG_ILLEGAL_INITIALIZATION);
            }
        }
    }
    if (!(flags & KEEP_EXPRESSIONS))
        FREE_EXPRESSIONS();
}
