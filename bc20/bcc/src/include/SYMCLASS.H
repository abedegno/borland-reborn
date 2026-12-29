/* SYMCLASS.H: the numbers of symbol classes, function kinds, calling conventions and modes. */
#ifndef SYMCLASS_H
#define SYMCLASS_H
/* a symbol's class: CSYM_CLASS, VAR_SYMBOL_KIND, C_DECL_STORAGE_CLASS, and SYM_STORAGE_CLASS>>3 */
#define SC_GLOBAL        1   /* defined at file level */
#define SC_EXTERN        2   /* extern */
#define SC_STATIC        3   /* static at file level */
#define SC_BLOCK_STATIC  4   /* static in a block */
#define SC_AUTO          5   /* auto */
#define SC_PARAM         6   /* parameter */
#define SC_PSEUDO_REG    7   /* pseudo-register, _AX and the others */
#define SC_TYPEDEF       8   /* typedef */
#define SC_ENUM_CONST    9   /* constant of an enum */
#define SC_INTRINSIC     10   /* intrinsic function */
#define SC_TAG           11   /* struct, union or enum tag */
#define SC_REGISTER      13   /* register */
#define SC_MEMBER_ALIAS  14   /* a member of an anonymous union, by its bare name (SYM_ALIAS_MEMBER, SYM_ALIAS_OBJECT) */
#define SC_INT_CONST     15   /* an enumerator, its value in SYM_CONST_VALUE */
/* SYM_FUNC_KIND; 0 is an ordinary function */
#define FK_ORDINARY      0
#define FK_OPERATOR      1   /* operator function */
#define FK_CONVERSION    2   /* conversion operator */
#define FK_CONSTRUCTOR   3   /* constructor */
#define FK_DESTRUCTOR    4   /* destructor */
/* OPTION_MEMORY_MODEL */
#define MM_TINY          0
#define MM_SMALL         1
#define MM_MEDIUM        2
#define MM_COMPACT       3
#define MM_LARGE         4
#define MM_HUGE          5
/* TYPE_CALL_CONV, TYPE_C_CALL_CONV, CODEGEN_CALL_CONV, C_DECL_CALL_CONVENTION */
#define CC_CDECL         1   /* cdecl */
#define CC_PASCAL        2   /* pascal */
#define CC_INTERRUPT     4   /* interrupt */
/* the distance or segment of a declarator: DeclAttributes.distance, DCLR_DISTANCE, C_DECL_DISTANCE; 0 none */
#define DIST_ES          1   /* _es */
#define DIST_CS          2   /* _cs */
#define DIST_SS          3   /* _ss */
#define DIST_DS          4   /* _ds */
#define DIST_SEG         7   /* _seg */
#define DIST_NEAR        8   /* near */
#define DIST_FAR         9   /* far */
#define DIST_HUGE        10  /* huge */
#define DIST_MEMBER      11  /* a pointer to member */
/* the other modifiers of a declarator, bits of DeclAttributes.flags */
#define MOD_LOADDS       0x02 /* _loadds */
#define MOD_SAVEREGS     0x10 /* _saveregs */
#define MOD_EXPORT       0x80 /* _export */
/* what a C++ symbol names: bits 0-2 of SYM_STORAGE_CLASS */
#define SK_TAG           2   /* a struct, union or enum tag */
#define SK_INT_CONST     3   /* a constant of an integer type */
#define SK_REAL_CONST    4   /* a constant of a floating type */
#define SK_OBJECT        5   /* a variable */
#define SK_FUNCTION      6   /* a function */
/* LANGUAGE_MODE */
#define LANG_ANSI        1   /* strict ANSI, -A */
/* OPTION_WINDOWS_MODE; which switch gives which number is read from what the code does */
#define WIN_ALL          1   /* -W: every far function can be exported */
#define WIN_DLL          2   /* -WD: the same in a DLL */
#define WIN_EXPLICIT     3   /* -WE: only functions marked _export */
#define WIN_SMART        4   /* -WS: smart callbacks */
#define WIN_DLL_EXPLICIT 5   /* -WDE: a DLL, only functions marked _export */
#endif
