/* in BCC: 40 at 0AB1 */
/* opts: -d -b- */
/* OBJPUBS.C: the names of the program in an object file, at its end: EXTDEF and COMDEF for names of other files, PUBDEF for those
   that other files can use, LPUBDEF for functions that the overlay manager or Windows has to find. With -v each has its type in a
   comment for Turbo Debugger. In 2.0 that was done twice, for C (OBJSYMS.C) and for C++ (OBJPUBS.C). */
#define RECORD_TYPE_IS_BYTE     /* for OBJ_WRITE_RECORD */
#include "OUTPUT.H"
#include "OPTIONS.H"
#include "OMF.H"
#include "KIND.H"
#include "RTL.H"

int far pascal RTL_TOUPPER(int c);
int far pascal FLOATING_POINT_USED(void);
void far pascal SEGMENT_AND_GROUP_NUMBER(int number, unsigned far *group, unsigned far *segment_number);

extern NAME TEMPLATE_NAME, THUNK_NAME;

/* what Turbo Debugger gets with a function that has code: CONV_... gives the place */
byte CALL_KIND_LETTERS[] = { 0x18, 0x18, 0x18, 0x18, 0x98 };

static int OPEN_RECORD;                 /* the type of the record that names are being added to, or 0 */
static int FIRST_STRING;                /* where the strings begin in the data: their names have only the place among the strings */

/* where a symbol is stored, the numbers of SYMCLASS.H. match: an enum of one byte (-b-) is on the stack, at an even place; a
   byte would be in a register. */
enum StorageClass { STORAGE_NONE, STORAGE_LAST = SC_INLINE };

/* C++ functions, and everything that is a member */
int far pascal HAS_MANGLED_NAME(SYMBOL symbol)
{
    if (CPLUSPLUS) {
        if (symbol->storage == SC_MEMBER)
            return 1;
        if (symbol->flags & SYMF_CONST_MEMBER)
            return 1;
        if (symbol->type->kind == TK_FUNCTION && FUNCTION_LINKAGE(symbol) == LINKAGE_CPP)
            return 1;
        if (symbol->name == THUNK_NAME || symbol->name == TEMPLATE_NAME)
            return 1;
    }
    return 0;
}

void far pascal OBJ_PUT_SYMBOL_NAME(SYMBOL symbol)
{
    char far *text;
    register int mangled;
    int length;

    mangled = HAS_MANGLED_NAME(symbol);
    text = mangled ? LINKER_NAME(symbol) : symbol->name->text;
    length = STRING_LENGTH(text);
    if (symbol->storage != SC_STATIC) {
        if (symbol->flags & SYMF_PASCAL) {
            OBJ_PUT_BYTE(length);
            while (*text) {
                OBJ_PUT_BYTE(RTL_TOUPPER((byte) *text));
                text++;
            }
            return;
        }
        if (!mangled && OPTION_UNDERSCORES) {
            OBJ_PUT_BYTE(length + 1);
            OBJ_PUT_BYTE('_');
        } else
            OBJ_PUT_BYTE(length);
    } else
        OBJ_PUT_BYTE(length);
    while (*text)
        OBJ_PUT_BYTE(*text++);
}

/* only for the debugger: a name in a segment that several files can have */
static void near pascal WRITE_COMMON_TYPE(SYMBOL symbol)
{
    TYPE type = symbol->type;
    register unsigned flags = symbol->flags;

    if (flags & SYMF_NAMELESS)
        return;
    if (CPLUSPLUS && type->kind == TK_FUNCTION && symbol->storage == SC_MEMBER)
        EMIT_METHOD_TYPE(symbol);
    else
        EMIT_DEBUG_TYPE(type);
    if (OPEN_RECORD) {
        OBJ_WRITE_RECORD(OPEN_RECORD);
        OBJ_RESET_RECORD();
    }
    OBJ_PUT_WORD(COM_PUBLIC);
    OBJ_PUT_SYMBOL_NAME(symbol);
    OBJ_PUT_INDEX(type->debug_id);
    if (flags & SYMF_ASSIGNED)
        OBJ_PUT_BYTE(CALL_KIND_LETTERS[type->mode]);
    else
        OBJ_PUT_BYTE(0);
    OBJ_PUT_BYTE(0);
    OBJ_WRITE_RECORD(OMF_COMENT);
    OBJ_RESET_RECORD();
    OPEN_RECORD = 0;
}

