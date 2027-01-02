/* in the IDE: 76 at BADC */
/* segment: 19 at 244C */
/* in BCC: 8 at 60CE */
/* PARSVARS.C: variables of the parser. The compiler puts the last one first; unused_... are those of parts that only BCC has. */
#define PARSVARS_C
#include "TREES.H"
#include "CPP.H"
#include "DECL.H"
#include "FUNCSTAT.H"
#ifdef BCC

struct Linkage far *LINKAGE_STACK;
byte CURRENT_LINKAGE;
#else

static char unused_1;
#endif
TYPE VOID_POINTER, VOID_NEAR_POINTER, VOID_FAR_POINTER;
TYPE CHAR_NEAR_POINTER, CHAR_FAR_POINTER;
TYPE NEAR_TO_FAR_POINTER, FAR_TO_FAR_POINTER, NEAR_TO_NEAR_POINTER, FAR_TO_NEAR_POINTER;
#ifdef BCC
TYPE MEMBER_PTR_LAYOUTS[2][3];           /* by mode */
#else
static char unused_18[24];
#endif
struct FunctionState FUNCTION_STATE;     /* of the function that is being compiled */
int PARAMETER_DEPTH;
#ifdef BCC
/* functions of the library that the compiler calls in C++ */
SYMBOL OPERATOR_NEW, FAR_OPERATOR_NEW;
SYMBOL VECTOR_NEW, FAR_VECTOR_NEW, VECTOR_VNEW, FAR_VECTOR_VNEW;
SYMBOL OPERATOR_DELETE, FAR_OPERATOR_DELETE;
SYMBOL VECTOR_DELETE, FAR_VECTOR_DELETE;
SYMBOL DISPATCH_NEAR, DISPATCH_FAR, CAST_MEMBER_PTR;
TYPE NEAR_PURE_TYPE, FAR_PURE_TYPE;
SYMBOL VECTOR_APPLY, VECTOR_VAPPLY;
SYMBOL NEAR_PURE_ERROR, FAR_PURE_ERROR;
#else
static char unused_4C[0x4C];
#endif
int COMMON_SEGMENTS;
#ifdef BCC
unsigned HIDDEN_NAMES;
struct Destruction far *FILE_DESTRUCTORS;
struct DefaultConstructor far *DEFAULT_CONSTRUCTORS;
extern struct NeededFunctionQueue NEEDED_FUNCTIONS;
struct WaitingTable far *WAITING_TABLES;
struct Thunk far *THUNKS;
#else
static char unused_18_2[24];
#endif
byte STATIC_WITH_INLINE;
byte NO_TYPE_GIVEN;
byte OVERLOAD_ALLOWED, OVERLOAD_COUNT;
byte VIRTUAL_ALLOWED, VIRTUAL_COUNT;
byte FRIEND_ALLOWED, FRIEND_COUNT;
#ifdef BCC

#include "COMPILER.H"
#include "CPPFILE.H"

struct NeededFunctionQueue NEEDED_FUNCTIONS;       /* above there was only its place */
#endif
