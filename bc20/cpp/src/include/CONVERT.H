/* CONVERT.H: the declarations and record layouts of expr/CONVERT.C. */
#ifndef CONVERT_H
#define CONVERT_H
#include "DATA.H"

extern unsigned int EXPR_POOL_SEG;
struct NodePayload { unsigned char bytes[6]; };

extern unsigned char far pascal TYPES_COMPATIBLE(unsigned int,unsigned int,unsigned int);
extern unsigned int far pascal MAKE_CAST_NODE(unsigned int,unsigned int);
extern unsigned int far pascal ANALYZE_EXPRESSION(unsigned int,unsigned int,unsigned int);

struct Range { long minimum,maximum; };
extern struct Range TYPE_RANGE_TABLE[];
struct TokenRecord { unsigned char bytes[19]; };
extern struct TokenRecord CURRENT_TOKEN_RECORD;
extern unsigned int far pascal REPORT_EXPR_ERROR_PLAIN(unsigned int,unsigned int);
extern void far pascal FREE_EXPR_NODE(unsigned int);

#endif
