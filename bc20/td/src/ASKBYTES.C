/* target: ovr172 */
/* tdw: seg031_125E */
/* opts: -mm -O -d -Y -Z */
/* ASKBYTES.C: asks for a list of bytes, to search for or to write: numbers and strings, as textToBytes() reads them */
#include "ASK.H"

/* ask with TITLE and HISTORY, and put the bytes that the answer stands for in *TO; how many they are */
int far pascal askBytes(register char **to, message far *title, list **history)
{
	char *answer;
	int length = 0;

	if ((answer = askText(title, history)) != 0) {
		if ((length = textToBytes(answer)) != 0) {
			dispose(*to);
			if ((*to = newZeroed(length)) != 0)
				movmem(answer, *to, length);
			else {
				outOfMemory();
				length = 0;
			}
			dispose(answer);	/* bug (read, not run): not done when the text holds no bytes or an error */
		}
	}
	return length;
}
