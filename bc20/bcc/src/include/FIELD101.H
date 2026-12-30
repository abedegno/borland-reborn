/* FIELD101.H: where Turbo C++ 1.01's records have their fields at other offsets than Borland C++ 2.0's
   (FIELDS.H, which says what each field is).  1.01 was compiled with word alignment, so no word is at an odd
   offset.  The C++ front end's type record starts with the debug id, and what 2.0 keeps in a body record of a class
   (TAG_) is in the class's type record itself; TYPE_TAG_BODY names that record, the type without const and volatile.
   The symbol record has one byte less before SYM_INLINE_ACCESS.
   The compiler inside 1.01's IDE (TC.EXE) was compiled without word alignment: its records have no padding. */
#include "VERSION.H"                    /* WORD_PAD */
#undef TYPE_C_DEBUG_INDEX
#define TYPE_C_DEBUG_INDEX           (0x01+WORD_PAD)
#undef TYPE_KIND
#define TYPE_KIND                    0x02
#undef TYPE_TARGET
#define TYPE_TARGET                  (0x07+WORD_PAD)
#undef TYPE_ATTRS
#define TYPE_ATTRS                   0x04
#undef TYPE_C_SIZE
#define TYPE_C_SIZE                  (0x03+WORD_PAD)
#undef TYPE_C_TARGET
#define TYPE_C_TARGET                (0x03+WORD_PAD)
#undef TYPE_FREE_NEXT
#define TYPE_FREE_NEXT               (0x03+WORD_PAD)
#undef TYPE_MEMBER_CLASS
#define TYPE_MEMBER_CLASS            (0x05+WORD_PAD)
#undef TYPE_C_PARAMS
#define TYPE_C_PARAMS                (0x05+WORD_PAD)
#undef TYPE_C_PTR_BASE
#define TYPE_C_PTR_BASE              (0x05+WORD_PAD)
#undef TYPE_DEBUG_ID
#define TYPE_DEBUG_ID                0x00
#undef TYPE_TAG_BODY
#define TYPE_TAG_BODY                (0x0B+WORD_PAD)
#undef TYPE_C_CALL_CONV
#define TYPE_C_CALL_CONV             (0x07+WORD_PAD)
#undef TYPE_C_PTR_QUALS
#define TYPE_C_PTR_QUALS             (0x07+WORD_PAD)
#undef TYPE_ARRAY_COUNT
#define TYPE_ARRAY_COUNT             (0x09+WORD_PAD)
#undef TYPE_C_BYTE9
#define TYPE_C_BYTE9                 (0x09+WORD_PAD)
#undef TYPE_PARAMS
#define TYPE_PARAMS                  (0x09+WORD_PAD)
#undef TYPE_PTR_BASE
#define TYPE_PTR_BASE                (0x09+WORD_PAD)
#undef TYPE_CALL_CONV
#define TYPE_CALL_CONV               (0x0B+WORD_PAD)
#undef TYPE_FUNC_FLAGS
#define TYPE_FUNC_FLAGS              (0x0C+WORD_PAD)
#undef TYPE_DIM_EXPR
#define TYPE_DIM_EXPR                (0x0D+WORD_PAD)
#undef TYPE_PTR_MODE
#define TYPE_PTR_MODE                (0x0D+WORD_PAD)
#undef TYPE_PTR_WORD_B
#define TYPE_PTR_WORD_B              (0x0B+WORD_PAD)
#undef SYM_INLINE_ACCESS
#define SYM_INLINE_ACCESS            0x0B
#undef SYM_INLINE_POS
#define SYM_INLINE_POS               0x0C
#undef SYM_INTRINSIC_NUM
#define SYM_INTRINSIC_NUM            0x0C
#undef SYM_SPECIAL_KIND
#define SYM_SPECIAL_KIND             0x0C
#undef SYM_FUNC_KIND
#define SYM_FUNC_KIND                0x0E
#undef SYM_LINKAGE
#define SYM_LINKAGE                  0x10
#undef SYM_NEXT_OVERLOAD
#define SYM_NEXT_OVERLOAD            0x12
#undef SYM_VIRTUAL_INDEX
#define SYM_VIRTUAL_INDEX            0x14
#undef TAG_MEMBERS
#define TAG_MEMBERS                  (0x07+WORD_PAD)
#undef TAG_SIZE
#define TAG_SIZE                     (0x09+WORD_PAD)
#undef TAG_SYMBOL
#define TAG_SYMBOL                   (0x0D+WORD_PAD)
#undef TAG_FRIEND_OF
#define TAG_FRIEND_OF                (0x11+WORD_PAD)
#undef TAG_BASES
#define TAG_BASES                    (0x13+WORD_PAD)
#undef TAG_VTABLE_SIZE
#define TAG_VTABLE_SIZE              (0x17+WORD_PAD)
#undef TAG_VTABLE_SYMBOL
#define TAG_VTABLE_SYMBOL            (0x19+WORD_PAD)
#undef TAG_THIS_TYPE
#define TAG_THIS_TYPE                (0x1B+WORD_PAD)
#undef TAG_OWN_SIZE
#define TAG_OWN_SIZE                 (0x1D+WORD_PAD)
#undef TAG_CLASS_FLAGS
#define TAG_CLASS_FLAGS              (0x1F+WORD_PAD)
#undef TAG_DDVT_COUNT
#define TAG_DDVT_COUNT               (0x21+WORD_PAD)
#undef RHIST_INSN_INDEX
#define RHIST_INSN_INDEX             (0x03+WORD_PAD)
#undef RHIST_VALUE_OP
#define RHIST_VALUE_OP               (0x05+WORD_PAD)
#undef RHIST_PARTNER
#define RHIST_PARTNER                (0x07+WORD_PAD)
#undef SEGDEF_NAME
#define SEGDEF_NAME                  (0x11+WORD_PAD)
#undef SEGDEF_PARENT_ID
#define SEGDEF_PARENT_ID             (0x19+WORD_PAD)
#undef TYPE_C_MEMBERS
#define TYPE_C_MEMBERS               (0x05+WORD_PAD)
#undef TYPE_C_TAG_SYMBOL
#define TYPE_C_TAG_SYMBOL            (0x07+WORD_PAD)
#undef VAR_SEGMENT
#define VAR_SEGMENT                  (0x09+WORD_PAD)
#undef VAR_TYPE
#define VAR_TYPE                     (0x0B+WORD_PAD)
#undef VAR_SYMBOL_KIND
#define VAR_SYMBOL_KIND              (0x0D+WORD_PAD)
#undef VAR_FLAGS
#define VAR_FLAGS                    (0x0E+WORD_PAD)
#undef VAR_FRAME_OFFSET
#define VAR_FRAME_OFFSET             (0x0F+WORD_PAD)
#undef VAR_USE_COUNT
#define VAR_USE_COUNT                (0x11+WORD_PAD)
#undef VAR_STORE_STAMP
#define VAR_STORE_STAMP              (0x19+WORD_PAD)
#undef TAG_DEBUG_CLASS_INDEX
#define TAG_DEBUG_CLASS_INDEX        (0x0F+WORD_PAD)
#undef TAG_ACCESS_DECLS
#define TAG_ACCESS_DECLS             (0x15+WORD_PAD)
#undef SEGDEF_BUFFER_BASE
#define SEGDEF_BUFFER_BASE           (0x17+WORD_PAD)
#undef VAR_ES_CLASS_WEIGHT
#define VAR_ES_CLASS_WEIGHT          (0x13+WORD_PAD)
#undef VAR_INDEX_WEIGHT
#define VAR_INDEX_WEIGHT             (0x15+WORD_PAD)
#undef VAR_SHIFT_COUNT_USES
#define VAR_SHIFT_COUNT_USES         (0x17+WORD_PAD)
#undef VAR_EXCLUDED_REGS
#define VAR_EXCLUDED_REGS            (0x1B+WORD_PAD)
#undef DCLR_PARAMS
#define DCLR_PARAMS                  (0x09+WORD_PAD)
#undef DCLR_PTR_BASE
#define DCLR_PTR_BASE                (0x09+WORD_PAD)
#undef DCLR_CHILD
#define DCLR_CHILD                   (0x0B+WORD_PAD)
#undef LABEL_TEMPS
#define LABEL_TEMPS                  (0x0B+WORD_PAD)
#define TYPE_ENUM_BASE               (0x09+WORD_PAD)   /* enum: its underlying integer type */
#define TAG_BODY_POOL_SEG TYPE_POOL
#undef SEGDEF_BUFFER_HANDLE
#define SEGDEF_BUFFER_HANDLE         (0x13+WORD_PAD)
#undef TYPE_C_FUNC_FLAGS
#define TYPE_C_FUNC_FLAGS            (0x08+WORD_PAD)
#undef MEMB_C_TYPE
#define MEMB_C_TYPE                  (0x09+WORD_PAD)
/* sizes of records */
#undef RHIST_SIZE
#define RHIST_SIZE                   (9+WORD_PAD)
#undef VAR_SIZE
#define VAR_SIZE                     (29+WORD_PAD)
