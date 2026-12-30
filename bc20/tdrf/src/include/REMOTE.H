/* REMOTE.H: the link to TDREMOTE on the other machine */

#include <io.h>

#define MAXDATA		129	/* a command and 128 bytes */

/* A packet goes over the line as its length and that many bytes. The receiver answers the length with
   a byte 0 before the rest is sent. A packet of length 0 is an acknowledgement, or the end of
   something. */
struct packet {
	unsigned char length;		/* of data */
	char data[MAXDATA];
};
#define ANSWER(type)	(*(type *)reply.data)

/* commands to TDREMOTE, the first byte of data */
#define R_SEND		0x42	/* its time, name: take a file; packets of 1 to 128 bytes follow */
#define R_GETTIME	0x43	/* name: the time of a file */
#define R_QUIT		0x55
#define R_ISDIR		0x56	/* path: 1 a directory, 0 not, -1 no such drive */
#define R_RECEIVE	0x57	/* name: give a file */
#define R_MKDIR		0x58
#define R_RMDIR		0x59
#define R_DELETE	0x5A
#define R_RENAME	0x5B	/* the old name; then the new name in a second one */
#define R_DIR		0x5C	/* pattern: a struct entry for each file, then the free space */
#define R_CHDIR		0x5D
#define R_GETCWD	0x5E
#define R_FINDFIRST	0x5F	/* pattern: a struct found */
#define R_FINDNEXT	0x60

struct entry {			/* the parts of a DOS directory entry, as DOS's search gives them */
	char attrib;
	struct ftime time;
	long size;
	char name[13];
};
struct found {
	char result;		/* 0: found */
	struct entry file;
};

/* the options, in the program file where WRITEOPT.C can find them */
struct options {
	char signature[8];
	char port;		/* 0: COM1, 1: COM2 */
	char speed;		/* 0 to 3 */
#ifdef BC30
	char link;		/* SERIAL or NETWORK */
#ifndef REMOTE
	char localName[17];	/* of the two machines on the network */
#endif
	char remoteName[17];	/* TDREMOTE's own */
#endif
};
#ifdef BC30

#define SERIAL		1
#define NETWORK		2
#endif

/* SERIAL.C */
extern struct packet send, reply;
#ifdef BC30
extern char netOpen;		/* there is a session over the network */
extern char netFailed;
void far netError(char result);
#endif
int far pascal openLink(int port, int speed);
void far closeLink(void);
int far received(void);
void far sendPacket(void);
void far waitReply(void);
void far setNoWait(void);

/* TDRF.C */
extern struct options options;
void far quit(int code);
void far fatal(char *format, ...);
long far ticks(void);

/* WRITEOPT.C */
void far pascal writeOptions(char *program);
