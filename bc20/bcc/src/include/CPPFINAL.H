/* CPPFINAL.H: the declarations and record layouts of cpp/CPPFINAL.C. */
#ifndef CPPFINAL_H
#define CPPFINAL_H

extern unsigned int EXPR_POOL_SEG;
extern unsigned int CODE_SEGMENT_ID;

extern unsigned int FUNCTION_DEF_POSITION;

/* The pools of the this-adjusting thunks and of the virtual table slots. */
struct PoolBank { unsigned int segment,capacity,used,free_list; };
extern struct PoolBank THUNK_POOL,VTABLE_SLOT_POOL;
/* One slot of the virtual table that is being built: the virtual index, the function that
   fills it, and the distance that a thunk must add to this. */
struct VtableSlot { unsigned int key,symbol,offset; };
#include "SRCLOC.H"
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"
extern struct SourceLocation NO_SOURCE_LOCATION;

extern void (far pascal *SET_SYMBOL_SEGMENT_HOOK)(unsigned int,unsigned int);
extern int (far pascal *GET_SYMBOL_SEGMENT_HOOK)(unsigned int);
extern void (far pascal *SET_SYMBOL_OFFSET_HOOK)(unsigned int,unsigned int);
extern void (far pascal *EMIT_THIS_ADJUST_THUNK_HOOK)(unsigned int,unsigned int,unsigned int,int);

extern void far pascal APPEND_RETURN_JUMP_BLOCK(unsigned int,struct SourceLocation);
extern unsigned int far pascal POOL_INIT(unsigned int far *,unsigned int);

#endif
