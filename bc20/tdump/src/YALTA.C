/* opts: -ml -O -Z -N -d -v */
/*
 * YALTA.C: protected-mode overlay files, .OVY and .YO.
 */
#include <io.h>
#include <stdio.h>
#include "TDUMP.H"

/* the header of a protected-mode overlay file ("Yalta"); ../xloader makes such files */
struct YaltaHeader {
	unsigned signature;		/* "YO" */
	unsigned flags;
	unsigned long segmentTable;	/* offsets in the file, and sizes in bytes */
	unsigned long segments;
	unsigned long image;
	unsigned long imageSize;
	unsigned long relocations;
	unsigned long lastMin;		/* of the last segment */
	unsigned long lastMax;
	unsigned long checksum;
	long unused[2];
	unsigned ds, ds2;		/* the registers as the program starts */
	unsigned ss, ss2;
	unsigned cs, cs2;
	unsigned es, es2;
	unsigned long edi, esi, ebp, esp, ebx, edx, ecx, eax;
	unsigned long eflags;
	unsigned long eip;
};

struct SegmentRecord {			/* a descriptor of the 80386 */
	unsigned limit;
	unsigned base;
	unsigned char baseMiddle;
	unsigned char flags;
	unsigned char limitHigh;
	unsigned char baseHigh;
};

/* prints the header, the registers and the segments, and Turbo Debugger's symbols when they follow */
void dumpYalta(FILE *f)
{
	struct SegmentRecord segment;
	unsigned long i;
	unsigned long position;
	long signature;
	long size;
	unsigned long fileSize;
	char *wordFormat;
	char *longFormat;
	struct YaltaHeader header;

	wordFormat = "\t%s\t    %04Xh\n";
	longFormat = "\t%s\t%08Xh\n";	/* bug: X without l prints the low word only */
	fileSize = filelength(fileno(f));
	out("\nYalta Protected Mode Overlay file\n\n");
	fread(&header, sizeof header, 1, f);
	if (header.signature != 'YO')
		out("Invalid Yalta file: %Xh\n", header.signature);
	outWord("YO Flags", header.flags);
	outLong("Seg table offset", header.segmentTable);
	outLong("Seg table entries", header.segments);
	outLong("Image offset", header.image);
	outLong("Image size", header.imageSize);
	outLong("Relocation offset", header.relocations);
	outLong("Last segment min extent", header.lastMin);
	outLong("Last segment max extent", header.lastMax);
	outLong("Checksum", header.checksum);
	out("Registers:\n");
	out(wordFormat, "DS", header.ds);
	out(wordFormat, "SS", header.ss);
	out(wordFormat, "CS", header.cs);
	out(wordFormat, "ES", header.es);
	out(longFormat, "EDI", header.edi);
	out(longFormat, "ESI", header.esi);
	out(longFormat, "EBP", header.ebp);
	out(longFormat, "ESP", header.esp);
	out(longFormat, "EBX", header.ebx);
	out(longFormat, "EDX", header.edx);
	out(longFormat, "ECX", header.ecx);
	out(longFormat, "EAX", header.eax);
	out(longFormat, "EDI", header.eip);	/* bug: EIP is meant */
	out(longFormat, "EFLAGS", header.eflags);
	out("\nSegment records\n");
	fseek(f, header.segmentTable, SEEK_SET);
	i = 0;
	while (i <= header.segments) {		/* bug: one record too many */
		fread(&segment, sizeof segment, 1, f);
		out("  Base: %02X%02X%04Xh  Limit: %02X%04Xh  Flags: %02Xh\n",
			segment.baseHigh, segment.baseMiddle, segment.base,
			segment.limitHigh, segment.limit, segment.flags);
		i++;
	}
	out("\n");
	position = header.image + header.imageSize;
	fseek(f, position, SEEK_SET);
	if (!fread(&signature, 4, 1, f))
		return;
	while (signature == FBOV || signature == FBRS) {
		fread(&size, 4, 1, f);
		position += size + 16;
		if (signature == FBOV) {
			out("Borland Overlays found\n");
			out("\4Overlay information %lu bytes\n\n", size);
		}
		if (position >= fileSize)
			return;
		fseek(f, position, SEEK_SET);
		if (!fread(&signature, 4, 1, f))
			return;
	}
	fseek(f, position, SEEK_SET);
	fread(&signature, 4, 1, f);
	if ((signature & 0xFFFF) == DEBUG_MAGIC) {
		fseek(f, -4, SEEK_CUR);
		dumpDebugInfo(f, 0);
	}
}
