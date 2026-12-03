M=2**64; MULT=6364136223846793005; INC0=1442695040888963407
def out(s):
    xs=(((s>>18)^s)>>27)&0xFFFFFFFF; r=s>>59
    return ((xs>>r)|(xs<<((-r)&31)))&0xFFFFFFFF
class P:
    def __init__(s,seed):
        s.inc=((INC0<<1)|1)%M; s.st=0; s.r(); s.st=(s.st+seed)%M; s.r()
    def r(s):
        o=s.st; s.st=(o*MULT+s.inc)%M; return out(o)
p=P(12345); print([p.r() for _ in range(4)])
def signed(x): return x-M if x>=2**63 else x
p=P(12345); print("state after seed", signed(p.st))
inc=P(0).inc
# want s2 with out(s2)=0xFFFFFFFF: rot=0 (bits59-63 =0), xorshift bits all 1
x=[0]*64
for i in range(58,26,-1):
    hi = x[i+18] if i+18<64 else 0
    x[i]=1^hi
base=sum(b<<i for i,b in enumerate(x))
inv=pow(MULT,-1,M)
for free in range(512):
    s2=base|free
    assert out(s2)==0xFFFFFFFF
    s1=((s2-inc)*inv)%M
    if out(s1)>>31:
        print("s1(signed)",signed(s1),"out1",hex(out(s1)),"out2",hex(out(s2))); break
