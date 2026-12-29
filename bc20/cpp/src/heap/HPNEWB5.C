/* target: HPNEWB5 */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p -zCCODE2 */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The same file as bcc's src/heap/HPNEWB5.C, with "CPP.EXE:" at the differences; compiled by Turbo C 2.01 (see CPPHEAP.H). */
/* Role: far-memory heap: NEW_DISCARDED_NODE allocates a node in the null bank (bank 4 in
   CPP.EXE; the name is BCC's, whose null bank is bank 5). Entry points: NEW_DISCARDED_NODE. */
/* Overview: the null bank's allocate hook (allocate_node, installed by
   INIT_DISCARD_BANK): that bank has no memory, so a "block" there is just a
   descriptor that remembers a discarded block.  NEW_DISCARDED_NODE links a new
   node after chain_head with request_size = request, bank 4 in bank_bits and owner
   tag 0.  Used by DISCARD_NODE (through CALL_BANK_HOOK). */
#include "CPPHEAP.H"
extern HeapNode near * near pascal RNEWNODE(void);
extern void near pascal RHLINK(HeapNode near *after,HeapNode near *node);
/* Null bank allocate hook: links a bare descriptor node for a discarded block of request bytes; returns it. */
HeapNode near * near pascal NEW_DISCARDED_NODE(unsigned int request)
{
    HeapNode near *node=RNEWNODE();
    RHLINK(ACTIVE_HEAP.chain_head,node);
    node->request_size=request;
    node->bank_bits=4;    /* CPP.EXE: bank 4, CPP's last bank (BCC: 5) */
    node->owner_tag=0;
    return node;
}
