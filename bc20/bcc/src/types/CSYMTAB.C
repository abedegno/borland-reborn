/* target: ovr131_C124UNIT */
/* Role: types and symbols (C mode): scopes and symbol table: lookup, declaring locals and
   globals, member lookup, unused/never-used/use-before-assign warnings. Entry points:
   CREATE_SCOPE, LOOKUP_SYMBOL, BCC_STMT_FIND2, DECLARE_SYMBOL, WARN_UNUSED_SYMBOLS,
   LOOKUP_MEMBER, ADD_STRUCT_MEMBER, BUILD_SYMBOL_OPERAND (+15 more). Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: the symbol table used when compiling C (not C++; C++ uses cpp/CPPSCOPE.C).
   It runs during parsing: the declaration parser (parser/CDECL.C) declares names here,
   the expression parser looks them up, and at the end of each block or function
   WARN_UNUSED_SYMBOLS gives the "never used" warnings.
   Data: C symbols are 16-byte CSYM_POOL_SEG records (CSYM_* fields). Their name space
   (CSYM_NAMESPACE) is 0 for ordinary names, 1 for labels and 2 for tags; their class
   (CSYM_CLASS) is one of the SC_ numbers. Global symbols hang on the name record
   (NAME_SYMBOLS chain of NAME_POOL_SEG, see types/NAMEPOOL.C), unnamed global ones on
   C_UNNAMED_GLOBAL_LIST; local symbols are kept in the symbol list (SCOPE_C_SYMBOLS) of
   a scope cell in SCOPE_POOL_SEG, and scope cells form a tree (child, sibling, parent)
   whose root is C_GLOBAL_SCOPE. An extern declared inside a block makes a real global
   symbol plus a local cell of class SC_EXTERN whose CSYM_TYPE word points at the global
   symbol; LOOKUP_SYMBOL follows that link.
   CSYM_FLAGS holds the CFLAG_ bits. CFLAG_FAR is what C_DECLARE_RUNTIME_SYMBOL sets for
   far helper calls; an extern with it gets the segment 0xFFFF (none known). The many
   small accessors at the end exist so that the back end can reach the C symbol fields
   through the hook table. */
/* opts: -mm -G -O -Z -p -Y -y -k- */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "SYMCLASS.H"
#include "MSG.H"
#include "POOL.H"
#ifdef TC101       /* the C layout is word aligned in 1.01 */
#undef TYPE_C_FUNC_FLAGS
#define TYPE_C_FUNC_FLAGS 0x09
#undef MEMB_C_TYPE
#define MEMB_C_TYPE 0x0A
#define C_MEMBER_RECORD_SIZE 12
#define REGISTER_20
#else
#define C_MEMBER_RECORD_SIZE 11
#define REGISTER_20 register
#endif

/* CREATE_SCOPE: makes a new, empty C scope cell as the first child of "owner" and
   returns it. The ListCell fields are SCOPE_C_CHILD, SCOPE_C_SIBLING, SCOPE_C_PARENT and
   SCOPE_C_SYMBOLS in that order. */

extern unsigned int  SCOPE_POOL_SEG;
extern unsigned int far pascal POOL_ALLOC_REUSE(unsigned int far *,unsigned int);
struct ListCell { unsigned int head,next,owner,reserved; };
unsigned int far pascal CREATE_SCOPE(register unsigned int owner)
{
    register unsigned int cell;
    cell=POOL_ALLOC_REUSE(&SCOPE_POOL_SEG,sizeof(struct ListCell));
    RTL_MEMSET(MK_FP(SCOPE_POOL_SEG,cell),0,sizeof(struct ListCell));
    ((struct ListCell far *)MK_FP(SCOPE_POOL_SEG,cell))->owner=owner;
    ((struct ListCell far *)MK_FP(SCOPE_POOL_SEG,cell))->next=((struct ListCell far *)MK_FP(SCOPE_POOL_SEG,owner))->head;
    ((struct ListCell far *)MK_FP(SCOPE_POOL_SEG,owner))->head=cell;
    return cell;
}

/* LOOKUP_SYMBOL: finds "name" in a name space, searching the scope input and its
   parents up to (not including) the global scope, then the global symbols (only those
   with CFLAG_VISIBLE). A local extern cell gives the global symbol it points at.
   Returns the CSYM record or 0. */

extern unsigned int NAME_POOL_SEG;
unsigned int far pascal LOOKUP_SYMBOL(unsigned int name,unsigned int input,unsigned char name_space)
{
    register unsigned int node;
    register unsigned int scope=input;
    while(scope!=0 && scope!=C_GLOBAL_SCOPE) {
        node=SCOPE_W(scope,SCOPE_C_SYMBOLS);
        while(node) {
            if(CSYM_W(node,CSYM_NAME)==name && CSYM_B(node,CSYM_NAMESPACE)==name_space) {
                if(CSYM_B(node,CSYM_CLASS)==SC_EXTERN)
                    return CSYM_W(node,CSYM_TYPE);
                else
                    return node;
            }
            node=CSYM_W(node,CSYM_NEXT);
        }
        scope=SCOPE_W(scope,SCOPE_C_PARENT);
    }
    node=NAME_W(name,NAME_SYMBOLS);
    while(node && CSYM_B(node,CSYM_NAMESPACE)!=name_space) node=CSYM_W(node,CSYM_NEXT);
    if(node && (CSYM_W(node,CSYM_FLAGS)&CFLAG_VISIBLE))
        return node;
    else
        return 0;
}

