/* data: DS:5700 */
/* tdw data: DS:34DE */
/* tdw bc30 data: DS:32A2 */
/* opts: -mm -O -d -Y -Z */
/* TEXTS.C: texts that several files use: titles of windows, words of menus, names of keys, registers and
   types, the signs of the languages; and the tables of the keys that every window has. Texts that only a table here uses are
   constants, and the compiler puts them behind everything else. */
#include "MENUS.H"
#include "CONFIG.H"
#include "TEXTS.H"

place origin = { 0, 0 };

/* messages (ERRTEXT.C, MSGTEXT.C), titles of windows, commands and buttons */
char cannotLoadText[] = "Error loading program";
char enterPassCountText[] = "Enter breakpoint pass count";
char blankText[] = " ";
char noText[] = "";
char inspectText[] = "Inspect";
char globalText[] = "Global";
char changeText[] = "Change";
char rangeText[] = "Range";
char gotoText[] = "Goto";
char searchText[] = "Search";
char nextText[] = "Next";
char originText[] = "Origin";
char editText[] = "Edit";
#if defined(BC30) && !defined(INSTALLER)
char breakText[] = "Break";
#endif
char breakpointWord[] = "Breakpoint";
char breakpointsTitle[] = "Breakpoints";
char messagesTitle[] = "Windows messages";
char removeText[] = "Remove";
char deleteAllText[] = "Delete\377all";
char watchesTitle[] = "Watches";
char watchText[] = "Watch";
char moduleTitle[] = "Module";
char variablesTitle[] = "Variables";
char stackTitle[] = "Stack";
char cpuTitle[] = "CPU";
char dumpTitle[] = "Dump";
char registersTitle[] = "Registers";
char toggleText[] = "Toggle";
char zeroText[] = "Zero";
char hexText[] = "Hex";
char logTitle[] = "Log";
char previousText[] = "Previous";
char bothText[] = "Both";
char registerText[] = "Register";
#ifdef TDW
char defaultConfiguration[] = "tdconfig.tdw";
char helpFileName[] = "tdwhelp.tdh";
#else
char defaultConfiguration[] = "tdconfig.td";
char helpFileName[] = "tdhelp.tdh";
#endif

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

char historyTitle[] = "Execution history";
char hierarchyTitle[] = "Hierarchy";
char showInheritedText[] = "Show inherited      ";
char virtualText[] = "VIRTUAL ";
char modText[] = "mod";
char notText[] = "not";
char divText[] = "div";
char andText[] = "and";
char shlText[] = "shl";
char shrText[] = "shr";
char orText[] = "or";
char xorText[] = "xor";
char inText[] = "in";
char anyFile[] = "*.*";
char helpTitle[] = "Help";
char selectText[] = "Select";
char moveText[] = "Move";
char abortText[] = "Abort";
char numericTitle[] = "Numeric processor";
char dataText[] = "Data";
char fileTitle[] = "File";
char hardwareText[] = "Hardware";
char mainMenuText[] = "Main menu";
char escText[] = "Esc";
char bkptText[] = "Bkpt";
char runText[] = "Run";
char traceText[] = "Trace";
char stepText[] = "Step";
char noMemoryText[] = "Not enough memory";
char exitText[] = "Type EXIT to return to Turbo Debugger...";
char configurationText[] = "Turbo Debugger configuration file\032";

/* the registers, in the order of their numbers in an instruction */
char axText[] = "ax";
char bxText[] = "bx";
char cxText[] = "cx";
char dxText[] = "dx";
char siText[] = "si";
char diText[] = "di";
char bpText[] = "bp";
char spText[] = "sp";
char dsText[] = "ds";
char ssText[] = "ss";
char esText[] = "es";
char csText[] = "cs";
char fsText[] = "fs";
char gsText[] = "gs";
char alText[] = "al";
char clText[] = "cl";
char ipText[] = "ip";

char *registerNames[] = { axText, cxText, dxText, bxText, spText, bpText, siText, diText, alText, clText, "dl", "bl", "ah", "ch", "dh", "bh", 0 };

