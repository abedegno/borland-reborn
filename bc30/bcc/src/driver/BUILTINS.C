/* in BCC: 32 at 0C1E */
/* in the IDE: 159 at 09F7 */
/* opts: -d */
/* BUILTINS.C: what C++ needs of its own in every file: types, operator new and delete, and the functions of the library that the
   compiler calls itself. CPP.EXE makes only the pointer types, in PREPFILE.C. */
#include "TREES.H"
#include "CPP.H"
#include "TOKEN.H"
#include "DIAG.H"
#include "OPTIONS.H"
#include "MEMORY.H"
#include "INPUT.H"
#include "RTL.H"
#include "DECL.H"
#include "COMPILER.H"
#include "CPPFILE.H"
#include "PCH.H"
#include "TYPEPOOL.H"

extern TYPE VOID_POINTER, VOID_NEAR_POINTER, VOID_FAR_POINTER;
extern TYPE CHAR_NEAR_POINTER, CHAR_FAR_POINTER;
extern TYPE NEAR_TO_NEAR_POINTER, FAR_TO_NEAR_POINTER, NEAR_TO_FAR_POINTER, FAR_TO_FAR_POINTER;      /* char **, outer first */

/* how far the pointer reaches */
#define POINTER_DEFAULT 0               /* by the memory model */
#define POINTER_NEAR    8
#define POINTER_FAR     9

/* a name that no program can have: _$ and letters */
NAME far pascal NEW_HIDDEN_NAME(void)
{
    char text[20];
    register char _ss *p = (char _ss *) text;
    unsigned number;

    number = HIDDEN_NAMES++;
    *p++ = '_';
    *p++ = '$';
    do {
        *p++ = 'A' + number % 26;
        number /= 26;
    } while (number);
    *p = 0;
    _SI = (unsigned) text;
    return FIND_NAME();
}

/* the type of a function; after the result come the types of the parameters, and then 0 */
TYPE far cdecl MAKE_BUILTIN_TYPE(byte flags, TYPE result, TYPE first, ...)
{
    register TYPE _ss *parameter;
    register int count;
    struct Param far *list, far *next;

    for (parameter = &first, count = 0; *parameter; count++)
        parameter++;
    for (list = 0; parameter--, count; count--) {
        next = list;
        list = KEEP_ALLOC(PARAM_RECORD_SIZE, KEEP_PARAM);
        list->wC = 0xFF;
        list->wD = 0xFF;
        list->next = next;
        list->type = *parameter;
        list->name = 0;
        list->qualifiers = 0;
    }
    return MAKE_FUNCTION_TYPE(result, list, CALL_CDECL_GIVEN, flags);
}

/* declares a function of the library; another: there is one with this name, and this one overloads it */
static SYMBOL near pascal DECLARE_BUILTIN(NAME name, TYPE type, byte linkage, int another)
{
    SYMBOL symbol, first;
    int flags;

    flags = MODEL_FAR_CODE ? SYMF_FAR : 0;
    if (another) {
        symbol = NEW_SYMBOL(name, SC_EXTERN, type, -1, flags, GLOBAL_SCOPE);
        first = FIND_IN_SCOPE(name, 0, GLOBAL_SCOPE);
        NEXT_OVERLOADED(symbol) = NEXT_OVERLOADED(first);
        NEXT_OVERLOADED(first) = symbol;
    } else
        symbol = DECLARE_SYMBOL(name, GLOBAL_SCOPE, 0, SC_EXTERN, type, 0, flags);
    FUNCTION_LINKAGE(symbol) = linkage;
    return symbol;
}

#define NAME_OF(text)   (_SI = (unsigned) (text), FIND_NAME())
#define VOID_TYPE       BASIC_TYPES[TK_VOID]
#define INT_TYPE        BASIC_TYPES[TK_INT]
#define UINT_TYPE       BASIC_TYPES[TK_UINT]
#define ULONG_TYPE      BASIC_TYPES[TK_ULONG]