/* BCC_STMT_FIND2: like LOOKUP_SYMBOL but searches only the one scope given (used to
   check for a redeclaration in the same block, e.g. of a struct or enum tag). */

unsigned int far pascal BCC_STMT_FIND2(register unsigned int name,unsigned int scope,unsigned char kind)
{
    register unsigned int node;
    if(scope!=C_GLOBAL_SCOPE) {
        node=SCOPE_W(scope,SCOPE_C_SYMBOLS);
        while(node) {
            if(CSYM_W(node,CSYM_NAME)==name && CSYM_B(node,CSYM_NAMESPACE)==kind) {
                if(CSYM_B(node,CSYM_CLASS)==SC_EXTERN)
                    return CSYM_W(node,CSYM_TYPE);
                else
                    return node;
            }
            node=CSYM_W(node,CSYM_NEXT);
        }
        return 0;
    }
    node=NAME_W(name,NAME_SYMBOLS);
    while(node && CSYM_B(node,CSYM_NAMESPACE)!=kind) node=CSYM_W(node,CSYM_NEXT);
    if(node && (CSYM_W(node,CSYM_FLAGS)&CFLAG_VISIBLE))
        return node;
    else
        return 0;
}

/* DECLARE_SYMBOL: declares "name" (0 for an unnamed symbol) in "scope", name space and
   class, with "type", "segment" and "flags". Returns the symbol, which may be an
   existing one: at file level a redeclaration is merged into the old symbol after
   checking the classes (MSG_MULTIPLE_DECLARATION) and the types
   (TYPE_RECORDS_COMPATIBLE, MSG_TYPE_MISMATCH), and MERGE_DECLARED_TYPES keeps the more
   complete of the two types. In a block an extern is entered as a global symbol plus a
   local cell; any other redeclaration in the same block is an error. New symbols get
   default use flags by class, probably so that kinds of symbol that cannot be "unused"
   never trigger the warnings below. */

