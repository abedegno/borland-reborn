/* NETBIOS.H: the link over a network, for the programs of Borland C++ 3.0 */

#define NAMELEN		16	/* of a machine on the network */
#define NETDATA		256	/* the most bytes of a packet */
#define NO_COMMAND	3	/* NetBIOS's answer to findNetbios() */
#define N_RECEIVE	0x15	/* the command that a packet came in with */

/* the last packet of receivePacket() */
struct netPacket {
	char data[NETDATA];
	int length;
	unsigned char result;
	unsigned char command;
};
extern struct netPacket arrivedPacket;

unsigned char far findNetbios(void);
unsigned char far resetAdapter(void);
unsigned char far addName(char *name);
unsigned char far deleteName(char *name);
unsigned char far listenFor(char *name, char receiveTimeout, char sendTimeout);
unsigned char far callName(char *local, char *remote, char receiveTimeout, char sendTimeout);
int far endSession(void);
unsigned char far sendNet(char far *data, int length);
unsigned char far receivePacket(void);
