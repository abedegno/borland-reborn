/* data: DS:3872 */
/* opts: -mm -O -d -Y -Z */
/* VIDDATA.C: variables with a value for ADAPTER.C (seg028), VIDEO.C (seg029) and SCRNINIT.C (ovr116). Each may have had its own of
   them: ADAPTER.C the first two, SCRNINIT.C the last three. Their order here is that of DGROUP, 3872h to 38B5h */
#include "TD.H"
#include "B1.H"
#include "A3.H"

/* the 6845's registers 0 to 15 for the graphics of a Hercules */
char herculesTiming[16] = {
	0x35, 0x2D, 0x2E, 0x07, 0x5B, 0x02, 0x57, 0x57,
	0x02, 0x03, 0, 0, 0, 0, 0, 0
};
char far * far *timings = (char far * far *)0x00000074L;	/* interrupt 1Dh: the BIOS's tables of the 6845's registers */

/* the BIOS's data */
unsigned char far *biosData = (unsigned char far *)0x00000400L;
unsigned char far *biosEquipment = (unsigned char far *)0x00000410L;	/* nothing uses it */
unsigned char far *biosModeControl = (unsigned char far *)0x00000465L;
unsigned char far *biosEgaInfo = (unsigned char far *)0x00000487L;
void far * far *biosSaveTable = (void far * far *)0x000004A8L;
void far *unknown389A = 0;			/* nothing was found that uses it */

char far *savedPlane = 0;			/* 8 Kbytes of plane 2, which has the characters' shapes in text modes */
void far *kept = 0;				/* where the colours of both screens are kept */
int keepsFont = 1;
char pagesOff = 1;				/* SCRNINIT.C clears it, and nothing uses it */
char unknown38A9[7] = { 0x2C, 0x28, 0x2D, 0x29, 0, 0, 0 };	/* nothing was found that uses it */
unsigned char modes[] = { 0x29, 0x03, 0x02, 0x07, 0x02 };	/* the video modes that the configuration can choose, by chosenMode; 0 means to find it out */
