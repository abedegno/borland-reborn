#ifndef HEAP_HOOK_CALLSITE_VIEW_PROPOSAL_H
#define HEAP_HOOK_CALLSITE_VIEW_PROPOSAL_H
/* The heap's status hook (program DS:05EEh in TLINKX), installed by INIT_HEAP.
   TLINKX calls it with no arguments, as TLINK.EXE does (BCCX pushes a domain
   and a status). */
typedef void (far pascal *HeapHookCallsite)(void);
extern HeapHookCallsite HEAP_HOOK_CALLSITE;
#endif
