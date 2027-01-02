/* DOSTEXT.H: functions of FILENAME.C that write a text on the screen of DOS. They stand in another place of it in 3.0 */
void writeCharacter(char c)
{
	_AL = c;
	_AH = 0x0E;
	_BL = 7;
	VIDEO_CALL();
}

void writeText(char *text)
{
	while (*text) {
		if (*text == MARK) {
			text++;
			text++;
			continue;
		}
		if (*text == '\n') writeCharacter('\r');
		writeCharacter(*text++);
	}
}

#ifndef TC101
void printCharacter(char c)
{
	_AH = 6;
	_DL = c;
	DOS_CALL();
}

void printText(char far *text)
{
	while (*text) {
		if (*text == MARK) {
			text++;
			text++;
			continue;
		}
		if (*text == '\n') printCharacter('\r');
		printCharacter(*text++);
	}
}
#endif
