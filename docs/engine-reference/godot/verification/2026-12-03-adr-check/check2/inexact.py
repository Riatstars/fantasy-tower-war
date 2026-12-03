import math
from decimal import Decimal
bad=[]
for k in range(1,6001):
    s='%.2f'%(k/100)
    x=float(s); p=x*60
    exact=Decimal(s)*60
    if Decimal(p)!=exact and exact==exact.to_integral_value():
        bad.append((s,repr(p),math.ceil(p),round(p),int(exact)))
print(len(bad)); print(bad[:30])
print([b for b in bad if b[2]!=b[4]][:15])
print([b for b in bad if b[2]==b[4]+1][:5], len([b for b in bad if b[2]==b[4]+1]))
