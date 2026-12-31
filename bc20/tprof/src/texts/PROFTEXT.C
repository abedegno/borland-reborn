/* tprof data: DS:16B0 */
/* tprof bc30 data: DS:1396 */
/* tprofw bc30 data: DS:1490 */
/* opts: -mm -O -d -Y -Z */
/* PROFTEXT.C: the profiler's version of ../../../td/src/texts/TEXTS.C: texts that several files use, and the tables of
   the keys that every window has. Of a text without a line in a header no use was found but in the tables here and in
   PROFERR.C */
#include "CONFIG.H"
#include "MENUS.H"
#include "TEXTS.H"

place origin = { 0, 0 };

char exitText[] = "Type EXIT to return to Turbo Profiler...";

/* the first bytes of the files. ^Z ends what TYPE shows of them */
char configurationText[] = "Turbo Profiler configuration file\032";
char statisticsMark[] = "Turbo Profiler statistics file\032";
char areasFileText[] = "Turbo Profiler areas file\032";

/* PROFERR.C */
char noCallersText[] = "No caller information for this area";
char noStatisticsText[] = "No statistics for this area";

/* commands and buttons */
char blankText[] = " ";
char noText[] = "";
char inspectText[] = "Inspect";
char runText[] = "Run";
char gotoText[] = "Goto";
char searchText[] = "Search";
char nextText[] = "Next";
char originText[] = "Origin";
char editText[] = "Edit";
char removeText[] = "Remove";
char deleteText[] = "Delete";
char moduleTitle[] = "Module";
char allText[] = "All";
char functionText[] = "Function";
char stopText[] = "Stop";
char enableText[] = "Enable";
char disableText[] = "Disable";
char normalText[] = "Normal";
char lineWord[] = "Line";
char noneText[] = "None";
char helpTitle[] = "Help";
char selectText[] = "Select";
char moveText[] = "Move";
char abortText[] = "Abort";
char mainMenuText[] = "Main menu";
char escText[] = "Esc";
char deleteAllText[] = "Delete\377all";
char noMemoryText[] = "Not enough memory";
char cannotOpenText[] = "Can't open file %s";		/* PROFERR.C */
char cannotLoadText[] = "Error loading program";	/* MSGTEXT.C */
char enterSearchText[] = "Enter expression to search for";
char virtualText[] = "VIRTUAL ";
char anyFile[] = "*.*";
char questionMarks[] = "????";
char hashText[] = "#";
char dotText[] = ".";
char starText[] = "*";
char cancelText[] = "Cancel";
char okText[] = BY_VERSION("Ok", "OK");
#ifdef TDW
char defaultConfiguration[] = "tfconfig.tfw";
char helpFileName[] = "tfwhelp.tfh";
#else
char defaultConfiguration[] = "tfconfig.tf";
char helpFileName[] = "tfhelp.tfh";
#endif
char statisticsMask[] = "*.tfs";		/* no use was found: MAINCMDS.C has a text of its own */
char areasExtension[] = ".tfa";
char statisticsExtension[] = ".tfs";

/* ---- the keys that the last line of the screen shows */
hint itemKeys[2] = { { 0 } };		/* one hint, for the text of a menu item: MENUS.C fills it in */

/* no use of these two was found */
hint choiceKeys[] = {
	{ f1Text, helpTitle, 0x13B },
	{ "\021\304\331", selectText, 0x1C0D },
	{ escText, abortText, 0x01B },
	{ 0 }
};

hint listKeys[] = {
	{ f1Text, helpTitle, 0x13B },
	{ "\030\031", moveText, 0 },
	{ "\021\304\331", selectText, 0x1C0D },
	{ "Letters", "Match", 0 },
	{ escText, abortText, 0x01B },
	{ 0 }
};

/* with Alt, and with Ctrl when that is for all windows */
hint altKeys[] = {
	{ "Alt: F1", "Last Help", 0x168 },
	{ "F2", "Mark function", 0x169 },
	{ f3Text, "Close", 0x16A },
	{ f5Text, "User", 0x16C },
	{ f6Text, "Undo", 0x16D },
	{ f10Text, "Local menu", 0x171 },
	{ 0 }
};

