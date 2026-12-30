/* target: ovr056_C83UNIT */
/* opts: -mm -O -Z -p -Y -B -Tm2 */
/* opts101: -a -mm -O -Z -p -Y -y */
/* Role: parser: external (file-level) declarations; declares functions, typedefs and
   variables, merges redeclarations, parses declaration initialisers. Entry points:
   SET_FUNCTION_SYMBOL_TYPE, MERGE_FUNCTION_DECLARATION, DECLARE_FUNCTION, DECLARE_TYPEDEF,
   DECLARE_VARIABLE, PARSE_DECL_INITIALIZER, PARSE_EXTERNAL_DECLARATIONS. Map of all
   sources: docs/SOURCE-MAP.md. */
#ifdef TC101       /* 1.01: PARSE_DECLARATOR reports one set of modifiers */
#define PARSE_DECLARATOR(initial,mode,type,name,scope,owner,spec,scratch) PARSE_DECLARATOR(initial,mode,type,name,scope,owner,spec)
#endif
#include <dos.h>
#include "BUILD.H"
#include "SYMCLASS.H"
#include "EXTDECL.H"
#include "MSG.H"
#include "TOKEN.H"
#include "POOL.H"
#include "OMF.H"
/* Overview: the top level of the C++ front end's parse (it also compiles C
   when CPP_MODE, the C++ language flag, is clear).
   PARSE_EXTERNAL_DECLARATIONS is called once per compile (from
   BEGIN_SESSION in INITPOOL.C): it initialises the parser and reads
   external declarations until end of input, handling extern "C" { ... }
   linkage blocks (PUSH_LINKAGE / POP_LINKAGE keep a stack of CURRENT_LINKAGE),
   then processes deferred work (inline bodies and the like) and runs the
   end-of-file symbol checks (CHECK_FILE_SYMBOLS, SYMSCAN.C).
   PARSE_EXTERNAL_DECLARATION parses one declaration: specifiers, then each declarator in
   turn, sending it to DECLARE_TYPEDEF, DECLARE_FUNCTION,
   COMPILE_FUNCTION_DEFINITION (FUNCDEF.C) when a body follows, or
   DECLARE_VARIABLE plus PARSE_DECL_INITIALIZER.  The same DECLARE_*
   functions serve local declarations too (STMTCPP.C).
   Storage classes are kept in bits 3-7 of SYM_STORAGE_CLASS; from how DECLARE_IN_SCOPE
   assigns them: 1 a global definition, 2 extern, 3 file static (or inline function), 4
   static inside a block, 5 auto (local), 6 a function (the symbol of a declared
   function starts as 6), 8 typedef, 9 a constant whose value is known (C++ const
   scalars), 10 probably a predeclared intrinsic. The storage class of a declaration is
   its token, TOK_NONE when none is given. */
#ifdef TC101       /* the two versions keep other variables in registers */
#define REGISTER_101 register
#define REGISTER_20
#else
#define REGISTER_101
#define REGISTER_20 register
#endif
#ifdef TC101       /* message: the '=' of an initializer is missing */
#define MSG_ASSIGN_MISSING 196
#else
#define MSG_ASSIGN_MISSING 197
#endif
#define HEAD(n) (*(unsigned int far *)MK_FP(NAME_POOL_SEG,(n)))
#define LW(n) (*(unsigned int far *)MK_FP(LINKAGE_STACK_POOL_SEG,(n)))
#define TEXT(n) ((char near *)(n))
#ifdef IDE                          /* the strings "friend" and "virtual" in DGROUP (see PARSE_EXTERNAL_DECLARATION) */
extern char near DATA_0702[],DATA_0709[];
#define FRIEND_TEXT DATA_0702
#define VIRTUAL_TEXT DATA_0709
extern void far pascal SET_CODE_SEGMENT_LAST_LINE(unsigned int line);
#elif defined(TC101)
#define FRIEND_TEXT DS_NUM(0x6B0)
#define VIRTUAL_TEXT DS_NUM(0x6B7)
#else
#define FRIEND_TEXT DS_NUM(0x702)
#define VIRTUAL_TEXT DS_NUM(0x709)
#endif


/* MOVE_TO_CURRENT_SCOPE: moves symbol input from the head list of its name into the
   current scope's name list, unless the current scope is the file scope
   (GLOBAL_SCOPE_NAMES); also sets its name-space kind to 1. Used in C when a
   block-scope extern refers to a symbol found elsewhere (DECLARE_IN_SCOPE). */
static void near pascal MOVE_TO_CURRENT_SCOPE(unsigned int input)
{
    register unsigned int record=input;
    register unsigned int symbol;
    unsigned int previous;

    SYM_B(record,SYM_STORAGE_CLASS)=(SYM_B(record,SYM_STORAGE_CLASS)&0xF8)|1;
    if(SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)!=GLOBAL_SCOPE_NAMES) {
        symbol=HEAD(SYM_W(record,SYM_NAME));
        previous=0;
        while(symbol!=record) {
            previous=symbol;
            symbol=SYM_W(symbol,SYM_NEXT);
        }
        if(!previous) HEAD(SYM_W(record,SYM_NAME))=SYM_W(record,SYM_NEXT);
        else SYM_W(previous,SYM_NEXT)=SYM_W(record,SYM_NEXT);
        SYM_W(record,SYM_NEXT)=SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES);
        SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES)=record;
    }
}

/* DECLARE_IN_SCOPE: finds or creates the symbol for a declaration of name in the
   current scope. token is the storage-class token, declaration the kind of thing
   declared (6 a function, 5 a variable, 3 or 4 a constant). An existing symbol is
   reused when the redeclaration is legal (extern after extern, a file-scope
   redeclaration, and so on), with the "previously declared" style diagnostics;
   otherwise a new symbol is created with the storage class worked out from token,
   declaration and scope (see the file overview). *selected receives the symbol,
   *created 1 if it is new. */