static unsigned int near pascal DECLARE_GLOBAL_VARIABLE(REGISTER_20 unsigned int name,unsigned int scope,unsigned char storage,unsigned int kind,unsigned int type,unsigned int value,unsigned int flags);
extern unsigned int CODE_SEGMENT_ID; extern unsigned int DIAG_NAME_BUFFER;
extern int far pascal TYPE_RECORDS_COMPATIBLE(unsigned int,unsigned int,signed char);
extern char far * far pascal NAME_TEXT_COPY(unsigned int);
static void near pascal REPORT_MULTIPLE_DECLARATION(unsigned int);
static unsigned int near pascal MERGE_DECLARED_TYPES(unsigned int,unsigned int);
#define TB(n) (*(unsigned char far *)MK_FP(TYPE_POOL,(n)))
unsigned int far pascal DECLARE_SYMBOL(register unsigned int name,unsigned int scope,unsigned char name_space,unsigned int class_number,unsigned int type,unsigned int segment,unsigned int flags)
{
    unsigned int cell;
    unsigned int is_far;
    register unsigned int node;
    is_far=flags&CFLAG_FAR;
    if(name) {
        /* file level: find an earlier symbol of the same name space (a typedef only
           counts if visible) */
        if(scope==C_GLOBAL_SCOPE) {
            for(node=NAME_W(name,NAME_SYMBOLS);node;node=CSYM_W(node,CSYM_NEXT)) {
                if(CSYM_B(node,CSYM_NAMESPACE)!=name_space)
                    continue;
                if(class_number!=SC_TYPEDEF) break;
                if(CSYM_W(node,CSYM_FLAGS)&CFLAG_VISIBLE) break;
            }
            if(node) {
                if((CSYM_W(node,CSYM_FLAGS)&CFLAG_HAS_DEFINITION) && (flags&CFLAG_HAS_DEFINITION)) {
                    REPORT_MULTIPLE_DECLARATION(name);
                    return node;
                }
                switch(class_number) {
                case SC_EXTERN:
                    if(CSYM_B(node,CSYM_CLASS)==SC_INTRINSIC) {
                        if(CSYM_W(node,CSYM_TYPE)==0) {
                            CSYM_W(node,CSYM_TYPE)=type;
                            return node;
                        }
                        break;
                    }
                    if(CSYM_B(node,CSYM_CLASS)!=SC_EXTERN && CSYM_B(node,CSYM_CLASS)!=SC_STATIC && CSYM_B(node,CSYM_CLASS)!=SC_GLOBAL)
                        REPORT_MULTIPLE_DECLARATION(name);
                    else if(is_far && CSYM_B(node,CSYM_CLASS)==SC_EXTERN && CSYM_W(node,CSYM_SEGMENT)!=0xffff) REPORT_MULTIPLE_DECLARATION(name);
                    break;
                case SC_GLOBAL:case SC_STATIC:
                    if(CSYM_B(node,CSYM_CLASS)!=SC_EXTERN && CSYM_B(node,CSYM_CLASS)!=SC_GLOBAL && CSYM_B(node,CSYM_CLASS)!=SC_STATIC) REPORT_MULTIPLE_DECLARATION(name);
                    else if(CSYM_B(node,CSYM_CLASS)!=SC_STATIC) {
                        CSYM_B(node,CSYM_CLASS)=class_number;
                        CSYM_W(node,CSYM_FLAGS)|=CFLAG_ASSIGNED;
                        if(class_number==SC_GLOBAL) CSYM_W(node,CSYM_FLAGS)|=CFLAG_USED;
                    }
                    if(flags&CFLAG_HAS_DEFINITION) CSYM_W(node,CSYM_SEGMENT)=segment;
                    break;
                default:
                    REPORT_MULTIPLE_DECLARATION(name);
                }
                CSYM_W(node,CSYM_FLAGS)|=CFLAG_VISIBLE|flags;
                if(!TYPE_RECORDS_COMPATIBLE(CSYM_W(node,CSYM_TYPE),type,0)) {
                    DIAG_NAME_BUFFER=0;
                    REPORT_ERROR(MSG_TYPE_MISMATCH,NAME_TEXT_COPY(name));
                } else CSYM_W(node,CSYM_TYPE)=MERGE_DECLARED_TYPES(type,CSYM_W(node,CSYM_TYPE));
                return node;
            }
        } else {
            for(node=SCOPE_W(scope,SCOPE_C_SYMBOLS);node;node=CSYM_W(node,CSYM_NEXT)) {
                if(CSYM_W(node,CSYM_NAME)==name && CSYM_B(node,CSYM_NAMESPACE)==name_space) break;
            }
            if(class_number==SC_EXTERN) {
                if(node) {
                    if(CSYM_B(node,CSYM_CLASS)!=SC_EXTERN) REPORT_MULTIPLE_DECLARATION(name);
                    node=CSYM_W(node,CSYM_TYPE);
                    if(!TYPE_RECORDS_COMPATIBLE(CSYM_W(node,CSYM_TYPE),type,0)) {
                        DIAG_NAME_BUFFER=0;
                        REPORT_ERROR(MSG_TYPE_MISMATCH,NAME_TEXT_COPY(name));
                    } else CSYM_W(node,CSYM_TYPE)=MERGE_DECLARED_TYPES(type,CSYM_W(node,CSYM_TYPE));
                } else {
                    node=DECLARE_GLOBAL_VARIABLE(name,C_GLOBAL_SCOPE,name_space,class_number,type,segment,flags);
                    cell=POOL_ALLOC_REUSE(&CSYM_POOL_SEG,0x10);
                    RTL_MEMSET(MK_FP(CSYM_POOL_SEG,cell),0,0x10);
                    CSYM_W(cell,CSYM_TYPE)=node;
                    CSYM_B(cell,CSYM_CLASS)=SC_EXTERN;
                    CSYM_W(cell,CSYM_NAME)=name;
                    CSYM_W(cell,CSYM_FLAGS)=CSYM_W(node,CSYM_FLAGS);
                    CSYM_W(cell,CSYM_NEXT)=SCOPE_W(scope,SCOPE_C_SYMBOLS);
                    SCOPE_W(scope,SCOPE_C_SYMBOLS)=cell;
                }
                return node;
            } else if(node) {
                REPORT_MULTIPLE_DECLARATION(name);
                return node;
            }
        }
    }
/* create a new symbol: at file level on the name's chain (or the unnamed list) ... */
    if(scope==C_GLOBAL_SCOPE) {
        node=POOL_ALLOC_REUSE(&CSYM_POOL_SEG,0x10);
        RTL_MEMSET(MK_FP(CSYM_POOL_SEG,node),0,0x10);
        if(name) {
            CSYM_W(node,CSYM_NEXT)=NAME_W(name,NAME_SYMBOLS);
            NAME_W(name,NAME_SYMBOLS)=node;
        } else {
            CSYM_W(node,CSYM_NEXT)=C_UNNAMED_GLOBAL_LIST;
            C_UNNAMED_GLOBAL_LIST=node;
        }
        CSYM_B(node,CSYM_CLASS)=class_number;
        CSYM_W(node,CSYM_TYPE)=type;
        CSYM_W(node,CSYM_NAME)=name;
        CSYM_B(node,CSYM_NAMESPACE)=name_space;
        CSYM_W(node,CSYM_SEGMENT)=segment;
        CSYM_W(node,CSYM_FLAGS)=CFLAG_VISIBLE|flags;
        if(!is_far && TB(CSYM_W(node,CSYM_TYPE))==TK_FUNCTION) CSYM_W(node,CSYM_SEGMENT)=CODE_SEGMENT_ID;
        switch(class_number) {
        case SC_STATIC:
            CSYM_W(node,CSYM_FLAGS)|=CFLAG_ASSIGNED;
            break;
        case SC_PSEUDO_REG:case SC_INTRINSIC:
            CSYM_W(node,CSYM_FLAGS)|=(CFLAG_ASSIGNED|CFLAG_USED);
            break;
        case SC_EXTERN:
            if(is_far)
                CSYM_W(node,CSYM_SEGMENT)=0xffff;
            break;
        case SC_GLOBAL:case SC_TYPEDEF:case SC_ENUM_CONST:
            CSYM_W(node,CSYM_FLAGS)|=(CFLAG_ASSIGNED|CFLAG_USED);
        }
        return node;
    } else {
        node=POOL_ALLOC_REUSE(&CSYM_POOL_SEG,0x10);
        RTL_MEMSET(MK_FP(CSYM_POOL_SEG,node),0,0x10);
        CSYM_W(node,CSYM_NEXT)=SCOPE_W(scope,SCOPE_C_SYMBOLS);
        SCOPE_W(scope,SCOPE_C_SYMBOLS)=node;
        CSYM_B(node,CSYM_CLASS)=class_number;
        CSYM_W(node,CSYM_TYPE)=type;
        CSYM_W(node,CSYM_NAME)=name;
        CSYM_W(node,CSYM_SEGMENT)=segment;
        CSYM_W(node,CSYM_FLAGS)=flags;
        CSYM_B(node,CSYM_NAMESPACE)=name_space;
        switch(class_number) {
        case SC_TYPEDEF:case SC_ENUM_CONST:
            CSYM_W(node,CSYM_FLAGS)|=CFLAG_USED;
        case SC_BLOCK_STATIC:
            CSYM_W(node,CSYM_FLAGS)|=CFLAG_ASSIGNED;
        }
        return node;
    }
}
#undef TB

