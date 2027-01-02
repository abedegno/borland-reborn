/* Borland C++ 2.0's IDE, BC.EXE, holds this same compiler.  Its copy was compiled without
   optimisation and with IDE defined; bc20/bc compiles these sources that way and compares them.
   The few places where the IDE's source differs are under #ifdef IDE or test COMPILING. */
/* messages 286 to 289, for expressions of the debugger. BCC.EXE does not have them, nor the
   IDE's messages 50, 72, 93, 95, 98, 99 and 183 */
#ifdef TC101
#define MSG_NO_FUNCTION_CALLS 285
#define MSG_NO_OVERLOADED_FUNCTIONS 286
#define MSG_NO_NEW_AND_DELETE 287
#define MSG_NO_TEMPORARIES 288
#else
#define MSG_NO_FUNCTION_CALLS 286       /* Function calls not supported */
#define MSG_NO_OVERLOADED_FUNCTIONS 287 /* Overloaded function resolution not supported */
#define MSG_NO_NEW_AND_DELETE 288       /* 'new' and 'delete' not supported */
#define MSG_NO_TEMPORARIES 289          /* Cannot evaluate; requires a temporary variable */
#endif
#ifdef IDE
#if !defined(BC30) || !defined(IDEMAIN_H)       /* there it is a word */
extern unsigned char COMPILER_USE;      /* what the compiler is running for: 1 a compile,
                                           2 probably a link or make, 3 one expression, probably
                                           for the debugger's Evaluate and Watch (inferred) */
#endif
#define COMPILING (COMPILER_USE!=3)
/* an error in an expression of the debugger, not in a compile */
#define REPORT_IN_EXPRESSION(message) (!COMPILING ? _REPORT_ERROR(message) : (void)0)
extern unsigned int far pascal FIND_MEMBER_POINTER_FUNCTION(unsigned int);   /* 131A:2454, only in the IDE:
                                           an expression (object .* pointer) for a member function */
extern unsigned int far pascal FIND_DEBUG_TYPE(unsigned int,unsigned int);   /* 131A:1AFC, only in the IDE:
                                           the struct, union, class or enum (second argument 1) of that name in
                                           the debugged program's symbol table, or 0 */
extern unsigned int far pascal RESOLVE_DEBUG_TYPE_NAME(void);   /* 131A:1C1C, only in the IDE: the current
                                           token as the name of a class of the debugged program */
extern unsigned int far pascal MAKE_DEBUG_NAME_NODE(unsigned int,unsigned int,unsigned char);   /* 131A:1916,
                                           only in the IDE: the node for name, class and 'global' (after ::) */
extern unsigned int far pascal MAKE_MODULE_NAME_NODE(unsigned int,unsigned int);   /* 131A:1648, only in the
                                        IDE: the node of a name in a module (names of both) */
extern unsigned int far pascal SELECT_DEBUG_MEMBER(unsigned int);        /* 131A:1F86, only in the IDE:
                                           the node object.member for the debugger (inferred) */
extern unsigned int far pascal MAKE_FUNCTION_LOCAL_NODE(unsigned int);   /* 131A:1C75, only in the IDE: the
                                           node function.name for a local variable of a function (inferred) */
extern unsigned int far pascal FIND_DEBUG_STATIC(unsigned int,unsigned int);   /* 131A:1A68, only in the IDE:
                                           an expression of the type (second argument) for the static of that
                                           name in the debugged program's symbol table, or 0 */
extern void far cdecl _REPORT_ERROR(unsigned int,...);
#define REPORT_WARNING ADD_WARNING_LINE     /* also in RTL.H */
extern void far SET_MODEL_POINTER_SIZES(void);   /* MODEL_FAR_DATA and MODEL_FAR_CODE, from the memory model */
/* a construct the compiler takes but the debugger's expressions do not */
#define NOT_IN_DEBUGGER(message) if(!COMPILING) _REPORT_ERROR(message);
/* what the project manager keeps for the file being compiled */
extern void far pascal ADD_PROJECT_DEPENDENCY(char far *,long);     /* 1281:22F8: a file read, and its time */
extern void far pascal SET_PROJECT_SEGMENT(unsigned int far *,unsigned int,int,long,unsigned int);
                                        /* 1281:26E4: pool and offset of the class name, number, size, last line */
