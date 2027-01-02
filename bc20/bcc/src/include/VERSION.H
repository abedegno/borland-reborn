/* VERSION.H: where the compiler of Turbo C++ 1.01 (TC101) and that of Borland C++ 2.0 differ in how a function
   is declared.  The record layouts and numbers are in FIELD101.H and MSG101.H. */
#ifndef VERSION_H
#define VERSION_H
#ifdef TC101
/* A record of TCC.EXE has a byte before a word that would be at an odd offset.  Turbo C++ 1.01's IDE (TC.EXE) was
   compiled without word alignment: its records have no such bytes. */
#ifdef IDE
#define WORD_PAD 0
#define REGISTER_TC register            /* a variable that only TC.EXE keeps in a register, */
#define REGISTER_NOT_TC                 /* and one that only TC.EXE does not */
#else
#define WORD_PAD 1
#define REGISTER_TC
#define REGISTER_NOT_TC register
#endif
#define REGISTER_20                     /* a variable that only 2.0 keeps in a register */
#define REGISTER_101 register           /* a variable that only 1.01 keeps in a register */
#define REGISTER_BEFORE_30 register     /* a variable that 3.0 does not keep in a register */
/* 1.01: the operator checkers have no context parameter (2.0 added it).  These macros take
   it out of the prototypes, the definitions and the calls alike. */
#define CHECK_MULTIPLICATIVE_OP(node,context,type,mask) CHECK_MULTIPLICATIVE_OP(node,type,mask)
#define CHECK_SUBTRACTION(node,context,type) CHECK_SUBTRACTION(node,type)
#define CHECK_INTEGRAL_OP(node,context) CHECK_INTEGRAL_OP(node)
#define CHECK_COMPARISON(node,context) CHECK_COMPARISON(node)
#define CHECK_LOGICAL_OP(node,context) CHECK_LOGICAL_OP(node)
#define CHECK_ADDITION(node,context,type) CHECK_ADDITION(node,type)
#define BUILD_LOGICAL_NOT(node,context) BUILD_LOGICAL_NOT(node)
#define BUILD_UNARY_ARITH(node,context,type) BUILD_UNARY_ARITH(node,type)
#define BUILD_COMPLEMENT(node,context,type) BUILD_COMPLEMENT(node,type)
#define BUILD_DEREF(node,context,reference) BUILD_DEREF(node,reference)
#define BUILD_ADDRESS_OF(node,context,type) BUILD_ADDRESS_OF(node,type)
#define BUILD_INCDEC(node,context) BUILD_INCDEC(node)
#define PREPARE_OPERAND(output,context,hint,mask) PREPARE_OPERAND(output,hint,mask)
#define CHECK_SUBSCRIPT(node,context) CHECK_SUBSCRIPT(node)
#define CHECK_POINTER_INDIRECTION(node,context,kind) CHECK_POINTER_INDIRECTION(node,kind)
#define CHECK_COMPOUND_ASSIGNMENT(node,context,hint) CHECK_COMPOUND_ASSIGNMENT(node,hint)
#define ANALYZE_COMMA_EXPR(node,context,type) ANALYZE_COMMA_EXPR(node,type)
#define TRY_BINARY_OPERATOR_CALL(output,operation,context) TRY_BINARY_OPERATOR_CALL(output,operation)
#define TRY_UNARY_OPERATOR_CALL(output,operation,context) TRY_UNARY_OPERATOR_CALL(output,operation)
/* 1.01: TYPE_PATH_FAR takes no scratch parameter. */
#define TYPE_PATH_FAR(type,mode,owner,spec,scratch) TYPE_PATH_FAR(type,mode,owner,spec)
/* 1.01: PARSE_DECLARATOR reports one set of modifiers, and IS_PAREN_TYPE_NAME always records
   the tokens in stream mode 3. */
#define PARSE_DECLARATOR(initial,mode,type,name,scope,owner,spec,scratch) PARSE_DECLARATOR(initial,mode,type,name,scope,owner,spec)
/* Functions that are static in only one of the two versions (the entries of the overlays show it). */
#define STATIC_20
#define STATIC_101 static
#define IS_PAREN_TYPE_NAME(mode) IS_PAREN_TYPE_NAME()
/* An entry of the heap, called with the program's DS.  Turbo C 2.0, which compiled the heap for 1.01, has no
   _loadds; its huge functions load DS too. */
#define HEAP_ENTRY huge pascal
/* The heap of 1.01 was compiled with only the declared register variables in SI and DI, which Turbo C 2.0 has
   no switch for.  Taking a variable's address gives no code and keeps it on the stack. */
#define ON_STACK(v) (void)&v
#define FUNC_FLAGS_OF(s) SYM_B(s,SYM_FUNC_FLAGS)        /* 1.01 keeps the function flags in a byte */
#define ASMT_CODE(n) ((n)-1)            /* 1.01 has one class of assembler keyword less: no 75h */
#else
#define HEAP_ENTRY far pascal _loadds
#define ON_STACK(v)
#define FUNC_FLAGS_OF(s) SYM_W(s,SYM_FUNC_FLAGS)
#define ASMT_CODE(n) (n)
#define WORD_PAD 0
#if __BORLANDC__ >= 0x400               /* 3.0's compiler, for files of its IDE */
#define REGISTER_20
#define REGISTER_BEFORE_30
#else
#define REGISTER_20 register
#define REGISTER_BEFORE_30 register
#endif
#define REGISTER_101
#define REGISTER_TC
#define REGISTER_NOT_TC register
#define STATIC_20 static
#define STATIC_101
#endif
#endif
