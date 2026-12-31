/* opts: -mm -O -d */
/* tdw bc30: seg048_02A0 */
/* tdw bc30 opts: -mm -2 -WS -O -d -v -Fc */
/* tprofw bc30: seg041_02A0 */
/* WINVIDEO.C: TDVIDEO.DLL, a library that shows the debugger's screen and Windows' on an adapter that the debugger does not know. The
   names of its functions are its own; WINSELF.H says what they do. New in 3.0 */
#include "FILES.H"
#include "TOOLS.H"
#include "CLIB.H"
#include "WINAPI.H"
#include "WINSELF.H"

#define PATH_LENGTH	81
#define FIRST_HANDLE	32		/* LoadLibrary() gives less than that after an error */
#define NOT_WANTED	4		/* VideoInit(): the library is there, but its user has turned it off */

typedef struct {
	char *name;
	FARPROC at;
} libraryFunction;

static char libraryLoaded = 0;
static libraryFunction functions[8] = {
	{ "VideoInit", 0 },		/* 0, or the number of an error */
	{ "VideoDone", 0 },
	{ "VideoGetTextSelector", 0 },
	{ "VideoDebuggerScreen", 0 },
	{ "VideoWindowsScreen", 0 },
	{ "VideoBigSize", 0 },
	{ "VideoSetSize", 0 },
	{ "VideoIsColor", 0 }
};
#define VIDEO_INIT		(*functions[0].at)
#define VIDEO_DONE		(*functions[1].at)
#define VIDEO_TEXT_SELECTOR	(*functions[2].at)
#define VIDEO_DEBUGGER_SCREEN	(*functions[3].at)
#define VIDEO_WINDOWS_SCREEN	(*functions[4].at)
#define VIDEO_BIG_SIZE		(*functions[5].at)
#define VIDEO_SET_SIZE		(*functions[6].at)
#define VIDEO_IS_COLOR		(*functions[7].at)
static HANDLE library;

/* the library lies where the debugger looks for its other files */
void far loadVideoDll(void)
{
	int file;
	char path[PATH_LENGTH];
	libraryFunction *f;
	int error;

	if ((file = searchDirectories("TDVIDEO.DLL", path, 1, 0)) >= 0) {
		close(file);
		library = LoadLibrary(path);
		if (library >= FIRST_HANDLE) {
			for (f = functions; f < functions + 8; f++) {
				if ((f->at = GetProcAddress(library, f->name)) == 0)
					fatal("Invalid TDVIDEO.DLL, missing %s", f->name);
			}
			if ((error = VIDEO_INIT()) == 0)
				libraryLoaded++;
			else {
				static char *errors[5] = {
					"Display adapter not supported by TDVIDEO.DLL",
					"Video mode not supported by TDVIDEO.DLL",
					"Not enough memory to load TDVIDEO.DLL",
					0,
					"Error loading TDVIDEO.DLL"
				};

				FreeLibrary(library);
				if (error != NOT_WANTED)
					fatal(errors[--error]);
			}
		} else
			fatal("Error loading TDVIDEO.DLL");
	}
}

void far unloadVideoDll(void)
{
	if (libraryLoaded) {
		VIDEO_DONE();
		FreeLibrary(library);
		libraryLoaded = 0;
	}
}

int far videoTextSelector(int isMono)
{
	return libraryLoaded ? VIDEO_TEXT_SELECTOR(isMono) : 0;
}

int far videoDebuggerScreen(void)
{
	return VIDEO_DEBUGGER_SCREEN();
}

int far videoWindowsScreen(void)
{
	return VIDEO_WINDOWS_SCREEN();
}

int far videoBigSize(void)
{
	return VIDEO_BIG_SIZE();
}

int far videoIsColour(void)
{
	return VIDEO_IS_COLOR();
}

void far videoSetSize(int big)
{
	VIDEO_SET_SIZE(big);
}

int far hasVideoDll(void)
{
	return libraryLoaded;
}
