/* target: seg063 */
/* opts: -mm -p -Y -O -Z -d -y */
/* ABSOLUTE.C: a number without its sign */
int absolute(int value)
{
	return value < 0 ? -value : value;
}
