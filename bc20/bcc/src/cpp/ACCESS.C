/* target: ovr168_C112UNIT */
/* Role: C++ classes: member lookup through base classes (ambiguity report), friend tests
   and access checks for members and symbols. Entry points: FIND_MEMBER_IN_BASES,
   FIND_MEMBER_REPORT, FIND_MEMBER_QUIET, IS_FRIEND, MEMBER_ACCESSIBLE, SYMBOL_ACCESSIBLE.
   Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: name lookup in a class and its bases, and the C++ access rules. Used by
   every part of the C++ front end that names a member: expression analysis, the
   constructor builders of CPPCTOR.C, overload resolution, class definition checks.
   - FIND_MEMBER_IN_BASES looks a name (a NAME_POOL record) up in a class type with
     FIND_MEMBER_BY_NAME and, if it is not declared there, in each base class in turn.
     Finding it along two different paths is an ambiguity, unless the two finds are the
     same member reached through virtual bases, or both are member functions and one
     class is a base of the other along a virtual path (the derived one dominates).
     FIND_MEMBER_REPORT reports MSG_FIELD_AMBIGUOUS, FIND_MEMBER_QUIET does not.
   - MEMBER_ACCESSIBLE and SYMBOL_ACCESSIBLE answer whether a member may be used from
     the code being compiled (CURRENT_CLASS_TYPE is the class whose member function is
     being compiled, 0 outside classes) when reached through an object of class value.
     Access codes, as read from the code: bits 2-4 of MEMB_FLAGS (bits 2-4 of
     SYM_INLINE_ACCESS for a symbol) hold 0 public, 1 protected, 2 private; 3 means not
     accessible at all (private member of a base class) and 4 always accessible.
     ACCESS_MODE_VIA_BASES recomputes the code as seen through the derivation path
     (private inheritance turns public into private, a private member of a base becomes
     3), unless the member was named in an access declaration of the class
     (TAG_ACCESS_DECLS). The friend list in RETURN_FORM_SEEN: in C++ that word is
     reused, while a function is compiled, for the list of classes that made the
     function a friend (set from CACHE_HEAD in FUNCDEF.C and INLINEXP.C); in C it is a
     byte about return statements (STMTC.C). The
   code of FIND_MEMBER_IN_BASES works through register pseudo-variables (_SI is the
   member found so far, _DI walks the base list, _ES/_BX read pool records directly) . */
/* opts: -mm -O -Z -p -Y */
#include <dos.h>
#include "DATA.H"
#include "MSG.H"
#include "POOL.H"
#include "VERSION.H"


static unsigned int near pascal MEMBER_RESULT_TYPE(unsigned int value);

/* MEMBER_RESULT_TYPE: the class a member belongs to: MEMB_CLASS for a data member or
   enumerator, the owner class of the symbol for a static member or a function. */
static unsigned int near pascal MEMBER_RESULT_TYPE(register unsigned int member)
{
    switch (MEMBER_B(member, MEMB_FLAGS) & MEMBF_KIND) {
    case MEMBER_IS_FIELD:
        return MEMBER_W(member, MEMB_CLASS);
    case MEMBER_IS_ENUMERATOR:
        return MEMBER_W(member, MEMB_CLASS);
    default:
        return SYM_W(SYM_W(MEMBER_W(member, MEMB_VALUE), SYM_OWNER_CLASS), SYM_TYPE);
    }
}


extern unsigned int far pascal FIND_MEMBER_BY_NAME(unsigned int,unsigned int);
extern unsigned char far pascal IS_BASE_CLASS(unsigned int,unsigned int,unsigned char);
/* FIND_MEMBER_IN_BASES: looks up name in class node. *out gets the member found (0 if
   none), *conflict the class in which two finds clashed (0 if unambiguous), and *state
   is nonzero when the member was reached through a virtual base. Recurses into the base
   classes only in C++ (CPP_MODE) and only when the class does not declare the name
   itself. */
