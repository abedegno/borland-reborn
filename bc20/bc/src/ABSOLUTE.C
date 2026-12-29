/* target: seg063 */
/* opts: -mm -p -Y -O -Z -d -y */
int absolute(int value)
{
    return value < 0 ? -value : value;
}
