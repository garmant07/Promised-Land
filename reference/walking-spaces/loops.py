# Turns the approved walking maps (walk.json) into closed walking loops for villagers.
import json,math,heapq,random
MAPS=json.load(open('walk.json'))
COAST='matthew mark luke john romans 1corinthians 2corinthians galatians ephesians philippians colossians 1thessalonians 2thessalonians 1timothy 2timothy titus philemon 1peter 2peter jonah'.split()
N=25
def grid(id,ring):
    m=MAPS[id];G={}
    for y in range(-ring,N+ring):
        for x in range(-ring,N+ring):
            if 0<=x<N and 0<=y<N:
                c=m[y*N+x]
                if c!='0':G[x,y]=(ord(c.lower())-97,c.isupper(),True)
            else:G[x,y]=(0,x>=N or y>=N,False)
    return G
def line(a,b):
    n=max(abs(a[0]-b[0]),abs(a[1]-b[1]))*8 or 1
    return [(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n) for i in range(n+1)]
def cells(p):
    e=1e-6
    return {(f(p[0]),g(p[1])) for f in (lambda v:math.floor(v+e),lambda v:math.ceil(v-e)) for g in (lambda v:math.floor(v+e),lambda v:math.ceil(v-e))}
def near(p):return (math.floor(p[0]+.5),math.floor(p[1]+.5))
def climb(G,pts):
    h=[G[near(p)][0] for p in pts];return sum(abs(a-b) for a,b in zip(h,h[1:]))
def clear(G,a,b):return all(c in G for p in line(a,b) for c in cells(p))
def route(G,a,b):
    D={a:0};F={};Q=[(0,a)];S=set()
    while Q:
        _,k=heapq.heappop(Q)
        if k in S:continue
        S.add(k)
        if k==b:break
        for u in(-1,0,1):
            for v in(-1,0,1):
                m=(k[0]+u,k[1]+v)
                if m==k or m not in G or m in S:continue
                if u and v and not((k[0]+u,k[1]) in G and (k[0],k[1]+v) in G):continue
                c=D[k]+math.hypot(u,v)+.8*abs(G[m][0]-G[k][0])+(0 if G[m][1] else .15)
                if c<D.get(m,1e9):D[m]=c;F[m]=k;heapq.heappush(Q,(c+math.hypot(m[0]-b[0],m[1]-b[1]),m))
    if b not in D:return None
    p=[b]
    while p[-1]!=a:p.append(F[p[-1]])
    p.reverse();o=[a];l=0
    while l<len(p)-1:
        m=min(len(p)-1,l+30)
        while m>l+1 and not(clear(G,p[l],p[m]) and climb(G,line(p[l],p[m]))<=climb(G,p[l:m+1])):m-=1
        o.append(p[m]);l=m
    return o
def fr(v):return round((v+.5)/N,4)
def walk(G,path):
    """Waypoints after the first, with a short slope wherever the ground changes height."""
    out=[]
    for a,b in zip(path,path[1:]):
        L=line(a,b);h=[G[near(p)][0] for p in L]
        for i in range(1,len(L)):
            if h[i]!=h[i-1]:
                for p,z in((L[max(0,i-3)],h[i-1]),(L[min(len(L)-1,i+2)],h[i])):
                    q=[fr(p[0]),fr(p[1]),z,0]
                    if out and out[-1][:2]==q[:2]:out[-1][2]=z
                    else:out.append(q)
        q=[fr(b[0]),fr(b[1]),h[-1],0]
        if out and out[-1][:2]==q[:2]:out[-1]=q
        else:out.append(q)
    return out
def comps(G):
    C={};n=0
    for k in G:
        if k in C:continue
        n+=1;q=[k];C[k]=n
        while q:
            x,y=q.pop()
            for m in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                if m in G and m not in C:C[m]=n;q.append(m)
    return C