/* DECLARE_GLOBAL_VARIABLE: the file-level half of a block-level extern declaration:
   finds the global symbol of that name and name space (skipping typedefs) and merges
   with it, or appends a new extern global symbol at the end of the name's chain. */

#define TB(n) (*(unsigned char far *)MK_FP(TYPE_POOL,(n)))
static unsigned int near pascal DECLARE_GLOBAL_VARIABLE(REGISTER_20 unsigned int name,unsigned int scope,unsigned char name_space,unsigned int class_number,unsigned int type,unsigned int segment,unsigned int flags)
{
    unsigned int prev;
    unsigned int is_far;
    register unsigned int node;
    is_far=flags&CFLAG_FAR;
    prev=0;
    for(node=NAME_W(name,NAME_SYMBOLS);node;node=CSYM_W(node,CSYM_NEXT)) {
        /* match: the label at the loop step makes the compiler load ES again there */
        if(CSYM_B(node,CSYM_NAMESPACE)!=name_space) goto next;
        if(CSYM_B(node,CSYM_CLASS)!=SC_TYPEDEF) break;
    next:
        prev=node;
    }
    if(node) {
        if(CSYM_B(node,CSYM_CLASS)==SC_INTRINSIC) {
            if(CSYM_W(node,CSYM_TYPE)==0) {
                CSYM_W(node,CSYM_TYPE)=type;
                return node;
            }
        } else if(CSYM_B(node,CSYM_CLASS)!=SC_EXTERN && CSYM_B(node,CSYM_CLASS)!=SC_STATIC && CSYM_B(node,CSYM_CLASS)!=SC_GLOBAL)
            REPORT_MULTIPLE_DECLARATION(name);
        else if(is_far && CSYM_B(node,CSYM_CLASS)==SC_EXTERN && CSYM_W(node,CSYM_SEGMENT)!=0xffff)
            REPORT_MULTIPLE_DECLARATION(name);
        CSYM_W(node,CSYM_FLAGS)|=flags;
        if(!TYPE_RECORDS_COMPATIBLE(CSYM_W(node,CSYM_TYPE),type,0)) {
            DIAG_NAME_BUFFER=0;
            REPORT_ERROR(MSG_TYPE_MISMATCH,NAME_TEXT_COPY(name));
        } else
            CSYM_W(node,CSYM_TYPE)=MERGE_DECLARED_TYPES(type,CSYM_W(node,CSYM_TYPE));
        return node;
    }
    {
        node=POOL_ALLOC_REUSE(&CSYM_POOL_SEG,0x10);
        RTL_MEMSET(MK_FP(CSYM_POOL_SEG,node),0,0x10);
        if(prev==0) NAME_W(name,NAME_SYMBOLS)=node;
        else CSYM_W(prev,CSYM_NEXT)=node;
        CSYM_B(node,CSYM_CLASS)=SC_EXTERN;
        CSYM_W(node,CSYM_TYPE)=type;
        CSYM_W(node,CSYM_NAME)=name;
        CSYM_B(node,CSYM_NAMESPACE)=name_space;
        CSYM_W(node,CSYM_FLAGS)=flags;
        if(is_far) CSYM_W(node,CSYM_SEGMENT)=0xffff;
        else if(TB(CSYM_W(node,CSYM_TYPE))==TK_FUNCTION) CSYM_W(node,CSYM_SEGMENT)=CODE_SEGMENT_ID; else CSYM_W(node,CSYM_SEGMENT)=segment;
    }
    return node;
}
#undef TB

