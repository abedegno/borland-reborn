/* segment: 4 at 175F */
/* in BCC: 21 at 0000 */
/* opts: -d */
/* DECLSPEC.C: the words at the beginning of a declaration, and the types made from them */
#define DECLSPEC_C
#include "TREES.H"
#include "CPP.H"
#include "OPTIONS.H"
#include "DIAG.H"
#include "TOKEN.H"
#include "DECL.H"

/* the compiler puts the last one first */
static char unused_2[3];
byte DECL_STORAGE;
struct Modifiers DECL_MODIFIERS;
int DECL_QUALIFIERS;
TYPE DECL_TYPE;
struct Param far *OLD_STYLE_PARAMS;
int DECL_WORD;

char near *STORAGE_TEXTS[] = {
    0, 0, "extern", "static", "static", "auto", 0, 0, "typedef", 0, 0, 0, 0, "register", 0, 0, 0, 0, 0, 0, "inline"
};

struct Modifiers far pascal PARSE_TYPE_MODIFIERS(void)
{
    int distance, convention, flags;
    struct Modifiers result;

    result = DECL_MODIFIERS;
    for (;;) {
        flags = convention = distance = 0;
        switch (TOKEN.kind) {
        case TOK_CDECL:
            convention = CONV_CDECL;
            break;
        case TOK_PASCAL:
            convention = CONV_PASCAL;
            break;
        case TOK_INTERRUPT:
            convention = CONV_INTERRUPT;
            break;
        case TOK_FASTCALL:
            convention = CONV_FASTCALL;
            break;
        case TOK_LOADDS:
            flags = MODF_LOADDS;
            break;
        case TOK_EXPORT:
            flags = MODF_EXPORT;
            break;
        case TOK_SAVEREGS:
            flags = MODF_SAVEREGS;
            break;
        case TOK_NEAR:
            distance = DIST_NEAR;
            break;
        case TOK_FAR:
            distance = DIST_FAR;
            break;
        case TOK_HUGE:
            distance = DIST_HUGE;
            break;
        case TOK_SEG:
            distance = DIST_SEG;
            break;
        case TOK_CS:
            distance = DIST_CS;
            break;
        case TOK_DS:
            distance = DIST_DS;
            break;
        case TOK_ES:
            distance = DIST_ES;
            break;
        case TOK_SS:
            distance = DIST_SS;
            break;
        default:
            /* a function is in none of the data segments */
            if (result.convention && (result.distance == DIST_DS || result.distance == DIST_SS || result.distance == DIST_ES)) {
                result.distance = DIST_DEFAULT;
                REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
            }
            return result;
        }
        if (flags & result.flags)
            REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
        result.flags |= flags;
        if (convention) {
            if (result.convention && result.convention != convention)
                REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
            result.convention = convention;
        }
        if (distance) {
            if (result.distance && result.distance != distance)
                REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
            result.distance = distance;
        }
        if (result.distance == DIST_NEAR && result.convention == CONV_INTERRUPT) {
            REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
            result.distance = DIST_DEFAULT;
        }
        NEXT_TOKEN();
        MESSAGE_LINE = TOKEN.line;
    }
}

int far pascal TOKEN_IS_TYPE_START(int token)
{
    if (TOKEN_FLAGS[token] & (TF_QUALIFIER | TF_STORAGE | TF_TYPE))
        return 1;
    DECL_TYPE = 0;
    return 0;
}

