; STRASM: the assembler part of STRS.PAS. Each is a far function(S : string) : string, which
; takes S off the stack and leaves the pointer to the result there for the caller.

        locals

code    segment byte public
        assume  cs:code

        public  StUpcase, StLocase, Trim

source  equ     <ss:[bx+4]>             ; S
result  equ     <ss:[bx+8]>

; S in upper case
StUpcase proc   far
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

; S in lower case
StLocase proc   far
        mov     bx,sp
        cld
        mov     dx,ds
        lds     si,source
        les     di,result
        lodsb
        stosb
        xor     ch,ch
        mov     cl,al
        jcxz    @@done
        mov     bx,'ZA'
@@next: lodsb
        cmp     al,bl
        jb      @@store
        cmp     al,bh
        ja      @@store
        add     al,'a'-'A'
@@store: stosb
        loop    @@next
@@done: mov     ds,dx
        ret     4
StLocase endp

; S without the blanks at its two ends; everything up to a space counts as a blank
Trim    proc    far
        mov     bx,sp
        push    ds
        lds     si,source
        les     di,result
        mov     bx,di
        xor     cx,cx
        mov     ah,cl                   ; ah = length of the result
        mov     cl,[si]
        jcxz    @@done
        mov     dx,si
        add     si,cx
        std
@@last: lodsb                           ; back to the last character that is not a blank
        cmp     al,' '
        ja      @@found
        loop    @@last
        jmp     short @@done
@@found: mov    si,dx
        inc     si
        inc     di
        cld
@@first: lodsb                          ; and on to the first one
        cmp     al,' '
        ja      @@copy
        loop    @@first
@@copy: mov     ah,cl
        dec     si
        rep     movsb
@@done: mov     es:[bx],ah
        pop     ds
        ret     4
Trim    endp

code    ends
        end