/* REPORT_MULTIPLE_DECLARATION: reports MSG_MULTIPLE_DECLARATION for name. */

static void near pascal REPORT_MULTIPLE_DECLARATION(unsigned int name)
{
    DIAG_NAME_BUFFER=0;
    REPORT_ERROR(MSG_MULTIPLE_DECLARATION,NAME_TEXT_COPY(name));
}

/* WARN_UNUSED_SYMBOLS: called when the scope cell "list" closes. For each named symbol:
   a struct/union tag whose size is still 0 gets "undefined structure" (enum tags are
   skipped); local extern cells are skipped; a symbol assigned but never used gets
   "parameter never used" for a parameter (unless #pragma argsused is pending) or
   "assigned a value that is never used" for anything outside the label name space; a
   symbol with neither flag gets "declared but never used". struct Record is the CSYM
   record by its field names. */

typedef unsigned int word;
extern char  PRAGMA_ARGSUSED_PENDING;
struct List { word head,next,owner,records; };
struct Record { word next,name; unsigned char name_space,class_number; word flags,type; };
struct Type { unsigned char kind,pad[2]; word size; };
#define SYMBOL(n) ((struct Record far *)MK_FP(CSYM_POOL_SEG,n))
#define TYPE(n) ((struct Type far *)MK_FP(TYPE_POOL,n))
void far pascal WARN_UNUSED_SYMBOLS(REGISTER_20 word list)
{
    register word record;
#ifdef TC101
    record=SCOPE_W(list,SCOPE_C_SYMBOLS);
#else
    record=((struct List far *)MK_FP(SCOPE_POOL_SEG,list))->records;
#endif
    for(;record;record=SYMBOL(record)->next) {
        if(!SYMBOL(record)->name) continue;
        if(SYMBOL(record)->class_number==SC_TAG) {
            if(TYPE(SYMBOL(record)->type)->kind!=TK_ENUM && TYPE(SYMBOL(record)->type)->size==0) {
                DIAG_NAME_BUFFER=0;
                REPORT_WARNING(MSG_UNDEFINED_STRUCTURE_383,NAME_TEXT_COPY(SYMBOL(record)->name));
            }
            continue;
        }
        if(SYMBOL(record)->class_number!=SC_EXTERN && SYMBOL(record)->name!=0) {
            if((SYMBOL(record)->flags&(CFLAG_ASSIGNED|CFLAG_USED))==CFLAG_ASSIGNED) {
                if(SYMBOL(record)->class_number==SC_PARAM) {
                    if(!((int)PRAGMA_ARGSUSED_PENDING)) {
                        DIAG_NAME_BUFFER=0;
                        REPORT_WARNING(MSG_PARAMETER_NEVER_USED,NAME_TEXT_COPY(SYMBOL(record)->name));
                    }
                } else if(SYMBOL(record)->name_space!=1) {
                    DIAG_NAME_BUFFER=0;
                    REPORT_WARNING(MSG_ASSIGNED_VALUE_THAT,NAME_TEXT_COPY(SYMBOL(record)->name));
                }
            } else if(!(SYMBOL(record)->flags&(CFLAG_ASSIGNED|CFLAG_USED))) {
                DIAG_NAME_BUFFER=0;
                REPORT_WARNING(MSG_DECLARED_BUT_NEVER,NAME_TEXT_COPY(SYMBOL(record)->name));
            }
        }
    }
}
#undef SYMBOL
#undef TYPE

/* MERGE_DECLARED_TYPES: of two compatible declarations of one symbol, picks the type to
   keep: for functions the one with a parameter list (or with a prototype), for arrays
   the one with a known size; otherwise the first. */

static unsigned int near pascal MERGE_DECLARED_TYPES(unsigned int first,unsigned int second)
{
#ifdef TC101
#define right second
    register unsigned int left=first;
#else
    register unsigned int left=first,right=second;
#endif
    if(TYPE_B(left,TYPE_C_KIND)==TK_FUNCTION) {
#ifdef TC101
        if(TYPE_W(left,TYPE_C_PARAMS)==0)
#else
        if(TYPE_W(left,TYPE_C_PARAMS)==0 && (TYPE_W(right,TYPE_C_PARAMS)!=0 || (TYPE_B(right,TYPE_C_FUNC_FLAGS)&FUNCF_NO_PROTOTYPE)==0))
#endif
            return right;
        return left;
    } else {
        if(TYPE_B(left,TYPE_C_KIND)==TK_ARRAY) {
            if(TYPE_UL(left,TYPE_C_SIZE)==0L)
                return right;
            else return left;
        } else
            return left;
    }
}
#ifdef TC101
#undef right
#endif

/* LOOKUP_MEMBER: finds the struct or union member "name". With a struct type, searches
   its member list. With type 0 (the left operand of . or -> is not a struct, which old
   C allowed, and the inline assembler) it searches the members of every struct tag
   visible from scope input, then of all global tags; the search stops at the first
   member of the same name that has a different offset or type. Returns the member
   record (or 0). */