#define SEGDEF_LAST_LINE 27             /* one more word in a segment's record (see OBJSEGS.C) */
#define SEGDEF_RECORD_SIZE 29
extern void far pascal SET_CODE_SEGMENT_LAST_LINE(unsigned int);
extern void far pascal STOP_COMPILING(int);   /* Ctrl-Break: the IDE's takes an argument */
#define ABORT_AFTER_BREAK() STOP_COMPILING(0)
/* a file's compile, as the IDE starts it */
extern void far pascal SHOW_FILE_IN_MESSAGES(char far *);   /* 12EC:1125, message window: its name, with the full path */
extern void far pascal APPLY_OPTION_TEXT(char far *);       /* 14C1:04AD: options as #pragma option takes them */
extern char far *IDE_DEFINES;           /* text of the "Defines" box, name=value;... */
extern char far *IDE_EXTRA_OPTIONS;     /* more options as text, or 0; its errors name
                                           "project override", so probably the project's for one source */
extern unsigned int far *CURRENT_FILE_POOL;  /* the pool in which CURRENT_FILE_NAME lies */
extern unsigned int STATUS_FILE_CHANGED;  /* 1 when the status window must show a new file name (inferred) */
extern unsigned int LINES_COMPILED;     /* for the status window */
extern unsigned int LOGICAL_COLUMN;     /* goes with LOGICAL_LINE, for the place of a message */
extern void far pascal SET_LOGICAL_COLUMN(void);        /* INPUT.C */
extern void far pascal STRING_TO_UPPER(char far *);     /* 0ED1:000B, in place */
#define MARK_LOGICAL_LINE() (LOGICAL_LINE=CURRENT_LINE,SET_LOGICAL_COLUMN())
/* the IDE's file functions take the segment through a pointer, because an open file may be an
   editor window's text, which the function loads into memory (inferred) */
extern int far pascal IDE_OPEN(unsigned int far *,unsigned int,int);                /* 12B5:0000 */
extern int far pascal IDE_READ(int,unsigned int far *,unsigned int,unsigned int);   /* 12B5:00E0 */
extern long far pascal IDE_LSEEK(int,long,int);                                     /* 12B5:01BE */
extern void far pascal IDE_CLOSE(unsigned int);                                     /* 12B5:017B */
/* handles from 901 up are editor texts there; IDE_CLOSE and IDE_LSEEK pass the others to DOS */
#if defined(IDE) && !defined(BC30)
#define RTL_CLOSE IDE_CLOSE
#endif
extern unsigned int ERROR_TOTAL;        /* a second count of the errors, for the message window */
extern unsigned char COMPILER_MODE,OPTION_COMPILE_VIA_ASM;
#ifndef BC30    /* there DEBUGTAB.H must be the first to declare it */
#define DEBUG_LANGUAGE cppProgram       /* this spelling gives its place in _BSS */
extern unsigned char DEBUG_LANGUAGE;    /* 1 when the debugged program is C++ (inferred) */
#endif
extern signed char DEBUG_INT_SIZE;      /* bytes in an int, for the debugger's types and character
                                           constants (inferred) */
#else
#ifdef TC101
#define SEGDEF_RECORD_SIZE (27+WORD_PAD)
#else
#define SEGDEF_RECORD_SIZE 27
#endif
#define COMPILING 1
#define MARK_LOGICAL_LINE() (LOGICAL_LINE=CURRENT_LINE)
#define NOT_IN_DEBUGGER(message)
#endif
