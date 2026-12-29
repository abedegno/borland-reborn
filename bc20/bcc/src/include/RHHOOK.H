#ifndef HEAP_HOOK_CALLSITE_VIEW_PROPOSAL_H
#define HEAP_HOOK_CALLSITE_VIEW_PROPOSAL_H
/* The hook that the heap calls when it runs out of memory or finds an error. The callers push
   domain and status and take nothing off the stack, although the handler (OOMHAND.C) is cdecl:
   it does not return, it ends the program or jumps out of the compile. */
typedef void (far pascal *HeapHookCallsite)(unsigned int domain,
                                         unsigned int status);
extern HeapHookCallsite HEAP_HOOK_CALLSITE;
#endif
