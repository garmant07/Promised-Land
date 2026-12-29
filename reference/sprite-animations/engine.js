// Animation engine. A piece is a list of blocks; each frame moves the whole piece, its blocks, or both.
const clamp=(x,a=0,b=1)=>Math.max(a,Math.min(b,x)),out=t=>1-(1-t)**3,back=t=>1+2.1*(t-1)**3+1.1*(t-1)**2,smooth=t=>t*t*(3-2*t);
const cache={};
const blocks=k=>{if(!cache[k]){REC=[];S[k]();cache[k]=REC}return cache[k]};
const key=b=>b.slice(0,6).map(x=>x.toFixed(1)).join()+b[6].join('')+(b[7]||0);
const rnd=n=>{const x=Math.sin(n*127.1+311.7)*43758.5453;return x-Math.floor(x)};
const BLOCKWISE=new Set(['build','grow','flow','lay','rise','swarm','scatter','unfurl','write','spin','part']);
const WOODY=new Set([E.wood,E.woodDark,E.woodDeep]);

// Work out, once per piece, which blocks are new, which are leaving, and when each one starts.
const plans={};
function plan(kind,k,old){
  const id=kind+k+'|'+(old||'');if(plans[id])return plans[id];
  const N=blocks(k),O=old&&old!=k?blocks(old):null;let list;
  if(old==k)list=N.map(b=>({b,s:0}));
  else if(!O)list=N.map(b=>({b,s:1}));
  else{ // s: 0 stays, 1 arrives, -1 leaves. Leaving blocks keep their place in the paint order.
    const have={},left={};O.forEach(b=>{const q=key(b);have[q]=(have[q]||0)+1});
    const isNew=N.map(b=>{const q=key(b);if(have[q]>0){have[q]--;left[q]=(left[q]||0)+1;return 0}return 1});
    const after={'':[]};let a='';for(const b of O){const q=key(b);if(left[q]>0){left[q]--;a=q;after[a]=after[a]||[]}else after[a].push(b)}
    list=after[''].map(b=>({b,s:-1}));N.forEach((b,i)=>{list.push({b,s:isNew[i]});const q=key(b);if(!isNew[i]&&after[q]){after[q].forEach(b=>list.push({b,s:-1}));after[q]=null}});
  }
  const A=list.filter(q=>q.s==1),M=(f,l=A)=>{const v=l.map(q=>f(q.b));return[Math.min(...v),Math.max(...v)]};
  if(A.length){
    const[z0,z1]=M(b=>b[2]),[u0,u1]=M(b=>b[0]),[v0,v1]=M(b=>b[1]),wide=u1-u0>=v1-v0;
    const firstCloth=kind=='write'?A.findIndex(q=>q.b[6]===gold||q.b[6][0]==E.goldDome):0;
    A.forEach((q,i)=>{const b=q.b,zn=(b[2]-z0)/(z1-z0||1),al=wide?(b[0]-u0)/(u1-u0||1):(b[1]-v0)/(v1-v0||1),h=rnd(Math.round(b[0]/22)*7+Math.round(b[1]/22)*13+Math.round(b[2]/40)*3);
      q.zn=zn;q.al=al;q.h=h;
      q.d={build:zn*.85+al*.15,rise:zn*.5+al*.2,grow:zn*.6+al*.4,flow:al*.9+zn*.1,lay:al*.85+zn*.15,part:Math.abs(al-.5)*2,swarm:h,scatter:h,spin:zn*.6}[kind]||0;
      if(kind=='write')q.gold=firstCloth>=0&&i>=firstCloth&&(b[6]===gold||b[6][0]==E.goldDome);
      q.low=zn<.25&&(kind=='swarm'||b[2]<14||kind=='scatter');if(q.low&&/swarm|scatter/.test(kind))q.d=0;
      if(kind=='unfurl'){q.pole=WOODY.has(b[6][0]);q.d=1-zn}});
    if(kind=='write'){const L=A.filter(q=>q.gold).sort((a,b)=>(a.b[0]-a.b[1])-(b.b[0]-b.b[1])||b.b[2]-a.b[2]);L.forEach((q,i)=>q.d=i/(L.length||1))}
  }
  const X=N.map(b=>[b[0]-b[1]-b[3]-b[4],b[0]-b[1]+b[3]+b[4],(b[0]+b[1])/2-b[2]-b[5]-(b[3]+b[4])/2-(b[7]||0),(b[0]+b[1]+b[3]+b[4])/2-b[2]]);
  const box4=[Math.min(...X.map(x=>x[0])),Math.max(...X.map(x=>x[1])),Math.min(...X.map(x=>x[2])),Math.max(...X.map(x=>x[3]))];
  return plans[id]={list,box:box4,changed:A.length,gone:list.some(q=>q.s<0)};
}
// Paint one block at the origin's ground point. Same shape as box() in CodeSpriteArt.swift.
function face(g,c,p){g.fillStyle=c;g.beginPath();g.moveTo(p[0],p[1]);g.lineTo(p[2],p[3]);g.lineTo(p[4],p[5]);g.lineTo(p[6],p[7]);g.closePath();g.fill()}
function paint(g,u,v,z,a,b,h,c,pitch){
  const x=u-v,y=(u+v)/2-z,s=(a+b)/2,d=(a-b)/2,t=y-h;
  face(g,c[0],[x-a-b,t-d,x+a-b,t+s,x+a-b,y+s,x-a-b,y-d]);face(g,c[1],[x+a-b,t+s,x+a+b,t+d,x+a+b,y+d,x+a-b,y+s]);
  if(pitch>0){const q=t-pitch;face(g,c[1],[x+a-b,t+s,x+a,q+a/2,x+a+b,t+d,x+a+b,t+d]);face(g,c[2],[x-a-b,t-d,x-a,q-a/2,x+a,q+a/2,x+a-b,t+s])}
  else face(g,c[2],[x-a+b,t-s,x+a+b,t+d,x+a-b,t+s,x-a-b,t-d]);
}
function still(g,k){for(const b of blocks(k))paint(g,...b)}

