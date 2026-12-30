/* data: DS:1DD8 */
/* opts: -mm -O -d -Z */
/* INSTTEXT.C: texts that several files use, and the hints in the last line of the screen: what TEXTS.C is in the debugger */
#include "INSTALL.H"
#include "MENUS.H"
#include "KEYS.H"
#include "TEXTS.H"

#ifdef PROFILER
place origin = { 0, 0 };
#ifdef BC30
char programTitle[] = "Turbo Profiler Installation V2.0  (C) 1990,91 Borland International";
#else
char programTitle[] = "Turbo Profiler Installation V1.11  (C) 1990,91 Borland International";
#endif
char starText[] = "*";
char blankText[] = " ";
char noText[] = "";
char defaultConfiguration[] = "tfconfig.tf";
char noMemoryText[] = "Not enough memory";
char cancelText[] = "Cancel";
char okText[] = "Ok";
char helpTitle[] = "Help";
char selectText[] = "Select";
char moveText[] = "Move";
char abortText[] = "Abort";
char escText[] = "Esc";
char f1Text[] = "F1";
#ifdef BC30
char f3Text[] = "F3";
char f4Text[] = "F4";
char f5Text[] = "F5";
char f6Text[] = "F6";
char f7Text[] = "F7";
char f8Text[] = "F8";
char f9Text[] = "F9";
char f10Text[] = "F10";
#endif
#define CODE_OF_SELECT	0
#else
#ifdef BC30
char programTitle[] = "Turbo Debugger Installation V3.00  (C) 1988, 1991 Borland Intl";
#else
char programTitle[] = "Turbo Debugger Installation V2.51  (C) 1988, 1991 Borland Intl";
#endif
place origin = { 0, 0 };
char enableText[] = "Enable";		/* nothing uses these two, and those for the languages and numbers */
char disableText[] = "Disable";
char blankText[] = " ";
char noText[] = "";
char defaultConfiguration[] = "tdconfig.td";
hint unusedKeys[3] = { { 0 } };		/* 18 bytes with 0. That they are hints is guessed from the size */
char noMemoryText[] = "Not enough memory";
char helpTitle[] = "Help";
char selectText[] = "Select";
char moveText[] = "Move";
char abortText[] = "Abort";
char escText[] = "Esc";
char cText[] = "C";
char pascalText[] = "Pascal";
char basicText[] = "Basic";
char hexText[] = "Hex";
char bothText[] = "Both";
char f1Text[] = "F1";
#ifdef BC30
char f3Text[] = "F3";		/* the names of the keys in KEYS.C */
char f4Text[] = "F4";
char f5Text[] = "F5";
char f6Text[] = "F6";
char f7Text[] = "F7";
char f8Text[] = "F8";
char f9Text[] = "F9";
char f10Text[] = "F10";
#endif
char starText[] = "*";
#define CODE_OF_SELECT	K_ENTER
#endif

/* ---- hints: the key, what it does, and the key that a click on it stands for */
#define ARROWS		"\030\031"
#define ENTER_SIGN	"\021\304\331"

/* in a menu */
hint itemKeys[] = {
	{ ARROWS, moveText, 0 },
	{ ENTER_SIGN " or first letter", selectText, CODE_OF_SELECT },
	{ escText, abortText, K_ESC },
	{ 0 }
};

/* the next two are used by nothing */
hint choiceKeys[] = {
	{ ENTER_SIGN, selectText, K_ENTER },
	{ escText, abortText, K_ESC },
	{ 0 }
};

hint listKeys[] = {
	{ ARROWS, moveText, 0 },
	{ ENTER_SIGN, selectText, K_ENTER },
	{ escText, abortText, K_ESC },
	{ 0 }
};

hint altKeys[] = {
	{ "Alt: X", "exit", K_ALT_X },
	{ 0 }
};

hint ctrlKeys[] = {
	{ 0 }
};

char noWord[] = "No";
char yesWord[] = "Yes";
char *noYesTexts[] = { noWord, yesWord };

#ifdef PROFILER
char configurationText[] = "Turbo Profiler configuration file\032";
char *exeName = "tprof.exe";
#else
char configurationText[] = "Turbo Debugger configuration file\032";
char *exeName = "td.exe";
char cancelText[] = "Cancel";
char okText[] = "Ok";
#endif

char scratch[82];			/* for texts that are put together */