/* storage class, qualifiers, modifiers and type. All but the modifiers go to the variables of DECL.H, and the type is returned, too. */
TYPE far pascal PARSE_DECL_SPECIFIERS(void)
{
    TYPE type = 0;
    int is_unsigned = 0, is_signed = 0, is_short = 0, is_long = 0;
    int kind = TK_UNDEFINED;
    int qualifiers = 0;
    int base = TK_INT;
    int count = 0;                      /* of short, long, signed and unsigned */

    DECL_WORD = DECL_MODIFIERS.convention = DECL_MODIFIERS.distance = DECL_MODIFIERS.flags = 0;
    DECL_STORAGE = 0;
    for (;;) {
        if (TOKEN_FLAGS[TOKEN.kind] & TF_MODIFIER)
            DECL_MODIFIERS = PARSE_TYPE_MODIFIERS();
        switch (TOKEN.kind) {
        case TOK_STATIC:
            if (VIRTUAL_ALLOWED && VIRTUAL_COUNT) {
                REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) "virtual");
                break;
            }
            if (DECL_STORAGE) {
                if (DECL_STORAGE == SC_INLINE) {
                    DECL_INLINE = 1;
                    break;
                }
                REPORT_ERROR(MSG_TOO_MANY_STORAGE);
            }
            DECL_STORAGE = SC_STATIC;
            break;
        case TOK_EXTERN:
            if (DECL_STORAGE)
                REPORT_ERROR(MSG_TOO_MANY_STORAGE);
            DECL_STORAGE = SC_EXTERN;
            break;
        case TOK_TYPEDEF:
            if (DECL_STORAGE)
                REPORT_ERROR(MSG_TOO_MANY_STORAGE);
            DECL_STORAGE = SC_TYPEDEF;
            break;
        case TOK_AUTO:
            if (DECL_STORAGE)
                REPORT_ERROR(MSG_TOO_MANY_STORAGE);
            DECL_STORAGE = SC_AUTO;
            break;
        case TOK_REGISTER:
            if (DECL_STORAGE)
                REPORT_ERROR(MSG_TOO_MANY_STORAGE);
            DECL_STORAGE = SC_DECL_REGISTER;
            break;
        case TOK_INLINE:
            if (DECL_STORAGE) {
                if (DECL_STORAGE == SC_STATIC)
                    DECL_INLINE = 1;
                else
                    REPORT_ERROR(MSG_TOO_MANY_STORAGE);
            }
            DECL_STORAGE = SC_INLINE;
            break;
        case TOK_CONST:
            if (qualifiers & TA_CONST)
                REPORT_ERROR(MSG_ALREADY_INCLUDED, (char far *) "const");
            qualifiers |= TA_CONST;
            break;
        case TOK_VOLATILE:
            if (qualifiers & TA_VOLATILE)
                REPORT_ERROR(MSG_ALREADY_INCLUDED, (char far *) "volatile");
            qualifiers |= TA_VOLATILE;
            break;
        case TOK_VOID:
            if (kind)
                REPORT_ERROR(MSG_TOO_MANY_TYPES);
            kind = TK_VOID;
            break;
        case TOK_CHAR:
            if (kind)
                REPORT_ERROR(MSG_TOO_MANY_TYPES);
            kind = TK_CHAR;
            break;
        case TOK_SHORT:
            is_short = 1;
            base = TK_SHORT;
            count++;
            break;
        case TOK_LONG:
            is_long = 1;
            base = TK_LONG;
            count++;
            break;
        case TOK_UNSIGNED:
            is_unsigned = 1;
            count++;
            break;
        case TOK_SIGNED:
            is_signed = 1;
            count++;
            break;
        case TOK_INT:
            if (kind)
                REPORT_ERROR(MSG_TOO_MANY_TYPES);
            kind = TK_INT;
            break;
        case TOK_DOUBLE:
            if (kind)
                REPORT_ERROR(MSG_TOO_MANY_TYPES);
            kind = TK_DOUBLE;
            break;
        case TOK_FLOAT:
            if (kind)
                REPORT_ERROR(MSG_TOO_MANY_TYPES);
            kind = TK_FLOAT;
            break;
        case TOK_FRIEND:
            if (FRIEND_ALLOWED) {
                if (FRIEND_COUNT++ == 0)
                    break;
                REPORT_ERROR(MSG_ALREADY_INCLUDED, (char far *) "friend");
            } else
                REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) "friend");
            break;
        case TOK_VIRTUAL:
            if (VIRTUAL_ALLOWED && DECL_STORAGE != SC_STATIC) {
                if (VIRTUAL_COUNT++ == 0)
                    break;
                REPORT_ERROR(MSG_ALREADY_INCLUDED, (char far *) "virtual");
            } else
                REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) "virtual");
            break;
        case TOK_OVERLOAD:
            if (OVERLOAD_ALLOWED) {
                if (OVERLOAD_COUNT++ == 0)
                    break;
                REPORT_ERROR(MSG_ALREADY_INCLUDED, (char far *) "overload");
            } else
                REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) "overload");
            break;
        default:
            goto all_read;
        }
        NEXT_TOKEN();
        MESSAGE_LINE = TOKEN.line;
    }
