from test import exe,R,subprocess
from itertools import combinations
# Check the dominance reduction with repeated coordinates.
n=21; W=100; B=n*W+1
lines=[f'{2*n*n+1} {3*n*n} {n+n*(n+1)**2}']
for i in range(n*n):
    lines+= [f'{i} {i+1} 2',f'{i} {n*n+1+i} 1',f'{n*n+1+i} {i+1} 1']
pts=[];want=[]
for i in range(n):
    x,y,w=R.randrange(n),R.randrange(n),R.randrange(W+1)
    pts.append((x,y,w))
    lines.append(f'U {3*(x*n+i)+2} {1+B*(n-y)+w}')
    for a in range(-1,n):
        for b in range(-1,n):
            lines.append(f'Q 0 {(a+1)*n} {B*(n-1-b)+W}')
            want.append(sum(z for u,v,z in pts if u<=a and v<=b))
out=subprocess.check_output([exe],input=('\n'.join(lines)+'\n').encode()).splitlines()
assert [int(line.split()[-1])%B for line in out]==want
print(len(out),'dominance queries OK')
# Independently enumerate sets of failed physical edges on a triangle chain.
for n in range(1,7):
    a=[R.randrange(1,8) for _ in range(n)]
    L=sum(a)+1
    for k in range(n+1):
        hist={}
        for f in combinations(range(3*n),k):
            if any(3*i in f and (3*i+1 in f or 3*i+2 in f) for i in range(n)):continue
            s=sum(L+a[i] for i in range(n) if 3*i in f)
            hist[s]=hist.get(s,0)+1
        for t in range(L):
            assert hist.get(k*L+t,0)==sum(sum(z)==t for z in combinations(a,k))
print('fixed-cardinality extraction OK')
