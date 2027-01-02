/* in 3.0: 50 at 0000 */
/* STARTDLG.C: the fields of the dialog Options|Environment|Startup, which is new in 3.0. Before, these were only switches of the command line.
   They take effect when the IDE starts the next time */
#include "RTL.H"
#include "INPUTLIN.H"
#include "DIALOG.H"
#include "NOTICE.H"
#include "FILENAME.H"
#include "IDEMAIN.H"
#include "IDEMEM.H"
#include "VIDEO.H"
#include "STARTDLG.H"

/* the variables of the dialog */
int startupPalette = 0;
int startupDual = 0;
int startupSnow = 0;
int startupMode = ANY_MODE;

/* Use Extended Memory */
int checkExtendedMemory(void far *field, int key, int event)
{
	unsigned amount;

	if (event & CD_END) {
		if (!(int)extendedText[0]) extendedSize = NO_LIMIT;
		else {
			amount = extendedSize;
			if (!checkWordInField(&amount, extendedText, 0, 0xFFFF)) return 0;
			extendedSize = amount;
		}
	}
	return key;
}

/* Use EMS Memory */
int checkEmsMemory(void far *field, int key, int event)
{
	unsigned amount;

	if (event & CD_END) {
		if (!(int)emsText[0]) memoryForEms = NO_LIMIT;
		else {
			amount = memoryForEms;
			if (!checkWordInField(&amount, emsText, 0, 0xFFFF)) return 0;
			memoryForEms = amount;
		}
	}
	return key;
}

/* Swap File Drive */
int checkSwapDrive(void far *field, int key, int event)
{
	unsigned char drive;

	if (event & CD_END) {
		drive = RTL_TOUPPER(swapDriveText[0]);
		if (drive && (drive < 'A' || drive > 'Z')) {
			showFatal("Invalid swap drive", swapDriveText);
			return 0;
		}
	}
	return key;
}

/* main() calls this when it has read the configuration file: takes what it says, before the switches of the command line */
void useStartupOptions(void)
{
	if (swapDriveText[0]) {
		swapDiskName[0] = swapDriveText[0];
		swapDiskName[2] = slash;
	}
	if (memoryForEms != NO_LIMIT) RTL_ITOA(memoryForEms, emsText, 10);
	else emsText[0] = 0;
	if (extendedSize != NO_LIMIT) RTL_ITOA(extendedSize, extendedText, 10);
	else extendedText[0] = 0;
	restorePalette = startupPalette;
	dualMonitor = startupDual;
	snowOption = startupSnow;
	screenMode = startupMode;
}