all_read:
    if (is_long && is_short || is_signed && is_unsigned)
        REPORT_ERROR(MSG_TOO_MANY_TYPES);
    switch (kind) {
    case TK_CHAR:
        if (is_unsigned)
            kind = TK_UCHAR;
        else if (!is_signed && UNSIGNED_CHAR)
            kind = TK_UCHAR;
        break;
    case TK_FLOAT:
        if (is_long)                    /* bug: long float is not an error */
            kind = TK_DOUBLE;
        if (is_unsigned || is_signed)
            REPORT_ERROR(MSG_TOO_MANY_TYPES);
        break;
    case TK_DOUBLE:
        if (is_long)
            kind = TK_LDOUBLE;
        if (is_unsigned || is_signed)
            REPORT_ERROR(MSG_TOO_MANY_TYPES);
        break;
    case TK_UNDEFINED:
        if (!type && !count && base == TK_INT)
            NO_TYPE_GIVEN = 1;
        /* fall through */
    case TK_INT:
        kind = base + is_unsigned;
        break;
    }
    if (!type)
        type = BASIC_TYPES[kind];
    DECL_QUALIFIERS = qualifiers;
    DECL_TYPE = type;
    return type;
}

TYPE far pascal MAKE_FUNCTION_TYPE(TYPE result, struct Param far *params, byte convention, byte flags)
{
    if (convention == CONV_INTERRUPT)
        flags |= FF_FAR_GIVEN;
    else {
        if (convention == 0)
            switch (CALLING_CONVENTION) {
            case CALL_CDECL:
                convention = CONV_CDECL;
                break;
            case CALL_PASCAL:
                convention = CONV_PASCAL;
                break;
            case CALL_FASTCALL:
                convention = CONV_FASTCALL;
                break;
            }
        if ((flags & (FF_NEAR | FF_FAR)) == 0) {
            if (MEMORY_MODEL == MODEL_HUGE)
                flags |= FF_FAR_GIVEN;
            else
                flags |= MODEL_FAR_CODE ? FF_FAR : FF_NEAR;
        }
    }
    switch (result->kind) {
    case TK_ARRAY:
    case TK_FUNCTION:
        REPORT_ERROR(MSG_TYPE_NOT_ALLOWED);
    }
    return NEW_FUNCTION_TYPE(result, params, convention, flags);
}

TYPE far pascal MAKE_POINTER_TYPE(TYPE target, byte attributes, void far *base, byte distance)
{
    int mode = 0;
    int kind = TK_FAR_PTR;

    switch (distance) {
    case DIST_SEG:
        kind = TK_SEG_PTR;
        break;
    case DIST_HUGE:
        kind = TK_HUGE_PTR;
        break;
    case DIST_ES:
    case DIST_CS:
    case DIST_SS:
    case DIST_DS:
    case 5:
    case 6:
        mode = distance;
        kind = TK_NEAR_PTR;
        break;
    case DIST_NEAR:
        mode = (byte) (target->kind == TK_FUNCTION ? PM_CODE : PM_DATA);
        kind = TK_NEAR_PTR;
        break;
    case DIST_DEFAULT:
        if (target->kind == TK_FUNCTION) {
            if (!MODEL_FAR_CODE && !(target->attributes & FF_FAR)) {
                mode = PM_CODE;
                kind = TK_NEAR_PTR;
            }
        } else if (!MODEL_FAR_DATA) {
            if (CPLUSPLUS && target->kind == TK_STRUCT && AS_STRUCT(target)->flags & (STF_FAR | STF_HUGE))
                break;
            mode = PM_DATA;
            kind = TK_NEAR_PTR;
        }
        break;
    case DIST_FAR:
        break;
    }
    return NEW_POINTER_TYPE(target, kind, attributes, base, mode);
}

void far pascal REPORT_MULTIPLE_DECLARATION(NAME name)
{
    REPORT_NAME_ERROR(MSG_MULTIPLE_DECLARATION, name);
}
