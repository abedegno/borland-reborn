/* target: ovr162 */
/* opts: -mm -p -Y -O -Z -d -y -zRIDEUSAGE_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* IDEUSAGE.C: what BC /? and BC /H show */

char commandLineHelp[] =
	"Borland C++ Version 2.0  Copyright (c) 1990, 1991 Borland International\n"
	"Syntax:   BC [option [option...]] [srcname|projname [srcname...]]\n"
	"\n"
	"srcname  is any ASCII file (default extension assumed)\n"
	"projname is a project file (must have .PRJ extension)\n"
	"option   is any of the following: (/x- = turn option x off):\n"
	" /b              batch mode build project then exit\n"
	" /d              dual monitor mode with BC++ on the other monitor\n"
	" /e[=n]       *  use n pages of expanded memory for swapping\n"
	" /h              displays this help\n"
	" /l              LCD/B&W colors for screen\n"
	" /m              batch mode make project then exit\n"
	" /p              restore palette on EGA after swap\n"
	" /rx             use alternate disk 'x' for swap file\n"
	" /s           *  allow maximum swapping (thrashing)\n"
	" /x[=[r][,n]]    use n KB of extended memory for swapping,\n"
	"                 reserve r KB of extended memory for other programs\n"
	"\n"
	"              *  means enabled by default\n"
	"\n";
