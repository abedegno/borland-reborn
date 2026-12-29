/* target: ovr147 */
/* opts: -mm -O -d -Y -Z */
/* TYPENAME.C: names for values of types */
#include "TD.H"

extern char tablesOnDisk;

/* the name of VALUE of the enumeration TYPE, with the number behind it, in TO */
void far pascal enumerationName(register char *to, int value, typeRecord far *type)
{
	register int n;
	member far *m;

	n = type->members;
	for (m = memberAt(n); ; m = tablesOnDisk ? memberAt(++n) : m + 1) {
		if (m->value == value) {
			nameText(m->name, to);
			strcat(to, blankText);
			to += strlen(to);
			break;
		}
		if (m->bits == LAST_MEMBER)
			break;
	}
	sprintf(to, bracketText, value);
}

/* what a typedef's TYPE is in the end */
typeRecord far * far plainType(typeRecord far *type)
{
	typeRecord far *next;

	while (type->to) {
		if ((next = typeNumbered(type->to))->id != TID_TYPEDEF)
			break;
		type = next;
	}
	return type;
}
