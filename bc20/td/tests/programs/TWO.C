/* two modules: TWO.C and MORE.C */
extern int more(int n);
int here(int n) { return n + 1; }
int main(void)
{
	int i, n = 0;
	for (i = 0; i < 5; i++) n = here(n);
	for (i = 0; i < 7; i++) n = more(n);
	return 0;
}
