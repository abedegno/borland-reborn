/* target: ovr172 */
/* tdw: seg031_125E */
/* td286: seg104 */
/* td286 bc30: seg108 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg039_167E */
/* td bc30: ovr179 */
/* ASKBYTES.C: asks for a list of bytes, to search for or to write: numbers and strings, as textToBytes() reads them */
#include "ASK.H"
#include "DIALOG.H"

/* ask with TITLE and HISTORY, and put the bytes that the answer stands for in *TO; how many they are */
int far pascal askBytes(char **to, message TEXT_FAR *title, list **history)
{
	char *answer;
	int length = 0;

#ifdef BC30
	answer = askTextDialog(title, history, 0, 0, PASTE_BYTES);
#else
	answer = askText(title, history);
#endif
	if (answer) {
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
