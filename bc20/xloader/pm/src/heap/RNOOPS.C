/* target: PM_RNOOPS */
/* opts: -mm -G -O -Z -p */
/* Role: far-memory heap: the empty bank's do-nothing hooks. Entry points:
   BANK5_NOOP_NODE_HOOK, BANK5_NOOP_REQUEST_HOOK. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: bank 5's empty hooks (installed by INIT_NULL_BANK): bank 5 has
   no memory, so writing a block into it, reading it out, moving it and
   finding free space there do nothing. */
/* Bank5 callbacks: slot 2Ch/2Eh/30h hooks take a near node plus a 32-bit key;
   slot 2Ah takes one 32-bit request (protected-mode layout; real mode passes
   words). The bank5 paths do not consume an AX result. */
struct HeapNode;
void near pascal BANK5_NOOP_NODE_HOOK(struct HeapNode near *node,unsigned long value)
{
}
void near pascal BANK5_NOOP_REQUEST_HOOK(unsigned long request)
{
}
