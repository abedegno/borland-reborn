/* target: PM_RNOOPS */
/* opts: -mm -G -O -Z -p */
/* Role: far-memory heap: the empty bank's do-nothing hooks. Entry points:
   DISCARD_BANK_NO_MOVE, DISCARD_BANK_NO_SPACE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: bank 5's empty hooks (installed by INIT_DISCARD_BANK): bank 5 has
   no memory, so writing a block into it, reading it out, moving it and
   finding free space there do nothing. */
/* Bank5 callbacks: slot 2Ch/2Eh/30h hooks take a near node plus a 32-bit key;
   slot 2Ah takes one 32-bit request (protected-mode layout; real mode passes
   words). The bank5 paths do not consume an AX result. */
struct HeapNode;
void near pascal DISCARD_BANK_NO_MOVE(struct HeapNode near *node,unsigned long value)
{
}
void near pascal DISCARD_BANK_NO_SPACE(unsigned long request)
{
}
