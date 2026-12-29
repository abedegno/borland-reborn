/* target: ovr135_C141UNIT */
/* opts: -mm -G -O -Z -p -Y -B */
/* LMUL_WITH_OVERFLOW: the signed 32-bit multiply of constant folding (FOLD_CONSTANT_NODE in CONSTFLD.C).
   The result is a.lo*b.lo + ((a.hi*b.lo + b.hi*a.lo) << 16), the product mod 2^32; a cross product is left
   out when its high word is zero.  The caller looks at the overflow flag, which is set if either cross
   product overflows, or their sum.  That misses some overflows (a = b = 10000h gives 0 with the flag clear)
   and flags some products that fit; the caller then takes 1.
   It is C with inline assembler: BC.EXE's copy, compiled without -O, has the jump that `return' makes. */
#pragma inline

long far pascal LMUL_WITH_OVERFLOW(long a, long b)
{
    asm mov ax,word ptr a+2
    asm mov bx,word ptr b
    asm test ax,ax
    asm je high_b               /* a.hi = 0: no a.hi*b.lo */
    asm imul bx
    asm jo done
high_b:
    asm mov cx,word ptr b+2
    asm xchg cx,ax              /* cx = a.hi*b.lo, ax = b.hi */
    asm mov si,word ptr a
    asm test ax,ax
    asm je low                  /* b.hi = 0: no b.hi*a.lo */
    asm imul si
    asm jo done
    asm add cx,ax
    asm jo done
low:
    asm mov ax,si
    asm mul bx
    asm add dx,cx
done:
    return;                     /* the result is in DX:AX, the overflow in the flags */
}
