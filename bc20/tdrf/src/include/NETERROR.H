/* NETERROR.H: the texts of NetBIOS's return codes, for SERIAL.C of TDRF and TDREMOTE and SERIAL.C of the debuggers. It is a function, not
   declarations: each of them has it at this place */

/* ends the program when NetBIOS's return code is an error */
void far netError(char result)
{
	char *message;

	if (netFailed)
		return;
	switch ((unsigned char)result) {
	case 0x01:
		message = "Illegal buffer length";
		break;
	case 0x03:
		message = "Illegal command";
		break;
	case 0x05:
		message = "Command timed out";
		break;
	case 0x06:
		message = "Message incomplete";
		break;
	case 0x07:
		message = "No acknowledgement";
		break;
	case 0x08:
		message = "Session number out of range";
		break;
	case 0x09:
		message = "No resource available";
		break;
	case 0x0A:
		message = "Session closed";
		break;
	case 0x0B:
		message = "Command cancelled";
		break;
	case 0x0D:
		message = "Duplicate name";
		break;
	case 0x0E:
		message = "Name table full";
		break;
	case 0x11:
		message = "Local session table full";
		break;
	case 0x12:
		message = "No listen is pending";
		break;
	case 0x13:
		message = "Illegal names number";
		break;
	case 0x14:
		message = "Couldn't find called name";
		break;
	case 0x15:
		message = "Can't put * in name";
		break;
	case 0x16:
		message = "Name in use";
		break;
	case 0x17:
		message = "Name deleted";
		break;
	case 0x18:
		message = "Session ended abnormally";
		break;
	case 0x19:
		message = "Name conflict";
		break;
	case 0x1A:
		message = "Incompatible remote device";
		break;
	case 0x21:
		message = "Interface busy";
		break;
	case 0x22:
		message = "Too many commands";
		break;
	case 0x23:
		message = "Invalid LANA_NUM value";
		break;
	case 0x24:
		message = "Command completed while cancel occurring";
		break;
	case 0x25:
		message = "Reserved name";
		break;
	case 0x26:
		message = "Command not valid to cancel";
		break;
	case 0x40:
		message = "System error";
		break;
	case 0x41:
		message = "Continuous carrier detected (not me)";
		break;
	case 0x42:
		message = "Continuous carrier detected (me)";
		break;
	case 0x43:
		message = "No carrier";
		break;
	case 0xFD:
		message = "Bad application";
		break;
	default:
		return;
	}
	netFailed = 1;
	fatal(message);
}