/* a name of another file, or a variable without a value for which the linker makes room. The names go into one record as long as
   they are of one kind; the number of each is its place among them. Returns the type of the record. */
static int near pascal WRITE_EXTERNAL(SYMBOL symbol)
{
    int record;
    TYPE type = symbol->type;
    unsigned flags = symbol->flags;
    unsigned size;

    symbol->value = COMMON_SEGMENTS++;
    record = flags & SYMF_SIZE_UNKNOWN ? OMF_COMDEF : OMF_EXTDEF;
    if (OPEN_RECORD && OPEN_RECORD != record) {
        OBJ_WRITE_RECORD(OPEN_RECORD);
        OBJ_RESET_RECORD();
    }
    OPEN_RECORD = record;
    OBJ_PUT_SYMBOL_NAME(symbol);
    OBJ_PUT_BYTE(0);
    if (record == OMF_COMDEF) {
        if (symbol->segment != BSS_SEGMENT) {
            unsigned long count;

            OBJ_PUT_BYTE(COMDEF_FAR);
            count = 1;
            while (type->kind == TK_ARRAY) {
                count *= type->more.count;
                type = type->target;
            }
            if (count <= 0x80)
                OBJ_PUT_BYTE(count);
            else if (count <= 0x7FFF) {
                OBJ_PUT_BYTE(COMDEF_WORD);
                OBJ_PUT_WORD(count);
            } else {
                OBJ_PUT_BYTE(COMDEF_DWORD);
                OBJ_PUT_WORD(count);
                OBJ_PUT_WORD(count >> 16);
            }
        } else
            OBJ_PUT_BYTE(COMDEF_NEAR);
        size = TYPE_SIZE(type);
        if (size <= 0x80)
            OBJ_PUT_BYTE(size);
        else {
            OBJ_PUT_BYTE(COMDEF_WORD);
            OBJ_PUT_WORD(size);
        }
    }
    if (OPTION_DEBUG) {
        OBJ_WRITE_RECORD(record);
        if (CPLUSPLUS && symbol->storage == SC_MEMBER) {
            EMIT_DEBUG_TYPE(MEMBER_OWNER(symbol));
            if (type->kind == TK_FUNCTION)
                EMIT_METHOD_TYPE(symbol);
            else
                EMIT_DEBUG_TYPE(type);
        } else
            EMIT_DEBUG_TYPE(type);
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_EXTERN_TYPE);
        OBJ_PUT_INDEX(type->debug_id);
        OBJ_PUT_SYMBOL_PLACE(symbol);
        OBJ_WRITE_RECORD(OMF_COMENT);
        OBJ_RESET_RECORD();
    } else if (OBJ_RECORD_LENGTH() > 4000) {
        OBJ_WRITE_RECORD(record);
        OBJ_RESET_RECORD();
    }
    return record;
}

