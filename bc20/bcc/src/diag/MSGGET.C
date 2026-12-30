/* target: CODE_4_MSGGET */
/* opts: -mm -G- -O -Z -r- -p */
/* opts101: -a -mm -G- -O -Z -p -Y -zEMESSAGES_TEXT -zF@OVYDATA */
/* Role: diagnostics: returns the text of a message number from BCC's message table, loading
   its overlay image first. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: BCC's message texts are not in the data segment. They live in a separate
   loadable image (MESSAGES.C, described by BCC_MESSAGE_IMAGE) that the overlay
   manager brings into memory on demand: OVR_ENSURE_IMAGE_LOADED (overlay/OVRLOAD.ASM)
   loads it if needed and returns a far pointer to its start. The image starts with a
   table of word offsets, one per message number, so the text of message index is at
   segment of the image : table[index]. Called only by BCC_FORMAT_DIAGNOSTIC
   (DIAGFMT.C), which is built in the same object.
   BC.EXE, the IDE, has a larger one, which serves more message tables than this. */
#include <dos.h>
#ifdef TC101
/* 1.01 has the messages in this object: resident code and an overlay of far data, which
   TLINK's /oFCODE takes by its class.  The reference below is to the segment, not to a public name. */
#include "MESSAGES.C"
#define BCC_MESSAGE_IMAGE (&private_message_payload)
#else
extern unsigned char far BCC_MESSAGE_IMAGE[];
#endif
extern unsigned int far * far pascal OVR_ENSURE_IMAGE_LOADED(void far *);
/* BCC_MESSAGE_TEXT: returns a far pointer to the printf format text of message number
   index. The pointer is valid while the image stays loaded; the caller uses it at once. */
static char far * far pascal BCC_MESSAGE_TEXT(unsigned int index)
{
    unsigned int far *table;
    table=OVR_ENSURE_IMAGE_LOADED(BCC_MESSAGE_IMAGE);
#ifdef TC101
    return (char far *)MK_FP(_DX,table[index]);     /* DX still holds the image's segment */
#else
    return (char far *)(((unsigned long)FP_SEG(table)<<16)|table[index]);
#endif
}
#ifdef TC101
/* 1.01 has the five functions of the diagnostic printer in one object, in this order. */
#include "DIAGFMT.C"
#include "FATAL.C"
#include "ERRREPT.C"
#include "WARNREPT.C"
#endif
