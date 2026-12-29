/* opts: -ml -O -Z -N -d -v */
/*
 * OLDEXE.C: the header of a DOS program, and what follows its image.
 */
#include <alloc.h>
#include <io.h>
#include <stdio.h>
#include "TDUMP.H"

/* the header of a DOS program */
struct ExeHeader {
	unsigned signature;		/* EXE_SIGNATURE */
	unsigned lastPage;		/* bytes in the last page of 512, 0 when it is full */
	unsigned pages;
	unsigned relocations;
	unsigned headerSize;		/* this and the next two in paragraphs */
	unsigned minMemory;
	unsigned maxMemory;
	unsigned ss;
	unsigned sp;
	unsigned checksum;
	unsigned ip;
	unsigned cs;
	unsigned relocationTable;	/* NEW_EXE: there is a second header */
	unsigned overlay;
	unsigned one;			/* these four written by TLINK: 1, */
	unsigned char linker;		/* 0FBh, */
	unsigned char version;		/* the version of TLINK, a digit in 4 bits */
	unsigned jr;			/* and "jr" */
};
#define EXE_SIGNATURE	0x5A4D
#define NEW_EXE		0x40
#define CODEVIEW	0x424E		/* "NB" */
#define PLINK_OVERLAYS	1		/* what PLINK86's symbols start with; see PLINK.C */
#define PLINK_MODULE	3

/* prints the program's header, the relocations, and what else the file has: a Windows header, symbols of three
   kinds, overlays */
void dumpExe(FILE *f)
{
	struct ExeHeader *header;
	long fileSize;
	long imageSize;
	long signature;
	unsigned ip, cs;
	int byTlink;			/* bug: not set when another linker made the file */
	unsigned pages;
	long length;
	long marker;
	int windows;
	int i;

	header = malloc(sizeof *header);
	fread(header, sizeof *header, 1, f);
	if (header->relocationTable == NEW_EXE && showNewExe) {
		outChar('\n');
		out("Old Executable Header\n");
	}
	if (header->signature != EXE_SIGNATURE)
		out("Invalid signature for an .EXE file - found %04X, expected %04X\n",
			header->signature, EXE_SIGNATURE);
	outChar('\n');
	fseek(f, 0, SEEK_END);
	fileSize = ftell(f);
	out("%-48s  %6lXh  (%6ld. )\n", "DOS File Size", fileSize, fileSize);
	pages = header->pages - (header->lastPage ? 1 : 0);
	imageSize = ((long)pages << 9) + header->lastPage - ((long)header->headerSize << 4);
	out("%-48s  %6lXh  (%6lu. )\n", "Load Image Size", imageSize, imageSize);
	outWord("Relocation Table entry count", header->relocations);
	outWord("Relocation Table address", header->relocationTable);
	outWord("Size of header record      (in paragraphs)", header->headerSize);
	outWord("Minimum Memory Requirement (in paragraphs)", header->minMemory);
	outWord("Maximum Memory Requirement (in paragraphs)", header->maxMemory);
	outWord("File load checksum", header->checksum);
	outWord("Overlay Number", header->overlay);
	outChar('\n');
	if (header->linker == 0xFB && (header->jr == 0x6A72 || header->jr == 0x726A)) {
		byTlink = 1;
		out("Borland TLINK Version %d.%02d\n\n", (header->version >> 4) & 15,
			header->version & 15);
	}
	out("Initial Stack Segment  (SS:SP)\t\t\t  %04X:%04X\n", header->ss, header->sp);
	out("Program Entry Point    (CS:IP)\t\t\t  %04X:%04X\n", header->cs, header->ip);
	if (header->relocations && showRelocations) {
		out("\nRelocation Locations (%u %s)\n\n", header->relocations,
			header->relocations == 1 ? "Entry" : "Entries");
		fseek(f, header->relocationTable, SEEK_SET);
		for (i = 0; i < header->relocations; i++) {
			ip = getw(f);
			cs = getw(f);
			out("    %04X:%04X", cs, ip);
			if (i % 5 == 4)
				outChar('\n');
		}
		outChar('\n');
	}
	outChar('\n');
	if ((header->relocationTable == NEW_EXE && showNewExe) != 0) {
		windows = 1;
		dumpNewExe(f);
	} else
		windows = 0;
	imageSize += (long)header->headerSize << 4;
	if (fileSize > imageSize) {
		fseek(f, -8, SEEK_END);
		fread(&signature, sizeof signature, 1, f);
		if ((signature & 0xFFFF) == CODEVIEW) {
			fread(&length, sizeof length, 1, f);
			fseek(f, -length, SEEK_END);
			fread(&signature, sizeof signature, 1, f);
			if ((signature & 0xFFFF) == CODEVIEW) {
				fread(&marker, sizeof marker, 1, f);
				if (marker == -1) {
					fseek(f, -length + 16, SEEK_END);
					fread(&signature, sizeof signature, 1, f);
					if ((signature & 0xFFFF) == DEBUG_MAGIC) {
						fseek(f, -length + 16, SEEK_END);
						dumpDebugInfo(f, windows);
					}
				} else {
					fseek(f, -length, SEEK_END);
					dumpCodeView(f);
				}
			}
		} else {
			fseek(f, imageSize, SEEK_SET);
			fread(&signature, sizeof signature, 1, f);
			while (signature == FBOV || signature == FBRS) {
				fseek(f, imageSize + 4, SEEK_SET);
				fread(&length, sizeof length, 1, f);
				if (signature == FBOV) {
					out("Borland Overlays found\n");
					out("\4Overlay information %lu bytes\n\n", length);
				}
				if (fileSize <= imageSize)
					return;
				imageSize += length + (16 - length % 16);
				fseek(f, imageSize, SEEK_SET);
				if (!fread(&signature, sizeof signature, 1, f))
					break;
				fseek(f, imageSize, SEEK_SET);
			}
			if ((signature & 0xFFFF) == DEBUG_MAGIC && byTlink) {
				fseek(f, imageSize, SEEK_SET);
				dumpDebugInfo(f, windows);
			} else {
				fseek(f, signature, SEEK_SET);
				i = getc(f);
				ungetc(i, f);
				if (i == PLINK_MODULE || i == PLINK_OVERLAYS)
					dumpPlink(f);
			}
		}
	}
}
