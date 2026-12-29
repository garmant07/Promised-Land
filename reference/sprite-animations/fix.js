const fs=require('fs');const {X,scenes}=require('./load.js');const {plan,MOVES,moveOf,blocks,moving,S,ONE}=X;
class G{constructor(){this.m=[1,0,0,1,0,0];this.globalAlpha=1;this.st=[];this.out=[];this.p=[]}
save(){this.st.push([this.m.slice(),this.globalAlpha])}restore(){[this.m,this.globalAlpha]=this.st.pop()}
transform(a,b,c,d,e,f){const[A,B,C,D,E,F]=this.m;this.m=[A*a+C*b,B*a+D*b,A*c+C*d,B*c+D*d,A*e+C*f+E,B*e+D*f+F]}
translate(x,y){this.transform(1,0,0,1,x,y)}scale(x,y){this.transform(x,0,0,y,0,0)}rotate(r){const c=Math.cos(r),s=Math.sin(r);this.transform(c,s,-s,c,0,0)}
pt(x,y){const m=this.m;return[m[0]*x+m[2]*y+m[4],m[1]*x+m[3]*y+m[5]]}
beginPath(){this.p=[]}moveTo(x,y){this.p.push(this.pt(x,y))}lineTo(x,y){this.p.push(this.pt(x,y))}closePath(){}
fill(){this.out.push({c:this.fillStyle,a:this.globalAlpha,p:this.p})}
createRadialGradient(x,y,a,b,c,r){return{glow:[x,y,r],addColorStop(){}}}
fillRect(x,y,w,h){if(this.fillStyle.glow){const g=this.fillStyle.glow;this.out.push({c:'glow',a:this.globalAlpha,p:[this.pt(g[0],g[1]),this.pt(g[0]+g[2],g[1])]})}else this.out.push({c:this.fillStyle,a:this.globalAlpha,p:[this.pt(x,y),this.pt(x+w,y),this.pt(x+w,y+h),this.pt(x,y+h)]})}}
// If app_blocks.json is here, use the app's own blocks instead of the mockup's copy of the art.
const own=process.argv[2]+'/app_blocks.json';
const app=n=>'code_'+n.replace(/([A-Z])/g,'_$1').replace(/(\d+)/g,'_$1').toLowerCase();
if(fs.existsSync(own)){const B=JSON.parse(fs.readFileSync(own));let miss=[];for(const s of scenes)for(const e of s.ev){const L=B[app(e[2])];if(!L){miss.push(e[2]);continue}S[e[2]]=()=>L.forEach(b=>box(...b))}if(miss.length)throw Error('no blocks for '+miss);console.log('using app_blocks.json')}
const frame=(k,t,old)=>{const g=new G;moving(g,k,t,old);return g.out};
const r=(x,n=3)=>{const v=+x.toFixed(n);return v===0?0:v};
const lum=c=>c=='glow'?0:[1,3,5].reduce((s,i)=>s+parseInt(c.slice(i,i+2),16),0)/765;
const names=new Set,pairs=new Map;
for(const s of scenes){const l={};for(const e of s.ev){const o=l[e[1]];l[e[1]]=e;names.add(e[2]);pairs.set(e[2]+'|'+(o?o[2]:''),[e[2],o?o[2]:null])}}
const T=[.15,.5,.85],all=[];let bad=0;
for(const[k,o]of pairs.values()){const row=[app(k),o&&app(o)];for(const t of T){const f=frame(k,t,o),n=f.length;let x=0,y=0,a=0,w=0,c=0;f.forEach((q,i)=>{const z=(i+1)/n;for(const p of q.p){x+=p[0];y+=p[1];w+=z*q.a*(p[0]+p[1])}a+=q.a;c+=z*lum(q.c)});const v=[n,r(x,2),r(y,2),r(a),r(w,2),r(c)];if(v.some(q=>!isFinite(q)))bad++;row.push(v)}all.push(row)}
// detailed frames: smallest arriving piece for each move, smallest growing pair for stacked kinds, all one-offs
const pick=[];for(const m in MOVES){const c=[...pairs.values()].filter(q=>moveOf(q[0])==m);const n=q=>blocks(q[0]).length;const a=c.filter(q=>!q[1]&&n(q)>4).sort((x,y)=>n(x)-n(y))[0]||c.filter(q=>!q[1])[0];if(a)pick.push(a);const u=c.filter(q=>q[1]&&q[1]!=q[0]&&plan('build',q[0],q[1]).list.some(z=>z.s<0)).sort((x,y)=>n(x)-n(y))[0];if(u)pick.push(u);const s=c.find(q=>q[1]==q[0]);if(s)pick.push(s)}
for(const k in ONE){const q=[...pairs.values()].find(q=>q[0]==k);if(q&&!pick.includes(q)&&blocks(k).length<140)pick.push(q)}
const frames=pick.map(([k,o])=>({sprite:app(k),old:o&&app(o),move:moveOf(k),at:[.1,.3,.5,.7,.9].map(t=>({t,shapes:frame(k,t,o).map(q=>[q.c,r(q.a),...q.p.flat().map(v=>r(v,2))])}))}));
const out={note:'Made by running engine.js. Origin is the ground point, y down, sprite canvas pixels.',moves:Object.fromEntries([...names].sort().map(n=>[app(n),moveOf(n)])),ms:Object.fromEntries(Object.entries(MOVES).map(([k,v])=>[k,v.ms])),
 checksTimes:T,checks:all,frames};
fs.mkdirSync('out',{recursive:true});fs.writeFileSync('out/sprite_animations.json',JSON.stringify(out));
console.log(names.size,all.length,'bad',bad,pick.length,new Set(pick.map(q=>moveOf(q[0]))).size,fs.statSync('out/sprite_animations.json').size);
fs.writeFileSync('out/names.txt',[...names].map(app).join('\n'));
console.log(pick.map(q=>q.join('<')+':'+blocks(q[0]).length).join(' '));
console.log('same sprite bigger',[...pairs.values()].filter(q=>q[0]==q[1]).length);
