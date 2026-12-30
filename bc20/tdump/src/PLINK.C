/* opts: -ml -O -Z -N -d -v */
/*
 * PLINK.C: the symbols that Phoenix's PLINK86 puts behind a program.
 */
#include <stdio.h>
#include "TDUMP.H"

/* the overlay table and the symbols that Phoenix's PLINK86 puts behind a program */
void dumpPlink(FILE *f)
{
	char *name;
	int number;
	int count;
	unsigned segment;
	struct {
		unsigned segment;
		unsigned overlays;
		unsigned symbols;
		unsigned symbolEnd;
		unsigned exitSegment, exitOffset;
	} addresses;
	int code;
	unsigned offset;

	code = 0;
	out("Phoenix PLink86+ Symbol Table Present:\n\n");
	while (code != 7) {
		code = getc(f);
		if (feof(f))
			fatal("Premature end of file.");
		switch (code & 15) {
		case 1:
			fread(&addresses, 12, 1, f);
			segment = getw(f);
			offset = getw(f);
			out("Address of Overlay Table:         %04X:%04X\n",
				addresses.segment, addresses.overlays);
			out("Address of Symbol Vector Table:   %04X:%04X\n",
				addresses.segment, addresses.symbols);
			out("Offset to End of Vector Table:    %04X\n", addresses.symbolEnd);
			out("Overlay Loader Exit Point:        %04X:%04X\n\n",
				addresses.exitSegment, addresses.exitOffset);
			break;
		case 2:
			if ((number = getw(f)) != 0)
				out("Overlay Number: %d\n", number);
			break;
		case 3:
			name = readPascalString(f);
			out("Module: %s\n", name);
			break;
		case 4:
			name = readPascalString(f);
			segment = getw(f);
			offset = getw(f);
			out("\2Public Symbol:  %-15s   %04X:%04X  %s\n", name, segment, offset,
				0x80 & code ? "Abs" : "Rel");
			break;
		case 5:
			name = readPascalString(f);
			segment = getw(f);
			offset = getw(f);
			out("\2Local Symbol:   %-15s   %04X:%04X  %s\n", name, segment, offset,
				0x80 & code ? "Abs" : "Rel");
			break;
		case 6:
			number = getw(f);
			segment = getw(f);
			offset = getw(f);
			out("\2Line Numbers\n    #%-4d : %04X:%04X", number, segment, offset);
			count = 1;
			code = getc(f);
			ungetc(code, f);
			while (code == 6) {
				code = getc(f);
				number = getw(f);
				segment = getw(f);
				offset = getw(f);
				out("\4#%-4d : %04X:%04X", number, segment, offset);
				code = getc(f);
				ungetc(code, f);
				count++;
				if (count % 3 == 0)
					printf("\n");	/* bug: goes to the screen */
			}
			if (count % 3)
				outChar('\n');
			break;
		case 7:
			out("End of Table\n");
			break;
		default:
			out("Unknown Code: %02X\n", code);
		}
	}
}
