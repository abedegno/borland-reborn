/* KEYS.C: the keys that the editor and the environment use themselves. The table is more than
 * TEMC needs, and scanLetters is not used at all, so the module was probably the environment's
 * own. */
/* opts: -mc -N -d -K -O -Z -G -y */
#include "CONFIG.H"

/* First the editor's keys, up to F3 (3D00h), where the environment's own begin; initActions()
 * skips the first part. The environment's commands are negative numbers, and the same ones
 * that returnMacros in ACTIONS.C has. The keys with a low byte of 0FFh are the ones the
 * environment's keyboard handler makes, as the BIOS has no code for them (bc20/xloader's
 * KEYS.ASM): 01FFh Ctrl-Ins, 02FFh Shift-Ins, 03FFh Ctrl-Del, 04FFh Shift-Del, 05FFh Alt-Space,
 * 06FFh to 09FFh Shift with Up, Left, Right and Down, 0AFFh to 0DFFh Shift with Home, End, PgUp
 * and PgDn. (0FFFFh is not one of them; what it stands for is not known.) */
HOTKEY keyTable[] = {
	{ 0x4800, 19 }, { 0x0005, 19 }, { 0x06FF, 23 }, { 0x5000, 20 }, { 0x0018, 20 },
	{ 0x09FF, 24 }, { 0x4B00, 21 }, { 0x0013, 21 }, { 0x07FF, 25 }, { 0x7300, 27 },
	{ 0x4D00, 22 }, { 0x0004, 22 }, { 0x08FF, 26 }, { 0x7400, 28 }, { 0x000D, 29 },
	{ 0x001B, 30 }, { 0x4700, 34 }, { 0x0001, 34 }, { 0x0AFF, 35 }, { 0x4F00, 36 },
	{ 0x0006, 36 }, { 0x0BFF, 37 }, { 0x4900, 38 }, { 0x0012, 38 }, { 0x0CFF, 39 },
	{ 0x5100, 40 }, { 0x0003, 40 }, { 0x0DFF, 41 }, { 0x8400, 44 }, { 0x7600, 45 },
	{ 0x0008, 33 }, { 0x5200, 31 }, { 0x0016, 31 }, { 0x5300, 32 }, { 0x0007, 32 },
	{ 0x0019, 59 }, { 0x000E, 60 }, { 0x5300, 32 }, { 0x0007, 32 }, { 0x0019, 59 },
	{ 0x000E, 60 }, { 0x2A00, 49 }, { 0x1D00, 50 }, { 0x3800, 51 }, { 0x4500, 46 },
	{ 0x4600, 48 }, { 0x3A00, 47 }, { 0x0009, 62 }, { 0x0F00, 63 }, { 0x3200, 77 },
	{ 0xC000, 66 }, { 0xC100, 67 }, { 0xC200, 68 }, { 0xC300, 69 }, { 0xC400, -122 },
	{ 0xC800, 71 }, { 0xCC00, -122 }, { 0xF200, 64 }, { 0xF100, 65 }, { 0xFFFF, 52 },
	{ 0x7700, 53 }, { 0x8400, 53 }, { 0x7500, 54 }, { 0x7600, 54 }, { 0x1700, 61 },
	{ 0x3D00, -114 }, { 0x3C00, -113 }, { 0x4000, -125 }, { 0x6D00, -80 },
	{ 0x3F00, -117 }, { 0x4300, -109 }, { 0x7000, -110 }, { 0x4400, -116 },
	{ 0x6E00, -111 }, { 0x6F00, -112 }, { 0x6600, -107 }, { 0x3E00, -104 },
	{ 0x5F00, -96 }, { 0x6000, -95 }, { 0x6B00, -94 }, { 0x6100, -102 },
	{ 0x4100, -106 }, { 0x4200, -105 }, { 0x6400, -98 }, { 0x6500, -100 },
	{ 0x3B00, -124 }, { 0x6800, -123 }, { 0x5E00, -122 }, { 0x5400, -120 },
	{ 0x6C00, -108 }, { 0x6A00, -115 }, { 0x7800, -91 }, { 0x7900, -90 },
	{ 0x7A00, -89 }, { 0x7B00, -88 }, { 0x7C00, -87 }, { 0x7D00, -86 },
	{ 0x7E00, -85 }, { 0x7F00, -84 }, { 0x8000, -83 }, { 0x8100, -82 },
	{ 0x05FF, -73 }, { 0x2100, -72 }, { 0x1200, -71 }, { 0x1F00, -70 },
	{ 0x1300, -69 }, { 0x2E00, -68 }, { 0x2000, -67 }, { 0x1900, -66 },
	{ 0x1800, -65 }, { 0x1100, -63 }, { 0x2300, -62 }, { 0x2D00, -126 },
	{ 0x04FF, -61 }, { 0x02FF, -60 }, { 0x01FF, -59 }, { 0x03FF, -58 },
	{ 0x6200, -74 }, { 0x5500, -56 }, { 0x5600, -55 }, { 0x5700, -54 },
	{ 0x5800, -53 }, { 0x5900, -52 }, { 0x5A00, -51 }, { 0x5B00, -50 },
	{ 0x5C00, -49 }, { 0x5D00, -48 }, { 0x0000, -1 }
};

/* the table to search; it starts at F3 after initActions() */
HOTKEY *hotKeys = keyTable;

/* the letter on each key, by scan code; not used in TEMC */
char scanLetters[] =
	"\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0QWERTYUIOP\0\0\0\0ASDFGHJKL\0\0\0\0\0ZXCVBNM";
