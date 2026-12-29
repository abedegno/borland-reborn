/* KEYS.H: keys and the status line */
#ifndef KEYS_H
#define KEYS_H

extern char *lastKey;			/* DS:222C */
extern int PEEK_KEY(void);		/* 03FF:0925 */

extern int helpNumber;			/* DS:27E4: the text for F1 */
extern char far *statusText;		/* DS:2238 */
extern char far messageStatus[];	/* 12A4:0184 */

#endif
