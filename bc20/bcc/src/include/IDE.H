/* Borland C++ 2.0's IDE, BC.EXE, holds this same compiler.  Its copy was compiled without
   optimisation and with IDE defined; bc20/bc compiles these sources that way and compares them.
   The few places where the IDE's source differs are under #ifdef IDE or test COMPILING. */
#ifdef IDE
extern unsigned char COMPILER_USE;      /* DS:8C04: what the compiler is running for: 1 a compile,
                                           2 probably a link or make, 3 one expression, probably
                                           for the debugger's Evaluate and Watch (inferred) */
#define COMPILING (COMPILER_USE!=3)
extern unsigned int far pascal FIND_MEMBER_POINTER_FUNCTION(unsigned int);   /* 131A:2454, only in the IDE:
                                           an expression (object .* pointer) for a member function */
extern unsigned int far pascal FIND_DEBUG_TYPE(unsigned int,unsigned int);   /* 131A:1AFC, only in the IDE:
                                           the struct, union, class or enum (second argument 1) of that name in
                                           the debugged program's symbol table, or 0 */
extern unsigned int far pascal RESOLVE_DEBUG_TYPE_NAME(void);   /* 131A:1C1C, only in the IDE: the current
                                           token as the name of a class of the debugged program */
extern unsigned int far pascal MAKE_DEBUG_NAME_NODE(unsigned int,unsigned int,unsigned char);   /* 131A:1916,
                                           only in the IDE: the node for name, class and 'global' (after ::) */
extern unsigned int far pascal FIND_DEBUG_STATIC(unsigned int,unsigned int);   /* 131A:1A68, only in the IDE:
                                           an expression of the type (second argument) for the static of that
                                           name in the debugged program's symbol table, or 0 */
extern void far cdecl _REPORT_ERROR(unsigned int,...);
extern void far SET_MODEL_POINTER_SIZES(void);   /* MODEL_FAR_DATA and MODEL_FAR_CODE, from the memory model */
/* messages 286 to 289, which BCC.EXE does not have */
#define MSG_NO_FUNCTION_CALLS 286       /* Function calls not supported */
#define MSG_NO_OVERLOADED_FUNCTIONS 287 /* Overloaded function resolution not supported */
#define MSG_NO_NEW_AND_DELETE 288       /* 'new' and 'delete' not supported */
#define MSG_NO_TEMPORARIES 289          /* Cannot evaluate; requires a temporary variable */
/* a construct the compiler takes but the debugger's expressions do not */
#define NOT_IN_DEBUGGER(message) if(!COMPILING) _REPORT_ERROR(message);
#define SEGDEF_LAST_LINE 27             /* one more word in a segment's record (see OBJSEGS.C) */
#define SEGDEF_RECORD_SIZE 29
extern void far pascal SET_CODE_SEGMENT_LAST_LINE(unsigned int);
extern void far pascal STOP_COMPILING(int);   /* Ctrl-Break: the IDE's takes an argument */
#define LINE_HOOK() STOP_COMPILING(0)
#else
#define SEGDEF_RECORD_SIZE 27
#define COMPILING 1
#define NOT_IN_DEBUGGER(message)
#endif