char *segmentNames[] = { esText, csText, ssText, dsText, fsText, gsText, 0 };

char eaxText[] = "eax";
char ebxText[] = "ebx";
char ecxText[] = "ecx";
char edxText[] = "edx";
char esiText[] = "esi";
char ediText[] = "edi";
char ebpText[] = "ebp";
char espText[] = "esp";

char *longNames[] = { eaxText, ecxText, edxText, ebxText, espText, ebpText, esiText, ediText, 0 };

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
	{ "Alt: F2", "Bkpt at", 0x169 },
	{ f3Text, "Close", 0x16A },
	{ f4Text, "Back", 0x16B },
	{ f5Text, "User", 0x16C },
	{ f6Text, "Undo", 0x16D },
	{ f7Text, "Instr", 0x16E },
	{ f8Text, "Rtn", 0x16F },
	{ f9Text, "To", 0x170 },
	{ f10Text, "Local", 0x171 },
	{ 0 }
};

hint ctrlKeys[] = {
	{ "Ctrl: F2", "Reset", 0x15F },
	{ f4Text, "Evaluate", 0x161 },
#ifdef BC30
	{ f5Text, sizeMoveText, 0x162 },
	{ f7Text, watchText, 0x164 },
#else
	{ f7Text, watchText, 0x164 },
	{ f8Text, bkptText, 0x165 },
	{ f9Text, "Run", 0x166 },
#endif
	{ 0 }
};

char noWord[] = "No";
char yesWord[] = "Yes";

char *noYesBothTexts[] = { noWord, yesWord, bothText };

/* types and signs of the languages */
char tbyteText[] = "tbyte";
char pwordText[] = "pword";
char qwordText[] = "qword";
char dwordText[] = "dword";
char wordText[] = "word";
char byteText[] = "byte";
char shortintText[] = "shortint";
char integerText[] = "integer";
char longintText[] = "longint";
char singleText[] = "single";
char realText[] = "real";
char compText[] = "comp";
char extendedText[] = "extended";
char voidText[] = "void";
char charText[] = "char";
char intText[] = "int";
char longText[] = "long";
char enumText[] = "enum";
char nearText[] = "near";
char farWord[] = "far";
char floatText[] = "float";
char doubleText[] = "double";
char booleanText[] = "boolean";
char questionText[] = "?";
char unequalText[] = "<>";
char assignText[] = ":=";
char notLessText[] = ">=";
char notGreaterText[] = "<=";
char caretText[] = "^";
char lessText[] = "<";
char greaterText[] = ">";
char colonText[] = ":";
char commaText[] = ",";
char openText[] = "(";
char closeText[] = ")";
char openIndex[] = "[";
char closeIndex[] = "]";
char slashText[] = "/";
char equalsText[] = "=";
char plusText[] = "+";
char minusText[] = "-";
char hashText[] = "#";
char dotText[] = ".";
char starText[] = "*";
char ptrWord[] = "ptr";
char colonsText[] = "::";
char stringText[] = "STRING";
char sizeofText[] = "sizeof";
char cText[] = "C";
char pascalText[] = "Pascal";
char basicText[] = "Basic";
char assemblerText[] = "Assembler";
char cannotChangeText[] = "Cannot be changed";
#ifdef TDW
char configurationMask[] = "*.tdw";
char configurationExtension[] = "tdw";
#else
char configurationMask[] = "*.td";
char configurationExtension[] = "td";
#endif
char cancelText[] = "Cancel";
char okText[] = "OK";
char twoDollarsText[] = "$$";
char dollarText[] = "$";
char percentText[] = "%";
char referenceText[] = "&";
char exclamationText[] = "!";
char atText[] = "@";
char nilText[] = "nil";
char questionMarks[] = "????";
char text80486[] = "80486";
#ifdef BC30
char clipboardText[] = "Clipboard";
char pasteWord[] = "Paste";
char sizeMoveText[] = "Size/move";
#endif

/* for texts that are put together. That it is of this file is inferred, from where it lies; it can also have 81 bytes */
char scratch[81];
