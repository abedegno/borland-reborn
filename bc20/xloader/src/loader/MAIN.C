/* MAIN.C: the main of TLINKX.EXE, BCCX.EXE (compiled with -DBCCX) and BCX.EXE (-DBCX): the
   real-mode loader that checks for extended memory, finds and installs TKERNEL.EXE, has it run the .OVY as a
   protected-mode task, serves the task's
   requests until it ends, and removes the kernel again if it put it there.
   Borland C++ 2.0, large model, no register variables (-r-), stack checking (-N), jump
   optimisation (-O) with line numbers (-y: BCC then merges code only within a statement, as
   the original shows), duplicate strings merged (-d).
   BCX.EXE, the loader of the protected-mode IDE, differs in this: its option is -X (or /X, or
   either in lower case); it needs more memory; it refuses to start from a shell of the IDE
   (KEYS.ASM tells), and does nothing with an .OVY of another version; and KEYS.ASM's keyboard
   handler is on while the task runs. */
/* opts: -c -ml -N -O -y -d -r- */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dir.h>
#include <dos.h>
#include <process.h>

struct task_regs {                      /* the task's state segment (an 80286 one, and what the kernel keeps behind it) */
    char r0[0x0E];
    unsigned ip;
    char r1[0x08];
    unsigned bx;                        /* the request's function number (80286 TSS order) */
    char r2[0x0A];
    unsigned cs;
    char rest[0x172 - 0x26];
};
#define STATE_BYTES sizeof(struct task_regs)

struct kernel_info {                    /* what KERNEL_DATA_AREA points at */
    char r0[0x5B];
    unsigned long memory;               /* extended memory the kernel holds */
};

extern unsigned _envseg;			/* C0: the environment's segment */

/* KERNEL.ASM: the kernel's functions.  They give 0 for success, unless something else is said */
extern struct kernel_info far *KERNEL_DATA_AREA(void); /* NULL when no kernel is there */
extern int KERNEL_START(int);
extern int KERNEL_EXEC(char far *path, long, void far *command_line, int, unsigned environment, int far *task);
extern int KERNEL_RUN_TASK(int task, int); /* gives the event that stopped it (EVENT_) */
extern int KERNEL_GET_LAST_ERROR(void); /* the exit code of the task */
extern int KERNEL_CHECK_HANDLE(int task); /* the selector of the task's state, or 0 */
extern int KERNEL_READ_LINEAR(int task, int selector, long offset, int bytes, void far *to);
extern int KERNEL_WRITE_LINEAR(int task, int selector, long offset, int bytes, void far *from);
extern int KERNEL_SET_MODE(int user);   /* who uses the kernel (KERNEL_USER), 0 for nobody */
extern int KERNEL_GET_MODE(void);
/* MEMORY.ASM */
extern unsigned long EXTENDED_MEMORY(void); /* bytes */
/* SERVER.ASM */
extern int serveTask(void);             /* 1 when the function that the task wants does not exist */

/* what KERNEL_RUN_TASK gives.  0x100 and above: an interrupt or exception */
#define EVENT_END       0x1E
#define EVENT_INTERRUPT 0x100
#define EVENT_INT3      0x103
#define EVENT_SERVER    0x141           /* INT 41h: the task wants a server function */
#define END_TASK        4               /* for KERNEL_RUN_TASK: does not go on */
#define KERNEL_IN_USE   20              /* error of KERNEL_EXEC */

#ifdef BCX
/* KEYS.ASM */
extern void KEYS_START(void);
extern void KEYS_END(void);
extern void KEYS_ON(void);
extern void KEYS_OFF(void);
extern void SWAP_INT9(void);            /* the INT 9 handler put in, or taken out again */
extern int far other_copies;            /* the copies of the IDE already running */
/* HOOKS.ASM */
extern unsigned long far debugVersion;  /* the version this loader's debugger part is */
extern unsigned far taskVersionAt;      /* where the .OVY has its own, in its first segment */
#endif

#if defined(BCX)
#define PROGRAM "BCX"
#define OPTION "-X"
#define OPTION_LEN 2
#define TASK_KB 576                     /* KB of a kernel's memory the program needs */
#define NEEDED_KB 706                   /* KB of extended memory, the kernel's too */
#define KERNEL_USER 1                   /* what KERNEL_SET_MODE is given */
#elif defined(BCCX)
#define PROGRAM "BCCX"
#define OPTION "-Qx"
#define OPTION_LEN 3
#define TASK_KB 320
#define NEEDED_KB 450
#define KERNEL_USER 2
#else
#define PROGRAM "TLINKX"
#define TASK_KB 320
#define NEEDED_KB 450
#define KERNEL_USER 3
#endif
char stamp[] = "$*$*$*\1\0\0\2" PROGRAM; /* Borland's version stamp */
int task = 0x1313;
char kernel_name[80] = "TKERNEL.EXE";
char exe_name[80] = PROGRAM ".EXE";
char ovy_name[80] = PROGRAM ".OVY";

