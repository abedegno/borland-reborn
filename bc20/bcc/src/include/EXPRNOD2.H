/* EXPRNOD2.H: the declarations and record layouts of expr/EXPRNOD2.C. */
#ifndef EXPRNOD2_H
#define EXPRNOD2_H
#include <dos.h>
#include "OVL.H"
typedef unsigned int NodeWord;
typedef unsigned char NodeByte;
struct PoolBank { unsigned int segment,capacity,used,free_list; };
/* An expression node, copied as a whole. */
struct ExprNode { unsigned char bytes[20]; };
extern struct PoolBank EXPR_POOL_SEG;
extern unsigned char (far pascal *GET_TYPE_KIND_HOOK)(unsigned int);
extern unsigned int (far pascal *NEW_EXPR_NODE_HOOK)(signed char,unsigned int,unsigned int,unsigned int);
extern unsigned int (far pascal *NEW_SYMBOL_NODE_HOOK)(signed char,unsigned int,unsigned int,unsigned int,signed char);
extern unsigned int (far pascal *NEW_BITFIELD_NODE_HOOK)(unsigned int,unsigned int,unsigned char,unsigned char);
extern unsigned int (far pascal *NEW_TEMPORARY_HOOK)(unsigned int);
extern int (far pascal *TREE_HAS_SIDE_EFFECTS_HOOK)(unsigned int);
/* C_NEW_NODE and NEW_SYMBOL_NODE take chars; the calls that pass whole words go through
   these types. */
typedef unsigned int (far pascal *NewNodeWithWords)(unsigned int,unsigned int,unsigned int,unsigned int);
typedef unsigned int (far pascal *NewSymbolNodeWithWords)(unsigned int,unsigned int,unsigned int,unsigned int,unsigned int);
static int near pascal BCC_NODE_TEST2(unsigned int);
static unsigned int near pascal BCC_NODE_REBUILD(unsigned int);
static unsigned int near pascal BCC_NODE_CLONE(unsigned int);
static unsigned int near pascal BCC_NODE_COPY_NEAR(unsigned int);
static unsigned int near pascal BCC_NODE_NORMALIZE(unsigned int);
#endif