void far pascal INIT_CPP_TYPES(void)
{
    TYPE type;
    TYPE object;                        /* what new returns and delete gets */

    if (!HEADER_LOADED) {               /* otherwise all of this was in the file with the precompiled headers */
        VOID_POINTER = MAKE_POINTER_TYPE(VOID_TYPE, 0, 0, POINTER_DEFAULT);
        VOID_NEAR_POINTER = MAKE_POINTER_TYPE(VOID_TYPE, 0, 0, POINTER_NEAR);
        VOID_FAR_POINTER = MAKE_POINTER_TYPE(VOID_TYPE, 0, 0, POINTER_FAR);
        CHAR_NEAR_POINTER = MAKE_POINTER_TYPE(CHAR_TYPE, 0, 0, POINTER_NEAR);
        CHAR_FAR_POINTER = MAKE_POINTER_TYPE(CHAR_TYPE, 0, 0, POINTER_FAR);
        FAR_TO_FAR_POINTER = MAKE_POINTER_TYPE(CHAR_FAR_POINTER, 0, 0, POINTER_FAR);
        NEAR_TO_FAR_POINTER = MAKE_POINTER_TYPE(CHAR_FAR_POINTER, 0, 0, POINTER_NEAR);
        FAR_TO_NEAR_POINTER = MAKE_POINTER_TYPE(CHAR_NEAR_POINTER, 0, 0, POINTER_FAR);
        NEAR_TO_NEAR_POINTER = MAKE_POINTER_TYPE(CHAR_NEAR_POINTER, 0, 0, POINTER_NEAR);

        /* what member pointers look like in memory: to near functions and then to far ones, each by what the base classes need */
        MEMBER_PTR_LAYOUTS[0][0] = NEW_STRUCT_TYPE(0);
        AS_STRUCT(MEMBER_PTR_LAYOUTS[0][0])->size = 2;
        MEMBER_PTR_LAYOUTS[0][1] = NEW_STRUCT_TYPE(0);
        AS_STRUCT(MEMBER_PTR_LAYOUTS[0][1])->size = 4;
        MEMBER_PTR_LAYOUTS[0][2] = NEW_STRUCT_TYPE(0);
        AS_STRUCT(MEMBER_PTR_LAYOUTS[0][2])->size = 6;
        MEMBER_PTR_LAYOUTS[1][0] = NEW_STRUCT_TYPE(0);
        AS_STRUCT(MEMBER_PTR_LAYOUTS[1][0])->size = 4;
        MEMBER_PTR_LAYOUTS[1][1] = NEW_STRUCT_TYPE(0);
        AS_STRUCT(MEMBER_PTR_LAYOUTS[1][1])->size = 6;
        MEMBER_PTR_LAYOUTS[1][2] = NEW_STRUCT_TYPE(0);
        AS_STRUCT(MEMBER_PTR_LAYOUTS[1][2])->size = 8;

        object = VOID_POINTER;
        if ((WINDOWS_MODE == WIN_DLL || WINDOWS_MODE == WIN_DLL_EXPLICIT) && !SMART_DLL_OPTION)
            object = VOID_FAR_POINTER;
        type = MAKE_BUILTIN_TYPE(0, object, UINT_TYPE, (TYPE) 0);
        OPERATOR_NEW = DECLARE_BUILTIN(KEYWORDS[TOK_NEW], type, LINKAGE_CPP, 0);
        SYMBOL_2B(OPERATOR_NEW) = 1;
        type = MAKE_BUILTIN_TYPE(0, VOID_FAR_POINTER, ULONG_TYPE, (TYPE) 0);
        FAR_OPERATOR_NEW = DECLARE_BUILTIN(KEYWORDS[TOK_NEW], type, LINKAGE_CPP, 1);
        SYMBOL_2B(FAR_OPERATOR_NEW) = 1;
        type = MAKE_BUILTIN_TYPE(0, VOID_TYPE, object, (TYPE) 0);
        OPERATOR_DELETE = DECLARE_BUILTIN(KEYWORDS[TOK_DELETE], type, LINKAGE_CPP, 0);
        SYMBOL_2B(OPERATOR_DELETE) = 1;
        if (MODEL_FAR_DATA || object == VOID_FAR_POINTER)
            FAR_OPERATOR_DELETE = OPERATOR_DELETE;
        else {
            type = MAKE_BUILTIN_TYPE(0, VOID_TYPE, VOID_FAR_POINTER, (TYPE) 0);
            FAR_OPERATOR_DELETE = DECLARE_BUILTIN(KEYWORDS[TOK_DELETE], type, LINKAGE_CPP, 1);
            SYMBOL_2B(FAR_OPERATOR_DELETE) = 1;
        }

        /* arrays of objects: the array, the size of an object, how many, flags; and the constructor or destructor */
        type = MAKE_BUILTIN_TYPE(FF_ELLIPSIS, VOID_FAR_POINTER, VOID_FAR_POINTER, UINT_TYPE, ULONG_TYPE, UINT_TYPE, (TYPE) 0);
        FAR_VECTOR_NEW = DECLARE_BUILTIN(NAME_OF("_vector_new_"), type, LINKAGE_CPP, 0);
        FAR_VECTOR_VNEW = DECLARE_BUILTIN(NAME_OF("_vector_vnew_"), type, LINKAGE_CPP, 0);
        type = MAKE_BUILTIN_TYPE(FF_ELLIPSIS, VOID_TYPE, VOID_FAR_POINTER, UINT_TYPE, ULONG_TYPE, UINT_TYPE, (TYPE) 0);
        FAR_VECTOR_DELETE = DECLARE_BUILTIN(NAME_OF("_vector_delete_"), type, LINKAGE_CPP, 0);
        if (MODEL_FAR_DATA) {
            VECTOR_NEW = FAR_VECTOR_NEW;
            VECTOR_VNEW = FAR_VECTOR_VNEW;
            VECTOR_DELETE = FAR_VECTOR_DELETE;
        } else {
            type = MAKE_BUILTIN_TYPE(FF_ELLIPSIS, VOID_POINTER, VOID_POINTER, UINT_TYPE, UINT_TYPE, UINT_TYPE, (TYPE) 0);
            VECTOR_NEW = DECLARE_BUILTIN(NAME_OF("_vector_new_"), type, LINKAGE_CPP, 1);
            VECTOR_VNEW = DECLARE_BUILTIN(NAME_OF("_vector_vnew_"), type, LINKAGE_CPP, 1);
            type = MAKE_BUILTIN_TYPE(FF_ELLIPSIS, VOID_TYPE, VOID_POINTER, UINT_TYPE, UINT_TYPE, UINT_TYPE, (TYPE) 0);
            VECTOR_DELETE = DECLARE_BUILTIN(NAME_OF("_vector_delete_"), type, LINKAGE_CPP, 1);
        }
        /* and with a second array, from which the first one is copied */
        type = MAKE_BUILTIN_TYPE(FF_ELLIPSIS, VOID_TYPE, VOID_FAR_POINTER, VOID_FAR_POINTER,
                                 UINT_TYPE, UINT_TYPE, UINT_TYPE, (TYPE) 0);
        VECTOR_APPLY = DECLARE_BUILTIN(NAME_OF("_vector_apply_"), type, LINKAGE_C, 0);
        VECTOR_VAPPLY = DECLARE_BUILTIN(NAME_OF("_vector_vapply_"), type, LINKAGE_C, 0);

        /* what stands in a table of virtual functions for a pure one */
        NEAR_PURE_TYPE = type = MAKE_BUILTIN_TYPE(FF_NEAR, VOID_TYPE, (TYPE) 0);
        NEAR_PURE_ERROR = DECLARE_SYMBOL(NAME_OF("_npure_error_"), GLOBAL_SCOPE, 0, SC_EXTERN, type, 0, 0);
        FUNCTION_LINKAGE(NEAR_PURE_ERROR) = LINKAGE_C;
        FAR_PURE_TYPE = type = MAKE_BUILTIN_TYPE(FF_FAR, VOID_TYPE, (TYPE) 0);
        FAR_PURE_ERROR = DECLARE_SYMBOL(NAME_OF("_fpure_error_"), GLOBAL_SCOPE, 0, SC_EXTERN, type, 0, SYMF_FAR);
        FUNCTION_LINKAGE(FAR_PURE_ERROR) = LINKAGE_C;

        type = MAKE_BUILTIN_TYPE(0, VOID_TYPE, VOID_FAR_POINTER, VOID_FAR_POINTER, UINT_TYPE, UINT_TYPE, UINT_TYPE, (TYPE) 0);
        CAST_MEMBER_PTR = DECLARE_BUILTIN(NAME_OF("_cast_memptr"), type, LINKAGE_CPP, 0);

        /* finds the function for a message of Windows */
        type = MAKE_BUILTIN_TYPE(0, VOID_FAR_POINTER, VOID_NEAR_POINTER, INT_TYPE, (TYPE) 0);
        DISPATCH_NEAR = DECLARE_BUILTIN(NAME_OF("_DDVTdispatch"), type, LINKAGE_CPP, 0);
        type = MAKE_BUILTIN_TYPE(0, VOID_FAR_POINTER, VOID_FAR_POINTER, INT_TYPE, (TYPE) 0);
        DISPATCH_FAR = DECLARE_BUILTIN(NAME_OF("_DDVTdispatch"), type, LINKAGE_CPP, 1);

        EMPTY_STRUCT = NEW_STRUCT_TYPE(0);
        NEEDED_FUNCTIONS.first = NEEDED_FUNCTIONS.last = 0;
        FILE_DESTRUCTORS = 0;
        FILE_INITIALIZERS.first = FILE_INITIALIZERS.last = 0;
        WAITING_TABLES = 0;
        THUNKS = 0;
        DEFAULT_CONSTRUCTORS = 0;
        FRIEND_FUNCTIONS = 0;
        HIDDEN_NAMES = 0;
        WAITING_EXPANSIONS.first = WAITING_EXPANSIONS.last = 0;
    }
    READING_MEMBERS = 0;
    PARAMETER_DEPTH = 0;
    READING_TEMPLATE_PARAMETERS = READING_FUNCTION_TEMPLATE = DEFINING_TEMPLATE_MEMBER = 0;
    TEMPLATE_DEPTH = 0;
    CURRENT_EXPANSION = 0;
    OPERATOR_DEPTH = 0;
    LOOKING_FOR_SIMILAR = 0;
    EXPANDED_CALLS = 0;
    NESTED_BODIES = 0;
    READING_INLINE_BODY = 0;
    WAITING_CLASSES = LAST_WAITING_CLASS = 0;
    CONSTRUCTOR_DEPTH = DESTRUCTOR_DEPTH = 0;
}

void far pascal RESET_MESSAGES(void)
{
    TEXT_AFTER_MESSAGE = 0;
}