/* BC 2.0 lays out these variables by a hash of each name (../../../../exhume/profiles/borland-tc101/bssorder.py),
   so the names are chosen for the places that they must get; the prefixes our_ and the_ are only for
   that, and so are short ones like xopt and drv.  All three programs have all of them, used or not. */
struct task_regs our_task_regs;
char spawn_args_text[42];               /* the kernel's command line */
char far *xopt;                         /* the option OPTION in the command line */
int unused_val;                         /* not used */
unsigned count;
char far *scan_at;                      /* what comes after the option */
int kernel_present;
int tss_sel;                            /* the selector of the task's state */
char far *program_path;                 /* of the .OVY */
char far *tkernel_path;
char digits[6];                         /* of a number in the option */
char cmdline[30];                       /* a word with the length, then the command line for the task */
char drv[10];                           /* this program's drive */
char dir_name[216];
char far *next_digit;                   /* in digits */
unsigned long memory_free;
struct kernel_info far *kernel_info;
int task_result;
unsigned char task_cmd_len;
unsigned long the_ovy_version;          /* only for BCX */

#ifdef BCX
static void end_keys(void);
#endif
static void print_fault_address(void);

int main(int argc, char *argv[], char *envp[])
{
#ifdef BCX
    atexit(end_keys);
    KEYS_START();
    if (other_copies > 0) {
        printf("Error:  Cannot load %s because real-mode version is already running.\n", ovy_name);
        exit(1);
    }
#endif
    kernel_present = (kernel_info = KERNEL_DATA_AREA()) != 0;
    if (kernel_present) {
        if (kernel_info->memory < TASK_KB * 1024L) {
            printf("Error:  %s is allocated %lu KB but requires %u KB.\n", kernel_name, kernel_info->memory >> 10, TASK_KB);
            exit(1);
        }
    } else {
        memory_free = EXTENDED_MEMORY();
        if (memory_free < NEEDED_KB * 1024L) {
            printf("Error:  %lu KB of extended memory is available, but %u KB is required.\n", memory_free >> 10, NEEDED_KB);
            exit(1);
        }
    }
    if (_osmajor >= 3) {
        fnsplit(argv[0], drv, dir_name, NULL, NULL);
        sprintf(cmdline, "PATH=%s%s", drv, dir_name);
        *(cmdline + strlen(cmdline) - 1) = ';';
        strcat(cmdline, getenv("PATH"));
        putenv(cmdline);
    }
    program_path = searchpath(ovy_name);
    if (program_path == NULL) {
        printf("Error:  Cannot locate %s in PATH.\n", ovy_name);
        exit(1);
    }
    *(unsigned *)cmdline = task_cmd_len = *(unsigned char far *)MK_FP(_psp, 0x80);
    memcpy(cmdline + 2, MK_FP(_psp, 0x81), task_cmd_len);
    cmdline[task_cmd_len + 2] = 0;
    spawn_args_text[0] = 0;
#ifdef OPTION
    /* -Qx=start,minimum (BCX: -X=start,minimum): the kernel's memory in KB (STARTKILO, 1024 more than given) and the
       least the program needs (KILOS); taken out of the command line */
#ifdef BCX
    /* bug: any "-x" or "/x" in the command line is taken for the option, one inside a file's
       name too (MY-X.PRJ becomes MY.PRJ) */
    if ((xopt = strstr(cmdline + 2, "/x")) != NULL || (xopt = strstr(cmdline + 2, "-x")) != NULL ||
        (xopt = strstr(cmdline + 2, "/X")) != NULL || (xopt = strstr(cmdline + 2, "-X")) != NULL) {
#else
    if ((xopt = strstr(cmdline + 2, "/Qx")) != NULL || (xopt = strstr(cmdline + 2, "-Qx")) != NULL) {
#endif
        scan_at = xopt + OPTION_LEN;
        task_cmd_len -= OPTION_LEN;
        if (kernel_present)
            printf("Warning:  %s is already loaded; " OPTION " ignored.\n", kernel_name);
        if (*scan_at == '=') {
            next_digit = digits;
            count = 0;
            scan_at++;
            task_cmd_len--;
            while (count < 5) {
                if (*scan_at >= '0' && *scan_at <= '9') {
                    *next_digit = *scan_at;
                    scan_at++;
                    next_digit++;
                    task_cmd_len--;
                    count++;
                } else
                    break;
            }
            *next_digit = 0;
            if (digits[0] != 0 && !kernel_present) {
                count = atol(digits);
                count += 1024;
                itoa(count, digits, 10);
                strcat(strcat(spawn_args_text, " STARTKILO="), digits);
            }
            if (*scan_at++ == ',') {
                task_cmd_len--;
                next_digit = digits;
                count = 0;
                while (count < 5) {
                    if (*scan_at >= '0' && *scan_at <= '9') {
                        *next_digit = *scan_at;
                        scan_at++;
                        next_digit++;
                        task_cmd_len--;
                        count++;
                    } else
                        break;
                }
                *next_digit = 0;
                if (digits[0] != 0 && !kernel_present) {
                    if ((int)atol(digits) < TASK_KB) {
                        printf("Error:  Application requires %u KB of extended memory.\n", TASK_KB);
                        exit(1);
                    }
                    strcat(strcat(spawn_args_text, " KILOS="), digits);
                }
            }
        }
        memmove(xopt, scan_at, strlen(scan_at) + 1);
        *(unsigned *)cmdline = task_cmd_len;
    }
#endif
    if (!kernel_present) {
        char far *path = searchpath(kernel_name);
        if (path == NULL) {
            printf("Error:  Cannot locate %s in PATH.\n", kernel_name);
            exit(1);
        }
        strcat(spawn_args_text, " HI=YES q 1");
        if (spawnlp(P_WAIT, path, path, spawn_args_text, NULL) == -1) {
            printf("Error:  Cannot install %s.\n", kernel_name);
            exit(1);
        }
    }
    if (KERNEL_GET_MODE()) {
        printf("Error:  Cannot load %s because %s is already in use.\n", ovy_name, kernel_name);
        exit(1);
    } else
        KERNEL_SET_MODE(KERNEL_USER);
    if (KERNEL_START(1)) {
        printf("Error:  Could not initialize %s.\n", kernel_name);
        exit(1);
    }
    program_path = searchpath(ovy_name);
    if ((task_result = KERNEL_EXEC(program_path, 0L, cmdline, 0, _envseg, &task)) != 0) {
        if (task_result == KERNEL_IN_USE)
            printf("Error:  Could not create task because %s is already in use.\n", kernel_name);
        else
            printf("Error:  Cannot create task.\n");
        exit(1);
    }
    KERNEL_READ_LINEAR(task, tss_sel = KERNEL_CHECK_HANDLE(task), 0L, STATE_BYTES, &our_task_regs);
#ifdef BCX
    /* the versions' low byte is not compared */
    KERNEL_READ_LINEAR(task, our_task_regs.cs, (long)taskVersionAt, 4, &the_ovy_version);
    if ((the_ovy_version & 0xFFFFFF00L) != (debugVersion & 0xFFFFFF00L)) {
        printf("Error:  Version mismatch between %s and %s.\n", exe_name, ovy_name);
        KERNEL_RUN_TASK(task, END_TASK);
        /* bug: SWAP_INT9 there puts the INT 9 handler in, as it has not been put in yet, and
           it is still in when the program has ended: the next key goes to freed memory */
        goto ended;
    }
    SWAP_INT9();
#endif
    for (;;) {
        int event;
#ifdef BCX
        KEYS_ON();
#endif
        event = KERNEL_RUN_TASK(task, 0);
#ifdef BCX
        KEYS_OFF();
#endif
        KERNEL_READ_LINEAR(task, tss_sel = KERNEL_CHECK_HANDLE(task), 0L, STATE_BYTES, &our_task_regs);
        if (event == EVENT_SERVER) {
            if (serveTask() == 0) {
                KERNEL_WRITE_LINEAR(task, tss_sel = KERNEL_CHECK_HANDLE(task), 0L, STATE_BYTES, &our_task_regs);
                continue;
            }
            printf("Internal error:  unhandled server function %04X.", our_task_regs.bx);
            break;
        }
        if (event == EVENT_INT3)
            continue;
        if (event == EVENT_END)
            break;
        if ((event & 0xFF00) == EVENT_INTERRUPT)
            printf("\nUnexpected interrupt/exception %02X", event & 0xFF);
        else
            printf("\nUnknown task exit code %04X", event);
        print_fault_address();
        break;
    }
#ifdef BCX
ended:
    SWAP_INT9();
#endif
    task_result = KERNEL_GET_LAST_ERROR();
    if (!kernel_present) {
        tkernel_path = searchpath(kernel_name);
        if (tkernel_path == NULL)
            printf("Error:  Cannot locate %s in PATH.\n", kernel_name);
        else if (spawnlp(P_WAIT, tkernel_path, tkernel_path, "q 1 REM", NULL) == -1)
            printf("Error:  Cannot remove %s.\n", kernel_name);
    }
    KERNEL_SET_MODE(0);
    return task_result;
}

#ifdef BCX
/* run at exit */
static void end_keys(void)
{
    KEYS_END();
}

#endif
static void print_fault_address(void)
{
    printf(" at %04X:%04X.\n", our_task_regs.cs, our_task_regs.ip);
}
