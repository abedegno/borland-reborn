/* POOL.H: field access in BCC's far record pools.  Each pool is one segment, held
   in the variable named on each line; a record is an offset in it, and NAME(r, o)
   is the field at offset o of record r, of the type the suffix gives (W unsigned
   int, B unsigned char, L long, I int, SC signed char, UL unsigned long).  The
   prefixes: EXPR expression nodes, TYPE types, TSEG SYMBOL_POOL_SEG records, LINK
   expression links, MEMBER members, PARAM parameters, SYM2 the second symbol
   segment, STMT statement records, NAME the name pool; Pnnnn pools are named by their segment
   variable's DS offset until their role is known.  FAR_x(s, r, o) is the field at
   offset o of record r in segment s, AT_x(s, o) the item at s:o, and ES_x(r, o)
   the field of record r in the segment held in ES. */
#ifndef POOL_H
#define POOL_H
#include <dos.h>
#include "FIELDS.H"
/* A name at offset o of pool segment s.  With the huge cast the compiler works out the
   offset before it pushes the segment, which is the order the original has in its calls. */
#define AT_NAME(s,o) ((char far *)(char huge *)MK_FP((s),(o)))
#define AT_B(s,o) (*(unsigned char far *)MK_FP((s),(o)))
#define AT_L(s,o) (*(long far *)MK_FP((s),(o)))
#define AT_W(s,o) (*(unsigned int far *)MK_FP((s),(o)))
#define ES_B(r,o) (*(unsigned char far *)MK_FP(_ES,(r)+(o)))
#define ES_L(r,o) (*(long far *)MK_FP(_ES,(r)+(o)))
#define ES_SC(r,o) (*(signed char far *)MK_FP(_ES,(r)+(o)))
#define ES_UL(r,o) (*(unsigned long far *)MK_FP(_ES,(r)+(o)))
#define ES_W(r,o) (*(unsigned int far *)MK_FP(_ES,(r)+(o)))
#define EXPR_B(r,o) (*(unsigned char far *)MK_FP(EXPR_POOL_SEG,(r)+(o)))
#define EXPR_I(r,o) (*(int far *)MK_FP(EXPR_POOL_SEG,(r)+(o)))
#define EXPR_L(r,o) (*(long far *)MK_FP(EXPR_POOL_SEG,(r)+(o)))
#define EXPR_SC(r,o) (*(signed char far *)MK_FP(EXPR_POOL_SEG,(r)+(o)))
#define EXPR_UL(r,o) (*(unsigned long far *)MK_FP(EXPR_POOL_SEG,(r)+(o)))
#define EXPR_W(r,o) (*(unsigned int far *)MK_FP(EXPR_POOL_SEG,(r)+(o)))
#define FAR_B(s,r,o) (*(unsigned char far *)MK_FP((s),(r)+(o)))
#define FAR_L(s,r,o) (*(long far *)MK_FP((s),(r)+(o)))
#define FAR_SC(s,r,o) (*(signed char far *)MK_FP((s),(r)+(o)))
#define FAR_W(s,r,o) (*(unsigned int far *)MK_FP((s),(r)+(o)))
#define TAG_W(r,o) (*(unsigned int far *)MK_FP(TAG_BODY_POOL_SEG,(r)+(o)))
#define TAG_B(r,o) (*(unsigned char far *)MK_FP(TAG_BODY_POOL_SEG,(r)+(o)))
/* The body record of class type t: in 1.01 its type record itself. */
#ifdef TC101
#define CLASS_BODY(t) (t)
#else
#define CLASS_BODY(t) TYPE_W(t,TYPE_TAG_BODY)
#endif
/* The underlying integer type of enum type t. */
#ifdef TC101
#define ENUM_BASE_TYPE(t) TYPE_W(t,TYPE_ENUM_BASE)
#else
#define ENUM_BASE_TYPE(t) TAG_W(TYPE_W(t,TYPE_TAG_BODY),TAG_ENUM_BASE)
#endif
#define MEMBER_B(r,o) (*(unsigned char far *)MK_FP(MEMBER_SEGMENT,(r)+(o)))
#define MEMBER_W(r,o) (*(unsigned int far *)MK_FP(MEMBER_SEGMENT,(r)+(o)))
#define MINIT_W(r,o) (*(unsigned int far *)MK_FP(INIT_RECORD_POOL_SEG,(r)+(o)))
#define TDTOR_W(r,o) (*(unsigned int far *)MK_FP(TEMP_ENTRY_POOL_SEG,(r)+(o)))
#define SCOPE_B(r,o) (*(unsigned char far *)MK_FP(SCOPE_POOL_SEG,(r)+(o)))
#define SCOPE_I(r,o) (*(int far *)MK_FP(SCOPE_POOL_SEG,(r)+(o)))
#define SCOPE_W(r,o) (*(unsigned int far *)MK_FP(SCOPE_POOL_SEG,(r)+(o)))
#define NAME_W(r,o) (*(unsigned int far *)MK_FP(NAME_POOL_SEG,(r)+(o)))
#define BASE_B(r,o) (*(unsigned char far *)MK_FP(BASE_LIST_SEG,(r)+(o)))
#define BASE_W(r,o) (*(unsigned int far *)MK_FP(BASE_LIST_SEG,(r)+(o)))
#define CSYM_B(r,o) (*(unsigned char far *)MK_FP(CSYM_POOL_SEG,(r)+(o)))
#define CSYM_W(r,o) (*(unsigned int far *)MK_FP(CSYM_POOL_SEG,(r)+(o)))
#define FORMAL_B(r,o) (*(unsigned char far *)MK_FP(FORMAL_POOL_SEG,(r)+(o)))
#define FORMAL_W(r,o) (*(unsigned int far *)MK_FP(FORMAL_POOL_SEG,(r)+(o)))
#define SYM_B(r,o) (*(unsigned char far *)MK_FP(SYMBOL_POOL_SEG,(r)+(o)))
#define SYM_L(r,o) (*(long far *)MK_FP(SYMBOL_POOL_SEG,(r)+(o)))
#define SYM_W(r,o) (*(unsigned int far *)MK_FP(SYMBOL_POOL_SEG,(r)+(o)))
#define TYPE_B(r,o) (*(unsigned char far *)MK_FP(TYPE_POOL,(r)+(o)))
#define TYPE_I(r,o) (*(int far *)MK_FP(TYPE_POOL,(r)+(o)))
#define TYPE_L(r,o) (*(long far *)MK_FP(TYPE_POOL,(r)+(o)))
#define TYPE_SC(r,o) (*(signed char far *)MK_FP(TYPE_POOL,(r)+(o)))
#define TYPE_UL(r,o) (*(unsigned long far *)MK_FP(TYPE_POOL,(r)+(o)))
#define TYPE_W(r,o) (*(unsigned int far *)MK_FP(TYPE_POOL,(r)+(o)))
/* accessors for the code generator, output and lexer pools (unify.py) */
#define CNODE_W(r,o) (*(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,(r)+(o)))
#define CONS_W(r,o) (*(unsigned int far *)MK_FP(CONS_CELL_POOL_SEG,(r)+(o)))
#define COP_B(r,o) (*(unsigned char far *)MK_FP(CODE_OP_POOL_SEG,(r)+(o)))
#define CPARM_B(r,o) (*(unsigned char far *)MK_FP(C_PARAM_POOL_SEG,(r)+(o)))
#define CPARM_W(r,o) (*(unsigned int far *)MK_FP(C_PARAM_POOL_SEG,(r)+(o)))
#define CTX_W(r,o) (*(unsigned int far *)MK_FP(CONTEXT_SEG,(r)+(o)))
#define DCLR_B(r,o) (*(unsigned char far *)MK_FP(DECLARATOR_NODE_POOL_SEG,(r)+(o)))
#define DCLR_L(r,o) (*(long far *)MK_FP(DECLARATOR_NODE_POOL_SEG,(r)+(o)))
#define DCLR_SC(r,o) (*(signed char far *)MK_FP(DECLARATOR_NODE_POOL_SEG,(r)+(o)))
#define DCLR_W(r,o) (*(unsigned int far *)MK_FP(DECLARATOR_NODE_POOL_SEG,(r)+(o)))
#define FNCACHE_W(r,o) (*(unsigned int far *)MK_FP(CACHE_POOL,(r)+(o)))
#define FRAG_W(r,o) (*(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG,(r)+(o)))
#define HLINK_W(r,o) (*(unsigned int far *)MK_FP(HASH_CHAIN_LINK_SEG,(r)+(o)))
#define LABEL_B(r,o) (*(unsigned char far *)MK_FP(LABEL_POOL_SEG,(r)+(o)))
#define LABEL_I(r,o) (*(int far *)MK_FP(LABEL_POOL_SEG,(r)+(o)))
#define LABEL_W(r,o) (*(unsigned int far *)MK_FP(LABEL_POOL_SEG,(r)+(o)))
#define LCELL_W(r,o) (*(unsigned int far *)MK_FP(LIST_CELL_POOL_SEG,(r)+(o)))
#define LINENUM_W(r,o) (*(unsigned int far *)MK_FP(LINE_NUMBER_POOL_SEG,(r)+(o)))
#define LINKSTK_W(r,o) (*(unsigned int far *)MK_FP(LINKAGE_STACK_POOL_SEG,(r)+(o)))
#define LVAL_W(r,o) (*(unsigned int far *)MK_FP(LIVE_VALUE_POOL_SEG,(r)+(o)))
#define MSNAP_B(r,o) (*(unsigned char far *)MK_FP(MACRO_SNAPSHOT_POOL_SEG,(r)+(o)))
#define OPND_B(r,o) (*(unsigned char far *)MK_FP(CODE_OPERAND_POOL_SEG,(r)+(o)))
#define OPND_L(r,o) (*(long far *)MK_FP(CODE_OPERAND_POOL_SEG,(r)+(o)))
#define OPND_W(r,o) (*(unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,(r)+(o)))
#define PCHTRIE_L(r,o) (*(long far *)MK_FP(PCH_INDEX_POOL_SEG,(r)+(o)))
#define PCHTRIE_W(r,o) (*(unsigned int far *)MK_FP(PCH_INDEX_POOL_SEG,(r)+(o)))
#define PDEP_UL(r,o) (*(unsigned long far *)MK_FP(PCH_DEPENDENCY_POOL_SEG,(r)+(o)))
#define PDEP_W(r,o) (*(unsigned int far *)MK_FP(PCH_DEPENDENCY_POOL_SEG,(r)+(o)))
#define PDIR_W(r,o) (*(unsigned int far *)MK_FP(PREAMBLE_POOL_SEG,(r)+(o)))
#define PDIR_UL(r,o) (*(unsigned long far *)MK_FP(PREAMBLE_POOL_SEG,(r)+(o)))
#define PSTOR_W(r,o) (*(unsigned int far *)MK_FP(STORAGE_POOL_SEG,(r)+(o)))
#define QWORD_W(r,o) (*(unsigned int far *)MK_FP(QUEUED_WORD_POOL_SEG,(r)+(o)))
#define RELOC_W(r,o) (*(unsigned int far *)MK_FP(RELOCATION_POOL_SEG,(r)+(o)))
#define RHIST_B(r,o) (*(unsigned char far *)MK_FP(REG_HISTORY_POOL_SEG,(r)+(o)))
#define RHIST_W(r,o) (*(unsigned int far *)MK_FP(REG_HISTORY_POOL_SEG,(r)+(o)))
#define SEGBLK_W(r,o) (*(unsigned int far *)MK_FP(SEG_DATA_BLOCK_POOL_SEG,(r)+(o)))
#define SEGDEF_B(r,o) (*(unsigned char far *)MK_FP(SEGDEF_POOL_SEG,(r)+(o)))
#define SEGDEF_L(r,o) (*(long far *)MK_FP(SEGDEF_POOL_SEG,(r)+(o)))
#define SEGDEF_SC(r,o) (*(signed char far *)MK_FP(SEGDEF_POOL_SEG,(r)+(o)))
#define SEGDEF_W(r,o) (*(unsigned int far *)MK_FP(SEGDEF_POOL_SEG,(r)+(o)))
#define SRCFILE_W(r,o) (*(unsigned int far *)MK_FP(SRCFILE_POOL_SEG,(r)+(o)))
#define SWCASE_L(r,o) (*(long far *)MK_FP(CASE_ENTRY_POOL_SEG,(r)+(o)))
#define SWCASE_W(r,o) (*(unsigned int far *)MK_FP(CASE_ENTRY_POOL_SEG,(r)+(o)))
#define VAR_B(r,o) (*(unsigned char far *)MK_FP(VARIABLE_TABLE_SEG,(r)+(o)))
#define VAR_SC(r,o) (*(signed char far *)MK_FP(VARIABLE_TABLE_SEG,(r)+(o)))
#define VAR_W(r,o) (*(unsigned int far *)MK_FP(VARIABLE_TABLE_SEG,(r)+(o)))
/* the flags of a class's body: 1.01 reads them as a byte */
#ifdef TC101
#define CLASS_FLAGS_OF(t) TAG_B(CLASS_BODY(t),TAG_CLASS_FLAGS)
#else
#define CLASS_FLAGS_OF(t) TAG_W(CLASS_BODY(t),TAG_CLASS_FLAGS)
#endif
#endif