static void near pascal DECLARE_IN_SCOPE(unsigned int name,REGISTER_20 unsigned int token,
    REGISTER_101 unsigned int declaration,unsigned int far *selected,unsigned char far *created)
{
    unsigned int context;
    int kind;
    unsigned int new_kind;
    register unsigned int record;

    context=SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES);
    if(CPP_MODE) {
        record=FIND_NAME_IN_LIST(name,SCOPE_W(CURRENT_SCOPE,SCOPE_TAGS));
        if(record && (EXPR_FLAGS[TYPE_W(SYM_W(record,SYM_TYPE),TYPE_KIND)]&TAG_KIND) &&
           (TYPE_B(SYM_W(record,SYM_TYPE),TYPE_ATTRS)&TYPEF_CTOR) && declaration==0)
            REPORT_NAME_DIAGNOSTIC(MSG_MULTIPLE_DECLARATION,name);
    }
    record=FIND_NAME_IN_LIST(name,context);
    if(!CPP_MODE && !record &&
       (declaration==SK_FUNCTION || token==TOK_EXTERN || (context==GLOBAL_SCOPE_NAMES && token==TOK_NONE))) {
        record=FIND_SYMBOL_IN_NAMESPACE(name,1);
        if(!record) {
            record=FIND_SYMBOL_IN_NAMESPACE(name,0);
            if(record) MOVE_TO_CURRENT_SCOPE(record);
        }
    }
    if(record) {
        kind=(int)SYM_B(record,SYM_STORAGE_CLASS)>>3;
        if(token==TOK_STATIC) {
            if(!CPP_MODE && kind!=SC_STATIC && SYM_W(record,SYM_TYPE)!=0) {
                if(NOT_ANSI_FLAG) SYM_B(record,SYM_STORAGE_CLASS)=(SYM_B(record,SYM_STORAGE_CLASS)&7)|(SC_STATIC<<3);
                else REPORT_NAME_DIAGNOSTIC(MSG_WAS_PREVIOUSLY_138,name);
            }
        } else if((context==GLOBAL_SCOPE_NAMES && (kind==SC_GLOBAL || kind==SC_EXTERN)) ||
                  declaration==SK_FUNCTION || token==TOK_EXTERN) {
            if(declaration==SK_REAL_CONST || declaration==SK_INT_CONST) {
                declaration=SK_OBJECT;
                token=kind==SC_GLOBAL?TOK_NONE:TOK_EXTERN;
            }
            if(token==TOK_STATIC && (kind==SC_GLOBAL || kind==SC_EXTERN) &&
               (CPP_MODE==0 || (TYPE_B(SYM_W(record,SYM_TYPE),TYPE_ATTRS)&TYPEF_CONST)==0)) {
                REPORT_NAME_DIAGNOSTIC(MSG_DECLARED_BOTH_EXTERNAL,name);
                SYM_B(record,SYM_STORAGE_CLASS)=(SYM_B(record,SYM_STORAGE_CLASS)&7)|(SC_STATIC<<3);
            }
        } else if(token==TOK_AUTO && kind==SC_AUTO && SYM_W(record,SYM_STORAGE)==0) ;
        else record=0;
    }
    if(!record) {
        *created=1;
        record=BCC_TYPE_CREATE(name,declaration);
        new_kind=SC_AUTO;
        if(declaration==SK_INT_CONST || declaration==SK_REAL_CONST) new_kind=SC_ENUM_CONST;
        else if(token==TOK_STATIC && declaration!=SK_FUNCTION && context!=GLOBAL_SCOPE_NAMES) new_kind=SC_BLOCK_STATIC;
        else if(token==TOK_STATIC || token==TOK_INLINE) new_kind=SC_STATIC;
        else if(token==TOK_EXTERN || declaration==SK_FUNCTION) new_kind=SC_EXTERN;
        else if(context==GLOBAL_SCOPE_NAMES) new_kind=SC_GLOBAL;
        if(new_kind<SC_AUTO) KEEP_POOL_RECORDS(1);
        SYM_B(record,SYM_STORAGE_CLASS)=(SYM_B(record,SYM_STORAGE_CLASS)&7)|((new_kind&0x1F)<<3);
    } else *created=0;
    *selected=record;
}

/* SET_FUNCTION_SYMBOL_TYPE: gives function symbol record its type and storage class
   (static for static or inline, else extern), its pascal and far bits, and in C++ its
   inline kind, linkage and function kind (scope). main gets linkage 2 and must return
   int (relaxed checks allow void). */
