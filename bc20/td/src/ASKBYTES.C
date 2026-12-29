/* target: ovr172 */
/* opts: -mm -O -d -Y -Z */
/* ASKBYTES.C: ask for a list of bytes */
#include "TD.H"

/* ask with TITLE, HISTORY and HELP, and put the bytes that the answer stands for in *TO; how many they are */
int far pascal askBytes(register char **to, char *title, int history, int help)
{
	char *answer;
	int length = 0;

	if ((answer = askText(title, history, help)) != 0) {
		if ((length = textToBytes(answer)) != 0) {
			dispose(*to);
			if ((*to = newZeroed(length)) != 0)
				movmem(answer, *to, length);
			else {
				outOfMemory();
				length = 0;
			}
			dispose(answer);	/* bug: not done when the text holds no bytes or an error */
		}
	}
	return length;
}
