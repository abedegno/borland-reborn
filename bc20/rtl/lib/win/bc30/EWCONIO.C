/* opts: -O1 */
/* library: CWIN */
/* EWCONIO.C: the functions of conio.h that EasyWin has, for the keyboard and single characters */
int _ReadKey(void);
void _WriteChar(char ch);
int _KeyPressed(void);

int getch(void)
{
    return _ReadKey();
}

int getche(void)
{
    int c;

    c = _ReadKey();
    _WriteChar(c);
    return c;
}

int kbhit(void)
{
    return _KeyPressed();
}

int putch(int c)
{
    _WriteChar(c);
    return c;
}
