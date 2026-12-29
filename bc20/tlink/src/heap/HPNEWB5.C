/* target: H_HPNEWB5 */
/* opts: -mm -G -O -Z -p -r- -zCCODE2 */
/* Role: far-memory heap: NEW_DISCARDED_NODE allocates a node in bank 5. Entry points:
   NEW_DISCARDED_NODE. */
/* Overview: bank 4's allocate hook (allocate_node): bank 4 has no memory, so a
   "block" there is just a descriptor that remembers a discarded block.
   NEW_DISCARDED_NODE links a new node after chain_head with request_size = request,
   bank 4 in bank_bits and owner tag 0.  Used by DISCARD_NODE (through
   CALL_BANK_HOOK) and ALLOC_DISCARDED_NODE. */
/* Unbuilt ordinary-C proposal for resident0094:19BD..19EC, full47 bytes. */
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
