import sys,time,subprocess
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tests'))
from test import graph,R,exe
def bench():
    for mode in ['chain','ring','mix','star']:
        n=100001;a,p=graph(n,mode);q=50000
        s=[f'{n} {len(a)} {q}']+['%d %d %d'%tuple(e) for e in a]
        for i in range(q):
            if i%3==0:s.append(f'U {R.randrange(len(a))} {R.randint(1,1000000)}')
            else:s.append(f'Q {p[R.randrange(n//4)]} {p[R.randrange(3*n//4,n)]} {R.randrange(1000000)}')
        data=('\n'.join(s)+'\n').encode();times=[]
        for _ in range(3):
            start=time.perf_counter();out=subprocess.check_output([exe],input=data)
            times.append(round(time.perf_counter()-start,3));assert len(out.splitlines())==33333
        print(mode,times,flush=True)
bench()
