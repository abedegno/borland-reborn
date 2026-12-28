/* MESSAGES.C: PRJCFG's messages. msgNoFile and msgUpdate are not used. */
/* opts: -ml -d */

int notUsedMsg = 1;

char msgNoMemory[] = "Out of memory";
char msgNoInput[] = "Input file not found";
char msgBadProject[] = "Invalid project file";
char msgNoProject[] = "Neither file specified is a valid project file";
char msgDiskFull[] = "Disk is full";
char msgReadCfg[] = "Read error in cfg file";
char msgNoFile[] = "File \"%s\" does not exist";
char msgUpdate[] = "Unable to update project file";
char msgBanner[] = "PRJCFG  2.0  Copyright (c) 1990, 1991 Borland International\n";
char msgUsage[] =
"Syntax:  PRJCFG <file1><.ext1>  [<file2>[.ext2]]\n"
"Config file - Project file converter\n\n"
"The default name for file2 will be the same as file1.  The extension\n"
".ext1 may be either PRJ or CFG, and ext2 will default to the other\n"
"value.\n";
