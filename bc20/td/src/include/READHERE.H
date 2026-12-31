/* READHERE.H: readByte() for a program on this machine. It is a function, not declarations: PROGMEM.C has it in front of writeHidden() or,
   from Borland C++ 3.0 on, behind it */

char far pascal readHere(address *from)
{
	char c;
	char inEms;
	int at;

	if ((inEms = isInEmsFrame(from->segment)) != 0)
		restoreEmsMap();
	if (overlapsScreen(from, 1)) {
		at = (from->segment << 4) + from->offset - (screenSegment << 4);
		c = ((char far *)screenOfProgram.cells)[at];
	} else if (!readHidden(from, &c)) {
#if defined(BC30) && !defined(INSTALLER)		/* match */
		c = monitorRuns ? peekMonitor(from) : **(char far **)from;
#else
		if (monitorRuns)
			c = peekMonitor(from);
		else
			c = **(char far **)from;
#endif
	}
	if (inEms)
		saveEmsMap();
	return c;
}
