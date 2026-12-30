/* opts: -ms */
/* MESSAGES.C: the installer's texts and keys. In a question $ is the name it is about, @ the drive;
   a list of keys can have more than one */
char presskey_esc[] = " Press ESC.";
char key_esc[] = "\x1b";
char key_continue[] = "C";
char key_abort_esc[] = "A\x1b";
char err_write[] = "Could not write file $, C)ontinue or A)bort?";
char err_read[] = "Could not read file $, C)ontinue or A)bort?";
char fatal_none[] = "No Error: ";
char fatal_memory[] = "Out of memory: ";
char fatal_internal[] = "Internal Error: ";
char fatal_window[] = "Window error: ";
char fatal_subdirs[] = "Too many subdirectories: ";
char fatal_other[] = "Error: ";
char err_call[] = "Call failed, C)ontinue or A)bort?";
char err_create[] = "Cannot create $, C)ontinue or A)bort?";
char err_execute[] = "Cannot execute $, C)ontinue or A)bort?";
char err_find[] = "Cannot find $, C)ontinue or A)bort?";
char err_execmem[] = "Not enough memory to execute $, C)ontinue or A)bort?";
char err_program[] = "Error detected by program $, C)ontinue or A)bort?";
char ask_restart[] = "Installation Aborted, Restart Installation? (Y/N)";
char key_yes[] = "Y";
char key_no_esc[] = "N\x1b";
char ask_edit_abort[] = " E)dit or A)bort?";
char key_edit[] = "E";
char ask_abort_restart[] = "A)bort or R)estart Installation? ESC to continue.";
char key_abort[] = "A";
char key_restart[] = "R";
char insert_dest[] = "Insert DESTINATION disk for drive $:, Press ENTER when ready.";
char insert_source[] = "Insert SOURCE disk for drive $:, Press ENTER when ready.";
char key_enter[] = "\r";
char status_anykey[] = "Any Key";
char status_continue[] = "Continue";
char status_esc[] = "ESC";
char status_cancel[] = "Cancel";
char status_enter[] = "ENTER";
char status_select[] = "Select";
char insert_into_drive[] = "disk into drive @:";
char err_diskfull[] = "Disk Full. Press ESC.";
char status_previous[] = "Previous";
char key_retry[] = "R";
char ask_abort_retry[] = "  A)bort or R)etry?";
char hard_protected[] = "Disk in Drive @: is Write Protected.";
char hard_unit[] = "Unknown Unit.";
char hard_notready[] = "Drive @: Not Ready.";
char hard_critical[] = "Critical Disk Error, Drive @:.";
char hard_data[] = "Data Integrity Error, Drive @:.";
char hard_seek[] = "Seek Error, Drive @:.";
char hard_media[] = "Unknown Media in Drive @:.";
char hard_sector[] = "Sector Not Found, Drive @:.";
char hard_paper[] = "Printer Out of Paper.";
char hard_write[] = "Write Fault, Drive @:.";
char hard_read[] = "Read Fault, Drive @:.";
char hard_failure[] = "Disk Failure.";
char hard_fat[] = "Bad Memory Image of FAT.";
char hard_device[] = "Error Accessing Device $.";
char title_sourcepath[] = " Enter the SOURCE Path ";
char title_sourcedrive[] = " Enter the SOURCE drive to use:";
char title_destdrive[] = " Enter the DESTINATION drive to use:";
char err_baddrive[] = " Invalid Drive. Press ESC ";
char err_nopath[] = " Path not Found. Press ESC ";
char err_badpath[] = " Invalid drive or path.  Press ESC.";
char title_description[] = " Description ";
char err_wrongdisk[] = "Wrong disk in drive $. Press ESC.";
char ask_abort[] = "Abort installation? (Y/N)";
char pack_diskfull[] = "Disk Full. Press ESC.";
char pack_notfound[] = "File $ not found. Press ESC.";
#ifdef TC101
char pack_problem[] = "Problem dectected in $. Press ESC.";
#else
char pack_problem[] = "Problem detected in $. Press ESC.";
#endif
char note_writing[] = "\n Writing files:\n     ";
char note_reading[] = "\n Reading files:\n     ";
char note_creating[] = "\n Creating file:\n     ";
char note_executing[] = "\n Executing:\n     ";
char insert_please[] = "Please insert your";
char insert_presskey[] = "Press any key to continue";
int insert_width = 27;		/* the smallest width of the window that asks for a disk */
char usage[] =
#ifdef TC101
	"INSTALL Copyright (c) 1990 by Borland International, Inc.\r\n"
#else
	"INSTALL Copyright (c) 1991 by Borland International, Inc.\r\n"
#endif
	"\r\n"
	"USAGE: INSTALL [/b]\r\n"
	"  /b - Default to Black and White color set.\r\n";
char diskline[20];
char title_install[] = " Install Utility ";
