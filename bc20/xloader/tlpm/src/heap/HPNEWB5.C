/* target: TL_HPNEWB5 */
/* opts: -mm -1 -G -O -Z -p -r- */
/* Role: far-memory heap: NEW_DISCARDED_NODE allocates a node in the descriptor-only
   bank. Entry points: NEW_DISCARDED_NODE. */
/* Overview: the descriptor-only bank's allocate hook (allocate_node).  TLINK's heap
   has five banks numbered 0..4 and no swap file, so the bank with no memory
   is bank 4: a "block" there is just a descriptor that remembers a discarded
   block.  NEW_DISCARDED_NODE links a new node after chain_head with request_size =
   request, bank 4 in bank_bits and owner tag 0. */
/* TLINKX: TLINK's C (bank 4) compiled for protected mode as BCCX's is (-1,
   BCCX's node layout).  Unlike BCCX's file, the release hook that returns the
   descriptor is not in this file: it is its own segment (TL_HPRELCB), as in
   TLINK.EXE. */
#include "RHHEAP.H"
extern HeapNode near * near pascal RNEWNODE(void);
extern void near pascal RHLINK(HeapNode near *after,HeapNode near *node);

HeapNode near * near pascal NEW_DISCARDED_NODE(unsigned int request)
{
    HeapNode near *node=RNEWNODE();
    RHLINK(ACTIVE_HEAP.chain_head,node);
    node->request_size=request;
    node->bank_bits=4;
    node->owner_tag=0;
    return node;
}
