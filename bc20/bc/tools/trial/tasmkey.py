"""the order of publics in an object that TASM 2.x wrote: the place of the name in its hash table"""
import sys
def key(n):
    h=0
    for c in n.upper().encode(): h=((h<<5|h>>11)&0xFFFF)^c
    return (h*2&0x3FFF)//2
if __name__=='__main__':
    for n in sorted(sys.argv[1:],key=key): print('%5d %s'%(key(n),n))
