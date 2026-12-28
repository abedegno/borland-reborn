/* opts: -B -Tm2 -O -Z -k- */
/* delay: waits some milliseconds by watching the timer chip. */
#include <dos.h>
#include <_clib3.h>
/* The time in steps of 1/1193182 second: the low word of the BIOS's tick count in DX, and in
   AX how far timer 0 has counted down since the last tick. If a tick is due that interrupts
   have not let through yet, it is added here. */
static unsigned long readTimer(void)
{
    asm xor ax, ax
    asm mov es, ax
    asm mov al, 0Ah             /* the interrupt controller is to show requests */
    asm cli
    asm out 20h, al
    asm mov al, 0               /* hold timer 0's count */
    asm out 43h, al
    asm in al, 20h
    asm xchg ax, di             /* DI = the requests */
    asm in al, 40h
    asm mov bl, al
    asm in al, 40h
    asm mov bh, al
    asm not bx                  /* it counts down */
    asm in al, 21h
    asm xchg ax, si
    asm mov al, 0FFh            /* mask all interrupts while the tick count is read */
    asm out 21h, al
    asm mov dx, es:[46Ch]
    asm xchg ax, si
    asm out 21h, al
    asm sti
    asm xchg ax, di
    asm test al, 1              /* a tick is waiting, */
    asm jz noTick
    asm cmp bx, 0FFh            /* and the count began again before it was read */
    asm ja noTick
    asm inc dx
noTick:
    asm xchg ax, bx
    return;                     /* the result is in DX:AX */
}
/* bug: the time wraps after 65536 ticks (an hour) and goes back 176 ticks at midnight. If end
   wraps, the delay ends at once; if only the time does, before end is seen, it lasts an hour
   more; at midnight it lasts about 10 seconds more. */
void delay(unsigned milliseconds)
{
    unsigned long start, end;
    start = readTimer();
    end = start + milliseconds * 1193UL;
    while (readTimer() < end)
        ;
}
