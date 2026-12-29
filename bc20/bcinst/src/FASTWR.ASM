; FASTWR: write to the screen's memory, without "snow" on a CGA. The assembler part of FASTWR.PAS.
;
; A CGA shows snow when the program and the display read its memory at the same time. With WaitForRetrace
; set, each character waits: either for the vertical retrace (bit 3 of the status port), or for the end of
; the horizontal retrace that is running and then the start of the next one (bit 0).

DATA    segment word public
        extrn   BaseOfScreen:word, WaitForRetrace:byte
DATA    ends

CODE    segment byte public
        assume  cs:CODE, ds:DATA

        public  FastWrite, PlainWrite, ChangeAttribute, MoveFromScreen, MoveToScreen
        public  EgaInstalled, CurrentVideoMode

STATUS  equ     3DAh                    ; the CGA's status port

; CH = row and BX = column, both from 1: gives ES:DI, the place in the screen's memory
CalcOffset proc near
        xor     ax, ax
        mov     cl, al                  ; CX = row * 256
        dec     ch
        shr     cx, 1                   ; row * 128
        mov     di, cx
        shr     di, 1
        shr     di, 1                   ; row * 32
        add     di, cx                  ; row * 160
        dec     bx
        shl     bx, 1
        add     di, bx
        mov     es, BaseOfScreen
        ret
CalcOffset endp

; wait until the memory can be used; label NEXT and what follows it come after the wait
; (the program repeats this code each time)
WAITSNOW macro  NEXT
        local   again, start
again:  in      al, dx
        test    al, 8
        jnz     NEXT
        rcr     al, 1
        jb      again
start:  in      al, dx
        rcr     al, 1
        jnb     start
        endm

; procedure FastWrite(St : string; Row, Col, Attr : Word)
FastWrite proc far
        push    bp
        mov     bp, sp
        push    ds
        mov     ch, [bp+10]             ; Row
        mov     bx, [bp+8]              ; Col
        call    CalcOffset
        mov     cl, WaitForRetrace
        lds     si, [bp+12]             ; St
        cld
        lodsb
        xchg    ax, cx                  ; CX = length, AL = WaitForRetrace
        jcxz    fwDone
        mov     ah, [bp+6]              ; Attr
        rcr     al, 1
        jnb     fwPlain
        mov     dx, STATUS
fwNext: lodsb
        mov     bx, ax
        cli
        WAITSNOW fwPut
fwPut:  mov     ax, bx
        stosw
        sti
        loop    fwNext
        jmp     fwDone
fwPlain:
        lodsb
        stosw
        loop    fwPlain
fwDone: pop     ds
        mov     sp, bp
        pop     bp
        ret     10
FastWrite endp

; procedure PlainWrite(St : string; Row, Col : Word): the attributes stay
PlainWrite proc far
        push    bp
        mov     bp, sp
        push    ds
        mov     ch, [bp+8]              ; Row
        mov     bx, [bp+6]              ; Col
        call    CalcOffset
        mov     cl, WaitForRetrace
        lds     si, [bp+10]             ; St
        cld
        lodsb
        xchg    ax, cx
        jcxz    pwDone
        rcr     al, 1
        jnb     pwPlain
        mov     dx, STATUS
pwNext: lodsb
        mov     ah, al
        cli
        WAITSNOW pwPut
pwPut:  mov     al, ah
        stosb
        sti
        inc     di
        loop    pwNext
        jmp     pwDone
pwPlain:
        movsb
        inc     di
        loop    pwPlain
pwDone: pop     ds
        mov     sp, bp
        pop     bp
        ret     8
PlainWrite endp

; procedure ChangeAttribute(Number : Word; Row, Col, Attr : Word): the characters stay
ChangeAttribute proc far
        push    bp
        mov     bp, sp
        mov     ch, [bp+10]             ; Row
        mov     bx, [bp+8]              ; Col
        call    CalcOffset
        inc     di
        cld
        mov     cx, [bp+12]             ; Number
        jcxz    caDone
        mov     al, [bp+6]              ; Attr
        cmp     WaitForRetrace, 1
        jne     caPlain
        mov     ah, al
        mov     dx, STATUS
caNext: cli
        WAITSNOW caPut
caPut:  mov     al, ah
        stosb
        sti
        inc     di
        loop    caNext
        jmp     caDone
caPlain:
        stosb
        inc     di
        loop    caPlain
caDone: mov     sp, bp
        pop     bp
        ret     8
ChangeAttribute endp

; procedure MoveFromScreen(var Source, Dest; Length : Word): Length is in words
MoveFromScreen proc far
        push    bp
        mov     bp, sp
        mov     bx, ds
        mov     al, WaitForRetrace
        les     di, [bp+8]              ; Dest
        lds     si, [bp+12]             ; Source
        mov     cx, [bp+6]              ; Length
        cld
        rcr     al, 1
        jnb     mfPlain
        mov     dx, STATUS
mfNext: cli
        WAITSNOW mfPut
mfPut:  lodsw
        sti
        stosw
        loop    mfNext
        jmp     mfDone
mfPlain:
        rep     movsw
mfDone: mov     ds, bx
        mov     sp, bp
        pop     bp
        ret     10
MoveFromScreen endp

; procedure MoveToScreen(var Source, Dest; Length : Word)
MoveToScreen proc far
        push    bp
        mov     bp, sp
        push    ds
        mov     al, WaitForRetrace
        les     di, [bp+8]              ; Dest
        lds     si, [bp+12]             ; Source
        mov     cx, [bp+6]              ; Length
        cld
        rcr     al, 1
        jnb     mtPlain
        mov     dx, STATUS
mtNext: lodsw
        mov     bx, ax
        cli
        WAITSNOW mtPut
mtPut:  mov     ax, bx
        stosw
        sti
        loop    mtNext
        jmp     mtDone
mtPlain:
        rep     movsw
mtDone: pop     ds
        mov     sp, bp
        pop     bp
        ret     10
MoveToScreen endp

; function EgaInstalled : Boolean: an EGA or VGA answers this call and changes CX
EgaInstalled proc far
        mov     ax, 1200h
        mov     bx, 10h
        mov     cx, 0FFFFh
        int     10h
        xor     ax, ax
        cmp     cx, 0FFFFh
        je      eiDone
        inc     ax
eiDone: or      ax, ax
        ret
EgaInstalled endp

; function CurrentVideoMode : Byte
CurrentVideoMode proc far
        mov     ah, 0Fh
        int     10h
        xor     ah, ah
        ret
CurrentVideoMode endp

CODE    ends
        end
