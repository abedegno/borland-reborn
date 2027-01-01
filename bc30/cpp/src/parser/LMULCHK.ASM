; segment: 4 at 1ECC
; in BCC: 24 at 0742
; in the IDE: 151 at 0FC6
; LMULCHK.ASM: a product of two long numbers, for constants: the caller looks at the overflow flag.  When it is set the result is
; not the product.
;
;     long far pascal MULTIPLY_CHECKED(long a, long b);
        .286
ifdef BCC
LMULCHK_TEXT    segment byte public 'LATE_CODE'
else
LMULCHK_TEXT    segment byte public 'CODE'
endif
        assume  cs:LMULCHK_TEXT
        public  MULTIPLY_CHECKED

MULTIPLY_CHECKED proc far
bLow    equ     word ptr [bp+6]
bHigh   equ     word ptr [bp+8]
aLow    equ     word ptr [bp+10]
aHigh   equ     word ptr [bp+12]
        push    bp
        mov     bp, sp
        push    si
        mov     ax, aHigh
        mov     bx, bLow
        test    ax, ax
        jz      noHighOfA
        imul    bx
        jo      done
noHighOfA:
        mov     cx, bHigh
        xchg    cx, ax
        mov     si, aLow
        test    ax, ax
        jz      noHighOfB
        imul    si
        jo      done
        add     cx, ax                  ; the high word of the product
        jo      done
noHighOfB:
        mov     ax, si
        mul     bx
        add     dx, cx
done:
        pop     si
        pop     bp
        ret     8
MULTIPLY_CHECKED endp
LMULCHK_TEXT    ends
        end
