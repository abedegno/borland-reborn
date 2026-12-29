/* target: ovr118_TLOOK */
/* opts: -mm -G- -O -Z -p */
/* Role: types: looks up an identifier as a type name (typedef or, with CPP_MODE, a class)
   in scopes and the current class. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the test "is this identifier a type name?". The parser calls
   TYPE_LOOKUP (through parser/TYPSTART.C, which shares this overlay) when it must decide
   whether a declaration or a cast starts, so it runs for every identifier at such a point.
   The search order is: the open scopes (FIND_SYMBOL_IN_SCOPES); then, inside a member
   function, the members of CURRENT_CLASS_TYPE, where a member of that name hides any
   outer type so the answer is "not a type"; then the global ordinary-name list
   GLOBAL_SCOPE_NAMES. A symbol counts as a type when its storage class (SYM_STORAGE_CLASS
   bits 3-7) is 8, probably typedef, or, in C++ mode, 11, probably a class/struct tag.
   Last, in C++ mode only, a struct/union/enum tag name alone also names a type, so the
   global tag list GLOBAL_SCOPE_TAGS is tried.
   Things to trip over: CPP_MODE is the C++ flag (set from OPTION_FLAGS bit 0 by
   INIT_PARSER: -P or a .CPP file); GLOBAL_SCOPE_NAMES and GLOBAL_SCOPE_TAGS are not types but the
   heads of the global scope's name list and tag list (set in driver/INITTYPE.C INIT_TYPE_POOLS).
   The parameter called "type" is really a name record (NAME_POOL). Symbol fields are read
   with raw offsets: byte 7 is SYM_STORAGE_CLASS, word [2] (offset 4) is SYM_TYPE. */

#include <dos.h>
#include "DATA.H"
#include "IDE.H"

extern int far FIND_SYMBOL_IN_SCOPES(unsigned int type);
extern int far FIND_NAME_IN_LIST(unsigned int type, unsigned int context);
extern int far FIND_MEMBER_QUIET(unsigned int type, unsigned int context);

#define STORAGE_CLASS(symbol) ((int)((unsigned char far *)MK_FP(SYMBOL_POOL_SEG, symbol))[7] >> 3)
/* TYPE_LOOKUP: returns the type record named by the name record "type" when that
   identifier currently names a type, else 0.  An expression of the IDE's debugger asks
   the debugged program's symbol table instead. */
static int far pascal TYPE_LOOKUP(unsigned int type)
{
    unsigned int node;
#ifdef IDE
    if (!COMPILING)
        return FIND_DEBUG_TYPE(type, 0);
#endif
    node = FIND_SYMBOL_IN_SCOPES(type);
    /* a member of the current class hides an outer type of that name */
    if (!node && CURRENT_CLASS_TYPE && FIND_MEMBER_QUIET(type, CURRENT_CLASS_TYPE))
        return 0;
    /* nothing in the open scopes: try the global name list */
    if (!node)
        node = FIND_NAME_IN_LIST(type, GLOBAL_SCOPE_NAMES);
    /* storage class 8: probably a typedef; in C++ also 11, probably a class name */
    if (node && (STORAGE_CLASS(node) == 8 || CPP_MODE && STORAGE_CLASS(node) == 11))
        return ((unsigned int far *)MK_FP(SYMBOL_POOL_SEG, node))[2];
    /* C++ only: an unhidden struct/union/enum tag name names its type too */
    if (CPP_MODE && !node) {
        node = FIND_NAME_IN_LIST(type, GLOBAL_SCOPE_TAGS);
        if (node)
            return ((unsigned int far *)MK_FP(SYMBOL_POOL_SEG, node))[2];
    }
    return 0;
}
