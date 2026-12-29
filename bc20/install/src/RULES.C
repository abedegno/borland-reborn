/* opts: -ms -O -Z -k- -y -d */
/* RULES.C: the installation: goes through the source disks' files, and does what the script's rules say
   for each of them */
#include <string.h>
#include <stdlib.h>
#include <alloc.h>
#include <process.h>
#include <io.h>
#include "INSTALL.H"
#include "WINMAN.H"
#include "MESSAGES.H"
#include "DOSIO.H"

int newwritelist = 1;
int newreadlist = 1;
int seendisk = -1;			/* the source disk that is in the drive */
struct rules *seenrule = 0;		/* the rule whose disk to install on is in the drive */
unsigned writecolumn = NOTEINDENT;	/* the column in the list of files written */
int writecomma = 0;			/* that list has a file already */
unsigned readcolumn = NOTEINDENT;
int readcomma = 0;

jmp_buf quit;				/* main()'s place to come back to when the user stops */
char output[512];			/* the last line that a program wrote, for the notes */
char diskdrive;				/* the drive with the source disks */
char destdrive;				/* the drive to install on */
struct rules *currentrule;		/* the rule that is being done */
int currentpass;			/* its pass */

/* add the file to the list in the notes; copyfile() calls it before it writes one */
void filewritten(char *name)
{
	register struct text *text;
	register struct check *check;

	while (keywaiting(KEYBOARD_STATUS))
		if (getkey() == KEY_ESC)
			ask(ask_abort_restart, 0, key_restart, key_esc, key_abort);
	/* a disk that had to be empty is from now on known by this file */
	if (seenrule->check->kind == CHECK_EMPTY) {
		check = seenrule->check;
		check->name = getmem(sizeof(struct text));
		text = check->name;
		text->value = getmem(strlen(name) + 1);
		text->kind = TEXT_LITERAL;
		strcpy(text->value, name);
		text->next = 0;
		check->kind = CHECK_FILE;
	}
	if (newwritelist) {
		note_write(note_writing);
		writecolumn = NOTEINDENT;
		newwritelist = 0;
		writecomma = 0;
	}
	if (writecomma) {
		note_write(", ");
		writecolumn++;
		writecolumn++;
	} else
		writecomma = 1;
	if (notewidth - strlen(name) - 2 < writecolumn) {
		note_write("\n     ");
		writecolumn = NOTEINDENT;
	}
	note_write(name);
	writecolumn += strlen(name);
}

/* the same for a file that is read */
void fileread(char *name)
{
	while (keywaiting(KEYBOARD_STATUS))
		if (getkey() == KEY_ESC)
			ask(ask_abort_restart, 0, key_restart, key_esc, key_abort);
	if (newreadlist) {
		note_read(note_reading);
		readcolumn = NOTEINDENT;
		newreadlist = 0;
		readcomma = 0;
	}
	if (readcomma) {
		note_read(", ");
		readcolumn++;
		readcolumn++;
	} else
		readcomma = 1;
	if (notewidth - strlen(name) - 2 < readcolumn) {
		note_read("\n     ");
		readcolumn = NOTEINDENT;
	}
	note_read(name);
	readcolumn += strlen(name);
}

/* from now on the notes show the files that are copied */
void startcopying(void)
{
	copyhooks(fileread, filewritten);
}

/* write the files that are still in memory */
void flushfiles(void)
{
	copyfile(0, 0, 0);
}

/* does the condition hold? No condition always does */
int istrue(struct condition *condition)
{
	char *a;
	char *b;

	if (!condition)
		return 1;
	switch (condition->kind) {
	case COND_AND:
		if (istrue(condition->a) && istrue(condition->b))
			return 1;
		break;
	case COND_OR:
		if (istrue(condition->a) || istrue(condition->b))
			return 1;
		break;
	case COND_EQUAL:
		a = gettext(condition->a);
		b = gettext(condition->b);
		if (strcmp(a, b) == 0) {
			free(a);
			free(b);
			return 1;
		}
		free(a);
		free(b);
		break;
	case COND_PASS1:
		return currentpass == 1;
	case COND_PASS0:
		return currentpass == 0;
	case COND_NOT:
		return !istrue(condition->a);
	default:
		fatal(FATAL_INTERNAL);
	}
	return 0;
}

