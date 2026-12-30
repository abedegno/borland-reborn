/* target: seg010 */
/* opts: -mm -p -Y -O -Z -d -y */
/* OPTVALUE.C: the options of the menu Options that are neither the compiler's nor the linker's, with the values they have in a new project, and
   the texts of the fields in which an option is typed. PRJCFG has the same data (bc20/prjcfg, PRJDATA.C). A file without code */
#include "OPTIONS.H"
#include "MENUS.H"

int checkAutoDependencies = 1;
int stopAfter = STOP_AT_ERRORS;
int alwaysCpp = 0;
int autoSaveFiles = 0;
int autoSaveEnvironment = 1;
int createBackups = 1;
int tracking = 2;
int keepOldMessages = 0;
int displaySwapping = 1;
int linkGraphics = 1;
int debugInfo = 0;

char identifierText[4] = "32";
char errorsText[5] = "25";
char warningsText[5] = "100";

/* the names of segments, groups and classes; "*" is the compiler's own name */
char codeSegmentName[30] = "*";
char codeGroupName[30] = "*";
char codeClassName[30] = "*";
char dataSegmentName[30] = "*";
char dataGroupName[30] = "*";
char dataClassName[30] = "*";
char bssSegmentName[30] = "*";
char bssGroupName[30] = "*";
char bssClassName[30] = "*";
#ifndef TC101
char farSegmentName[30] = "*";
char farGroupName[30] = "*";
char farClassName[30] = "*";
#endif

char definesText[127] = "";
char tabSizeText[4] = "8";
#ifdef TC101
char includeDirectories[128] = "C:\\TCLITE\\INCLUDE";
#else
char includeDirectories[128] = "";
#endif
char outputDirectory[68] = "";
#ifdef TC101
char libraryDirectories[128] = "C:\\TCLITE\\LIB";
#else
char libraryDirectories[128] = "";
#endif
char programArguments[128] = "";
#ifndef TC101
char farThresholdText[8] = "32767";
char codePackSizeText[8] = "4096";
char segmentAlignText[8] = "512";
#endif
char heapSizeText[20] = "64";

struct menuLook menuLine = { 0, 1, 1 };
