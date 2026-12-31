/* _ASM.H: macros for inline assembler that has to work in every memory model */
#ifndef ___ASM_H
#define ___ASM_H

/* LDATA: 1 when a plain data pointer is far (compact, large and huge models) */
#if defined(__COMPACT__) || defined(__LARGE__) || defined(__HUGE__)
#define LDATA 1
#else
#define LDATA 0
#endif

/* LCODE: 1 when a plain function pointer is far (medium, large and huge models) */
#if defined(__MEDIUM__) || defined(__LARGE__) || defined(__HUGE__)
#define LCODE 1
#else
#define LCODE 0
#endif

/* LES_ and LDS_ load a data pointer into ES:reg or DS:reg, or just reg when it is near. ES_ is
   the segment override for what LES_ has loaded, SS_ the one for data on the stack while DS may
   be another segment. LODSB_ is a lodsb from what LES_ si has loaded. PUSH_DS and POP_DS keep DS
   over an LDS_. */
#if LDATA
#define LES_ les
#define LDS_ lds
#define ES_ es:
#define SS_ ss:
#define LODSB_ lods byte ptr es:[si]
#define PUSH_DS asm push ds;
#define POP_DS asm pop ds;
#else
#define LES_ mov
#define LDS_ mov
#define ES_
#define SS_
#define LODSB_ lodsb
#define PUSH_DS
#define POP_DS
#endif

/* The same for a function that leaves the work to the compiler in the huge model, where DS is
   saved on entry anyway. SAVES_DS: 1 when the function has to do it. */
#if LDATA && !defined(__HUGE__)
#define SAVES_DS 1
#define SAVE_DS asm push ds;
#define RESTORE_DS asm pop ds;
#else
#define SAVES_DS 0
#define SAVE_DS
#define RESTORE_DS
#endif

/* NEAR_ENTRY gives the function that follows it a second entry, name, for near calls from its
   own segment: when the function is far, it puts CS under the return address and goes on into
   the function. With near code it is only another name. BCC puts assembler lines outside
   functions in the data segment, hence the segment lines. */
#if defined(BC30) && defined(_Windows)
#define CODE_ALIGN word                 /* what BCC gives the segment itself */
#else
#define CODE_ALIGN byte
#endif
#if LCODE
#define NEAR_ENTRY(name) \
    asm _TEXT segment CODE_ALIGN public 'CODE'; \
    asm assume cs:_TEXT; \
    asm public name; \
    asm name proc near; \
    asm pop ax; \
    asm push cs; \
    asm push ax; \
    asm name endp; \
    asm _TEXT ends;
#else
#define NEAR_ENTRY(name) \
    asm _TEXT segment CODE_ALIGN public 'CODE'; \
    asm assume cs:_TEXT; \
    asm public name; \
    asm name label near; \
    asm _TEXT ends;
#endif

/* ES = DS, for the string instructions with near pointers */
#ifdef BC30
#define ES_IS_DS asm mov ax, ds; asm mov es, ax;
#else
#define ES_IS_DS _ES = _DS;
#endif

/* For the functions with far pointers in every model: DS in DX or on the stack while it is used for something else; the huge model saves it in every function by itself */
#ifdef __HUGE__
#define DS_TO_DX
#define DX_TO_DS
#define FAR_SAVE_DS
#define FAR_RESTORE_DS
#else
#define DS_TO_DX asm mov dx, ds;
#define DX_TO_DS asm mov ds, dx;
#define FAR_SAVE_DS asm push ds;
#define FAR_RESTORE_DS asm pop ds;
#endif

/* offsets in union REGS and struct SREGS, whose members have names that the assembler takes for
   registers */
#define X_AX 0
#define X_BX 2
#define X_CX 4
#define X_DX 6
#define X_SI 8
#define X_DI 10
#define X_CFLAG 12
#define X_FLAGS 14
#define S_ES 0
#define S_CS 2
#define S_SS 4
#define S_DS 6

#endif