void far pascal SET_FUNCTION_SYMBOL_TYPE(register unsigned int record,unsigned int scope,
                       register unsigned int type,unsigned int token)
{
    SYM_W(record,SYM_TYPE)=type;
    SYM_B(record,SYM_STORAGE_CLASS)=(SYM_B(record,SYM_STORAGE_CLASS)&7)|((((token==TOK_STATIC || token==TOK_INLINE)?SC_STATIC:SC_EXTERN)&0x1F)<<3);
    if(TYPE_B(type,TYPE_CALL_CONV)==CC_PASCAL) SYM_B(record,SYM_FLAGS)|=SFLAG_PASCAL;
    if(TYPE_B(type,TYPE_FUNC_FLAGS)&FUNCF_FAR) SYM_B(record,SYM_FLAGS)|=SFLAG_FAR;
    if(CPP_MODE) {
        SYM_W(record,SYM_VIRTUAL_INDEX)=0;
        SYM_B(record,SYM_INLINE_ACCESS)=(SYM_B(record,SYM_INLINE_ACCESS)&0xFC)|(((token==TOK_INLINE)?1:0)&3);
        SYM_W(record,SYM_LINKAGE)=(CURRENT_LINKAGE==0)?1:CURRENT_LINKAGE;
        SYM_W(record,SYM_FUNC_KIND)=scope;
    }
#ifdef TC101       /* 1.01 takes a member function named main for the program's main */
    if(SYM_W(record,SYM_NAME)==MAIN_SYMBOL) {
#else
    if(SYM_W(record,SYM_NAME)==MAIN_SYMBOL && CURRENT_CLASS_TYPE==0) {
#endif
        if(CPP_MODE) SYM_W(record,SYM_LINKAGE)=2;
        if(NOT_ANSI_FLAG && TYPE_W(TYPE_W(type,TYPE_TARGET),TYPE_KIND)==TK_VOID) return;
        if(!TYPES_COMPATIBLE(TYPE_W(type,TYPE_TARGET),INT_TYPE,1)) REPORT_CURRENT_TOKEN(MSG_MAIN_MUST_HAVE_RETURN);
    }
}

/* MERGE_FUNCTION_DECLARATION: checks a function declaration against an earlier one
   (previous, 0 if none). First checks the return type (no arrays or functions, no
   abstract class in C++). With no earlier declaration it only checks that default
   arguments are all at the end. In C++ an earlier function goes to BCC_TYPE_MATCH,
   which decides between redeclaration and a new overload (*changed set). In C the newer
   prototype replaces an old-style declaration and the types must be compatible. A
   non-function of the same name is a multiple declaration. */
void far pascal MERGE_FUNCTION_DECLARATION(unsigned int scope,REGISTER_20 unsigned int type,
    unsigned int far *selected,unsigned int previous,unsigned int token,
    unsigned char far *changed)
{
    unsigned char special;
    unsigned int previous_type;
    REGISTER_101 unsigned int target_type;
#ifndef TC101
    unsigned int marked_count;
    unsigned int parameter;
#endif
    register unsigned int old_record;

    old_record=previous;
#ifndef TC101
    marked_count=0;
    parameter=TYPE_W(type,TYPE_PARAMS);
#endif
    special=(TYPE_B(type,TYPE_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE)!=0;
    target_type=TYPE_W(type,TYPE_TARGET);
    if(TYPE_W(target_type,TYPE_KIND)==TK_ARRAY || TYPE_W(target_type,TYPE_KIND)==TK_FUNCTION)
        REPORT_CURRENT_TOKEN(MSG_FUNCTIONS_CANNOT);
    else if(CPP_MODE && (EXPR_FLAGS[TYPE_W(target_type,TYPE_KIND)]&TAG_KIND) &&
#ifdef TC101       /* 1.01 reads the class flags as a byte */
            (FAR_B(TAG_BODY_POOL_SEG,CLASS_BODY(target_type),TAG_CLASS_FLAGS)&TAGF_ABSTRACT))
#else
            (TAG_W(CLASS_BODY(target_type),TAG_CLASS_FLAGS)&TAGF_ABSTRACT))
#endif
        REPORT_DIAGNOSTIC(MSG_CANNOT_CREATE_VARIABLE,(char far *)CLASS_NAME_OF_TYPE(target_type),0L);

#ifndef TC101
    if(old_record &&
       ((SYM_W(*selected,SYM_TYPE)!=0 && TYPE_W(SYM_W(*selected,SYM_TYPE),TYPE_KIND)!=TK_FUNCTION) ||
        ((int)SYM_B(*selected,SYM_STORAGE_CLASS)>>3)==SC_TYPEDEF))
        *selected=ALLOC_SYMBOL_ENTRY(SYM_W(*selected,SYM_NAME),SC_PARAM);
#endif
    if(*selected!=old_record) SET_FUNCTION_SYMBOL_TYPE(*selected,scope,type,token);
    if(CPP_MODE && SYM_W(*selected,SYM_FUNC_KIND)!=0)
        BCC_TYPE_VALIDATE(*selected,type);

    if(old_record==0) {
        *changed=0;
#ifndef TC101
        while(parameter!=0) {
            if(FORMAL_W(parameter,FORMAL_DEFAULT_ARG)!=0) ++marked_count;
            else if(marked_count!=0) {
                REPORT_CURRENT_TOKEN(MSG_DEFAULT_VALUE_MISSING);
                break;
            }
            parameter=FORMAL_W(parameter,FORMAL_NEXT);
        }
#endif
        return;
    }
    previous_type=SYM_W(old_record,SYM_TYPE);
    if(old_record==EMIT_INTRINSIC_SYMBOL) {
        *changed=0;
        return;
    }
    if(previous_type==0 && ((int)SYM_B(old_record,SYM_STORAGE_CLASS)>>3)==SC_INTRINSIC) {
        SYM_W(old_record,SYM_TYPE)=type;
        *changed=0;
        return;
    }
    if(TYPE_W(previous_type,TYPE_KIND)==TK_FUNCTION) {
        if(CPP_MODE)
            BCC_TYPE_MATCH(old_record,type,CURRENT_LINKAGE,selected,changed);
        else {
            *changed=0;
            if(!special && !(SYM_B(old_record,SYM_FLAGS)&SFLAG_DEFINED) && CURRENT_SCOPE==GLOBAL_SCOPE)
                SYM_W(old_record,SYM_TYPE)=type;
            if(!TYPES_COMPATIBLE(type,previous_type,0)) REPORT_NAME_DIAGNOSTIC(MSG_TYPE_MISMATCH,SYM_W(old_record,SYM_NAME));
        }
        return;
    }
    REPORT_NAME_DIAGNOSTIC(MSG_MULTIPLE_DECLARATION,SYM_W(old_record,SYM_NAME));
}

/* DECLARE_FUNCTION: declares function name with type (no body). Storage class must be
   extern, static or inline (none and overload mean extern). In C++ a declaration with a
   different signature becomes a new overload chained through SYM_NEXT_OVERLOAD. *result
   receives the symbol, *created 1 if it is new. */
void far pascal DECLARE_FUNCTION(REGISTER_20 unsigned int type,unsigned int name,unsigned int scope,
    register unsigned int token,unsigned int far *result,unsigned char far *created)
{
    REGISTER_101 unsigned int previous;
    unsigned char changed;
    unsigned int record;
    if(token==TOK_NONE || token==TOK_OVERLOAD) token=TOK_EXTERN;
    if(token!=TOK_EXTERN && token!=TOK_STATIC && token!=TOK_INLINE) REPORT_NAME_DIAGNOSTIC(MSG_STORAGE_CLASS_NOT_131,TOKEN_NAMES[token]);
    DECLARE_IN_SCOPE(name,token,SK_FUNCTION,&record,created);
    previous=*created ? 0 : record;
    MERGE_FUNCTION_DECLARATION(scope,type,&record,previous,token,&changed);
    if(CPP_MODE) {
        if(SYM_W(record,SYM_TYPE)==0) {
            SET_FUNCTION_SYMBOL_TYPE(record,scope,type,token);
            changed=1;
        } else if(changed) {
            record=ALLOC_SYMBOL_ENTRY(name,SC_PARAM);
            SET_FUNCTION_SYMBOL_TYPE(record,scope,type,token);
            SYM_W(record,SYM_NEXT_OVERLOAD)=SYM_W(previous,SYM_NEXT_OVERLOAD);
            SYM_W(previous,SYM_NEXT_OVERLOAD)=record;
        }
    }
#ifdef TC101
    SYM_B(record,SYM_FUNC_FLAGS)=SYM_B(record,SYM_FUNC_FLAGS)|0x80;
#else
    SYM_W(record,SYM_FUNC_FLAGS)|=0x80;
#endif
    *result=record;
}

/* DECLARE_TYPEDEF: declares typedef name for type in the current scope (storage class
   SC_TYPEDEF).
   An unnamed struct takes the typedef name as its own in C++.  A typedef
   repeating an identical earlier one is accepted.  The declaration
   attributes (memory model modifiers and the like) are kept in the
   symbol's storage word, except for pointer types. */
void far pascal DECLARE_TYPEDEF(register unsigned int type,struct DeclAttributes attributes,
    unsigned int name)
{
    register unsigned int record;
    record=FIND_NAME_IN_LIST(name,SCOPE_W(CURRENT_SCOPE,SCOPE_NAMES));
    if(CPP_MODE && record==0) record=FIND_NAME_IN_LIST(name,SCOPE_W(CURRENT_SCOPE,SCOPE_TAGS));
    if(record==0) {
        record=BCC_TYPE_CREATE(name,1);
        SYM_W(record,SYM_TYPE)=type;
        SYM_B(record,SYM_STORAGE_CLASS)=(SYM_B(record,SYM_STORAGE_CLASS)&7)|(SC_TYPEDEF<<3);
        if(CPP_MODE && (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&TAG_KIND) && SYM_W(TAG_W(CLASS_BODY(type),TAG_SYMBOL),SYM_NAME)==0)
            SYM_W(TAG_W(CLASS_BODY(type),TAG_SYMBOL),SYM_NAME)=name;
    } else if(((SYM_B(record,SYM_STORAGE_CLASS)>>3)!=SC_TYPEDEF && ((SYM_B(record,SYM_STORAGE_CLASS)>>3)!=SC_TAG || !CPP_MODE)) ||
               !TYPES_COMPATIBLE(SYM_W(record,SYM_TYPE),type,0))
        REPORT_NAME_DIAGNOSTIC(MSG_MULTIPLE_DECLARATION,name);
    *(struct DeclAttributes far *)MK_FP(SYMBOL_POOL_SEG,record+SYM_STORAGE)=
#ifdef TC101       /* 1.01 keeps them for a pointer, too */
        attributes;
#else
        (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&POINTER_KIND) ? EXPR_TEMP2 : attributes;
#endif
}

#ifndef TC101
/* DEFER_DEFINITION: turns a tentative definition into an extern-like symbol whose
   storage is placed later (storage class SC_EXTERN, prepared flag 0x80), with far data
   flags for a far array. DECLARE_VARIABLE uses it for Windows programs instead of
   reserving the storage at once (why is not visible here). */
static void far pascal DEFER_DEFINITION(unsigned int input)
{
    register unsigned int record=input;
    register unsigned int prepared;
    SYM_B(record,SYM_STORAGE_CLASS)=(SYM_B(record,SYM_STORAGE_CLASS)&7)|(SC_EXTERN<<3);
    prepared=PREPARE_SYMBOL(record);
    SET_PREPARED_FLAGS(prepared,PREPF_COMMUNAL);
    if(TYPE_W(SYM_W(record,SYM_TYPE),TYPE_KIND)==TK_ARRAY && (TYPE_B(SYM_W(record,SYM_TYPE),TYPE_ATTRS)&TYPEF_FAR_ARRAY)) {
        SET_PREPARED_FLAGS(prepared,PREPF_FAR_DATA);
        CLEAR_PREPARED_FLAGS(prepared,4);
        SYM_B(record,SYM_FLAGS)|=SFLAG_FAR;
    }
}

#endif
/* DECLARE_VARIABLE: declares variable name of type input. token is the storage-class
   token, defining nonzero when an initializer follows, attributes the declaration
   modifiers. Returns the symbol. Main steps: a C++ const object without storage class
   becomes static (and, when initialised, an SC_ENUM_CONST symbol); incomplete types are
   reported; DECLARE_IN_SCOPE finds or creates the symbol; a new symbol gets its flags
   (register, defined, far data when far is requested, the data and BSS groups differ,
   or the object is large and automatic far data is on); in C++ a global declared
   without initializer reserves its storage at once (statics inside functions likewise);
   a redeclaration must have a compatible type and may move the object between near and
   far data. */
unsigned int far pascal DECLARE_VARIABLE(unsigned int input,unsigned int name,
    unsigned int token,unsigned char defining,DeclAttributes attributes)
{
    unsigned char created;
    unsigned int requested_kind;
    unsigned int record;
    unsigned int prepared;
    unsigned int previous_type;
    unsigned int amount;
    unsigned int temporary;
    register unsigned int type=input;
    register unsigned int kind;

    requested_kind=SK_OBJECT;
    if(CPP_MODE && (TYPE_B(type,TYPE_ATTRS)&TYPEF_CONST) && (token==TOK_NONE || token==TOK_STATIC)) {
        token=TOK_STATIC;
        if(defining) {
            if(EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&INTEGER_KIND) requested_kind=SK_INT_CONST;
            else if(EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&REAL_KIND) requested_kind=SK_REAL_CONST;
        } else REPORT_CURRENT_TOKEN(MSG_OBJECT_MUST);
    }
    if(TYPE_SIZE(type)==0L) {
        temporary=TYPE_W(type,TYPE_KIND)==TK_ARRAY?TYPE_W(type,TYPE_TARGET):type;
        if(TYPE_SIZE(temporary)==0L) {
            while(TYPE_W(temporary,TYPE_KIND)==TK_ARRAY) temporary=TYPE_W(temporary,TYPE_TARGET);
            if((EXPR_FLAGS[TYPE_W(temporary,TYPE_KIND)]&TAG_KIND) && TYPE_SIZE(temporary)==0L) {
                if(token!=TOK_EXTERN)
                    REPORT_NAME_DIAGNOSTIC(MSG_UNDEFINED_STRUCTURE,SYM_W(TAG_W(CLASS_BODY(temporary),TAG_SYMBOL),SYM_NAME));
            } else REPORT_NAME_DIAGNOSTIC(MSG_SIZE_UNKNOWN_ZERO,name);
        }
    }
    if(CPP_MODE && (TYPE_B(type,TYPE_ATTRS)&TYPEF_CTOR)) {
        temporary=type;
        while(TYPE_W(temporary,TYPE_KIND)==TK_ARRAY) temporary=TYPE_W(temporary,TYPE_TARGET);
#ifdef TC101
        if(FAR_B(TAG_BODY_POOL_SEG,CLASS_BODY(temporary),TAG_CLASS_FLAGS)&TAGF_ABSTRACT)
#else
        if(TAG_W(CLASS_BODY(temporary),TAG_CLASS_FLAGS)&TAGF_ABSTRACT)
#endif
            REPORT_DIAGNOSTIC(MSG_CANNOT_CREATE_VARIABLE,(char far *)FORMAT_TYPE(temporary),0L);
    }
    DECLARE_IN_SCOPE(name,token,requested_kind,&record,&created);
    if(requested_kind!=SK_OBJECT && (SYM_B(record,SYM_STORAGE_CLASS)>>3)==SC_ENUM_CONST) {
#ifndef TC101
        if(!created) REPORT_NAME_DIAGNOSTIC(MSG_VARIABLE_INITIALIZED,name);
#endif
        return record;
    }
    kind=SYM_B(record,SYM_STORAGE_CLASS)>>3;
    if(created!=0) {
        SYM_W(record,SYM_TYPE)=type;
        if((EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&POINTER_KIND) && (TYPE_B(type,TYPE_ATTRS)&TYPEF_REFERENCE) &&
            !defining && kind!=SC_EXTERN) REPORT_CURRENT_TOKEN(MSG_OBJECT_MUST);
        if(defining && kind==SC_EXTERN && CURRENT_SCOPE==GLOBAL_SCOPE) {
            SYM_B(record,SYM_STORAGE_CLASS)=(SYM_B(record,SYM_STORAGE_CLASS)&7)|(SC_GLOBAL<<3);
            kind=SC_GLOBAL;
        }
        if(token==TOK_REGISTER) SYM_B(record,SYM_FLAGS)|=SFLAG_REGISTER;
        if(kind==SC_STATIC || kind==SC_GLOBAL) SYM_B(record,SYM_FLAGS)|=SFLAG_DEFINED;
        if(defining) SYM_B(record,SYM_FLAGS)|=(SFLAG_INITIALIZED|SFLAG_DEFINED);
        if((attributes.convention==CC_PASCAL || (attributes.convention==0 && OPTION_CALLING_CONVENTION==1)) &&
            (kind==SC_GLOBAL || kind==SC_EXTERN)) SYM_B(record,SYM_FLAGS)|=SFLAG_PASCAL;
#ifdef TC101
        if(attributes.distance==DIST_FAR || DATA_BSS_GROUPS_DIFFER!=0 ||
            (OPTION_MEMORY_MODEL==MM_HUGE && kind==SC_EXTERN)) {
            if(CPP_MODE && (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&TAG_KIND) &&
                !(FAR_B(TAG_BODY_POOL_SEG,CLASS_BODY(type),TAG_CLASS_FLAGS)&TAGF_FAR_CLASS)) REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
#else
        if(attributes.distance==DIST_NEAR)
            SYM_B(record,SYM_FLAGS)|=SFLAG_REGISTER;
        else if(attributes.distance==DIST_FAR || DATA_BSS_GROUPS_DIFFER!=0 ||
            ((kind==SC_EXTERN || (kind==SC_GLOBAL && TYPE_SIZE(type)>=(long)FAR_DATA_THRESHOLD)) &&
             ((MODEL_FAR_DATA && OPTION_AUTO_FAR_DATA) || OPTION_MEMORY_MODEL==MM_HUGE))) {
            if(CPP_MODE && (EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&TAG_KIND) &&
                (TAG_W(CLASS_BODY(type),TAG_CLASS_FLAGS)&(TAGF_FAR_CLASS|TAGF_HUGE_CLASS))==0) REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
#endif
            SYM_B(record,SYM_FLAGS)|=SFLAG_FAR;
        }
        if(!defining && CPP_MODE && token==TOK_NONE) {
#ifdef TC101
            temporary=PREPARE_SYMBOL(record);
            SYM_B(record,SYM_FLAGS)|=(SFLAG_INITIALIZED|SFLAG_DEFINED);
#endif
            if(TYPE_W(type,TYPE_KIND)==TK_ARRAY && TYPE_SIZE(type)==0L) REPORT_NAME_DIAGNOSTIC(MSG_SIZE_UNKNOWN_ZERO,name);
#ifndef TC101
            if(OPTION_WINDOWS_MODE)
                DEFER_DEFINITION(record);
            else
#endif
            if(TYPE_W(type,TYPE_KIND)==TK_ARRAY && (TYPE_B(type,TYPE_ATTRS)&TYPEF_FAR_ARRAY)) {
                SYM_B(record,SYM_FLAGS)|=SFLAG_FAR;
                SET_SYMBOL_SEGMENT_HOOK(PREPARE_SYMBOL(record),DEFINE_HUGE_DATA_SEGMENTS(type));
                EMIT_HUGE_DATA(record);
            } else {
#ifndef TC101
                temporary=PREPARE_SYMBOL(record);
#endif
                STREAM_HOOK(GET_SYMBOL_SEGMENT_HOOK(temporary));
                ALIGN_OUTPUT_HOOK(TYPE_ALIGNMENT_HOOK(type));
                DEFINE_SYMBOL_HERE_HOOK(temporary);
                amount=(unsigned int)TYPE_SIZE(type);
                if(amount) RESERVE_BYTES_HOOK(amount);
            }
#ifndef TC101
            SYM_B(record,SYM_FLAGS)|=(SFLAG_INITIALIZED|SFLAG_DEFINED);
#endif
        }
        if(kind==SC_AUTO) {
            if(attributes.convention|attributes.distance|attributes.flags) REPORT_CURRENT_TOKEN(MSG_CONFLICTING_TYPE);
            previous_type=SYM_W(record,SYM_TYPE);
            if(CPP_MODE &&
                (!((EXPR_FLAGS[TYPE_W(previous_type,TYPE_KIND)]&POINTER_KIND) && TYPE_W(TYPE_W(previous_type,TYPE_TARGET),TYPE_KIND)==TK_FUNCTION)) &&
                TYPE_W(previous_type,TYPE_KIND)==TK_NEAR_PTR && TYPE_B(previous_type,TYPE_PTR_MODE)==TO_MEMBER)
                previous_type=MEMBER_PTR_CLASS_TYPE;
            if(TYPE_SIZE(type)!=0L) REGISTER_SYMBOL_VARIABLE(record);
            return record;
        }
        if(kind==SC_EXTERN || kind==SC_GLOBAL)
            return record;
        if(kind==SC_STATIC || kind==SC_BLOCK_STATIC) {
            if(TYPE_W(type,TYPE_KIND)==TK_ARRAY && (TYPE_B(type,TYPE_ATTRS)&TYPEF_FAR_ARRAY)) {
                SYM_B(record,SYM_FLAGS)|=SFLAG_FAR;
                SET_SYMBOL_SEGMENT_HOOK(PREPARE_SYMBOL(record),DEFINE_HUGE_DATA_SEGMENTS(type));
                if(CURRENT_SCOPE!=GLOBAL_SCOPE && !defining) EMIT_HUGE_DATA(record);
                return record;
            }
            if(attributes.distance==DIST_FAR ||
                ((OPTION_MEMORY_MODEL==MM_HUGE || DATA_BSS_GROUPS_DIFFER!=0) && !defining && attributes.distance!=DIST_NEAR))
                SYM_B(record,SYM_FLAGS)|=SFLAG_FAR;
            prepared=PREPARE_SYMBOL(record);
            if(attributes.distance==DIST_FAR) SET_SYMBOL_SEGMENT_HOOK(prepared,DEFINE_FAR_SEGMENT());
            if(CURRENT_SCOPE!=GLOBAL_SCOPE && !defining) {
                STREAM_HOOK(GET_SYMBOL_SEGMENT_HOOK(prepared));
                ALIGN_OUTPUT_HOOK(TYPE_ALIGNMENT_HOOK(type));
                DEFINE_SYMBOL_HERE_HOOK(prepared);
                amount=(unsigned int)TYPE_SIZE(type);
                if(amount==0) REPORT_DIAGNOSTIC(MSG_SIZE_UNKNOWN_ZERO,SYMBOL_NAME_TEXT(record),0L);
                else RESERVE_BYTES_HOOK(amount);
            }
        }
        return record;
    }
    if(!TYPES_COMPATIBLE(SYM_W(record,SYM_TYPE),type,0)) REPORT_NAME_DIAGNOSTIC(MSG_TYPE_MISMATCH,name);
    if(defining || token==TOK_NONE) {
        SYM_B(record,SYM_FLAGS)|=(SFLAG_DEFINED|SFLAG_USED);
        if(kind==SC_EXTERN) SYM_B(record,SYM_STORAGE_CLASS)=(SYM_B(record,SYM_STORAGE_CLASS)&7)|(SC_GLOBAL<<3);
#ifndef TC101
        if(OPTION_AUTO_FAR_DATA) {
            if(TYPE_SIZE(type)>=(long)FAR_DATA_THRESHOLD) {
                if(!(SYM_B(record,SYM_FLAGS)&(SFLAG_REGISTER|SFLAG_FAR))) {
                    SYM_B(record,SYM_FLAGS)|=SFLAG_FAR;
                    if(SYM_W(record,SYM_STORAGE)!=0) {
                        prepared=PREPARE_SYMBOL(record);
                        SET_SYMBOL_SEGMENT_HOOK(prepared,DEFINE_FAR_SEGMENT());
                        CLEAR_PREPARED_FLAGS(prepared,4);
                        SET_PREPARED_FLAGS(prepared,PREPF_FAR_DATA);
                    }
                }
            } else if(SYM_B(record,SYM_FLAGS)&SFLAG_FAR) {
                SYM_B(record,SYM_FLAGS)&=~SFLAG_FAR;
                if(SYM_W(record,SYM_STORAGE)!=0) {
                    prepared=PREPARE_SYMBOL(record);
                    SET_SYMBOL_SEGMENT_HOOK(prepared,DATA_SEGMENT_ID);
                    CLEAR_PREPARED_FLAGS(prepared,0x10);
                    SET_PREPARED_FLAGS(prepared,PREPF_NEAR_DATA);
                }
            }
        }
#endif
        if(defining || CPP_MODE) {
#ifdef TC101
            prepared=PREPARE_SYMBOL(record);
#endif
            if((SYM_B(record,SYM_FLAGS)&SFLAG_INITIALIZED) && kind!=SC_AUTO && kind!=SC_BLOCK_STATIC) REPORT_NAME_DIAGNOSTIC(MSG_VARIABLE_INITIALIZED,name);
#ifdef TC101
            SYM_B(record,SYM_FLAGS)|=SFLAG_INITIALIZED;
            if(kind!=SC_AUTO)
                SET_SYMBOL_SEGMENT_HOOK(prepared,DATA_SEGMENT_ID);
#endif
            if(!defining) {
#ifndef TC101
                if(OPTION_WINDOWS_MODE)
                    DEFER_DEFINITION(record);
                else
#endif
                if(TYPE_W(type,TYPE_KIND)==TK_ARRAY && (TYPE_B(type,TYPE_ATTRS)&TYPEF_FAR_ARRAY)) {
                    SYM_B(record,SYM_FLAGS)|=SFLAG_FAR;
                    SET_SYMBOL_SEGMENT_HOOK(prepared,DEFINE_HUGE_DATA_SEGMENTS(type));
                    EMIT_HUGE_DATA(record);
                } else {
#ifndef TC101
                    prepared=PREPARE_SYMBOL(record);
                    SET_SYMBOL_SEGMENT_HOOK(prepared,(SYM_B(record,SYM_FLAGS)&SFLAG_FAR)?DEFINE_FAR_SEGMENT():BSS_SEGMENT_ID);
#endif
                    STREAM_HOOK(GET_SYMBOL_SEGMENT_HOOK(prepared));
                    ALIGN_OUTPUT_HOOK(TYPE_ALIGNMENT_HOOK(type));
                    DEFINE_SYMBOL_HERE_HOOK(prepared);
                    amount=(unsigned int)TYPE_SIZE(type);
                    if(amount==0) REPORT_DIAGNOSTIC(MSG_SIZE_UNKNOWN_ZERO,SYMBOL_NAME_TEXT(record),0L);
                    else RESERVE_BYTES_HOOK(amount);
                }
            }
#ifndef TC101
            else if(SYM_B(record,SYM_FLAGS)&SFLAG_FAR)
                SET_SYMBOL_SEGMENT_HOOK(PREPARE_SYMBOL(record),DEFINE_FAR_SEGMENT());
            else if(kind!=SC_AUTO)
                SET_SYMBOL_SEGMENT_HOOK(PREPARE_SYMBOL(record),DATA_SEGMENT_ID);
            SYM_B(record,SYM_FLAGS)|=SFLAG_INITIALIZED;
#endif
        }
    }
    if(TYPE_SIZE(SYM_W(record,SYM_TYPE))==0L) SYM_W(record,SYM_TYPE)=type;
    return record;
}

/* PARSE_DECL_INITIALIZER: parses the initializer of variable record of type: a constant
   (SC_ENUM_CONST) through PARSE_CONST_INITIALIZER, a reference through INIT_REFERENCE,
   a class object needing construction (defining set by the caller) through
   INIT_CLASS_OBJECT, a scalar written "x(value)" or "= value" through
   PARSE_SCALAR_INITIALIZER, and aggregates through INIT_DECLARATOR (INITLIST.C). */
void far pascal PARSE_DECL_INITIALIZER(unsigned char defining,unsigned int type,unsigned int record)
{
#ifndef TC101
    unsigned char incomplete;
#endif
    register unsigned int current_type=type;
    register unsigned int current_record=record;

    if((SYM_B(current_record,SYM_STORAGE_CLASS)>>3)==SC_ENUM_CONST) {
        REQUIRE_TOKEN_ELSE_ERROR(TOK_ASSIGN,MSG_ASSIGN_MISSING);
        PARSE_CONST_INITIALIZER(current_record,current_type);
    } else if((EXPR_FLAGS[TYPE_W(current_type,TYPE_KIND)]&POINTER_KIND) && (TYPE_B(current_type,TYPE_ATTRS)&TYPEF_REFERENCE))
        INIT_REFERENCE(current_record,current_type);
    else if(defining)
        INIT_CLASS_OBJECT(current_record,current_type);
    else {
        if(CURRENT_TOKEN==TOK_LPAREN && (EXPR_FLAGS[TYPE_W(current_type,TYPE_KIND)]&SCALAR_KIND)) {
            PARSE_SCALAR_INITIALIZER(current_record,current_type);
            return;
        }
        REQUIRE_TOKEN_ELSE_ERROR(TOK_ASSIGN,MSG_ASSIGN_MISSING);
        if((EXPR_FLAGS[TYPE_W(current_type,TYPE_KIND)]&SCALAR_KIND) ||
            (CPP_MODE && TYPE_W(current_type,TYPE_KIND)!=TK_ARRAY && CURRENT_TOKEN!=TOK_LBRACE))
        {
            PARSE_SCALAR_INITIALIZER(current_record,current_type);
        }
        else {
#ifndef TC101
            incomplete=TYPE_W(current_type,TYPE_KIND)==TK_ARRAY && TYPE_SIZE(current_type)==0L &&
                !(SYM_B(current_record,SYM_FLAGS)&(SFLAG_REGISTER|SFLAG_FAR));
#endif
            INIT_DECLARATOR(current_record,current_type);
#ifndef TC101
            if(incomplete!=0 && OPTION_AUTO_FAR_DATA && TYPE_SIZE(current_type)>=(long)FAR_DATA_THRESHOLD)
                REPORT_DIAGNOSTIC(MSG_ARRAY_VARIABLE_NEAR,(char far *)FORMAT_SYMBOL(current_record),0L);
#endif
        }
    }
}

/* PARSE_EXTERNAL_DECLARATION: parses one external declaration (or an asm statement at
   file level).
   A declaration without declarators ("struct S { ... };") goes to
   BCC_TYPE_RELATION in C++, and in C must at least name a tag.  The
   position of each declarator is saved first, because a function
   definition needs the line where it started.  Errors set IN_ERROR_RECOVERY and
   skip to a synchronising token. */
static void near pascal PARSE_EXTERNAL_DECLARATION(void)
{
    unsigned int token;
    unsigned int type;
    unsigned int base;
    unsigned int name;
    unsigned int scope;
    unsigned int context;
    unsigned int record;
    unsigned char specified;
    unsigned char member;
    unsigned char defining;
    unsigned char created;
    unsigned char implicit;
    DeclAttributes attributes;
    DeclAttributes modifiers;
#ifndef TC101
    unsigned long after_name;
#endif
    unsigned char friend_flag;
    unsigned char virtual_flag;
    unsigned long position;
    unsigned int saved_token_line;
    unsigned int saved_token_file;
    unsigned int saved_context;
    register unsigned int count;

    saved_context=CURRENT_CLASS_TYPE;
    if(CURRENT_TOKEN==TOK_ASM) {
        PARSE_ASM_STATEMENT();
        TOKEN_TYPE=TOK_NONE;
        ADVANCE_TOKEN();
        return;
    }
    if(!(TYPE_FLAGS[CURRENT_TOKEN]&0x18)) {
        REPORT_CURRENT_TOKEN(MSG_DECLARATION_WAS);
        IN_ERROR_RECOVERY=1;
        ADVANCE_TOKEN();
        SKIP_TO_SYNC_TOKEN(TOK_EXTERN);
        return;
    }
    IN_ERROR_RECOVERY=0;
    token=TOK_NONE;
    type=0;
    attributes=EXPR_TEMP2;
    if(TOKEN_IS_TYPE_START(&CURRENT_TOKEN_RECORD)) {
        if(CURRENT_TOKEN!=TOK_IDENT || (PEEK_TOKEN(),TOKEN_TYPE)!=TOK_SCOPE) {
            PARSE_DECL_SPECIFIERS(0,&token,&friend_flag,&virtual_flag,&type,&attributes,&specified);
            if(friend_flag || virtual_flag || token==TOK_AUTO || token==TOK_REGISTER)
                /* match: DS:0702 and DS:0709 are the strings "friend" and "virtual", but they stay numbers:
                   with a name (a fixup) BC compiles this ?: differently.  The modding build
                   keeps these two words right only while the data before 0709h keeps its size. */
                REPORT_DIAGNOSTIC(MSG_STORAGE_CLASS_NOT_258,friend_flag ? (char far *)MK_FP(_DS,FRIEND_TEXT) :
                    virtual_flag ? (char far *)MK_FP(_DS,VIRTUAL_TEXT) : NAME_TEXT_COPY(TOKEN_NAMES[token]),0L);
        }
    }
    implicit=type==0;
    if(implicit) type=INT_TYPE;
    if(!(TYPE_FLAGS[CURRENT_TOKEN]&0x10) && TYPE_W(type,TYPE_KIND)!=TK_ENUM) {
        if(CPP_MODE) BCC_TYPE_RELATION(type,token);
        else if(EXPR_FLAGS[TYPE_W(type,TYPE_KIND)]&TAG_KIND) {
            if(SYM_W(TAG_W(CLASS_BODY(type),TAG_SYMBOL),SYM_NAME)==0) REPORT_CURRENT_TOKEN(MSG_DECLARATION_DOES_NOT_352);
        } else REPORT_CURRENT_TOKEN(MSG_DECLARATION_DOES_NOT);
        REQUIRE_TOKEN_ELSE_ERROR(TOK_SEMICOLON,MSG_DECLARATION_MISSING);
    } else {
        count=0;
        while(TYPE_FLAGS[CURRENT_TOKEN]&0x10) {
            modifiers=attributes;
            saved_token_line=CURRENT_TOKEN_LINE;
            saved_token_file=CURRENT_TOKEN_FILE;
            position=TOKEN_POSITION;
            ++count;
            PARSE_DECLARATOR(type,0,&base,&name,&scope,&context,&modifiers,&after_name);
            if(name==0) {
                REPORT_CURRENT_TOKEN(MSG_NEED_IDENTIFIER);
                goto next;
            }
            if(token==TOK_TYPEDEF) {
                if(implicit) REPORT_CURRENT_TOKEN(MSG_TYPE_NAME_EXPECTED);
                if(context) REPORT_NAME_DIAGNOSTIC(MSG_IDENTIFIER_CANNOT_HAVE,name);
                if(scope) REPORT_CURRENT_TOKEN(MSG_NEED_IDENTIFIER);
                else DECLARE_TYPEDEF(base,modifiers,name);
                goto next;
            }
            if(TYPE_W(base,TYPE_KIND)==TK_FUNCTION) {
                if(CURRENT_TOKEN==TOK_COMMA || CURRENT_TOKEN==TOK_SEMICOLON) {
                    if(TYPE_B(base,TYPE_ATTRS)&TYPEF_FAR_ARRAY) {
                        REPORT_CURRENT_TOKEN(MSG_PARAMETER_NAMES_ARE);
                        goto next;
                    }
                    if(context) {
                        REPORT_NAME_DIAGNOSTIC(MSG_CLASS_MEMBER_DECLARED,name);
                        goto next;
                    }
                    DECLARE_FUNCTION(base,name,scope,token,&record,&created);
                    goto next;
                }
                if(type==base && specified) REPORT_CURRENT_TOKEN(CPP_MODE ? MSG_FUNCTION_DEFINITION : MSG_FUNCTION_DEFINITION_387);
                if(count>1 && !NOT_ANSI_FLAG) REPORT_CURRENT_TOKEN(MSG_OTHER_OBJECTS_CANNOT);
                FUNCTION_DEF_POSITION=position;
                FUNCTION_DEF_LINE=saved_token_line;
                CURRENT_SOURCE_FILE=saved_token_file;
                COMPILE_FUNCTION_DEFINITION(base,context,name,scope,token,implicit,0);
                while(CURRENT_TOKEN==TOK_SEMICOLON) {
                    if(!NOT_ANSI_FLAG) REPORT_CURRENT_TOKEN(MSG_DECLARATION_TERMINATED);
                    ADVANCE_TOKEN();
                }
                return;
            }
            if(token==TOK_OVERLOAD) goto next;
            if(implicit && token==TOK_NONE) {
                REPORT_CURRENT_TOKEN(MSG_TYPE_NAME_EXPECTED);
                IN_ERROR_RECOVERY=1;
            }
            defining=CURRENT_TOKEN==TOK_ASSIGN || CURRENT_TOKEN==TOK_LPAREN;
            member=(TYPE_B(base,TYPE_ATTRS)&TYPEF_CTOR) && (token!=TOK_EXTERN || (defining && (TYPE_B(base,TYPE_ATTRS)&TYPEF_CONST)));
            defining|=member;
            if(context) {
                record=DEFINE_STATIC_DATA_MEMBER(base,context,name,token,defining);
                CURRENT_CLASS_TYPE=context;
                base=SYM_W(record,SYM_TYPE);
            } else record=DECLARE_VARIABLE(base,name,token,defining,modifiers);
            if(defining) PARSE_DECL_INITIALIZER(member,base,record);
            else if(CPP_MODE && token!=TOK_EXTERN && record)
                TEMP_DESTRUCTOR_LIST=REGISTER_TEMP_DESTRUCTOR(MAKE_SYMBOL_NODE(record),base,TEMP_DESTRUCTOR_LIST);
            CURRENT_CLASS_TYPE=saved_context;
next:
            ACCEPT_LIST_SEPARATOR(TOK_SEMICOLON);
        }
        REQUIRE_TOKEN_ELSE_ERROR(TOK_SEMICOLON,MSG_DECLARATION_MISSING);
    }
}

/* PUSH_LINKAGE: extern "C" (or the other language name): pushes CURRENT_LINKAGE and
   sets it from the string literal just read (1 or 2; any other name is an error and
   gives 0). */
static void near pascal PUSH_LINKAGE(void)
{
    char text[10];
    char far *p;
    int c;
    register unsigned int entry;
    register unsigned int index;

    index=0;
    entry=POOL_ALLOC_REUSE(&LINKAGE_STACK_POOL_SEG,4);
    LW(entry)=CURRENT_LINKAGE;
    LW(entry+2)=LINKAGE_STACK;
    LINKAGE_STACK=entry;
    p=text;
    while((c=NEXT_LITERAL_CHAR(index++))!=-1)
        if(p<text+9) *p++=c;
    *p=0;
    if(!STRING_COMPARE(text,TEXT(STR_C_7))) CURRENT_LINKAGE=1;
    else if(!STRING_COMPARE(text,TEXT(STR_C_8))) CURRENT_LINKAGE=2;
    else {
        CURRENT_LINKAGE=0;
        REPORT_CURRENT_TOKEN(MSG_UNKNOWN_LANGUAGE_MUST);
    }
    ADVANCE_TOKEN();
}

/* POP_LINKAGE: end of a linkage specification: pops CURRENT_LINKAGE. */
static void near pascal POP_LINKAGE(void)
{
    register unsigned int entry;
    if(LINKAGE_STACK==0) REPORT_CURRENT_TOKEN(MSG_UNEXPECTED);
    else {
        entry=LINKAGE_STACK;
        LINKAGE_STACK=LW(entry+2);
        CURRENT_LINKAGE=LW(entry);
        POOL_FREE_ITEM(&LINKAGE_STACK_POOL_SEG,entry);
    }
}

/* PARSE_EXTERNAL_DECLARATIONS: parses the whole compilation unit (see the file
   overview). An empty file is an error unless checks are relaxed; stray semicolons are
   skipped. */
void far pascal PARSE_EXTERNAL_DECLARATIONS(void)
{
    INIT_PARSER();
    if(CURRENT_TOKEN==0 && !NOT_ANSI_FLAG) REPORT_CURRENT_TOKEN(MSG_FILE_MUST_CONTAIN);
    while(CURRENT_TOKEN!=0) {
        while((NOT_ANSI_FLAG || CPP_MODE) && CURRENT_TOKEN==TOK_SEMICOLON) ADVANCE_TOKEN();
        if(CURRENT_TOKEN==0) break;
        if(CURRENT_TOKEN==TOK_EXTERN && (PEEK_TOKEN(),TOKEN_TYPE)==TOK_STRING) {
            ADVANCE_TOKEN();
            PUSH_LINKAGE();
            if(CURRENT_TOKEN==TOK_LBRACE) ADVANCE_TOKEN();
            else {
                if(CURRENT_TOKEN!=TOK_LBRACE && CURRENT_TOKEN!=0) PARSE_EXTERNAL_DECLARATION();
                POP_LINKAGE();
            }
        } else if(CURRENT_TOKEN==TOK_RBRACE) {
            POP_LINKAGE();
            ADVANCE_TOKEN();
        } else if(CURRENT_TOKEN!=TOK_LBRACE && CURRENT_TOKEN!=0) PARSE_EXTERNAL_DECLARATION();
        else {
            REPORT_CURRENT_TOKEN(MSG_DECLARATION_WAS);
            IN_ERROR_RECOVERY=1;
            ADVANCE_TOKEN();
            SKIP_TO_SYNC_TOKEN(TOK_EXTERN);
        }
    }
    if(CPP_MODE) PROCESS_DEFERRED_DECLS();
#ifdef IDE
    /* The IDE also keeps the source's last line in the code segment's record. */
    SET_CODE_SEGMENT_LAST_LINE(CURRENT_LINE-1);
#endif
    CHECK_FILE_SYMBOLS();
}