/* does the check succeed? It does when there is none, and when its condition does not hold */
int checked(struct check *check)
{
	int result;

	result = 0;
	if (!check)
		return 1;
	if (!istrue(check->when))
		return 1;
	if (guarded())
		return 0;
	switch (check->kind) {
	case CHECK_LABEL: {
		char *name;

		name = gettext(check->name);
		result = haslabel(name);
		free(name);
		break;
	}
	case CHECK_EMPTY: {
		char pattern[] = "X:*.*";

		pattern[0] = destdrive;
		hardrethrow = 1;
		result = dosfind(pattern, 0, 0);
		hardrethrow = 0;
		break;
	}
	case CHECK_FILE: {
		char *name;

		name = gettext(check->name);
		result = isfile(name);
		free(name);
		break;
	}
	case CHECK_WRITE: {
		char *name;
		int handle;

		name = gettext(check->name);
		if ((diskdrive == 'A' || diskdrive == 'B') && name[0] == diskdrive && name[1] == ':') {
			free(name);
			result = 0;
			break;
		}
		makepath(name);
		handle = dosopen(name, OPEN_CREATE);
		dosclose(handle);
		dosdelete(name);
		free(name);
		result = 1;
	}
	}
	unguard();
	return result;
}

int disk = 0;		/* the source disk that is being read */
int started = 0;	/* "BEFORE" has been seen */

/* the next file on the source disks; asks for the disks. The first is "BEFORE", the last "AFTER" */
char *nextsource(void)
{
	register int asked;
	register char *name;

	asked = 0;
	if (seendisk != disk) {
		for (seendisk = disk; disks[disk].done || !istrue(disks[disk].when); )
			if (++disk >= diskcount - 1) {
				flushfiles();
				name = "AFTER";
				return name;
			}
		while (!checked(disks[disk].check)) {
			char drive[] = "X:";

			drive[0] = diskdrive;
			if (asked) {
				if (checked(disks[disk].check))
					break;
				ask(err_wrongdisk, drive, 0, key_esc, 0);
			} else
				asked = 1;
			insertsource(disks[disk].name);
		}
	}
	if ((name = nextfile()) == 0)
		fatal(FATAL_SUBDIRS);
	if (strcmp(name, "BEFORE") == 0) {
		if (!started) {
			startcopying();
			started = 1;
		} else
			return nextsource();
	} else if (strcmp(name, "AFTER") == 0) {
		if (diskcount - 1 == disk)
			flushfiles();
		else {
			copyfile(0, 0, 0);
			disk++;
			return nextsource();
		}
	}
	return name;
}

/* make sure that the disk that the current rule installs on is in the drive */
void needdest(void)
{
	register char *name;

	if (seenrule != currentrule) {
		copyfile(0, 0, 0);
		seenrule = currentrule;
		if (currentrule->check) {
			name = gettext(currentrule->disk);
			insertdest(name);
			while (!checked(currentrule->check)) {
				char drive[] = "X:";

				drive[0] = destdrive;
				if (checked(currentrule->check))
					continue;
				ask(err_wrongdisk, drive, 0, key_esc, 0);
				insertdest(name);
			}
			free(name);
		}
	}
}

/* CMD_RUNNOTE: gets what the program writes to its standard output, and shows it in the notes */
void far _loadds programoutput(char far *text, int length)
{
	register int i, n;

	for (i = 0, n = 0; i < length; i++)
		if (text[i] != '\r') {
			output[n++] = text[i];
			if (text[i] == '\n')
				output[n++] = ' ';
		}
	output[n] = 0;
	note_write(output);
}

