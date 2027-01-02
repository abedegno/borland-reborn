/* in 3.0: 96 at 0000 */
/* opts in 3.0: -mm -zRSTRTDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* STRTDLG.C: the dialog of Options|Environment|Startup; STARTDLG.C has its functions */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "STARTDLG.H"
#include "DIALOGS.H"

/* ---- Options|Environment|Startup */
static char videoModeText[] = "Video Mode                ";
static char autoDetectText[] = "~Auto detect          ";
static char blackWhiteLCDText[] = "~Black & White / LCD  ";
static char colorText[] = "~Color                ";
static char monochromeText[] = "~Monochrome           ";
static char videoStartupOptionsText[] = "Video Startup Options     ";
static char saveEntirePaletteText[] = "~Save entire palette  ";
static char dualMonitorModeText[] = "~Dual monitor mode    ";
static char snowCheckingText[] = "S~now checking        ";
static char swapFileDriveText[] = "Swap ~File Drive          ";
static char useExtendedMemoryText[] = "Use E~xtended Memory      ";
static char useEMSMemoryText[] = "Use ~EMS Memory           ";
static char kilobytesText[] = "kilobytes ";
static char n16kPagesText[] = "16K pages ";
static char startupWindowTitle[] = " Startup Options ";
static checkBox startupBoxes[] = {
	{ { 3, 3, 0, HC_SAVE_ENTIRE_PALETTE, hintSaveEntirePalette }, saveEntirePaletteText,
	  &startupPalette, 2, 1, 0, 2, 1, 2, 1 },
	{ { 3, 4, 0, HC_DUAL_MONITOR_MODE, hintDualMonitorMode }, dualMonitorModeText,
	  &startupDual, 2, 1, 0, 0, 2, 0, 2 },
	{ { 3, 5, 0, HC_SNOW_CHECKING, hintSnowChecking }, snowCheckingText,
	  &startupSnow, 2, 1, 0, 1, 0, 1, 0 }
};
static caption videoStartupOptionsTitle = { 3, 2, 0, videoStartupOptionsText };
static checkGroup startupChecks = { 0, 3, startupBoxes, &videoStartupOptionsTitle };
static choice videoModeChoices[] = {
	{ { 31, 3, 0, HC_VIDEO_MODE, hintVideoAuto }, autoDetectText, 0xff },
	{ { 31, 4, 0, HC_VIDEO_MODE, hintVideoColor }, colorText, 3 },
	{ { 31, 5, 0, HC_VIDEO_MODE, hintVideoBlackWhite }, blackWhiteLCDText, 2 },
	{ { 31, 6, 0, HC_VIDEO_MODE, hintVideoMonochrome }, monochromeText, 7 }
};
static caption videoModeTitle = { 31, 2, 0, videoModeText };
static radioGroup videoModeGroup = { &startupMode, 2, 4, videoModeChoices, &videoModeTitle };
static caption swapFileDriveTitle = { 3, 8, 0, swapFileDriveText };
static inputField swapFileDriveField = { { 30, 8, 5, HC_SWAP_FILE_DRIVE, hintSwapFileDrive },
	swapDriveText, 3, 0, checkSwapDrive, 0, &swapFileDriveTitle };
static caption useExtendedMemoryTitle = { 3, 9, 0, useExtendedMemoryText };
static inputField useExtendedMemoryField = { { 30, 9, 11, HC_USE_EXTENDED_MEMORY, hintUseExtendedMemory },
	extendedText, 8, 0, checkExtendedMemory, 0, &useExtendedMemoryTitle };
static caption kilobytesTitle = { 42, 9, 11, kilobytesText };
static caption useEMSMemoryTitle = { 3, 10, 0, useEMSMemoryText };
static inputField useEMSMemoryField = { { 30, 10, 11, HC_USE_EMS_MEMORY, hintUseEmsMemory },
	emsText, 8, 0, checkEmsMemory, 0, &useEMSMemoryTitle };
static caption n16kPagesTitle = { 42, 10, 11, n16kPagesText };
static button startupOk = { { 24, 12, 0, HC_OK, hintOk }, okText, pressedOk };
static button startupCancel = { { 36, 12, 0, HC_CANCEL, hintCancel }, cancelText, pressedCancel };
static button startupHelp = { { 48, 12, 0, HC_STARTUP_HELP, hintDialogHelp }, helpText, pressHelp };
static control startupControls[] = {
	{ CK_CHECKS, &startupChecks },
	{ CK_RADIO, &videoModeGroup },
	{ CK_INPUT, &swapFileDriveField },
	{ CK_TEXT, &kilobytesTitle },
	{ CK_INPUT, &useExtendedMemoryField },
	{ CK_TEXT, &n16kPagesTitle },
	{ CK_INPUT, &useEMSMemoryField },
	{ CK_BUTTON, &startupOk },
	{ CK_BUTTON, &startupCancel },
	{ CK_BUTTON, &startupHelp }
};
static dialog startupDialog = { DIALOG_SHAPE(startupWindowTitle, 58, 13),
	&startupOk, 10, startupControls };