static int near pascal FIND_MEMBER_IN_SCOPE(unsigned int,unsigned int,unsigned int far *);
unsigned int far pascal LOOKUP_MEMBER(unsigned int name,unsigned int input,unsigned int type)
{
    unsigned int found;
    register unsigned int node;
    register unsigned int scope;
    if(type) {
        node=TYPE_W(type,TYPE_C_MEMBERS);
        while(node) {
            if(MEMBER_W(node,MEMB_NAME)==name) break;
            node=MEMBER_W(node,MEMB_NEXT);
        }
        return node;
    }
    found=0;
    scope=input;
    while(scope) {
        if(!FIND_MEMBER_IN_SCOPE(scope,name,&found)) return found;
        scope=SCOPE_W(scope,SCOPE_C_PARENT);
    }
    if(!FIND_MEMBER_IN_SCOPE(C_GLOBAL_SCOPE,name,&found)) return found;
    return found;
}

/* FIND_MEMBER_IN_STRUCT: looks for "name" in the members of the tag symbol owner. The
   first match is stored in *found; returns 0 when a later match conflicts with it
   (different offset or type), else 1. */

static int near pascal FIND_MEMBER_IN_STRUCT(unsigned int owner,unsigned int name,unsigned int far *found)
{
    register unsigned int node;
    node=TYPE_W(CSYM_W(owner,CSYM_TYPE),TYPE_C_MEMBERS);
    while(node) {
        if(MEMBER_W(node,MEMB_NAME)==name) {
            if(*found==0) {
                *found=node;return 1;
            } else if(MEMBER_W(*found,MEMB_C_OFFSET)!=MEMBER_W(node,MEMB_C_OFFSET) ||
               !TYPE_RECORDS_COMPATIBLE(MEMBER_W(*found,MEMB_C_TYPE),MEMBER_W(node,MEMB_C_TYPE),0)) return 0;
        }
        node=MEMBER_W(node,MEMB_NEXT);
    }
    return 1;
}

/* FIND_MEMBER_IN_SCOPE: runs FIND_MEMBER_IN_STRUCT over every tag of one scope; for the
   global scope that means walking the whole name hash table and then the unnamed list.
   Returns 0 to stop the search (conflict), else 1. */

extern unsigned int HASH_CHAIN_LINK_SEG;
extern unsigned int near  NAME_HASH_TABLE[];
static int near pascal FIND_MEMBER_IN_STRUCT(unsigned int,unsigned int,unsigned int far *);
static int near pascal FIND_MEMBER_IN_SCOPE(unsigned int scope,unsigned int name,unsigned int far *found)
{
    register unsigned int symbol;
    int bucket;
    register unsigned int tag;
    register unsigned int chain;
    if(scope==C_GLOBAL_SCOPE) {
        for(bucket=0;bucket<0x400;bucket++) {
            for(chain=NAME_HASH_TABLE[bucket];chain;chain=HLINK_W(chain,HLINK_NEXT)) {
                for(tag=NAME_W(chain,NAME_SYMBOLS);tag;tag=CSYM_W(tag,CSYM_NEXT)) {
                    if(CSYM_B(tag,CSYM_CLASS)!=SC_TAG)
                        continue;
                    if(!FIND_MEMBER_IN_STRUCT(tag,name,found))
                        return 0;
                }
            }
        }
        for(symbol=C_UNNAMED_GLOBAL_LIST;symbol;symbol=CSYM_W(symbol,CSYM_NEXT)) {
            if(CSYM_B(symbol,CSYM_CLASS)!=SC_TAG)
                continue;
            if(!FIND_MEMBER_IN_STRUCT(symbol,name,found))
                return 0;
        }
        return 1;
    }
    for(symbol=SCOPE_W(scope,SCOPE_C_SYMBOLS);symbol;symbol=CSYM_W(symbol,CSYM_NEXT)) {
        if(CSYM_B(symbol,CSYM_CLASS)!=SC_TAG)
            continue;
        if(!FIND_MEMBER_IN_STRUCT(symbol,name,found))
            return 0;
    }
    return 1;
}

/* ADD_STRUCT_MEMBER: adds a member to a struct/union/enum member list (head; 0 for an
   empty list): name, offset (or an enumerator's value), bit offset, bit width, type and
   MEMB_C_FLAGS byte. A duplicate name is reported and the old member returned;
   otherwise returns the (possibly new) list head. */

