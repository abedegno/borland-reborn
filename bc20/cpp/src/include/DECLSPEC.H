/* DECLSPEC.H: the declarations and record layouts of parser/DECLSPEC.C. */
#ifndef DECLSPEC_H
#define DECLSPEC_H
#include "RTL.H"
#include "DATA.H"

extern unsigned int EXPR_POOL_SEG;
extern unsigned int SCOPE_POOL_SEG;
extern unsigned int NAME_POOL_SEG;
extern unsigned int CURRENT_TOKEN_VALUE;
extern unsigned int TOKEN_TYPE;
extern unsigned int CURRENT_TOKEN_RECORD;
extern unsigned char MODEL_FAR_CODE;
extern unsigned char DEFAULT_CALL_CONVENTION;
extern unsigned char OPTION_MEMORY_MODEL;
extern unsigned int far *BCC_TYPE_PTR;

/* What a declarator says besides the type: calling convention (cdecl 1, pascal 2, interrupt 4),
   distance (near, far, huge or a segment register) and flags (_loadds 2, _saveregs 0x10, ...). */
struct DeclAttributes { signed char convention,distance,flags; };
extern struct DeclAttributes EXPR_TEMP2;
/* The parser state that a nested declaration saves: 44 bytes from STRUCT_BODY_TYPE on. */
struct DeclContext { unsigned char bytes[44]; };
/* The current token: kind, flags, place in the source, and a value of ten bytes whose first
   word is the name of an identifier. */
struct TokenRecord {
    unsigned int kind;
    unsigned char flags;
    unsigned int location[3];
    unsigned int name;
    unsigned char payload[8];
};
/* The type words read so far (int, unsigned, long, const, ...). */
struct TypeWords {
    unsigned int primary,sign,size;
    unsigned char constant,changing;
};
/* Views of an array and of a function type record; both have the target type at 7. */
struct ArrayTypeView { unsigned char prefix[7]; unsigned int element; };
struct FunctionTypeView { unsigned char prefix[7]; unsigned int result; };

extern char far * far pascal NAME_TEXT_COPY(unsigned int);
extern void far pascal REPORT_DIAGNOSTIC(unsigned int,char far *,long);
extern void far pascal ADVANCE_TOKEN(void);
extern void far pascal REPORT_CURRENT_TOKEN(unsigned int);
extern void far pascal SKIP_TO_SYNC_TOKEN(unsigned int);
extern void far pascal PEEK_TOKEN(void);
extern unsigned int far pascal PARSE_ASSIGNMENT_EXPR(unsigned int);
extern unsigned char far pascal TOKEN_IS_TYPE_START(struct TokenRecord far *);
extern unsigned int far pascal CREATE_TYPE(unsigned int);
extern void far pascal PARSE_CONSTANT_EXPR_VALUE(unsigned int,long far *);
extern long far pascal TYPE_SIZE(unsigned int);

static unsigned char near pascal IS_VOID_PARAM_LIST(void);
static void near pascal PARSE_PARAM_LIST(unsigned int far *head,unsigned char far *variadic);
unsigned int far pascal PARSE_POINTER_DECLARATOR(register unsigned int type,struct DeclAttributes spec);
static unsigned int near pascal PARSE_ARRAY_DECLARATOR(unsigned char runtime,
    register unsigned int type,struct DeclAttributes spec);
unsigned int far pascal PARSE_FUNCTION_DECLARATOR(register unsigned int type,struct DeclAttributes spec);
static unsigned int near pascal ATTACH_DECLARATOR_BASE(register unsigned int declarator,
    register unsigned int base);
struct DeclAttributes far pascal PARSE_TYPE_MODIFIERS(struct DeclAttributes value);
void far pascal PARSE_DECLARATOR(unsigned int initial,register unsigned int mode,
    unsigned int far *type,unsigned int far *name,unsigned int far *scope,
    unsigned int far *owner,struct DeclAttributes far *spec,struct DeclAttributes far *scratch);
static unsigned char near pascal ACCEPT_TYPE_WORD(unsigned int context,
    struct TypeWords far *words,unsigned int far *type);
static unsigned int near pascal BUILD_BASIC_TYPE(struct TypeWords words,
    unsigned char named,unsigned int type);
static unsigned char near pascal MORE_TYPE_WORDS(register unsigned int primary);
void far pascal PARSE_DECL_SPECIFIERS(unsigned int context,unsigned int far *kind,
    unsigned char far *modifier1,unsigned char far *modifier2,unsigned int far *type,
    struct DeclAttributes far *spec,unsigned char far *named);

#endif