def d(a,b):return math.hypot(a[0]-b[0],a[1]-b[1])
def make(id):
    R=random.Random('walk-'+id);G=grid(id,2);C=comps(G);main=C[-1,-1]
    S=[k for k in G if G[k][1] and G[k][2]]
    size={c:sum(C[k]==c for k in S) for c in set(C.values())};S=[k for k in S if C[k]==main or size[C[k]]>=25]
    if len(S)<60:S+=[k for k in G if not G[k][2] and G[k][1] and max(k)==N and min(k)>=0]
    used=[];loops=[[],[],[],[]]
    # Up to five stops each, spread out, taken in turns, and never on a spot another villager stops at.
    for turn_ in range(5):
        for st in loops:
            for gap in (2.75,2.3) if turn_>1 else (2.75,2.3,2,1.4):
                L=[k for k in S if all(d(k,u)>=gap for u in used) and (not st or C[k]==C[st[0]])]
                if L:break
            if not L:continue
            if not st:
                areas=sorted({C[k] for k in L},key=lambda a:-sum(C[k]==a for k in S)/(1+sum(C[o[0]]==a for o in loops if o)));L=[k for k in L if C[k]==areas[0]]
            c=R.sample(L,min(6,len(L)))
            k=c[0] if not st else min(c,key=lambda k:abs(d(k,st[-1])-9))
            st.append(k);used.append(k)
    assert min(map(len,loops))>=2,(id,loops)
    out=[]
    for st in loops:
        w=[]
        for a,b in zip(st,st[1:]+st[:1]):
            p=walk(G,route(G,a,b));p[-1][3]=round(R.uniform(2.5,8),1);w+=p
        out.append(w)
    r={'loops':out}
    if id in COAST:r['shore']=shore(id,loops,R)
    return r,G,loops,main
def turn(x,y,t):
    for _ in range(t):x,y=1-y,x
    return x,y
def shore(id,loops,R):
    """For each way the sea can lie: from the water's edge to two stops on the tile, and back to the water's edge."""
    G=grid(id,5);res=[]
    k0=0 if id!='jonah' else 1
    st=loops[k0]
    if route(G,(29,12),st[0]) is None:st=next(l for l in loops if route(G,(29,12),l[0]))
    for t in range(4):
        e=[(29,12),(12,29),(-5,12),(12,-5)][t]
        s=sorted(st,key=lambda k:len(route(G,e,k))+sum(d(a,b) for a,b in zip(route(G,e,k),route(G,e,k)[1:])))[:2]
        a=route(G,e,s[0]);b=route(G,s[0],s[1]);c=route(G,s[1],e)
        w=[[fr(e[0]),fr(e[1]),0,0]]
        for p in(a,b):
            q=walk(G,p);q[-1][3]=round(R.uniform(2.5,6),1);w+=q
        w+=walk(G,c);res.append(w)
    return res
if __name__=='__main__':
    data={};bad=0;stats=[]
    for id in MAPS:
        if id in('psalm1','library'):continue
        r,G,loops,main=make(id);data[id]=r
        for l in r['loops']:
            per=0
            for a,b in zip(l,l[1:]+l[:1]):
                per+=d([5*v for v in a[:2]],[5*v for v in b[:2]])/.4+b[3]
                for i in range(41):
                    x=(a[0]+(b[0]-a[0])*i/40)*N-.5;y=(a[1]+(b[1]-a[1])*i/40)*N-.5
                    if near((x,y)) not in G:bad+=1
                if b[3] and not G[near((b[0]*N-.5,b[1]*N-.5))][1]:bad+=1
            stats.append((per,len(l),id,sum(1 for p in l if p[3])))
        for l in r.get('shore',[]):
            H=grid(id,5)
            for a,b in zip(l,l[1:]):
                for i in range(41):
                    if near(((a[0]+(b[0]-a[0])*i/40)*N-.5,(a[1]+(b[1]-a[1])*i/40)*N-.5)) not in H:bad+=1
    s=sorted(stats);print('books',len(data),'loops',len(s),'off-map samples',bad,'seconds',s[0],s[len(s)//2],s[-1],'max points',max(p[1] for p in s),'min stops',min(p[3] for p in s))
    print({i:len({c for c in []}) for i in []} or '')
    print('fewest stops',[p[2] for p in s if p[3]<4])
    out='{\n'+',\n'.join(json.dumps(k)+':'+json.dumps(v,separators=(',',':')) for k,v in data.items())+'\n}\n'
    open('tile_walks.json','w').write(out);print(len(out))