void far pascal FIND_MEMBER_IN_BASES(unsigned int name,unsigned int node,
                              unsigned int far *conflict,unsigned int far *out,
                              unsigned int far *state)
{
    register unsigned int member,base;
    unsigned int error,virtual_path,child,child_virtual_path,member_class,child_class;
    error=0;
    member=FIND_MEMBER_BY_NAME(name,node);
    virtual_path=0;
    if(CPP_MODE!=0 && member==0) {
        base=TAG_W(CLASS_BODY(node),TAG_BASES);
        while(base!=0) {
            FIND_MEMBER_IN_BASES(name,(BASE_W(base,BASE_TYPE)),&error,&child,&child_virtual_path);
            if(error!=0) {member=child; break;}
            if(child!=0) {
                child_virtual_path|=BASE_B(base,BASE_VIRTUAL);
                if(member==0) {member=child;virtual_path=child_virtual_path;goto next;}
                if(virtual_path!=0 && member==child) goto next;
                if(virtual_path!=child_virtual_path && (MEMBER_B(member,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FUNCTION && (MEMBER_B(child,MEMB_FLAGS)&MEMBF_KIND)==MEMBER_IS_FUNCTION) {
                    member_class=MEMBER_RESULT_TYPE(member);
                    child_class=MEMBER_RESULT_TYPE(child);
                    if(child_virtual_path!=0 && IS_BASE_CLASS(child_class,member_class,0)) goto next;
                    if(virtual_path!=0 && IS_BASE_CLASS(member_class,child_class,0)) {
                        member=child;virtual_path=0;goto next;
                    }
                }
conflict:
                error=node;break;
            }
next:
            base=BASE_W(base,BASE_NEXT);
        }
    }
    *out=member;
    *conflict=error;
    *state=virtual_path;
    return;
}


extern void far pascal REPORT_DIAGNOSTIC(unsigned int,long,long);
extern long far pascal MEMBER_NAME_TEXT(unsigned int);
extern long far pascal CLASS_NAME_OF_TYPE(unsigned int);

/* FIND_MEMBER_REPORT: FIND_MEMBER_IN_BASES that reports an ambiguity; returns the
   member or 0. FIND_MEMBER_QUIET below does the same silently. */
unsigned int far pascal FIND_MEMBER_REPORT(unsigned int name,unsigned int type)
{
    unsigned int result,conflict,virtual_path;
#ifdef TC101
    FIND_MEMBER_IN_BASES(name,TYPE_W(type,TYPE_TAG_BODY),&conflict,&result,&virtual_path);
#else
    FIND_MEMBER_IN_BASES(name,type,&conflict,&result,&virtual_path);
#endif
    if(conflict) REPORT_DIAGNOSTIC(MSG_FIELD_AMBIGUOUS,MEMBER_NAME_TEXT(result),CLASS_NAME_OF_TYPE(conflict));
    return result;
}


/* FIND_MEMBER_QUIET: looks name up in class type and its bases like FIND_MEMBER_REPORT, but
   reports no ambiguity; returns the member or 0 (types/TLOOK.C uses it). */
unsigned int far pascal FIND_MEMBER_QUIET(unsigned int name,unsigned int type)
{
    unsigned int result,conflict,virtual_path;
#ifdef TC101
    FIND_MEMBER_IN_BASES(name,TYPE_W(type,TYPE_TAG_BODY),&conflict,&result,&virtual_path);
#else
    FIND_MEMBER_IN_BASES(name,type,&conflict,&result,&virtual_path);
#endif
    return result;
}


STATIC_20 int far pascal ACCESS_MODE_VIA_BASES(int fallback,unsigned int key,unsigned int type,unsigned int node);
extern unsigned char far pascal TYPES_COMPATIBLE(unsigned int,unsigned int,unsigned int);
/* ACCESS_MODE_VIA_BASES: the access code of member key, declared in class type, as
   seen through class node. Returns fallback (the declared code) when node is type
   itself, when type is not a base of node, or when node has an access declaration
   for key. Otherwise takes the best code over all base paths: a code above 1 becomes 3
   (inaccessible), and a public or protected member becomes 2 through a non-public
   base. The LCELL search uses the null record 2 as a sentinel. */
STATIC_20 int far pascal ACCESS_MODE_VIA_BASES(int fallback,unsigned int key,unsigned int type,register unsigned int node)
{
    int best,candidate;
#ifdef TC101
    register unsigned int link;
    register unsigned int cursor;
#else
    unsigned int cursor;
    register unsigned int link;
#endif
    if(TYPES_COMPATIBLE(node,type,1) || !IS_BASE_CLASS(type,node,0))
        return fallback;
    cursor=TAG_W(CLASS_BODY(node),TAG_ACCESS_DECLS);
    LCELL_W(2,LCELL_NULL_VALUE)=key;
    while(LCELL_W(cursor,LCELL_VALUE)!=key)
        cursor=LCELL_W(cursor,LCELL_NEXT);
    if(cursor!=0) return fallback;
    best=3;
    link=TAG_W(CLASS_BODY(node),TAG_BASES);
    while(link!=0 && best>0) {
        candidate=ACCESS_MODE_VIA_BASES(fallback,key,type,BASE_W(link,BASE_TYPE));
        if(candidate>1) candidate=3;
        else if(!BASE_B(link,BASE_PUBLIC)) candidate=2;
        if(candidate<best) best=candidate;
        link=BASE_W(link,BASE_NEXT);
    }
    return best;
}


extern unsigned int RETURN_FORM_SEEN;

/* IS_FRIEND: 1 if the class whose tag symbol is tag has made the current code its
   friend: tag is on the friend list of the function being compiled (RETURN_FORM_SEEN,
   see the overview) or on the list TAG_FRIEND_OF of the current class's tag body (the
   classes that declared the current class a friend; filled by TYPE_FINALIZE in
   CLASSDEF.C).
   Both lists are CONS cells searched with record 0 as a sentinel. */
unsigned char far pascal IS_FRIEND(unsigned int tag)
{
    register unsigned int entry;

    entry = RETURN_FORM_SEEN;
    *((unsigned int far *)MK_FP(CONS_CELL_POOL_SEG, 2)) = tag;
    entry = RETURN_FORM_SEEN;
    while (*((unsigned int far *)MK_FP(CONS_CELL_POOL_SEG, entry + CONS_VALUE)) != tag)
        entry = *((unsigned int far *)MK_FP(CONS_CELL_POOL_SEG, entry));
#ifdef TC101
    if (entry == 0) {
#else
    if (entry == 0 && CURRENT_CLASS_TYPE != 0) {
#endif
        entry = TAG_W(CLASS_BODY(CURRENT_CLASS_TYPE), TAG_FRIEND_OF);
        while (*((unsigned int far *)MK_FP(CONS_CELL_POOL_SEG, entry + CONS_VALUE)) != tag)
            entry = *((unsigned int far *)MK_FP(CONS_CELL_POOL_SEG, entry));
    }
    return entry != 0;
}


STATIC_20 unsigned char far pascal ACCESS_ALLOWED(unsigned int key,int mode,unsigned int node,unsigned int other);
/* ACCESS_ALLOWED: may member key with access code mode, declared in class node, be used
   through an object of class other? Yes when node is 0 or the code is 4; friends of
   node (when other is 0 or derives from node) and members of node or other may use all
   but code 3; members of a class derived from node may use public and protected members
   through an object of their own class; friends of other may use all but 3. Note
   IS_BASE_CLASS(a,b,0) means "a is a base of b" (see CPPCTOR.C). */
#ifdef TC101
STATIC_20 unsigned char far pascal ACCESS_ALLOWED(unsigned int key,register int mode,unsigned int node,register unsigned int other)
#else
STATIC_20 unsigned char far pascal ACCESS_ALLOWED(unsigned int key,register int mode,register unsigned int node,unsigned int other)
#endif
{
    if(node==0 || mode==4) return 1;
    if(IS_FRIEND(TAG_W(CLASS_BODY(node),TAG_SYMBOL)) && (other==0 || IS_BASE_CLASS(node,other,0)))
        return mode!=3;
    mode=ACCESS_MODE_VIA_BASES(mode,key,node,other);
    if(mode==0) return 1;
    if(CURRENT_CLASS_TYPE!=0) {
        if(TYPES_COMPATIBLE(CURRENT_CLASS_TYPE,node,1) || TYPES_COMPATIBLE(CURRENT_CLASS_TYPE,other,1)) return mode!=3;
        if(IS_BASE_CLASS(node,CURRENT_CLASS_TYPE,0) && TYPES_COMPATIBLE(CURRENT_CLASS_TYPE,other,1)) return mode<=1;
    }
    if(IS_FRIEND(TAG_W(CLASS_BODY(other),TAG_SYMBOL))) return mode!=3;
    return 0;
}


unsigned char far pascal MEMBER_ACCESSIBLE(unsigned int node, unsigned int value);

/* MEMBER_ACCESSIBLE: may the member record member be used through an object of class
   object_class (usually CURRENT_CLASS_TYPE or the object expression's class)? */
unsigned char far pascal MEMBER_ACCESSIBLE(register unsigned int member, unsigned int object_class)
{
    register unsigned int target;
    switch (MEMBER_B(member, MEMB_FLAGS) & MEMBF_KIND) {
    case MEMBER_IS_FIELD:
        target = MEMBER_W(member, MEMB_CLASS);
        break;
    case MEMBER_IS_ENUMERATOR:
        target = MEMBER_W(member, MEMB_CLASS);
        break;
    case MEMBER_IS_STATIC:
    case MEMBER_IS_FUNCTION:
        target = SYM_W(SYM_W(MEMBER_W(member, MEMB_VALUE), SYM_OWNER_CLASS), SYM_TYPE);
        break;
    }
#ifdef TC101
    return ACCESS_ALLOWED(member, (MEMBER_B(member, MEMB_FLAGS) >> 2) & 7, target, TYPE_W(object_class, TYPE_TAG_BODY));
#else
    return ACCESS_ALLOWED(member, (MEMBER_B(member, MEMB_FLAGS) >> 2) & 7, target, object_class);
#endif
}


unsigned char far pascal SYMBOL_ACCESSIBLE(unsigned int value1,unsigned int value2);
/* SYMBOL_ACCESSIBLE: the same for symbol, a member symbol (a member function or static
   member): finds its member record in its owner class and checks the access code kept
   in SYM_INLINE_ACCESS. */
unsigned char far pascal SYMBOL_ACCESSIBLE(register unsigned int symbol,unsigned int object_class)
{
    unsigned int member;
    member=FIND_MEMBER_BY_NAME(SYM_W(symbol,SYM_NAME),SYM_W(SYM_W(symbol,SYM_OWNER_CLASS),SYM_TYPE));
    return ACCESS_ALLOWED(member,(int)SYM_B(symbol,SYM_INLINE_ACCESS)>>2,SYM_W(SYM_W(symbol,SYM_OWNER_CLASS),SYM_TYPE),object_class);
}
