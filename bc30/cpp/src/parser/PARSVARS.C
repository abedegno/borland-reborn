/* segment: 19 at 244C */
/* PARSVARS.C: variables of the parser. The compiler puts the last one first; unused_... are those of parts that only BCC has. */
#define PARSVARS_C
#include "TREES.H"
#include "CPP.H"
#include "DECL.H"
#include "FUNCSTAT.H"

static char unused_1;
TYPE VOID_POINTER, VOID_NEAR_POINTER, VOID_FAR_POINTER;
TYPE CHAR_NEAR_POINTER, CHAR_FAR_POINTER;
TYPE NEAR_TO_FAR_POINTER, FAR_TO_FAR_POINTER, NEAR_TO_NEAR_POINTER, FAR_TO_NEAR_POINTER;
static char unused_18[24];
struct FunctionState FUNCTION_STATE;     /* of the function that is being compiled */
int PARAMETER_DEPTH;
static char unused_4C[0x4C];
int COMMON_SEGMENTS;
static char unused_18_2[24];
byte STATIC_WITH_INLINE;
byte NO_TYPE_GIVEN;
byte OVERLOAD_ALLOWED, OVERLOAD_COUNT;
byte VIRTUAL_ALLOWED, VIRTUAL_COUNT;
byte FRIEND_ALLOWED, FRIEND_COUNT;
