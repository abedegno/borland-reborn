/* target: seg009 */
/* opts: -mm -p -Y -O -Z -d -y */
/* LINKOPTS.C: what the IDE tells the linker. The linker copies these 42 bytes to its own options (GET_OPTIONS in bc20/tlink/src/core/IDELINK.INC);
   their order is that of its variables from 120h on. PRJCFG has the same file. A file without code: its segment is one of seg007 to
   seg010, and which cannot be seen */
#include "OPTIONS.H"

int LINK_PARAMETERS = 3;		/* the version of this block */
char mapFileKind = 0;
char linkLines = 0;
char linkCaseSensitive = 1;
char linkInitSegments = 0;
char linkWarnDuplicates = 0;
char linkDefaultLibraries = 0;
char linkForDebug = 0;
char link32Bit = 0;
char linkPackCode = 0;
char linkCaseExports = 0;
char linkPlatform = 0;
char linkFileKind = 0;
char linkWarnNoStack = 0;
char linkUnknown[2] = { 0, 0 };		/* the linker does not look at them */
char linkOldDebugFormat = 0;
long linkImageLimit = 0;
int far *linkText = 0;
int linkObjects = 0;
int linkOutput = 0;
int linkMap = 0;
int linkLibraries = 0;
int linkDefinition = 0;
int linkLibraryPaths = 0;
unsigned codePackSize = 8192;
unsigned segmentAlign = 512;
