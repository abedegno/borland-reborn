/* WINMOUSE.H: what the hook of WINKEYS.C tells about the mouse. windowsMouse() is in ../td/src/screen/MOUSE.C. The names are ours */
#ifndef WINMOUSE_H
#define WINMOUSE_H

#include "WINAPI.H"

/* The mouse has moved, or a button has changed. Bits of CHANGES: 1 moved, 2 and 4 the left button went down and up, 8 and 10h the
   right one. BUTTONS: 1 the left one is down, 2 the right one. AT is in points of the screen */
void far windowsMouse(char changes, char buttons, POINT at);

#endif
