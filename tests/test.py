import random,subprocess,heapq,time,sys
from pathlib import Path
exe=Path(__file__).resolve().parents[1]/'build'/'noft.exe'
R=random.Random(1729)
def graph(n,mode):
    a=[];i=1
    while i<n:
        k=min(n-i,{'chain':2,'ring':n-1,'mix':R.randint(1,6),'star':2}[mode])
        p=i-1 if mode=='chain' else (0 if mode=='star' else R.randrange(i))
        v=[p]+list(range(i,i+k))
        if k>1:v.append(p)
        a.extend([[x,y,R.randint(1,9 if n<100 else 1000000)] for x,y in zip(v,v[1:])])
        i+=k
    perm=list(range(n));R.shuffle(perm);R.shuffle(a)
    return [[perm[x],perm[y],w] for x,y,w in a],perm
def check():
    lines=[];answers=[];updates=0
    for case in range(400):
        n=R.randint(1,26);a,_=graph(n,['mix','ring','chain','star'][case%4])
        g=[[] for _ in range(n)]
        lines.append(f'{n} {len(a)} 65')
        for i,(x,y,w) in enumerate(a):
            lines.append(f'{x} {y} {w}');g[x].append((y,i));g[y].append((x,i))
        def dist(skip):
            d=[10**30]*n;d[u]=0;h=[(0,u)]
            while h:
                z,x=heapq.heappop(h)
                if z!=d[x]:continue
                if x==v:return z
                for y,e in g[x]:
                    if e!=skip and (r:=z+a[e][2])<d[y]:
                        d[y]=r;heapq.heappush(h,(r,y))
        for j in range(65):
            if a and R.random()<.36:
                e=R.randrange(len(a));w=R.randint(1,12);a[e][2]=w
                lines.append(f'U {e} {w}');updates+=1
            else:
                u,v=R.randrange(n),R.randrange(n);t=R.choice([0,1,2,7,20])
                lines.append(f'Q {u} {v} {t}')
                d=dist(-1);z=[dist(e) for e in range(len(a))]
                loss=[x-d for x in z if x!=None and x>d+t]
                answers.append(f'{d} {z.count(None)} {len(loss)} {sum(loss)}')
    out=subprocess.check_output([exe],input=('\n'.join(lines)+'\n').encode()).decode().splitlines()
    assert len(out)==len(answers)
    for i,(x,y) in enumerate(zip(out,answers)):assert x==y,(i,x,y)
    print('400 cases',updates,'updates',len(out),'queries OK')
if __name__=="__main__":check()
