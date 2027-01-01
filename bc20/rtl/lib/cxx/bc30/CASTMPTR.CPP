/* opts: -O1 */
/* CASTMPTR: converts a pointer to member to one of another class, for the compiler. */

#include <_rtldll.h>

/* the last two words of a pointer to member */
struct MemberPointer {
	unsigned offset;	/* of the member, in its class or in the virtual base */
	unsigned base;		/* where the class has its pointer to that virtual base; 0: the member is in the class itself */
};

/* table: pairs of offsets of pointers to virtual bases, in the old class and in the new one, up to a 0
   size: of the whole pointer to member, which becomes 0 if the table does not have its base
   offset, base: where the new class has the old one */
void _FARFUNC _cast_memptr(void far *pointer, void far *table, unsigned size, unsigned offset, unsigned base)
{
	MemberPointer far *member = (MemberPointer far *)pointer;

	if (base != 0) {
		if (member->base != 0) {
			unsigned far *entry = (unsigned far *)table;
			unsigned from;

			for (;;) {
				from = *entry++;
				if (from == 0)
					break;
				if (member->base == from) {
					member->base = *entry;
					return;
				}
				entry++;
			}
			char far *byte = (char far *)pointer + sizeof(MemberPointer) - size;
			do
				*byte++ = 0;
			while (--size != 0);
		}
		else {
			member->offset += offset;
			member->base = base;
		}
	}
	else if (member->base != 0)
		member->base += offset;
	else
		member->offset += offset;
}