hint ctrlKeys[] = {
	{ "Ctrl: F2", "Reset", 0x15F },
	{ f9Text, "Run", 0x166 },
	{ 0 }
};

char noWord[] = "No";
char yesWord[] = "Yes";

char *noYesBothTexts[] = { noWord, yesWord, "Both" };

/* keys */
char f1Text[] = "F1";
char f3Text[] = "F3";
char f4Text[] = "F4";
char f5Text[] = "F5";
char f6Text[] = "F6";
char f7Text[] = "F7";
char f8Text[] = "F8";
char f9Text[] = "F9";
char f10Text[] = "F10";

/* titles of windows */
char routinesTitle[] = "Routines";
char profileTitle[] = "Profile";
char areasTitle[] = "Areas";
char callersTitle[] = "Callers";
char overlaysTitle[] = "Overlays";
char interruptsTitle[] = "Interrupts";
char filesTitle[] = "Files";
char clearText[] = "Clear";
char disassemblyTitle[] = "Disassembly";
char profileWindowTitle[] = "Execution Profile";
char profileText[] = "Profile";
char enableCollectionText[] = "Enable collection";
char disableCollectionText[] = "Disable collection";

char *modeTexts[] = { " Active", "Passive" };
char *settingTexts[] = { " Enabled", "Disabled" };
#ifdef TDW
char configurationExtension[] = "tfw";
char configurationMask[] = "*.tfw";
#else
char configurationExtension[] = "tf";
char configurationMask[] = "*.tf";
#endif
char *timingTexts[] = { "Separate", "Combined" };

char cpuTitle[] = "CPU";
char previousText[] = "Previous";

/* the registers, in the order of their numbers in an instruction */
char axText[] = "ax";
char bxText[] = "bx";
char cxText[] = "cx";
char dxText[] = "dx";
char siText[] = "si";
char diText[] = "di";
char bpText[] = "bp";
char spText[] = "sp";
char alText[] = "al";
char clText[] = "cl";
char dsText[] = "ds";
char ssText[] = "ss";
char esText[] = "es";
char csText[] = "cs";
char fsText[] = "fs";
char gsText[] = "gs";

char *segmentNames[] = { esText, csText, ssText, dsText, fsText, gsText, 0 };

char *registerNames[] = {
	axText, cxText, dxText, bxText, spText, bpText, siText, diText, alText, clText,
	"dl", "bl", "ah", "ch", "dh", "bh", 0
};

char eaxText[] = "eax";
char ebxText[] = "ebx";
char ecxText[] = "ecx";
char edxText[] = "edx";
char esiText[] = "esi";
char ediText[] = "edi";
char ebpText[] = "ebp";
char espText[] = "esp";

char *longNames[] = { eaxText, ecxText, edxText, ebxText, espText, ebpText, esiText, ediText, 0 };

/* words and signs of the languages */
char notText[] = "not";
char divText[] = "div";
char andText[] = "and";
char shlText[] = "shl";
char shrText[] = "shr";
char orText[] = "or";
char xorText[] = "xor";
char inText[] = "in";
char closeText[] = ")";
char commaText[] = ",";
char plusText[] = "+";
char tbyteText[] = "tbyte";
char pwordText[] = "pword";
char qwordText[] = "qword";
char dwordText[] = "dword";
char wordText[] = "word";
char byteText[] = "byte";
char nearText[] = "near";
char farWord[] = "far";
char ptrWord[] = "ptr";
char colonsText[] = "::";
char twoDollarsText[] = "$$";
char dollarText[] = "$";
char percentText[] = "%";
char referenceText[] = "&";
char exclamationText[] = "!";
char atText[] = "@";
char colonText[] = ":";
char coverageText[] = "Coverage";
#ifdef BC30
char messagesTitle[] = "Windows messages";
char pasteWord[] = "Paste";
char fileTitle[] = "File";
#endif

/* for texts that are put together. Many files use it, each for a moment */
char scratch[82];
