/* PRJCFG.C: main() of PRJCFG 2.0, which makes a BCC configuration file (.CFG) from a
 * project file (.PRJ) of the Borland C++ 2.0 environment, or puts the options of a
 * configuration file into a project file. */
/* opts: -ml -d */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <io.h>
#include "PRJCFG.H"

/* settings of the environment that go into the project file (PRJDATA.C has their section
 * ids); PRJCFG only copies them */
int heapSize = 64;		/* KB of heap for a program that is debugged in the environment */
int showInherited = 1;		/* the inspector windows show what a class inherits, */
int showMethods = 1;		/* and its methods */
int showIntegers = 3;		/* 1 decimal, 2 hexadecimal, 3 both */
long notUsed = 0;

char *cfgPath;
char *prjPath;
char savedPrjName[80];		/* a copy of prjPath that nothing reads */
int fromProject;
int prjExists;
FILE *cfgStream;
FILE *prjStream;

/* At exit, after an error: closes and deletes both files.
 * bug: one of the two is the user's own input, and a project that was to be updated goes
 * too. "PRJCFG X.CFG" with no X.CFG deletes a good X.PRJ. */
void cleanup(void)
{
	if (errCount) {
		if (prjStream)
			fclose(prjStream);
		unlink(prjPath);
		if (cfgStream)
			fclose(cfgStream);
		unlink(cfgPath);
	}
}

/* Is there a file of this name, and is it a project file? */
int isProject(char *name)
{
	FILE *f;
	int ok;

	if (access(name, 0) == 0) {
		f = fopen(name, "rb");
		ok = checkProject(f);
		fclose(f);
		return ok;
	}
	return 0;
}

/* Opens the two files, the one to read and the one to write or update. Returns 0. */
int openFiles(void)
{
	strcpy(savedPrjName, prjPath);
	if (prjExists)
		prjStream = fopen(prjPath, "r+b");
	else
		prjStream = fopen(prjPath, "wb");
	if (!prjStream) {
		error(msgNoInput, prjPath);
		return 1;
	}
	if (!fromProject)
		cfgStream = fopen(cfgPath, "rt");
	else
		cfgStream = fopen(cfgPath, "wt");
	if (!cfgStream) {
		error(msgNoInput, cfgPath);
		return 1;
	}
	return 0;
}

/* Does the conversion. */
void convert(void)
{
	if (!fromProject) {
		readConfig();
		writeProject();
	} else
		writeConfig();
}

/* The first file is a project file, and the second the configuration file to make; or else
 * the first is a configuration file and the second a project file, which may exist.
 * bug: the drive and directory of the second name are thrown away (makeName's last
 * argument), so the file is always looked for and made in the current directory. */
int main(int argc, char *argv[])
{
	prjExists = 0;
	puts(msgBanner);
	if (argc < 2 || argc > 3) {
		puts(msgUsage);
		return 0;
	}
	prjPath = strupr(makeName(argv[1], ".PRJ", 0, 1));
	argv[1] = prjPath;
	cfgPath = strupr(makeName(argv[(argc > 2) + 1], ".CFG", argc < 3, 0));
	if (!isProject(prjPath)) {
		cfgPath = strupr(makeName(argv[1], ".CFG", 0, 1));
		prjPath = strupr(makeName(argv[(argc > 2) + 1], ".PRJ", argc < 3, 0));
		if (access(prjPath, 0) == 0) {
			if (!isProject(prjPath))
				error(msgNoProject);
			prjExists = 1;
		} else
			prjExists = 0;
		fromProject = 0;
	} else {
		prjExists = 1;
		fromProject = 1;
	}
	atexit(cleanup);
	openFiles();
	convert();
	fclose(prjStream);
	fclose(cfgStream);
	return 0;
}
