/* MENUCMDS.H: commands of the main menu that are in a source of their own. Only the sources that make the menus need them
   (COMMANDS.C, and MAINCMDS.C of the profiler): the stubs of 3.0 show that none of these functions had a prototype where it is defined */
#ifndef MENUCMDS_H
#define MENUCMDS_H

int far getInfo(void);			/* GETINFO.C: File, "Get info" */
int far askForDir(void);		/* "Change dir" */
int far askSourcePath(void);		/* OPTIONS.C: Options, "Path for source" */
void far askArguments(void);		/* Run, "Arguments" */
int far selectExpressionLanguage(void);	/* Options, "Language" */
int far askSaveConfiguration(void);	/* SAVEOPTS.C: asks what to save, and in which file */
int far helpIndexPage(void);		/* HELP.C: the commands of the Help menu */
int far previousHelpTopic(void);
int far helpOnHelp(void);

#endif