/* do the commands up to CMD_END. When one fails the user can go on with the next, or stop */
void docommands(struct command *command)
{
	int canask;		/* on an error ask() whether to go on; else just go back */
	char *error;
	char *errorname;
	char showoutput;
	char noteoutput;

	for (;;) {
		showoutput = noteoutput = 0;
		canask = 1;
		error = 0;
		errorname = 0;
		if (guarded()) {
			if (canask) {
				ask(error, errorname, 0, key_continue, key_abort_esc);
				command++;
				continue;
			}
			rethrow();
		}
		switch (command->kind) {
		case CMD_CALL: {
			struct text **args;
			char *a, *b, *c;

			a = 0;
			b = 0;
			c = 0;
			error = err_call;
			needdest();
			args = command->b;
			if (args[0]) {
				a = gettext(args[0]);
				if (args[1]) {
					b = gettext(args[1]);
					if (args[2])
						c = gettext(args[2]);
				}
			}
			(*(int (*)())command->a)(a, b, c);
			if (a)
				free(a);
			if (b)
				free(b);
			if (c)
				free(c);
			break;
		}
		case CMD_COPYPART:
		case CMD_COPY: {
			struct text **args;
			char *from, *to;

			canask = 0;
			needdest();
			if (guarded())
				fatal(FATAL_INTERNAL);
			args = command->b;
			from = gettext(args[0]);
			to = gettext(args[1]);
			unguard();
			copyfile(from, to, command->kind == CMD_COPYPART ? 1 : 0);
			free(from);
			free(to);
			break;
		}
		case CMD_CREATE: {
			char *name;
			struct text **args;
			char *text;
			int handle;

			error = err_create;
			needdest();
			args = command->b;
			name = gettext(args[0]);
			text = gettext(args[1]);
			errorname = filepart(name) + 1;
			copyfile(0, 0, 0);
			if (command->a) {
				char *note;

				note = gettext(command->a);
				note_write(note);
			} else {
				note_write(note_creating);
				note_write(name);
			}
			makepath(name);
			handle = dosopen(name, OPEN_CREATE);
			doswrite(handle, text, strlen(text));
			dosclose(handle);
			free(name);
			free(text);
			break;
		}
		case CMD_APPEND: {
			struct text **args;
			char *name;
			char *text;
			int handle;

			error = err_create;
			needdest();
			args = command->b;
			name = gettext(args[0]);
			text = gettext(args[1]);
			errorname = filepart(name) + 1;
			copyfile(0, 0, 0);
			handle = dosopen(name, OPEN_WRITE);
			dosseek(handle, 0, FROM_END);
			doswrite(handle, text, strlen(text));
			dosclose(handle);
			free(name);
			free(text);
			break;
		}
		case CMD_RUNNOTE:
			noteoutput = 1;
		case CMD_RUNSHOW:
			showoutput = 1;
		case CMD_RUN: {
			char *program;
			struct text **args;
			char nul[] = "X:nul";
			int i;
			int nulhandle;
			int oldstdout;
			int result;
			char *note;
			char *argv[8];

			canask = 0;
			copyfile(0, 0, 0);
			canask = 1;
			error = err_execute;
			needdest();
			args = command->b;
			program = gettext(args[0]);
			errorname = filepart(program) + 1;
			argv[0] = program;
			for (i = 1; args[i]; i++)
				argv[i] = gettext(args[i]);
			argv[i] = 0;
			if (command->a) {
				note = gettext(command->a);
				note_write(note);
			} else {
				note_write(note_executing);
				note_write(program);
				for (i = 1; argv[i]; i++) {
					note_write(" ");
					note_write(argv[i]);
				}
			}
			error = err_find;
			dosclose(dosopen(program, OPEN_READ));
			if (!showoutput) {
				nul[0] = program[1] == ':' ? program[0] : destdrive;
				nulhandle = dosopen(nul, OPEN_WRITE);
				oldstdout = dup(1);
				dup2(nulhandle, 1);
				dosclose(nulhandle);
			}
			if (noteoutput) {
				note_write("\n ");
				catchoutput(programoutput);
			}
			error = err_execmem;
			hardguard = 1;
			result = spawnv(P_WAIT, program, argv);
			hardguard = 0;
			if (noteoutput)
				releaseoutput();
			dossetdta(filedta);
			if (!showoutput) {
				dup2(oldstdout, 1);
				dosclose(oldstdout);
			}
			if (result) {
				/* the exit codes of the two programs that unpack files have a meaning, and Esc stops the
				   installation then. Any other program: "Error detected by program" */
				if (strstr(program, "UNPACK.COM"))
					switch (result) {
					case 7:
						ask(pack_diskfull, "", "", "", key_esc);
						break;
					case 3:
						ask(pack_notfound, program, "", "", key_esc);
						break;
					case 1:
						ask(pack_problem, program, "", "", key_esc);
						break;
					}
				else if (strstr(program, "UNZIP.EXE"))
					switch (result) {
					case 1:
					case 2:
					case 3:
					case 11:
						ask(pack_problem, program, "", "", key_esc);
						break;
					case 9:
						ask(pack_notfound, program, "", "", key_esc);
						break;
					case 50:
						ask(pack_diskfull, "", "", "", key_esc);
					default:
						error = err_program;
						rethrow();
					}
				else {
					error = err_program;
					rethrow();
				}
			}
			free(program);
			for (i = 1; argv[i]; i++)
				free(argv[i]);
			break;
		}
		case CMD_MESSAGE:
			copyfile(0, 0, 0);
			canask = 0;
			message(0, command->b);
			break;
		case CMD_IF:
			canask = 0;
			if (istrue(command->a))
				docommands(command->b);
			break;
		case CMD_MENU:
			copyfile(0, 0, 0);
			canask = 0;
			note_close();
			submenu(KEY_ESC, command->b);
			break;
		case CMD_HIDE:
			copyfile(0, 0, 0);
			canask = 0;
			hidemenu(KEY_ESC, command->b);
			break;
		case CMD_ASSIGN:
			assign(0, command->a, command->b);
			break;
		case CMD_END:
			unguard();
			return;
		}
		command++;
		unguard();
	}
}