/* a name with its place; local: only this file uses it, but the overlay manager or Windows has to know it */
static void near pascal WRITE_PUBLIC_NAME(SYMBOL symbol, int local)
{
    TYPE type = symbol->type;
    unsigned flags = symbol->flags;
    unsigned segment = symbol->segment;
    unsigned group;

    if (segment == 0)
        segment = DATA_SEGMENT;
    SEGMENT_AND_GROUP_NUMBER(segment, &group, &segment);
    if (segment < FIRST_COMMON_SEGMENT || local) {
        if (symbol->segment == 0) {
            symbol->segment = segment;
            symbol->value += FIRST_STRING;
        }
        OBJ_RESET_RECORD();
        OBJ_PUT_INDEX(group);
        OBJ_PUT_INDEX(segment);
        OBJ_PUT_SYMBOL_NAME(symbol);
        OBJ_PUT_WORD(symbol->value);
        OBJ_PUT_BYTE(0);
        OBJ_WRITE_RECORD(local ? OMF_LPUBDEF : OMF_PUBDEF);
    }
    if (!local && segment < FIRST_COMMON_SEGMENT && OPTION_DEBUG) {
        if (CPLUSPLUS && symbol->storage == SC_MEMBER) {
            EMIT_DEBUG_TYPE(MEMBER_OWNER(symbol));
            if (type->kind == TK_FUNCTION)
                EMIT_METHOD_TYPE(symbol);
            else
                EMIT_DEBUG_TYPE(type);
        } else
            EMIT_DEBUG_TYPE(type);
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_PUBLIC_TYPE);
        OBJ_PUT_INDEX(type->debug_id);
        if (type->kind == TK_FUNCTION && flags & SYMF_ASSIGNED)
            OBJ_PUT_BYTE(CALL_KIND_LETTERS[type->mode]);
        else
            OBJ_PUT_BYTE(0);
        OBJ_PUT_SYMBOL_PLACE(symbol);
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
    if (symbol->flags & SYMF_EXPORT) {
        OBJ_RESET_RECORD();
        OBJ_PUT_WORD(COM_EXPORT);
        OBJ_PUT_WORD(2);
        OBJ_PUT_SYMBOL_NAME(symbol);
        OBJ_PUT_BYTE(0);
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
}

/* the end of the object file but for the segments; the strings of the program are in the data from first_string on */
void far pascal WRITE_OBJ_SYMBOLS(int first_string)
{
    int record;
    SYMBOL symbol;
    enum StorageClass storage;

    FIRST_STRING = first_string;
    OPEN_RECORD = 0;
    OBJ_RESET_RECORD();
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        storage = symbol->storage;
        if (storage == SC_MEMBER)
            storage = symbol->flags & SYMF_ASSIGNED ? SC_STATIC : SC_EXTERN;
        if (storage == SC_EXTERN) {
            if (symbol->flags & SYMF_COMMON) {
                if (OPTION_DEBUG)
                    WRITE_COMMON_TYPE(symbol);
            } else if (symbol->flags & (SYMF_USED | SYMF_WARNED | SYMF_ASSIGNED) || symbol->flags & SYMF_SIZE_UNKNOWN)
                record = WRITE_EXTERNAL(symbol);
        } else if (storage == SC_STATIC && symbol->flags & SYMF_COMMON && OPTION_DEBUG)
            WRITE_COMMON_TYPE(symbol);
    }
    /* this name makes the linker take the library's floating point part */
    if (FLOATING_POINT_USED()) {
        if (OPEN_RECORD == OMF_COMDEF) {
            OBJ_WRITE_RECORD(record);
            OBJ_RESET_RECORD();
        }
        OBJ_PUT_NAME("__turboFloat");
        OBJ_PUT_BYTE(0);
        OBJ_WRITE_RECORD(OMF_EXTDEF);
    } else if (OPEN_RECORD)
        OBJ_WRITE_RECORD(OPEN_RECORD);
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        storage = symbol->storage;
        switch (storage) {
            SYMBOL variable;

        case SC_MEMBER:
            if (!CPLUSPLUS)
                break;
            if (symbol->flags & SYMF_ASSIGNED) {
                if (symbol->type->kind == TK_FUNCTION && symbol->more_flags & FUNCTION_IS_INLINE) {
                    if (!OPTION_OVERLAY_CODE && !(byte) WINDOWS_MODE)
                        break;
                    if (((SYMF_ADDRESSED | SYMF_FAR) & symbol->flags) != (SYMF_ADDRESSED | SYMF_FAR))
                        break;
                    if (!(symbol->more_flags & FUNCTION_IS_NEEDED))
                        break;
                    if (symbol->flags & SYMF_COMMON)
                        break;
                    WRITE_PUBLIC_NAME(symbol, 1);
                } else
                    WRITE_PUBLIC_NAME(symbol, 0);
            }
            break;
        case SC_GLOBAL:
            if (CPLUSPLUS && symbol->type->kind == TK_FUNCTION && FUNCTION_FLAGS(symbol) & FUNCTION_IS_INLINE)
                break;
            WRITE_PUBLIC_NAME(symbol, 0);
            break;
        case SC_STATIC:
            if (symbol->flags & SYMF_NAMELESS && !(symbol->flags & SYMF_USED))
                break;
            if (symbol->segment == 0) {
                symbol->segment = DATA_SEGMENT;
                symbol->value += first_string;
            }
            if ((OPTION_OVERLAY_CODE || WINDOWS_MODE) && symbol->type->kind == TK_FUNCTION &&
                symbol->flags & SYMF_ADDRESSED && symbol->flags & SYMF_FAR)
                WRITE_PUBLIC_NAME(symbol, 1);
            break;
        case SC_KNOWN_CONST:
            if (!(symbol->flags & SYMF_USED))
                break;
            variable = symbol->owner;
            if (variable->storage == SC_STATIC)
                break;
            if (!(variable->flags & SYMF_ASSIGNED))
                break;
            WRITE_PUBLIC_NAME(variable, 0);
            break;
        }
    }
    if (OPTION_DEBUG) {
        EMIT_MODULE_DEBUG();
        EMIT_PENDING_CLASSES();
    }
}