unsigned int far pascal ADD_STRUCT_MEMBER(unsigned int name,unsigned int head,unsigned int type,unsigned int offset,unsigned char bit_offset,unsigned char bit_width,unsigned char member_flags)
{
    register unsigned int node=head;
    register unsigned int created;
    if(node) {
        for(;;) {
            if(MEMBER_W(node,MEMB_NAME)==name) {REPORT_MULTIPLE_DECLARATION(name);return node;}
            if(MEMBER_W(node,MEMB_NEXT)==0) break;
            node=MEMBER_W(node,MEMB_NEXT);
        }
    }
    created=POOL_ALLOC_REUSE(&MEMBER_SEGMENT,C_MEMBER_RECORD_SIZE);
    if(node) MEMBER_W(node,MEMB_NEXT)=created;
    else head=created;
    MEMBER_W(created,MEMB_NEXT)=0;
    MEMBER_W(created,MEMB_NAME)=name;
    MEMBER_W(created,MEMB_C_OFFSET)=offset;
    MEMBER_B(created,MEMB_C_BIT_OFFSET)=bit_offset;
    MEMBER_B(created,MEMB_C_BIT_WIDTH)=bit_width;
    MEMBER_W(created,MEMB_C_TYPE)=type;
    MEMBER_B(created,MEMB_C_FLAGS)=member_flags;
    return head;
}

/* BUILD_SYMBOL_OPERAND: builds the expression leaf for identifier "name" through the
   back-end node hooks. A pseudo-register gives a node with the symbol's offset; an
   intrinsic (fatal if it has no type yet) and every variable with a fixed address an
   EOP_SYMBOL node; autos and parameters an EOP_LOCAL node; an enumerator an int
   constant of its value. Anything else (a typedef name) is an error that returns an
   empty node. Returns 0 when the name is not declared. */