// Draw piece k at time t (0 to 1). old: the piece it replaces in the same spot, if any.
function moving(g,k,t,old,kind=moveOf(k)){
  const up=!!old,falls=kind=='fall',bk=falls?'build':BLOCKWISE.has(kind)?kind:up?'build':'',P=plan(bk||'drop',k,old),B=P.box,cx=(B[0]+B[1])/2,wd=B[1]-B[0],ht=B[3]-B[2];
  const whole=!up,base=g.globalAlpha;g.save();
  const move=(x,y)=>g.translate(x,y),turn=(r,py=0)=>{g.translate(cx,py);g.rotate(r);g.translate(-cx,-py)},size=(x,y,py=B[3])=>{g.translate(cx,py);g.scale(x,y);g.translate(-cx,-py)};
  let e=out(t),fade=1;
  if(whole)switch(kind){
    case'drop':{const q=clamp(t/.55),n=clamp((t-.55)/.45),s=Math.sin(n*Math.PI)*(1-n);move(0,-(1-q*q)*46);size(1+s*.12,1-s*.16);fade=clamp(t*6);break}
    case'step':{const x=-(1-e)*wd*.8,j=1-t;move(x,x/2-Math.abs(Math.sin(t*Math.PI*3.5))*ht*.16*j);turn(Math.sin(t*Math.PI*7)*.05*j,B[3]);fade=clamp(t*5);break}
    case'fly':{const j=(1-smooth(t));move(-j*wd*1.3,-Math.pow(j,1.6)*ht*1.5+Math.sin(t*Math.PI)*12);turn(j*.35-Math.sin(t*16)*.05*j);size(1,1+Math.sin(t*34)*.12*j);fade=clamp(t*4);break}
    case'drift':{move(-(1-e)*wd*.7,Math.sin(t*7)*5*(1-t));fade=smooth(clamp(t*1.6));break}
    case'sail':{const x=-(1-e)*wd*.75;move(x,x/2+Math.sin(t*12)*3*(1-t));turn(Math.sin(t*13)*.07*(1-t),B[3]);fade=clamp(t*3);break}
    case'roll':{const x=-(1-e)*wd*.85;move(x,x/2-Math.abs(Math.sin(t*22))*6*(1-t));turn(Math.sin(t*22)*.035*(1-t),B[3]);fade=clamp(t*4);break}
    case'raise':{const q=back(clamp(t/.85));size(1+.22*(1-e),Math.max(.02,q));fade=clamp(t*5);break}
    case'glow':{const q=clamp(t/.3);move(0,-(1-q*q)*34);fade=clamp(t*7);break}
    case'shine':{move(0,-(1-e)*ht*.4);fade=smooth(clamp(t*2.2));break}
    case'ring':{const q=clamp(t/.32),n=clamp((t-.32)/.68);move(0,-(1-q*q)*40);turn(Math.sin(n*Math.PI*8)*.09*(1-n),B[3]);fade=clamp(t*7);break}
    case'leap':{const q=clamp(t/.8);move(-(1-q)*wd*.45,(1-q)*ht*.25-Math.sin(q*Math.PI)*ht*.75);turn(-(1-q)*.7+Math.sin(q*Math.PI)*.15);fade=clamp(t*6);break}
  }
  if(kind=='grow'){const s=Math.sin(t*Math.PI*3)*.07*t*(1-t)*2.4;g.transform(1,0,-s,1,0,0)}
  if(falls&&t<.4)move(Math.sin(t*90)*2.4,0);
  if(kind=='spin')move((1-e)*-50,0);
  const T0=falls?.5:P.gone?.12:0,T=clamp((t-T0)/(1-T0)),W={build:.34,rise:.55,grow:.5,flow:.4,lay:.34,part:.45,swarm:.5,scatter:.5,spin:.6,unfurl:.6}[bk]||.5;
  for(const q of P.list){
    let[u,v,z,a,b,h,c,p]=q.b,A=fade;
    if(kind=='leap'&&whole&&z<2&&h<7){A*=clamp((t-.74)*8);if(A<=0)continue} // the foam shows when it lands
    if(q.s<0){
      if(falls){const n=clamp((t-.12-.12*rnd(u+v*3+z))/.42);A*=1-smooth(clamp((n-.55)/.45));z=Math.max(0,z*(1-n*n));u+=(rnd(z+u)-.4)*26*n;v+=(rnd(z+v+9)-.4)*26*n}
      else{const n=clamp(t/.4);A*=1-smooth(n);z-=n*4}
      if(A<=0)continue;
    }else if(q.s>0&&bk){
      let r=clamp((T-q.d*(1-W))/W);
      if(bk=='unfurl'){r=q.pole?clamp(T/.4):clamp((T-.3-q.d*.2)/.5);if(r<=0)continue;const n=q.pole?out(r):back(r);if(q.pole){z*=n;h*=n}else{z+=h*(1-n);h*=n;}A*=clamp(r*5)}
      else if(bk=='write'){r=q.gold?clamp((T-.45-q.d*.45)/.1):clamp((T-q.zn*.25)/.2);if(r<=0)continue;A*=r;if(!q.gold)z+=(1-out(r))*20}
      else{
        if(r<=0)continue;const n=out(r);
        if(bk=='build'){z+=(1-back(r))*30;A*=clamp(r*5)}
        else if(bk=='lay'){z+=(1-back(r))*15;A*=clamp(r*3)}
        else if(bk=='flow'){const m=.35+.65*n;a*=m;b*=m;A*=clamp(r*2);z+=Math.sin((T-q.d*.6)*16)*2.2*(1-T)*r}
        else if(bk=='rise'){z*=n;h*=n;A*=clamp(r*4)}
        else if(bk=='part'){z*=n;h*=n;A*=clamp(r*4)}
        else if(bk=='grow'){const m=Math.max(0,back(r));a*=m;b*=m;h*=m;z*=out(clamp(T/.75));A*=clamp(r*5)}
        else if(q.low&&(bk=='swarm'||bk=='scatter')){z*=n;h*=n;A*=clamp(r*4)}
        else if(bk=='swarm'){const j=1-n;u-=j*110;v+=j*(q.h-.5)*90;z+=j*70+Math.sin(T*24+q.h*20)*9*j;A*=clamp(r*4)}
        else if(bk=='scatter'){z+=(1-n)*130;A*=clamp(r*3)}
        else if(bk=='spin'){const w=(1-n)*7,s=Math.sin(w),o=Math.cos(w),x=u*o-v*s;v=u*s+v*o;u=x;A*=clamp(r*3)}
      }
    }
    g.globalAlpha=base*clamp(A);paint(g,u,v,z,a,b,h,c,p);
  }
  g.restore();g.globalAlpha=base;extras(g,kind,t,B,up,falls,P);
}
// Small touches on top: dust, sparkles, light.
function extras(g,kind,t,B,up,falls,P){
  const cx=(B[0]+B[1])/2,wd=B[1]-B[0],y=B[3]-wd*.22,base=g.globalAlpha;
  const dust=(at,len,n=8)=>{const d=clamp((t-at)/len);if(d<=0||d>=1)return;for(let i=0;i<n;i++){const w=i/n*6.283+.4,r=wd*(.42+.2*out(d));g.globalAlpha=base*(1-d)*.8;const s=(5+rnd(i)*4)*(1-d*.5),x=cx+Math.cos(w)*r,q=y+Math.sin(w)*r*.5-Math.sin(d*Math.PI)*12*rnd(i+5);g.fillStyle='#E9D3AA';g.beginPath();g.moveTo(x,q-s/2);g.lineTo(x+s,q);g.lineTo(x,q+s/2);g.lineTo(x-s,q);g.closePath();g.fill()}};
  if(kind=='drop'&&!up)dust(.5,.5,6);
  if(kind=='build'&&P.changed)dust(up?.12:0,.45,up?6:9);
  if(kind=='rise'&&P.changed)dust(0,.6,10);
  if(falls)dust(.3,.55,14);
  if(kind=='leap'){const d=clamp((t-.68)/.32);if(d>0&&d<1)for(let i=0;i<9;i++){const w=i/9*6.283;g.globalAlpha=base*(1-d);g.fillStyle=E.waterShine;const x=cx+Math.cos(w)*wd*.5*(.6+d*.5),q=y+Math.sin(w)*wd*.22-Math.sin(d*Math.PI)*40;g.fillRect(x-4,q-4,8,8)}}
  if(kind=='glow'){const n=clamp((t-.25)/.75);if(n>0&&n<1){const f=Math.sin(Math.pow(n,.6)*Math.PI)*(1+.12*Math.sin(t*46)),r=Math.max(wd,70)*.95,gy=B[2]+(B[3]-B[2])*.3,q=g.createRadialGradient(cx,gy,0,cx,gy,r);q.addColorStop(0,'rgba(255,226,140,.85)');q.addColorStop(.4,'rgba(255,205,110,.35)');q.addColorStop(1,'rgba(255,205,110,0)');g.globalAlpha=base*clamp(f*.9);g.fillStyle=q;g.fillRect(cx-r,gy-r,r*2,r*2)}}
  if(kind=='shine'||kind=='scatter')for(let i=0;i<6;i++){const d=clamp((t-.2-i*.09)/.32);if(d<=0||d>=1)continue;const s=Math.sin(d*Math.PI)*(11+wd*.03),x=B[0]+wd*(.08+.84*rnd(i+2)),q=B[2]+(B[3]-B[2])*(.05+.7*rnd(i+8));g.globalAlpha=base*.95;g.fillStyle='#FFF6D6';g.beginPath();for(let j=0;j<8;j++){const w=j*Math.PI/4,r=j%2?s*.26:s;g.lineTo(x+Math.sin(w)*r,q-Math.cos(w)*r)}g.closePath();g.fill()}
  g.globalAlpha=base;
}
