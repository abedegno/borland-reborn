; STRASM: the assembler part of STRS.PAS

        locals

; what the compare functions give in al: Comparison of STRS.PAS
LESS    equ     0
EQUAL   equ     1
GREATER equ     2

code    segment byte public
        assume  cs:code

        public  CompareNames, StUpcase, CompareBlocks

; function CompareNames(var A, B) : Comparison
CompareNames proc far
nameA   equ     <[bp+10]>
nameB   equ     <[bp+6]>
        push    bp
        mov     bp,sp
        push    ds
        cld
        mov     al,0
        les     di,nameB
        mov     bx,di
        mov     cx,-1
        repne   scasb
        sub     di,bx
        mov     dx,di
        dec     dx                      ; dx = length of B
        les     di,nameA
        mov     bx,di
        mov     cx,-1
        repne   scasb
        sub     di,bx
        mov     cx,di
        dec     cx                      ; cx = length of A
        les     di,nameB
        lds     si,nameA
        xor     ax,ax                   ; the result if the shorter one is the start of the other
        cmp     cx,dx
        je      @@same
        jb      @@compare
        inc     ax                      ; GREATER, with the next one
        mov     cx,dx
@@same: inc     ax                      ; EQUAL
@@compare:
        jcxz    @@done
        repe    cmpsb
        je      @@done
        mov     al,GREATER
        ja      @@done
        xor     ax,ax                   ; LESS
@@done: pop     ds
        mov     sp,bp
        pop     bp
        ret     8
CompareNames endp

; function StUpcase(S : string) : string
; The pointer to the result stays on the stack for the caller.
StUpcase proc   far
source  equ     <ss:[bx+4]>
result  equ     <ss:[bx+8]>
        mov     bx,sp
        cld
        mov     dx,ds
        lds     si,source
        les     di,result
        lodsb
        stosb                           ; the length
        xor     ch,ch
        mov     cl,al
        jcxz    @@done
        mov     bx,'za'                 ; bh = 'z', bl = 'a'
@@next: lodsb
        cmp     al,bl
        jb      @@store
        cmp     al,bh
        ja      @@store
        sub     al,'a'-'A'
@@store: stosb
        loop    @@next
@@done: mov     ds,dx
        ret     4
StUpcase endp

; function CompareBlocks(var A, B; Size : Word) : Comparison
CompareBlocks proc far
blockA  equ     <ss:[bx+10]>
blockB  equ     <ss:[bx+6]>
len     equ     <ss:[bx+4]>
        mov     bx,sp
        mov     dx,ds
        mov     ax,EQUAL
        mov     cx,len
        jcxz    @@done
        les     di,blockB
        lds     si,blockA
        cld
        repe    cmpsb
        je      @@done
        inc     ax                      ; GREATER
        ja      @@done
        xor     ax,ax                   ; LESS
@@done: mov     ds,dx
        ret     10
CompareBlocks endp

code    ends
        end