extern unsigned int far pascal LOOKUP_SYMBOL(unsigned int,unsigned int,unsigned char);
extern unsigned int (far pascal *NEW_SYMBOL_NODE_HOOK)(unsigned int,unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int (far pascal *NEW_CONST_NODE_HOOK)(unsigned int,long);
extern unsigned int (far pascal *NEW_EXPR_NODE_HOOK)(unsigned int,unsigned int,unsigned int,unsigned int);
extern unsigned int (far pascal *MODE_HOOK)(unsigned int);
unsigned int far pascal BUILD_SYMBOL_OPERAND(unsigned int name,unsigned int scope,unsigned char name_space)
{
    unsigned int type;
    register unsigned int node;
    register unsigned int result;
    node=LOOKUP_SYMBOL(name,scope,name_space);
    if(node==0) return 0;
    type=CSYM_W(node,CSYM_TYPE);
    switch(CSYM_B(node,CSYM_CLASS)) {
    case SC_PSEUDO_REG:result=NEW_SYMBOL_NODE_HOOK(EOP_REGISTER,type,node,CSYM_W(node,CSYM_OFFSET),CSYM_W(node,CSYM_FLAGS));break;
    case SC_INTRINSIC:
        if(CSYM_W(node,CSYM_TYPE)==0) REPORT_FATAL(MSG_BAD_CALL_INTRINSIC);
        case SC_GLOBAL:case SC_EXTERN:case SC_STATIC:case SC_BLOCK_STATIC:result=NEW_SYMBOL_NODE_HOOK(EOP_SYMBOL,type,node,0,CSYM_W(node,CSYM_FLAGS));break;
    case SC_AUTO:case SC_PARAM:result=NEW_SYMBOL_NODE_HOOK(EOP_LOCAL,type,node,0,CSYM_W(node,CSYM_FLAGS));break;
    case SC_ENUM_CONST:result=NEW_CONST_NODE_HOOK(MODE_HOOK(TK_INT),(long)(int)CSYM_W(node,CSYM_OFFSET));break;
    default:
        REPORT_ERROR(MSG_IMPROPER_USE_TYPEDEF);
        return NEW_EXPR_NODE_HOOK(0,0,0,0);
    }
    return result;
}

/* C_DECLARE_RUNTIME_SYMBOL: declares (or marks as used) an extern the compiler itself
   needs, given by its text, such as a run-time helper. _stklen (STR_STKLEN) gets the
   type unsigned int, every other name the helper function type C_HELPER_FUNC_TYPE.
   CFLAG_FAR is added when helpers are called far, 0x400 when extra is nonzero. */

extern signed char  NEAR_HELPER_CALLS;
extern unsigned int far pascal BCC_SYMBOL_CREATE(char far *,unsigned int);
unsigned int far pascal C_DECLARE_RUNTIME_SYMBOL(char *text,int extra)
{
    unsigned int name;
#ifndef TC101
    unsigned int type;
#endif
    register unsigned int node;
    register unsigned int flags;
    name=BCC_SYMBOL_CREATE(text,0);
    node=LOOKUP_SYMBOL(name,C_GLOBAL_SCOPE,0);
    if(node) {
        CSYM_W(node,CSYM_FLAGS)|=CFLAG_USED;
        return node;
    }
    flags=CFLAG_USED;
    if(!NEAR_HELPER_CALLS) flags|=CFLAG_FAR;
    if(extra) flags|=0x400;
#ifdef TC101       /* _stklen is no special case in 1.01 */
    node=DECLARE_SYMBOL(name,C_GLOBAL_SCOPE,0,SC_EXTERN,C_HELPER_FUNC_TYPE,0,flags);
#else
    type=STRING_COMPARE(text,STR_STKLEN) ? C_HELPER_FUNC_TYPE : MODE_HOOK(TK_UINT);
    node=DECLARE_SYMBOL(name,C_GLOBAL_SCOPE,0,SC_EXTERN,type,0,flags);
#endif
    return node;
}

/* C_NEW_TEMPORARY: declares an unnamed auto symbol of the given type in the current
   declaration scope, probably a compiler temporary. */

unsigned int far pascal C_NEW_TEMPORARY(unsigned int type)
{
    return DECLARE_SYMBOL(0,C_DECL_SCOPE,0,SC_AUTO,type,0,0);
}

/* WARN_USE_BEFORE_ASSIGN: warns "possible use of name before definition" for symbol
   node. */

void far pascal WARN_USE_BEFORE_ASSIGN(REGISTER_20 unsigned int node)
{
    DIAG_NAME_BUFFER=0;
    REPORT_WARNING(MSG_POSSIBLE_USE_BEFORE,NAME_TEXT_COPY(*(unsigned int far *)MK_FP(CSYM_POOL_SEG,node+CSYM_NAME)));
}

/* C_SYMBOL_ELEMENT_KIND: type kind of the symbol, looking through arrays to the element. */

unsigned char far pascal C_SYMBOL_ELEMENT_KIND(REGISTER_20 unsigned int input)
{
    register unsigned int node;
    node=*(unsigned int far *)MK_FP(CSYM_POOL_SEG,input+CSYM_TYPE);
    while(TYPE_B(node,TYPE_C_KIND)==TK_ARRAY) node=TYPE_W(node,TYPE_TARGET);
    return TYPE_B(node,TYPE_C_KIND);
}

/* The functions from here on are one-line accessors of C symbol fields, used by the
   back end (probably through the hook table): C_MARK_HAS_FRAME sets
   CFLAG_HAS_DEFINITION. */

void far pascal C_MARK_HAS_FRAME(REGISTER_20 unsigned int node)
{
    CSYM_W(node,CSYM_FLAGS)|=CFLAG_HAS_DEFINITION;
}


/* C_SYMBOL_OFFSET: returns CSYM_OFFSET. */
unsigned int far pascal C_SYMBOL_OFFSET(REGISTER_20 unsigned int node)
{
    return *(unsigned int far *)MK_FP(CSYM_POOL_SEG,node+CSYM_OFFSET);
}


/* C_SYMBOL_SEGMENT: returns CSYM_SEGMENT. */
unsigned int far pascal C_SYMBOL_SEGMENT(REGISTER_20 unsigned int node)
{
    return *(unsigned int far *)MK_FP(CSYM_POOL_SEG,node+CSYM_SEGMENT);
}


/* C_SET_SYMBOL_OFFSET: sets CSYM_OFFSET. */
void far pascal C_SET_SYMBOL_OFFSET(REGISTER_20 unsigned int node,unsigned int offset)
{
    CSYM_W(node,CSYM_OFFSET)=offset;
}


/* C_SET_SYMBOL_SEGMENT: sets CSYM_SEGMENT. */
void far pascal C_SET_SYMBOL_SEGMENT(REGISTER_20 unsigned int node,unsigned int segment)
{
    CSYM_W(node,CSYM_SEGMENT)=segment;
}


/* C_SET_SYMBOL_VAR_ENTRY: sets CSYM_VAR_ENTRY (variable table entry). */
void far pascal C_SET_SYMBOL_VAR_ENTRY(REGISTER_20 unsigned int node,unsigned int entry)
{
    CSYM_W(node,CSYM_VAR_ENTRY)=entry;
}


/* C_SYMBOL_CLASS: returns the class byte CSYM_CLASS. */
unsigned int far pascal C_SYMBOL_CLASS(REGISTER_20 unsigned int node)
{
    return *(unsigned char far *)MK_FP(CSYM_POOL_SEG,node+CSYM_CLASS);
}


/* C_SYMBOL_TYPE: returns CSYM_TYPE. */
unsigned int far pascal C_SYMBOL_TYPE(REGISTER_20 unsigned int node)
{
    return *(unsigned int far *)MK_FP(CSYM_POOL_SEG,node+CSYM_TYPE);
}


/* C_SYMBOL_VAR_ENTRY: returns CSYM_VAR_ENTRY (variable table entry). */
unsigned int far pascal C_SYMBOL_VAR_ENTRY(REGISTER_20 unsigned int node)
{
    return *(unsigned int far *)MK_FP(CSYM_POOL_SEG,node+CSYM_VAR_ENTRY);
}


/* C_SET_SYMBOL_REGISTER: says that the symbol lives in a register, given by its number. */
void far pascal C_SET_SYMBOL_REGISTER(register unsigned int node,unsigned int number)
{
    CSYM_W(node,CSYM_SEGMENT)=number;
    CSYM_W(node,CSYM_FLAGS)|=CFLAG_IN_REGISTER;
}


/* C_LITERAL_SYMBOL: returns the symbol (STR_S) that string literals are stored under.
   */
unsigned int far pascal C_LITERAL_SYMBOL(void)
{
    return C_STRING_LITERAL_SYMBOL;
}