/* install by these rules: give each file of the source disks to the first pattern that fits it in every rule.
   Returns 1; when the user stops, it resets what it knows of the disks, and rethrow() goes on */
int install(struct rules *rules)
{
	char *name;
	int matched;
	int n, j;
	char *checkname;
	char plain[14];
	register int i;
	register struct filerule *file;

	if (guarded()) {
		seenrule = 0;
		seendisk = -1;
		disk = 0;
		for (i = 0; i < diskcount; i++)
			disks[i].done = 0;
		newreadlist = 1;
		newwritelist = 1;
		closenote();
		forgetfiles();
		restartfiles();
		rethrow();
	}
	do {
		matched = 0;
		name = nextsource();
		/* a disk that is known by this file need not be asked for */
		for (i = 0; i < diskcount; i++)
			if (!disks[i].done && disks[i].check->kind == CHECK_FILE) {
				checkname = gettext(disks[i].check->name);
				j = 0;
				for (n = 0; name[j]; j++)
					if (name[j] != ' ')
						plain[n++] = name[j];
				plain[n] = 0;
				if (stricmp(checkname, plain) == 0)
					disks[i].done = 1;
				free(checkname);
			}
		for (currentrule = rules; currentrule->pass != 2; currentrule++) {
			currentpass = currentrule->pass;
			matched = 0;
			for (file = currentrule->files; file->pattern && !matched; file++)
				if (matches(file->pattern, name)) {
					docommands(file->commands);
					matched = 1;
				}
		}
	} while (strcmp(name, "AFTER") != 0);
	copyfile(0, 0, 0);
	closenote();
	unguard();
	return 1;
}
