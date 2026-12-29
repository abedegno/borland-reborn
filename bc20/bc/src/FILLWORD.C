/* target: seg052 */
/* opts: -mm -p -Y -O -Z -d -y */
/* fills memory with words */
#pragma inline

void fillWords(void far *to, int value, int count)
{
    asm les di, to
    asm mov cx, count
    asm mov ax, value
    asm cld
    asm rep stosw
}
