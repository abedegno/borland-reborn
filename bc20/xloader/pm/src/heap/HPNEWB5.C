/* target: PM_HPNEWB5 */
/* opts: -mm -1 -G -O -Z -p -r- */
/* Role: far-memory heap: NEW_DISCARDED_NODE allocates a node in bank 5. Entry points:
   NEW_DISCARDED_NODE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: bank 5's allocate hook (allocate_node): bank 5 has no memory, so a
   "block" there is just a descriptor that remembers a discarded block.
   NEW_DISCARDED_NODE links a new node after chain_head with request_size = request,
   bank 5 in bank_bits and owner tag 0.  Used by DISCARD_NODE (through
   CALL_BANK_HOOK) and ALLOC_DISCARDED_NODE. */
/* Protected mode: same C as real mode (only the node layout and -1 code differ). */
#include "RHHEAP.H"
extern HeapNode near * near pascal RNEWNODE(void);
extern void near pascal RHLINK(HeapNode near *after,HeapNode near *node);
extern void near pascal RRETNDES(HeapNode near *node);
extern void near pascal RRETNDES(HeapNode near *node);

HeapNode near * near pascal NEW_DISCARDED_NODE(unsigned int request)
{
    HeapNode near *node=RNEWNODE();
    RHLINK(ACTIVE_HEAP.chain_head,node);
    node->request_size=request;
    node->bank_bits=5;
    node->owner_tag=0;
    return node;
}


/* Bank 5's release hook (release_node): the block is only a descriptor, so releasing
   it just gives the descriptor back (RRETNDES). */
static unsigned int near pascal RELEASE_DISCARDED_NODE(HeapNode near *node)
{
    RRETNDES(node);
    return 0;
}
