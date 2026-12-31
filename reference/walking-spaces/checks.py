# Answer sheet: where each villager loop is at five moments, at 0.36 cells a second on a 5 by 5 tile.
import json,math
D=json.load(open('tile_walks.json'));O={}
for k,r in D.items():
    O[k]=[]
    for l in r['loops']:
        legs=[(a,b,math.hypot(b[0]-a[0],b[1]-a[1])*5/.36,b[3]) for a,b in zip(l,l[1:]+l[:1])];T=sum(g[2]+g[3] for g in legs);c=[]
        for f in(.07,.29,.51,.73,.93):
            t=T*f
            for a,b,w,p in legs:
                if t<w:q=t/w;c.append([round(T*f,4)]+[round(a[i]+(b[i]-a[i])*q,5) for i in range(3)]+[1]);break
                t-=w
                if t<p:c.append([round(T*f,4),b[0],b[1],b[2],0]);break
                t-=p
        assert len(c)==5;O[k].append({'period':round(T,4),'at':c})
open('tile_walks_checks.json','w').write('{\n'+',\n'.join(json.dumps(k)+':'+json.dumps(v,separators=(',',':')) for k,v in O.items())+'\n}\n')
hs=[p[2] for r in D.values() for l in r['loops'] for p in l];print(len(O),max(hs),sum('shore' in r for r in D.values()))
