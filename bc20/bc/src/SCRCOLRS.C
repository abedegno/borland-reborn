/* target: seg017 */
/* opts: -mm -p -Y -O -Z -d -y */
/* SCRCOLRS.C: the colours that are in use. setColours() copies one of the tables of COLOURS.C to the whole of it, from menuBarColours to
   the end of dialogColours, so these must stay together and in this order. A file without code: its segment is one of seg015 to seg018,
   seg022 and seg023, and which cannot be seen */
#include "SCRCOLRS.H"

unsigned char menuBarColours[7] = { 0 };
unsigned char menuColours[7] = { 0 };
unsigned char submenuColours[7] = { 0 };
unsigned char editorColours[15] = { 0 };
unsigned char outputColours[15] = { 0 };
unsigned char messageColours[15] = { 0 };
unsigned char watchColours[15] = { 0 };
unsigned char clipboardColours[14] = { 0 };
unsigned char helpColours[16] = { 0 };
unsigned char statusColours[15] = { 0 };
unsigned char statusLineColours[30] = { 0 };
unsigned char projectColours[15] = { 0 };
unsigned char inspectorColours[15] = { 0 };
unsigned char dialogColours[55] = { 0 };

unsigned char listBoxColours[15] = { 0 };
unsigned char far *coloursOfStatus = 0;
unsigned char far *listColours = 0;
