/* TYPES.H: the functions of src/types */
#ifndef TYPES_H
#define TYPES_H

/* how strictly TYPES_COMPATIBLE compares */
#define COMPARE_EXACTLY 0
#define COMPARE_ASSIGN  1
#define COMPARE_TARGETS 2
#define COMPARE_LOOSELY 3

/* MemberPtrType.bases */
#define BASES_SINGLE    1
#define BASES_MULTIPLE  2
#define BASES_VIRTUAL   3
#define MPF_FAR         0x10            /* MemberPtrType.flags: for far functions */

#ifndef TYPEREC_C     /* defined in TYPEREC.C */
extern byte near *RECORD_SIZES;         /* by kind */
#endif

TYPE far pascal FULLER_TYPE(TYPE a, TYPE b);
int far pascal OBJECT_SIZE(TYPE type);
int far pascal HAS_MEMBER_WITH(TYPE type, int flags);
int far pascal SAME_MEMBER_FUNCTION(TYPE a, TYPE b);
#endif
