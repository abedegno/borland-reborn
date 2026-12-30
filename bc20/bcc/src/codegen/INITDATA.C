/* target: ovr175_STAOV15F */
/* opts: -mm! -y -G -O -Z -p -Y */
/* opts101ide: -mm! -p -Y -O -Z -y -d */
/* Role: code generation: emits the bytes of a constant initialiser (integers, float/double
   from long double, addresses through hooks); reports illegal initialisation. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: writes the bytes of one constant initialiser value, for static data. The
   value is an already folded expression node: an integer or pointer constant (EOP_CONST),
   a floating constant (EOP_REAL_CONST, held as a 10-byte long double in the node from
   EXPR_LEFT on and narrowed with RTL_LDOUBLE_TO_FLOAT or RTL_LDOUBLE_TO_DOUBLE), or the
   address of a symbol (EOP_ADDR over an EOP_SYMBOL node, under any number of EOP_CAST),
   which goes out through WORD_HOOK (near address) or ALT_HOOK (far address) so the output
   layer can add a fixup. Anything else is reported as MSG_ILLEGAL_INITIALIZATION. Bytes go
   either to the data byte pool (APPEND_POOL_BYTE, BYTEPOOL.C) or to the current output through
   BYTE_HOOK. A constant of another kind (void, array, struct) writes no byte and gives no
   message. The expression pool is reset at the end (RESET_EXPR_POOL_HOOK). */
#include "VERSION.H"
#include <dos.h>
#include "MSG.H"
#include "EXPROP.H"
#include "POOL.H"
extern unsigned int EXPR_POOL_SEG;
typedef void (far pascal *EmitByte)(unsigned char);
extern EmitByte BYTE_HOOK;
extern void far pascal APPEND_POOL_BYTE(unsigned char);
extern void (far pascal *WORD_HOOK)(unsigned int,unsigned int);
extern void (far pascal *ALT_HOOK)(unsigned int,unsigned int);
extern void (far pascal *RESET_EXPR_POOL_HOOK)(void);
extern void far cdecl REPORT_FATAL(unsigned int);
extern void far cdecl REPORT_ERROR(unsigned int);
extern void far *far pascal RTL_MEMMOVE(void far *,void far *,unsigned int);
extern void far pascal RTL_LDOUBLE_TO_FLOAT(void far *,void far *);
extern void far pascal RTL_LDOUBLE_TO_DOUBLE(void far *,void far *);
/* EMIT_INITIALIZER_VALUE: emits constant expression 'node' as initialiser bytes, low byte
   first; 'direct' non-zero sends them to the data byte pool (APPEND_POOL_BYTE), zero to
   BYTE_HOOK. No call of it is in this file: it is static and far, so it can only be
   reached through a pointer. */
static void far pascal EMIT_INITIALIZER_VALUE(REGISTER_TC unsigned int node,unsigned int direct)
{
    REGISTER_101 unsigned int inner;
    EmitByte emit;
    unsigned char single[4],wide[8],extended[10];
    REGISTER_101 int index;
    if(direct!=0) emit=APPEND_POOL_BYTE;
    else emit=BYTE_HOOK;
    if(EXPR_W(node,EXPR_OP)==EOP_CONST) {
        switch(EXPR_W(node,EXPR_KIND)) {
        case TK_CHAR: case TK_UCHAR:
            emit(EXPR_B(node,EXPR_VALUE));break;
        case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_NEAR_PTR: case TK_SEG_PTR: case TK_ENUM:
            emit(EXPR_B(node,EXPR_VALUE));
            emit(EXPR_L(node,EXPR_LEFT)>>8);break;
        case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
            emit(EXPR_B(node,EXPR_VALUE));
            emit(EXPR_L(node,EXPR_LEFT)>>8);
            emit(EXPR_L(node,EXPR_LEFT)>>16);
            emit(EXPR_L(node,EXPR_LEFT)>>24);break;
        }
    } else if(EXPR_W(node,EXPR_OP)==EOP_REAL_CONST) {
        switch(EXPR_W(node,EXPR_KIND)) {
        case TK_FLOAT:
            RTL_MEMMOVE(extended,MK_FP(EXPR_POOL_SEG,node+EXPR_LEFT),10);
            RTL_LDOUBLE_TO_FLOAT(extended,single);
            for(index=0;index<4;index++) emit(single[index]);
            break;
        case TK_DOUBLE:
            RTL_MEMMOVE(extended,MK_FP(EXPR_POOL_SEG,node+EXPR_LEFT),10);
            RTL_LDOUBLE_TO_DOUBLE(extended,wide);
            for(index=0;index<8;index++) emit(wide[index]);
            break;
        case TK_LDOUBLE:
            for(index=0;index<10;index++) {
                emit(((unsigned char far *)MK_FP(EXPR_POOL_SEG,node+EXPR_LEFT))[index]);
            }
        }
    } else {
        inner=node;
        while(EXPR_W(inner,EXPR_OP)==EOP_CAST) inner=EXPR_W(inner,EXPR_LEFT);
        if(EXPR_W(inner,EXPR_OP)!=EOP_ADDR ||
           EXPR_W(EXPR_W(inner,EXPR_LEFT),EXPR_OP)!=EOP_SYMBOL)
            REPORT_ERROR(MSG_ILLEGAL_INITIALIZATION);
        else {
            inner=EXPR_W(inner,EXPR_LEFT);
            switch(EXPR_W(node,EXPR_KIND)) {
            /* A _seg pointer cannot be initialised with an address: fatal error (if REPORT_FATAL ever
               returned, the case would fall into the near-address hook). */
            case TK_SEG_PTR:
                REPORT_FATAL(MSG_ILLEGAL_INITIALIZATION);
            case TK_SHORT: case TK_USHORT: case TK_INT: case TK_UINT: case TK_NEAR_PTR: case TK_ENUM:
                WORD_HOOK(EXPR_W(inner,EXPR_LEFT),EXPR_W(inner,EXPR_RIGHT));break;
            case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
                ALT_HOOK(EXPR_W(inner,EXPR_LEFT),EXPR_W(inner,EXPR_RIGHT));break;
            default:
                REPORT_ERROR(MSG_ILLEGAL_INITIALIZATION);
            }
        }
    }
    RESET_EXPR_POOL_HOOK();
}
