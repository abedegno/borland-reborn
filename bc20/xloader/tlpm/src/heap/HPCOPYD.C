/* target: TL_HPCOPYD */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Protected mode (TLINKX.OVY): BCCX.OVY's protected-mode source built with -1
   (186 code) against the 24-byte protected-mode node in RHHEAP.H, but with
   TLINK's copy length: five words (+0Eh..+17h), as TLINK.EXE copies five words
   of its 20-byte node.  BCCX's copies six (its node has the word at +18h). */
/* Role: far-memory heap: RH_COPY_DESCRIPTOR copies a node descriptor's data bytes from one
   bank's descriptor table to another's. Entry points: RH_COPY_DESCRIPTOR. Map of all
   sources: docs/SOURCE-MAP.md. */
/* Overview: when a block moves between banks its descriptor moves with it
   (see HEAPMAIN.C's overview for banks and nodes): RH_COPY_DESCRIPTOR copies
   the part of a node that describes the block rather than its place (flags,
   owner tag, ring slot, output pointer, callback and bank byte) into a node of the other bank.  key, size, the chain links and
   request_size stay with each bank's own node.  Used by RH_TRY_FLAG20/40
   (HPEVICT.C), ALLOC_BANK0_NODE and ADOPT_EXTERNAL_REGIONS (RHAPI.C). */
/* TLINKX image D129..D177: copy a descriptor's ten data bytes (+0Eh..+17h in the
   protected-mode node; +0Ah..+13h in TLINK.EXE's real-mode node) from
   source in descriptor bank source_bank to target in target_bank,
   allocating target in that bank first when it is 0.  Returns target.
   Called at image D47D, D51B and E616.
   Bank switches are C assignments to _DS/_ES (segment set-up, as in
   HPALLOCH); the saved DS, the CS-relative program-DS loads and the rep movsw
   copy are inline asm. */
#include <dos.h>
#include "RHHEAP.H"
#include "DATA.H"
extern unsigned int far HEAP_PROGRAM_DS;
extern HeapNode near * near pascal RNEWNODE(void);

HeapNode near * near pascal RH_COPY_DESCRIPTOR(unsigned int source_bank,
    unsigned int target_bank,HeapNode near *source,HeapNode near *target)
{
    asm push ds;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[target_bank];
    if(!target) target=RNEWNODE();
    _ES=_DS;
    asm mov ds,word ptr cs:HEAP_PROGRAM_DS;
    _DS=HEAP_DESCRIPTOR_SEGMENTS[source_bank];
    asm mov si,source;
    asm mov di,target;
    asm add si,14;
    asm add di,14;
    asm mov cx,5;
    asm cld;
    asm rep movsw;
    asm pop ds;
    return target;
}
