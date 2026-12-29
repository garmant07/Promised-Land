
// Every approved sprite drawing, copied from the reference mockups. box() records blocks instead of painting them, so the page can animate each block.
let REC=[];
function box(u,v,z,a,b,h,c,pitch=0){REC.push([u,v,z,a,b,h,c,pitch])}
const E={wallLeft:'#F4D6AA',wallRight:'#E8C192',wallTop:'#F9E4C0',window:'#9C6E4E',roofLight:'#E39A7E',roofDark:'#C97A60',dome:'#BFA9DA',domeShine:'#D7C9EC',domeShade:'#A690C4',goldDome:'#F0C88C',goldShine:'#F8DFB2',goldShade:'#DDAA6E',leaf:'#A9B47C',leafShade:'#97A26B',bush:'#B3BE88',woodLight:'#C99466',wood:'#C08A5C',woodDark:'#A06A44',woodDeep:'#8A5A38',stone:'#E9D3AA',stoneShade:'#D9BD8E',water:'#B9D3DA',waterShine:'#D5E6EA',sea:'#BFD9DE',foam:'#F5F1E6',cloth:'#F1E6D7',clothShade:'#E2D3BF',clayL:'#EDC3A4',clayR:'#DDA987',clayT:'#F5D5BC'};
const leaf=[E.leaf,E.leafShade,E.bush],wood=[E.wood,E.woodDark,E.woodLight],rock=[E.stone,E.stoneShade,E.wallTop],gold=[E.goldDome,E.goldShade,E.goldShine],clay=[E.roofLight,E.roofDark,E.goldDome],linen=[E.cloth,E.clothShade,E.foam],wall=[E.wallLeft,E.wallRight,E.wallTop],dark=[E.woodDark,E.woodDeep,E.wood],hole=[E.woodDeep,E.woodDark,E.wood],water=[E.water,E.sea,E.waterShine],red=[E.clayL,E.clayR,E.clayT],grape=[E.dome,E.domeShade,E.domeShine];
let G,BB;
function flatHouse(x,y,z,a,b,h,door=1){
  box(x,y,z,a,b,h,wall);
  if(door)box(x-a*.25,y+b,z,6,1,Math.min(30,h*.6),hole);
  box(x+a*.45,y+b,z+h*.55,4,1,10,hole);box(x+a,y,z+h*.5,1,5,12,hole);
  box(x,y,z+h,a+3,b+3,7,clay);box(x,y,z+h+5,a-2,b-2,2,rock);
}
// Stone faces with a few darker blocks picked out on the two visible sides.
function bricks(x,y,z,a,b,h,rows,n){
  box(x,y,z,a,b,h,wall);const rh=h/rows,su=a/n,sv=b/n;
  for(let r=0;r<rows;r++)for(let i=0;i<n;i++)if((r*2+i)%3==0){
    box(x-a+su+i*2*su,y+b,z+r*rh,su-1,.6,rh-1.5,rock);box(x+a,y-b+sv+i*2*sv,z+r*rh,.6,sv-1,rh-1.5,rock)}
}
// A coursed wall whose top steps down along its length. hs: height in rows for each block.
function rising(x,y,z,t,s,rh,along,hs){
  const n=hs.length;hs.forEach((rows,i)=>{const o=(i-(n-1)/2)*2*s;for(let r=0;r<rows;r++){const c=(r*2+i)%3?wall:rock;
    along=='u'?box(x+o,y,z+r*rh,s-.4,t,rh-.8,c):box(x,y+o,z+r*rh,t,s-.4,rh-.8,c)}});
}
function deer(x,y,z){
  for(const i of[-20,18])for(const j of[-8,8])box(x+i,y+j,z,3,3,36,dark);
  box(x-29,y,z+50,4,5,14,linen);box(x,y,z+34,27,13,26,wood);box(x-2,y+13,z+34,20,.6,8,linen);
  box(x+23,y,z+54,7,7,32,wood);box(x+31,y,z+80,14,8,15,wood);box(x+43,y,z+80,3,6,8,dark);
  for(const j of[-9,9]){box(x+22,y+j*1.2,z+90,3,5,5,wood);box(x+22,y+j*.7,z+95,2,2,36,dark);box(x+30,y+j*.7,z+108,7,2,4,dark);box(x+36,y+j*.7,z+112,2,2,12,dark);box(x+16,y+j*.7,z+119,6,2,4,dark);box(x+11,y+j*.7,z+123,2,2,9,dark)}
}
function horse(c,m){
  for(const i of[-36,34])for(const j of[-14,14]){box(i,j,0,7,7,10,dark);box(i,j,10,6,6,44,c)}
  box(-55,0,34,6,7,52,m);box(0,0,52,50,23,44,c);
  box(40,0,84,15,13,52,c);box(26,0,92,5,7,56,m);box(62,0,118,25,13,26,c);box(83,0,116,7,12,18,m);
  for(const j of[-8,8])box(42,j,142,4,4,13,c);box(64,13.5,130,3,.6,6,hole);
}
// A villager. up: arms raised in song.
function person(x,y,s,robe,sash,hair,up){
  const b=(i,j,z,a,c,h,f)=>box(x+i*s,y+j*s,z*s,a*s,c*s,h*s,f);
  up?(b(-15,0,46,3.5,3.5,26,robe),b(-15,0,72,3.5,3.5,6,red)):b(-13,0,20,3.5,5,28,robe);
  b(0,0,0,12,10,30,robe);b(0,0,30,10,8.5,5,sash);b(0,0,35,10,8.5,17,robe);
  b(0,0,52,7.5,7.5,15,red);b(-1,-1,67,8.5,8.5,6,hair);b(-7,-2,54,2,7,14,hair);
  if(up)b(3,7.6,55,2.4,.4,5,hole);
  up?(b(15,0,46,3.5,3.5,26,robe),b(15,0,72,3.5,3.5,6,red)):b(13,0,20,3.5,5,28,robe);
}
function sack(x,y,z){box(x,y,z,12,11,22,linen);box(x,y,z+22,6,6,4,wood);box(x,y,z+26,8,8,5,linen)}
function store(n){
  box(0,0,0,63,47,8,rock);box(0,-40,8,60,5,86,[E.woodDark,E.woodDark,E.wood]);bricks(-56,-4,8,5,40,86,4,3);
  if(n>1){for(const x of[-36,-10])sack(x,-14,8);box(26,-14,8,18,14,40,gold)}
  if(n>2){for(const x of[-36,-10,16])sack(x,-14,39);sack(16,-14,8)}
  if(n>1){for(const x of[-38,-12])sack(x,16,8)}
  if(n>2){sack(14,16,8);sack(-25,14,39);box(38,16,8,11,11,34,clay);box(38,16,42,7,7,6,clay)}
  bricks(57,0,8,5,45,86,4,4);
  for(const x of[-56,0])box(x,40,8,6,5,86,wall);
  box(0,40,82,62,6,12,wood);
  for(let i=0;i<6;i++)box(i*22-55,47,86,4,4,6,dark);
  box(0,0,94,68,53,9,clay);box(0,0,103,63,48,3,rock);
  for(const[x,y,a,b]of[[0,-48,68,4],[-64,0,4,45]])box(x,y,103,a,b,10,wall);
  if(n>2){box(-14,-6,106,30,22,7,gold);box(-14,-6,113,18,13,7,gold)}
  for(const[x,y,a,b]of[[64,0,4,45],[0,49,68,4]])box(x,y,103,a,b,10,wall);
}
function smallHouse(x,y,h,a=15){box(x,y,0,a,a,h,wall);box(x-4,y+a,0,4,.8,17,hole);box(x+a,y,h*.5,.8,4,9,hole);if(h>40)box(x+5,y+a,h*.6,3,.8,8,hole);box(x,y,h,a+2,a+2,5,clay);box(x,y,h+4,a-1,a-1,2,rock)}
function openCity(n){
  const L=[[-42,-42,58,2],[0,-42,44,3],[42,-42,34,2],[-42,0,40,1],[0,0,76,1],[42,0,30,2],[-42,42,30,3],[0,42,26,2],[42,42,22,3]].filter(q=>q[3]<=n).sort((a,b)=>a[0]+a[1]-b[0]-b[1]);
  for(const[x,y,h]of L){smallHouse(x,y,h,x||y?14:17);
    if(!x&&!y&&n>2){box(0,0,h+6,13,13,9,gold);box(0,0,h+15,10,10,8,gold);box(0,0,h+23,5,5,6,gold);box(0,0,h+29,1.5,1.5,12,wood)}}
}
const S={
  // --- already in the app ---
  grass(){for(const[u,v,h]of[[-45,5,54],[8,-32,82],[35,22,42]])box(u,v,0,10,10,h,leaf)},
  flowers(){for(const[u,v,h]of[[-45,5,54],[8,-32,82],[35,22,42]]){box(u,v,0,10,10,h,leaf);box(u,v,h,21,21,28,u==8?gold:clay)}},
  reeds(){for(const[u,v,h]of[[-45,5,112],[8,-32,140],[35,22,100]]){box(u,v,0,10,10,h,leaf);box(u,v,h,12,12,46,wood)}},
  pebbles(){box(-20,-18,0,42,40,36,rock);box(-16,46,0,28,28,20,rock);box(46,-6,0,28,32,25,rock)},
  bush(){box(-20,-18,0,42,40,90,leaf);box(-16,46,0,28,28,50,leaf);box(46,-6,0,28,32,63,leaf)},
  tree(){box(0,0,0,16,16,115,wood);box(0,0,98,55,55,70,leaf);box(0,0,168,35,35,47,leaf)},
  animal(){for(const x of[-32,32])for(const y of[-20,20])box(x,y,0,8,8,40,wood);box(0,0,36,51,34,62,linen);box(58,0,64,22,22,42,wood);box(56,23,89,9,7,14,linen)},
  jars(){for(const x of[-37,37]){const h=x<0?98:65;box(x,0,0,31,31,h,clay);box(x,0,h,17,17,16,clay);box(x,0,h+16,22,22,9,[E.roofLight,E.roofDark,E.woodDeep])}},
  lamp(){box(0,0,0,32,32,20,gold);box(0,0,20,12,12,86,wood);box(0,0,106,37,37,28,gold);box(0,0,134,22,22,39,clay);box(0,0,173,12,12,38,gold)},
  banner(){box(-44,0,0,7,7,196,wood);box(7,0,110,46,4,76,clay);box(42,0,110,8,5,76,gold)},
  field(){for(const y of[-42,0,42])box(0,y,0,56,14,38,gold)},
  harp(){box(0,0,0,81,21,27,wood);box(-70,0,27,9,10,171,gold);for(let i=0;i<8;i++){const x=i*18-52,h=156-i*15;box(x,0,27,2,2,h,linen);box(x,0,27+h,12,9,18,gold)}box(74,0,27,9,10,52,wood)},
  water(){box(0,0,0,63,49,14,water);box(-14,8,14,29,5,4,[E.water,E.sea,E.foam])},
  figTree(){
    box(-10,0,0,10,10,66,wood);box(14,4,0,8,8,58,wood);
    box(-22,-22,60,34,32,42,leaf);box(28,-16,54,30,32,38,leaf);box(-2,0,96,34,32,34,leaf);box(-8,28,50,38,26,42,leaf);
    for(const[x,z]of[[-34,60],[-10,72],[16,58]])box(x,55,z,6,3,12,grape);
    for(const[y,z]of[[-30,62],[0,70]])box(59,y,z,3,6,12,grape);box(10,33,104,6,3,12,grape);
  },
  sycamoreFig(){
    box(0,0,0,19,18,12,wood);box(0,0,12,14,13,82,wood);box(-26,6,66,9,8,26,wood);box(28,4,62,9,8,30,wood);
    box(0,0,90,64,60,32,leaf);box(-6,-8,122,48,44,28,leaf);box(4,0,150,26,26,18,leaf);
    for(const[x,z]of[[-46,98],[-20,106],[8,95],[36,104]])box(x,61,z,7,3,12,clay);
    for(const[y,z]of[[-34,100],[-4,94],[28,104]])box(65,y,z,3,7,12,clay);
    for(const[x,z]of[[-30,130],[16,128]])box(x,37,z,6,3,11,clay);
  },
  harbourWater(){
    box(0,2,0,89,34,5,water);box(0,-34,0,89,4,11,rock);
    for(const[x,y,l]of[[-66,-14,12],[-30,14,16],[4,-16,10],[40,20,16],[66,-8,12],[-70,24,9],[8,28,9]])box(x,y,5,l,1.6,.8,[E.foam,E.foam,E.foam]);
  },
  dock(){
    for(const y of[-70,-24,22,68])for(const x of[-17,17])box(x,y,0,4,4,18,dark);
    for(let i=0;i<9;i++)box(0,-76+i*19,18,24,8.6,7,i%2?wood:[E.wood,E.woodDark,E.goldDome]);
    for(const y of[-24,68])box(19,y,25,4,4,22,wood);
    box(-8,-52,25,11,11,17,gold);box(8,-62,25,8,8,24,clay);
  },
  vine(){
    for(const x of[-48,0,48])box(x,-24,0,5,5,88,wood);
    box(-26,0,0,8,8,88,wood);
    for(const x of[-48,0,48])box(x,24,0,5,5,88,wood);
    for(const y of[-24,24])box(0,y,88,62,5,7,wood);
    for(const x of[-44,-22,0,22,44])box(x,29,66,7,6,22,grape);
    for(const y of[-14,10])box(58,y,66,6,7,22,grape);
    box(0,0,95,62,36,14,leaf);box(-26,-6,109,26,22,12,leaf);box(28,6,109,24,22,10,leaf);
  },
  oliveTree(){
    box(0,0,0,22,20,12,wood);box(-7,3,12,13,12,40,wood);box(9,-3,12,10,10,56,wood);
    box(-24,8,46,14,10,26,wood);box(24,-6,56,13,10,20,wood);
    box(26,-26,78,36,32,40,leaf);box(-28,-20,86,36,34,48,leaf);box(0,-10,124,38,34,34,leaf);
    box(26,24,68,34,32,38,leaf);box(-26,30,66,34,30,44,leaf);box(0,14,108,30,28,24,leaf);
    for(const[x,z]of[[-48,82],[-30,74],[-12,90]])box(x,61,z,4.5,2,9,hole);
    for(const[x,z]of[[8,78],[26,90],[46,76]])box(x,57,z,4.5,2,9,hole);
    for(const[y,z]of[[4,82],[26,92],[42,76]])box(61,y,z,2,4.5,9,hole);
    for(const[x,z]of[[-16,114],[10,118]])box(x,43,z,4.5,2,9,hole);
  },
  grainSacks(){sack(-26,-16,0);sack(4,-20,0);sack(32,-14,0);sack(-12,-18,31);sack(18,-16,31);sack(-14,16,0);sack(18,18,0);
    box(-44,30,0,17,17,16,wood);box(-44,30,16,14,14,7,gold);box(-44,30,23,7,7,5,gold)},
  redHorse(){horse(clay,hole)}
};
// ---------- batch 6 helpers ----------
const lit=[E.goldDome,E.goldShade,E.goldShine],flat=c=>[c,c,c];
function lakeBody(along){
  const b=(x,y,z,a,c,h,f)=>along=='u'?box(x,y,z,a,c,h,f):box(y,x,z,c,a,h,f);
  b(0,-31,0,80,5,3,rock);b(0,2,0,80,30,4,water);
  for(const[x,l]of[[-58,18],[-8,14],[46,22]])b(x,-26,3,l,3,2,rock);
  for(const[x,y,l]of[[-62,-10,11],[-28,6,14],[6,-12,10],[34,10,15],[62,-6,10],[-60,22,9],[4,24,11],[58,25,8]])b(x,y,4,l,1.4,.7,flat(E.foam));
}
function hull(){
  box(0,0,0,48,15,7,dark);box(0,0,7,58,20,11,wood);box(0,0,18,64,24,6,gold);box(0,0,24,57,17,.5,dark);
  box(-60,0,24,6,16,12,wood);
}
function bow(){box(60,0,24,7,13,12,wood);box(66,0,34,4,5,18,gold)}
function boat(sail){
  hull();for(const x of[-34,4])box(x,0,24.5,6,17,5,wood);
  if(sail){box(-14,0,24,3.5,3.5,136,wood);box(-14,3,60,34,2,78,linen);box(-14,5.3,84,34,.4,16,gold);box(-14,3,138,38,4,6,wood)}
  else{for(const[x,y,c]of[[-20,-6,water],[-14,6,linen],[-22,8,water],[-10,-7,linen]])box(x,y,24.5,6,4,6,c)}
  for(const[x,y,c]of[[24,-7,water],[30,5,linen],[38,-4,water],[22,7,water]])box(x,y,24.5,7,4,5,c);
  box(10,25,14,40,1.6,3,woodL);box(54,25,11,9,1.6,9,woodL);bow();
}
const woodL=[E.woodLight,E.wood,E.goldDome];
function thatch(x,y,z,a,b,p){box(x,y,z,a,b,5,gold,p);for(let i=1;i<4;i++){const t=i/4;box(x,y+b*(1-t)+.5,z+5+p*t-1,a,.8,1.6,flat(E.goldShade))}}
function net(x0,x1,y,z0,z1){
  for(let x=x0;x<=x1+.1;x+=(x1-x0)/8)box(x,y,z0,.9,.6,z1-z0,flat(E.foam));
  for(let z=z0;z<=z1;z+=(z1-z0)/5)box((x0+x1)/2,y,z,(x1-x0)/2,.6,1.6,flat(E.cloth));
}
function steps(x,y,n,w,dx,rise){for(let i=0;i<n;i++)box(x+i*dx,y,0,Math.abs(dx)/2,w,(i+1)*rise,rock)}
function win(x,y,z,a,h,c=hole){box(x,y,z,a,.8,h,c)}
function winR(x,y,z,b,h,c=hole){box(x,y,z,.8,b,h,c)}
function homes(n){
  box(-26,-26,0,33,31,14,rock);flatHouse(-26,-26,14,26,24,56);
  if(n>2){flatHouse(-32,-32,81,15,14,30,0)}
  if(n>1){flatHouse(36,-32,0,20,20,58);box(6,-6,0,8,8,14,rock);box(8,4,0,8,6,7,rock)}
  if(n>2){flatHouse(-40,34,0,20,19,50);box(-4,30,0,9,9,16,clay);box(-4,30,16,5,5,6,clay);
    flatHouse(38,30,0,20,19,44);for(const x of[24,54])box(x,64,0,2,2,30,wood);box(39,57,30,19,9,3,clay);box(39,57,33,15,6,1,linen)}
}
function hut(n){
  box(-4,-8,0,54,44,8,rock);
  if(n>1){box(-40,-26,8,18,22,84,wall);winR(-21,-26,66,5,12,lit);box(-40,-26,92,21,25,6,clay);box(-40,-26,97,17,21,2,rock)}
  box(4,-12,8,38,30,50,wall);win(-10,18.6,8,8,32);win(20,18.6,28,6,12,n>1?lit:hole);winR(42.6,-12,30,7,13,n>1?lit:hole);
  thatch(4,-12,58,44,36,30);
  if(n>1){
    box(-46,14,8,9,9,16,clay);box(-46,14,24,5,5,5,clay);
    for(const x of[-26,40])box(x,46,8,3,3,40,wood);box(7,34,48,38,15,4,wood);box(7,34,52,36,13,3,gold);
    box(54,14,8,2,2,40,wood);box(54,14,48,6,6,10,lit);
  }
}
function lowWall(x,y,len,along,h=20){const n=Math.round(len/11);for(let i=0;i<n;i++){const o=(i-(n-1)/2)*2*len/n;along=='u'?box(x+o,y,0,len/n-.4,5,h,i%3?wall:rock):box(x,y+o,0,5,len/n-.4,h,i%3?wall:rock)}}
function innHouse(n){
  const w=n>1?lit:hole;
  box(0,-2,0,66,56,5,rock);
  box(4,-32,5,54,22,60,wall);for(const x of[-18,8,40])win(x,-9.4,32,5,14,w);win(22,-9.4,5,8,30);winR(58.6,-32,32,6,14,w);
  box(4,-32,65,57,25,7,clay);box(4,-32,70,52,20,2,rock);
  if(n>1){box(-10,-34,72,38,17,46,wall);for(const x of[-34,-10,14])win(x,-16.4,88,5,15,lit);winR(28.6,-34,88,5,15,lit);
    box(-10,-34,118,42,21,7,clay);box(-10,-34,124,37,16,2,rock);
    for(const x of[-46,-10,26])box(x,-13,72,2,2,16,wood);box(-10,-13,86,38,2,3,wood)}
  box(-44,18,5,18,30,46,wall);winR(-25.4,20,5,8,28);win(-44,48.6,24,5,12,w);box(-44,18,51,21,33,7,clay);box(-44,18,56,17,28,2,rock);
  box(10,14,5,11,11,15,rock);box(10,14,20,8,8,.6,water);
  lowWall(58,20,32,'v',22);lowWall(-10,50,14,'u',22);lowWall(47,50,14,'u',22);
  if(n>1){for(const x of[8,29])box(x,50,0,4,4,62,wood);box(18.5,50,62,17,6,6,clay);box(18.5,51,46,5,4,10,lit);box(18.5,51,56,1.5,1.5,6,wood)}
}
function garland(x,y,z,w,n){for(let i=0;i<n;i++){const t=i/(n-1);box(x-w+2*w*t,y,z-Math.sin(t*Math.PI)*9,3.4,1.4,7,[clay,gold,linen,grape][i%4])}}
function cana(n){
  if(n>1){flatHouse(40,-38,0,20,19,72)}
  flatHouse(-10,-24,0,34,28,60);
  if(n>2){box(-14,-28,67,24,19,34,wall);win(-22,-8.4,76,5,14,lit);win(-2,-8.4,76,5,14,lit);winR(10.6,-28,76,5,14,lit);box(-14,-28,101,27,22,6,clay);
    for(const x of[-34,6])for(const y of[-44,-12])box(x,y,107,2,2,30,wood);box(-14,-28,137,27,22,7,leaf);for(const x of[-32,-14,4])box(x,-5,127,5,3,11,grape)}
  garland(-10,5.5,54,32,11);
  if(n>1){flatHouse(-46,28,0,18,20,52)}
  for(const[x,y]of[[-10,14],[40,14],[-10,54]])box(x,y,0,2.5,2.5,62,wood);
  box(15,34,0,22,18,1.5,clay);box(15,34,1.5,17,13,.6,gold);
  box(40,54,0,2.5,2.5,62,wood);
  for(let i=0;i<5;i++)box(-9+i*12,34,62,6,23,4,i%2?linen:clay);
  garland(15,57.5,58,25,8);
}
function vines(n){
  for(const y of[-42,0,42]){
    box(0,y,0,62,8,5,[E.woodLight,E.wood,E.woodLight]);
    for(const x of[-56,-19,19,56])box(x,y,5,2.6,2.6,54,wood);
    for(const z of[28,46])box(0,y,z,58,1,1.6,wood);
    for(const[x,h]of[[-38,0],[0,6],[38,2]]){box(x,y,5,3,3,24,dark);
      if(n>1){box(x,y,26,17.5,8,30+h,leaf);box(x-4,y,56+h,10,6,7,leaf);for(const[i,z]of[[-10,28],[1,36],[11,27]]){box(x+i,y+9,z,4,2,10,grape);box(x+i,y+9,z-4,2,1.5,4,grape)}}
      else{box(x,y,26,9,6,14,leaf);box(x+5,y,40,6,4,8,leaf)}}
  }
}
function disc(x,y,z,r,t,c){const k=9;for(let i=0;i<k;i++){const m=(i+.5)/k*2-1,w=Math.sqrt(1-m*m)*r;box(x,y,z+i*2*r/k,w,t,2*r/k+.3,c)}}
const flatTop=[E.stoneShade,E.woodLight,E.stoneShade];
function tomb(n){
  box(0,-8,0,66,50,8,rock);
  box(-4,-16,8,56,36,66,rock);box(-14,-22,74,42,28,24,rock);box(-20,-28,98,26,18,14,rock);
  box(44,-14,8,16,30,38,rock);box(-54,-6,8,10,30,30,rock);
  for(const[x,y,z,a,b,h]of[[-24,-28,112,18,12,8],[20,-20,74,12,16,12],[44,-20,46,12,16,10]])box(x,y,z,a,b,h,leaf);
  for(const[x,z,a,h]of[[-40,40,3,34],[-34,52,2.5,22],[32,48,3,26]])box(x,20.6,z,a,1,h,leaf);
  box(-8,20.5,8,20,.8,48,wall);box(-8,21,8,14,.8,40,n>1?lit:hole);
  if(n>1){box(-8,21.6,8,14,.5,7,flat(E.foam));box(-8,21.6,15,6,.5,4,linen)}
  box(8,28,8,50,6,3,wall);
  disc(n>1?34:-8,28,11,22,4,flatTop);
  box(-46,34,8,9,6,14,leaf);box(-46,34,22,4,4,6,clay);box(-30,36,8,5,4,10,leaf);box(-30,36,18,4,3,5,gold);
}
function upper(n){
  const w=n>1?lit:hole;
  if(n>3){flatHouse(-8,-60,0,15,14,74);flatHouse(-60,-8,0,14,15,62)}
  if(n>2){flatHouse(38,-46,0,17,17,56);flatHouse(-46,38,0,17,17,50)}
  box(-12,-14,0,34,30,58,wall);win(-26,16.6,0,7,32);win(4,16.6,30,5,12,w);winR(22.6,-22,30,6,13,w);
  box(-12,-14,58,38,34,7,clay);box(-12,-14,64,34,30,2,rock);
  box(-18,-20,66,26,22,46,wall);for(const x of[-32,-18,-4])win(x,2.6,78,4.5,22,w);for(const y of[-30,-12])winR(8.6,y,78,4.5,22,w);
  box(-18,-20,112,30,26,7,clay);box(-18,-20,118,26,22,2,rock);
  if(n>1)for(const[x,y,h]of[[-34,-30,20],[-14,-34,26],[-30,-10,24],[-6,-14,19]]){box(x,y,120,4.5,4.5,h*.35,clay);box(x,y,120+h*.35,3.2,3.2,h*.35,gold);box(x,y,120+h*.7,1.5,1.5,h*.35,flat(E.goldShine))}
  for(let i=0;i<7;i++)box(28,22-i*7,0,5,3.5,9+i*8.6,rock);
  if(n>2){flatHouse(8,40,0,15,14,40);flatHouse(48,2,0,14,14,42)}
  if(n>3){flatHouse(42,42,0,17,17,54);flatHouse(-20,58,0,13,13,36,1)
    for(const x of[62,74])box(x,24,0,1.8,1.8,26,wood);box(68,20,26,9,9,3,clay)}
}
function cargo(){
  box(0,0,0,56,18,12,dark);box(0,0,12,68,23,14,wood);box(0,0,26,78,26,10,gold);box(0,0,36,70,20,1,dark);
  box(-60,0,36,18,22,18,wood);box(-60,0,54,21,25,5,clay);box(-78,0,54,4,8,26,gold);
  box(-26,-4,37,9,9,14,clay);box(28,-6,37,10,9,12,gold);box(26,-6,49,6,6,8,linen);
  box(4,-4,37,4,4,160,wood);box(4,0,76,42,3,92,linen);for(const z of[92,124])box(4,3.4,z,42,.5,14,grape);box(4,0,168,48,5,6,wood);
  box(68,0,36,9,15,16,wood);box(78,0,46,5,6,26,gold);for(const x of[-38,-14,10,34])box(x,26.5,26,5,1,6,hole);
}
function wreck(){
  box(4,2,0,84,38,2.5,flat(E.foam));
  // stern half, still upright
  box(-50,-6,2,20,15,12,dark);box(-48,-6,14,25,19,14,wood);box(-50,-6,28,28,22,8,gold);box(-48,-6,36,22,16,1,dark);
  box(-60,-6,37,15,18,16,wood);box(-60,-6,53,18,21,5,clay);
  for(const[y,h]of[[-22,20],[-10,30],[2,16]])box(-20,y,14,4,4,h,dark);
  // broken mast and sail across the gap
  box(-34,-4,36,4,4,64,wood);box(12,6,10,44,3.5,6,wood);box(10,14,3,26,14,4,linen);box(10,14,7,26,4,.8,grape);
  // bow half, lower in the water
  for(const[y,h]of[[-12,18],[0,26],[12,14]])box(28,y-2,3,4,4,h,dark);
  box(52,-4,2,20,17,12,wood);box(54,-4,14,24,20,7,gold);box(52,-4,21,18,14,1,dark);box(74,-4,21,5,8,22,wood);
  for(const[x,y,a,b]of[[-10,34,14,3],[34,32,3,12],[58,30,13,3],[-52,30,12,3],[-22,26,3,9]])box(x,y,2.5,a,b,3.5,woodL);
  box(-2,-24,2,14,10,18,rock);box(8,-20,2,8,8,10,rock);box(14,36,2.5,7,7,11,clay);
}
Object.assign(S,{
  // --- new: Matthew ---
  lake(){lakeBody('u')},
  fishingHut(){
    box(0,0,0,50,42,8,rock);
    box(-4,-6,8,36,28,46,wood);for(const z of[18,30,42]){box(-4,22.5,z,36,.5,1.4,dark);box(32.5,-6,z,.5,28,1.4,dark)}
    win(-18,23,8,8,32,[E.woodDeep,E.woodDeep,E.woodDeep]);win(12,23,28,7,12,lit);
    thatch(-4,-6,54,43,35,34);
    box(44,34,8,2,2,44,wood);box(4,34,8,2,2,44,wood);box(24,34,50,24,1.5,2.5,wood);for(let i=0;i<4;i++){box(10+i*9.5,34,34,3,1,14,i%2?linen:water);box(10+i*9.5,34,30,4,1,4,i%2?linen:water)}
    box(-36,34,8,8,8,16,clay);box(-36,34,24,5,5,5,clay);
  },
  fishingBoat(){boat(0)},
  netRack(){
    for(const x of[-58,58])box(x,-16,0,4,4,96,wood);box(0,-16,92,64,3,6,wood);net(-52,52,-16,22,92);
    for(let i=0;i<7;i++)box(-52+i*17.3,-14,86,4,3,7,clay);
    for(const x of[-46,-6])box(x,24,0,3,3,48,wood);box(-26,24,46,24,3,5,wood);net(-42,-10,24,12,46);
    box(36,22,0,18,15,12,wood);box(36,22,12,20,17,5,gold);for(const[x,y]of[[28,16],[42,18],[34,28]])box(x,y,17,8,4,6,x==42?linen:water);
  },
  hillside(){
    box(0,0,0,64,60,22,leaf);box(-6,-6,22,52,48,22,leaf);box(-12,-12,44,40,36,22,leaf);box(-18,-18,66,26,24,18,leaf);
    for(let i=0;i<7;i++)box(20-i*3.4,64-i*9.4,Math.max(0,i*11.2-5),9,4.7,11,rock);
    box(-20,-18,84,11,10,12,rock);box(-20,-18,96,8,7,3,wall);
    for(const[x,y,z]of[[-30,32,44],[-46,46,22],[42,20,22],[50,-20,22],[24,-10,44],[54,48,22]]){box(x,y,z,2,2,8,leaf);box(x,y,z+8,4,4,6,x>0?clay:gold)}
    for(const[x,y,z]of[[36,-6,22+22],[-2,46,22],[40,44,22]])box(x,y,z>40?44:22,8,6,6,rock);
  },
  shoreHomes1(){homes(1)},shoreHomes2(){homes(2)},shoreHomes3(){homes(3)},
  marketStall(){
    for(const[x,y]of[[-54,-28],[54,-28]])box(x,y,0,3.5,3.5,92,wood);
    box(0,-22,0,50,8,26,wood);for(const[x,c]of[[-34,grape],[-12,clay],[12,gold],[34,linen]]){box(x,-22,26,9,8,26,c)}
    box(-54,28,0,3.5,3.5,82,wood);
    box(0,16,0,50,14,28,wood);box(0,16,28,53,17,5,gold);
    for(const[x,c]of[[-36,clay],[-12,leaf],[12,gold],[36,grape]]){box(x,16,33,10.5,13,4,wood);for(const[i,j]of[[-5,-6],[5,-6],[-5,5],[5,5]])box(x+i,16+j,37,4.4,4.8,7,c)}
    box(54,28,0,3.5,3.5,82,wood);
    for(let i=0;i<7;i++)box(-54+i*18,0,90,9,36,5,i%2?linen:clay);
    for(let i=0;i<7;i++)box(-54+i*18,36,80,9,1.5,12,i%2?linen:clay);
  },
  loavesFish(){
    box(0,0,0,44,44,12,wood);box(0,0,12,50,50,12,gold);box(0,0,24,55,55,12,wood);box(0,0,36,59,59,9,gold);box(0,0,45,52,52,1,linen);
    for(const[x,y]of[[-30,-30],[6,-32],[-32,6],[36,-14],[0,2]]){box(x,y,46,18,15,14,[E.goldShade,E.woodLight,E.goldDome]);box(x,y,60,12,9,5,gold)}
    for(const[x,y]of[[-8,34],[34,22]]){box(x,y,46,23,8,11,water);box(x-28,y,48,5,9,8,[E.sea,E.water,E.waterShine]);box(x+15,y+8.3,52,2,.4,3,hole)}
  },
  mustardTree(){
    box(0,0,0,18,17,10,wood);box(0,0,10,12,11,74,wood);box(-24,10,54,9,8,26,wood);box(26,0,60,8,8,24,wood);
    box(-30,-28,82,34,32,42,leaf);box(30,-30,78,34,30,36,leaf);box(0,-6,118,42,38,36,leaf);box(-4,-10,154,26,24,20,leaf);
    box(-30,30,74,34,30,40,leaf);box(32,26,80,34,32,36,leaf);
    for(const[x,z]of[[-54,92],[-38,84],[-20,98],[-8,80]])box(x,61,z,5,2,8,gold);for(const[x,z]of[[8,90],[26,102],[44,88]])box(x,59,z,5,2,8,gold);
    for(const[y,z]of[[2,92],[22,104],[42,90]])box(67,y,z,2,5,8,gold);for(const[x,y,z]of[[-40,24,114],[-14,38,114],[40,30,116],[20,12,116+0]])box(x,y,z,6,6,6,gold);
    for(const[x,y,z]of[[-8,-6,174],[46,8,116]]){box(x,y,z,9,6,9,linen);box(x+8,y,z+6,5,5,8,linen);box(x+14,y,z+8,2.5,2,3,gold)}
  },
  palm(){
    box(0,0,0,16,16,8,wood);for(let i=0;i<9;i++)box(i*1.6,-i*1.2,8+i*17,10-i*.35,10-i*.35,16,i%2?wood:woodL);
    const x=14,y=-10,z=160;
    for(const[i,j]of[[-1,0],[0,-1]]){box(x+i*30,y+j*30,z+6,i?26:9,j?26:9,9,leaf);box(x+i*58,y+j*58,z-10,i?10:8,j?10:8,18,leaf)}
    for(const[i,j]of[[-1,1],[1,-1]])box(x+i*22,y+j*22,z+2,13,13,9,leaf);
    for(const[i,j]of[[8,16],[18,4],[-6,18]])box(x+i,y+j,z-14,5,5,16,clay);
    for(const[i,j]of[[1,0],[0,1]]){box(x+i*30,y+j*30,z+6,i?26:9,j?26:9,9,leaf);box(x+i*58,y+j*58,z-14,i?10:8,j?10:8,22,leaf)}
    box(x+20,y+20,z,12,12,9,leaf);box(x,y,z+14,15,15,12,leaf);
  },
  // --- new: Mark ---
  lakeSide(){lakeBody('v')},
  lakeHut1(){hut(1)},lakeHut2(){hut(2)},
  sailBoat(){boat(1)},
  openRoofHouse(){
    box(0,-6,0,48,40,70,wall);win(-22,34.6,0,9,36);win(18,34.6,38,6,14);winR(48.6,-6,36,7,15);
    box(0,-6,70,52,44,7,clay);box(0,-6,76,48,40,2,rock);
    box(6,-8,78,25,21,.6,flat(E.woodDeep));for(const x of[-12,24])box(x,-8,78,2.2,21,3,wood);
    for(const[x,y]of[[-36,20],[-30,8],[-38,-4],[40,16]])box(x,y,78,6,5,6,clay);
    const m=[[-12,-22],[24,-22],[-12,6],[24,6]];
    for(const[x,y]of m.slice(0,2))box(x,y,80,1.2,1.2,46,linen);
    box(6,-8,88,17,13,4,gold);box(6,-8,92,17,13,3,linen);box(-7,-8,95,4,10,4,clay);
    for(const[x,y]of m.slice(2))box(x,y,80,1.2,1.2,46,linen);
    for(const y of[-22,6])box(6,y,124,24,2.2,4,wood);
    for(let i=0;i<8;i++)box(48-i*11,44,0,5.5,8,9+i*9,rock);
  },
  meadow(){
    const g=[E.leafShade,E.leafShade,E.bush];
    box(0,0,0,58,56,3,g);box(-24,0,0,38,63,3,g);box(8,-8,0,60,40,3,g);
    for(const[x,y,a,b]of[[-34,-30,14,12],[22,-34,18,9],[-12,36,18,12],[38,10,12,14]])box(x,y,3,a,b,.5,flat(E.leaf));
    for(const[x,y,c]of[[-38,10,clay],[0,-14,gold],[30,-14,linen],[-8,20,linen],[26,30,clay],[-40,44,gold]]){box(x,y,3,10,8,1.5,c);box(x,y,4.5,6,4.5,.4,c==linen?clay:linen)}
    for(const[x,y]of[[-52,-14],[-20,-44],[12,-40],[50,-30],[50,20],[14,8],[-22,2],[4,46],[42,44],[-24,54]]){box(x,y,3,1.6,1.6,11,leaf);box(x+5,y+2,3,1.6,1.6,7,leaf);box(x,y,14,3.2,3.2,5,(x+y)%4?gold:clay)}
  },
  // --- new: Luke ---
  road(){
    const s=[E.stoneShade,E.stoneShade,E.wallTop];
    for(let i=0;i<9;i++){const o=[0,1.5,3,2,0,-2,-3,-1.5,0][i];box(i*18-72,o,0,9.2,13,2,s)}
    for(let i=0;i<9;i++){const o=[0,1.5,3,2,0,-2,-3,-1.5,0][i];for(const j of[-6,6])box(i*18-72+(j>0?3:-1),o+j,2,j>0?5:7,4.6,.7,(i+j)%4?rock:flat(E.stone))}
  },
  stable(){
    box(0,0,0,62,48,6,rock);box(2,2,6,54,40,1.5,gold);
    box(0,-40,6,60,7,72,wall);for(const[x,z]of[[-30,20],[8,44],[34,18]])box(x,-32.6,z,9,.5,9,rock);
    box(-54,2,6,7,40,72,wall);
    box(30,-22,7.5,17,9,16,gold);box(30,-22,23,12,7,8,gold);
    for(const x of[-22,14])for(const y of[-6,14])box(x,y,7,3,3,16,wood);box(-4,4,20,25,14,6,wood);box(-4,4,26,28,17,7,woodL);box(-4,4,33,23,12,5,gold);box(-6,4,38,13,8,8,linen);box(9,4,38,5,6,8,red);
    box(54,40,6,4,4,72,wood);box(-54,42,6,4,3,72,wood);
    box(0,-2,78,68,52,5,wood);thatch(0,-2,83,66,50,26);
    box(34,30,64,1.2,1.2,14,wood);box(34,30,52,5,5,12,lit);
  },
  hillHomes(){
    box(0,0,0,62,58,14,leaf);box(-12,-12,14,46,42,14,leaf);box(-24,-24,28,30,28,14,leaf);
    for(const[x,y,z,a,h]of[[-26,-26,42,18,44],[28,-24,28,14,36],[-26,24,28,14,34]]){box(x,y,z,a,a,h,wall);win(x-4,y+a+.6,z,4,18);winR(x+a+.6,y,z+h*.5,4,9);box(x,y,z+h,a+2.5,a+2.5,5,clay);box(x,y,z+h+4,a-1,a-1,2,rock)}
    for(let i=0;i<5;i++)box(4+i*2,8+i*10,0,8,5,38-i*7,rock);
    box(40,38,14,14,14,32,wall);win(36,52.6,14,4,17);winR(54.6,38,30,4,9);box(40,38,46,16.5,16.5,5,clay);box(40,38,50,13,13,2,rock);
    box(-40,46,14,8,8,16,leaf);
  },
  inn1(){innHouse(1)},inn2(){innHouse(2)},
  donkey(){
    const c=[E.stoneShade,E.woodLight,E.stone];
    for(const i of[-34,32])for(const j of[-13,13]){box(i,j,0,6.5,6.5,8,dark);box(i,j,8,5.5,5.5,38,c)}
    box(-52,0,32,3.5,4,40,c);box(-52,0,26,5,6,12,dark);box(0,0,44,46,21,38,c);
    box(-2,0,60,20,22.5,23,clay);box(-2,0,83,17,18,4,gold);
    for(const j of[-24,24])box(-2,j,46,14,7,26,woodL);
    box(38,0,74,12,11,40,c);box(28,0,82,3.5,5,36,dark);box(56,0,102,22,12,23,c);box(76,0,101,6,11,15,linen);
    for(const j of[-8,8])box(40,j,122,4,4,30,c);box(56,12.5,112,2.6,.5,5,hole);
  },
  table(){
    for(const[x,c]of[[-38,clay],[0,grape],[38,clay]])box(x,-40,0,14,10,10,c);
    for(const x of[-52,52])for(const y of[-14,14])box(x,y,0,4,4,28,wood);
    box(0,0,28,62,22,6,wood);box(0,0,34,64,24,2,linen);box(0,24.4,22,64,.6,13,linen);box(0,0,36,64,8,.6,gold);
    for(const x of[-46,-16])box(x,-4,36.6,10,8,9,[E.goldShade,E.woodLight,E.goldDome]);
    box(12,-8,36.6,7,7,20,clay);box(12,-8,56,4.5,4.5,6,clay);
    box(36,0,36.6,13,11,5,wood);for(const[i,j]of[[-5,-4],[5,-4],[0,4]])box(36+i,j,41,4.5,4.5,7,grape);
    for(const x of[-32,0,22,54])box(x,14,36.6,3.4,3.4,8,gold);
    for(const[x,c]of[[-38,grape],[0,clay],[38,grape]])box(x,42,0,14,10,10,c);
  },
  // --- new: John ---
  stoneJars(){
    for(const y of[-24,24])for(const x of[-44,0,44]){box(x,y,0,12,12,6,rock);box(x,y,6,19,18,44,rock);box(x,y,50,12,12,8,wall);box(x,y,58,16,15,6,rock);box(x,y,64,11,10,.6,(x+y)%5?flat(E.waterShine):flat(E.dome))}
  },
  jacobsWell(){
    box(0,0,0,62,58,8,rock);box(0,0,8,50,46,8,wall);
    for(const[x,y,a,b]of[[0,-26,34,8],[-26,0,8,34]])for(let r=0;r<2;r++)box(x,y,16+r*15,a,b,14.4,r?wall:rock);
    box(0,0,16,19,19,20,flat(E.water));
    for(const[x,y,a,b]of[[26,0,8,34],[0,26,34,8]])for(let r=0;r<2;r++)box(x,y,16+r*15,a,b,14.4,r?wall:rock);
    for(const x of[-40,40])box(x,0,8,4,4,112,wood);box(0,0,114,50,5,8,wood);box(0,0,108,9,9,18,woodL);
    box(0,0,60,1.3,1.3,50,linen);box(0,0,44,8,8,16,clay);box(0,0,60,9.5,9.5,3,clay);
    box(50,48,8,10,9,22,clay);box(50,48,30,6,5,7,clay);box(50,48,37,8,7,3,clay);
  },
  canaHouse1(){cana(1)},canaHouse2(){cana(2)},canaHouse3(){cana(3)},
  vineyard1(){vines(1)},vineyard2(){vines(2)},
  gardenTomb1(){tomb(1)},gardenTomb2(){tomb(2)},
  // --- new: Acts ---
  upperRoom1(){upper(1)},upperRoom2(){upper(2)},upperRoom3(){upper(3)},upperRoom4(){upper(4)},
  paulShip(){cargo()},shipwreck(){wreck()},
  scrollDesk(){
    box(0,0,0,58,34,8,wood);for(const x of[-46,46])box(x,0,8,6,24,48,wood);box(0,0,30,46,20,5,wood);
    for(const[x,c]of[[-28,linen],[-10,gold],[10,linen],[28,clay]])box(x,4,35,6,16,10,c);
    box(0,0,56,58,32,7,woodL);
    box(0,0,63,38,20,1.4,linen);for(let i=0;i<5;i++)for(const x of[-18,18])box(x,-13+i*6.4,64.4,13-(i%2)*3,1.1,.5,flat(E.woodDark));
    for(const x of[-42,42]){box(x,0,63,5,22,11,linen);box(x,0,66,3,28,5,wood)}
  }
});
S.bird=function(){for(const s of[-1,1])for(let i=0;i<4;i++)box(-i*4,s*(24+i*16),35+i*13,36-i*4,11,16,i==3?linen:wood);box(0,0,12,54,19,40,wood);box(47,0,38,20,20,36,linen);box(73,0,44,11,9,10,gold)};
S.yoke=function(){for(const x of[-51,51]){box(x,0,0,30,9,12,gold);for(const d of[-25,25])box(x+d,0,12,6,8,58,gold)}box(0,0,66,101,13,23,wood);box(0,0,61,13,16,39,rock)};
S.tent=function(){box(0,0,0,59,51,12,linen,112);box(60,0,0,2,20,4,dark,60)};
S.campfire=function(){for(const y of[-26,26])box(0,y,0,65,13,24,wood);box(0,0,24,14,66,22,wood);box(0,0,46,22,22,39,clay);box(0,0,85,12,12,38,gold)};
Object.assign(S,{
  // --- already in the app: batches 4 and 5 ---
  townSquare(){
    box(0,0,0,63,63,4,[E.stoneShade,E.stoneShade,E.stone]);
    for(let i=0;i<6;i++)for(let j=0;j<6;j++)box(i*20-50,j*20-50,4,9.3,9.3,.6,(i+j)%2?rock:wall);
    for(const[a,c]of[[24,gold],[20,rock],[11,clay],[8,rock]])box(0,0,4.6,a,a,.5,c);
  },
  fruitBasket(){
    box(0,0,0,42,42,14,wood);box(0,0,14,48,48,14,gold);box(0,0,28,52,52,14,wood);box(0,0,42,56,56,10,gold);
    const f=[clay,gold,grape,leaf];let k=0;
    for(const x of[-34,0,34])for(const y of[-34,0,34])box(x,y,52,15,15,22,f[(k++*3+(x>0?1:0))%4]);
    for(const[x,y,c]of[[-16,-14,1],[20,-12,0],[0,22,2]])box(x,y,74,15,15,20,f[c]);
    box(2,0,94,12,12,16,clay);box(2,0,110,3,3,10,leaf);
  }
});
S.beehive=function(){box(0,0,0,55,55,13,wood);for(let i=0;i<6;i++){const r=49-i*i;box(0,0,13+i*21,r,r,19,gold)}box(0,49,14,12,2,17,[E.window,E.woodDeep,E.wood])};
S.lampstand=function(){
    box(0,0,0,48,40,12,gold);box(0,0,12,34,28,10,gold);box(0,0,22,20,17,10,gold);
    box(0,0,32,7,7,150,gold);
    for(const k of[1,2,3]){const r=k*28,z=134-k*26;box(0,0,z,r+5,5,9,gold);for(const s of[-1,1])box(s*r,0,z,5,5,176-z,gold)}
    for(const z of[60,86,112])box(0,0,z-2,11,10,13,gold);
    for(let i=-3;i<=3;i++){const x=i*28,z=i?176:182;box(x,0,z,12,11,9,gold);box(x,0,z+9,6,6,14,clay);box(x,0,z+23,3.5,3.5,10,gold)}
};
S.tabletStand=function(){
    box(0,0,0,66,26,10,wood);
    for(const x of[-58,0,58])box(x,-8,10,5,5,92,wood);box(0,-8,84,66,4,8,wood);
    for(const x of[-30,30]){box(x,6,20,25,6,82,rock);box(x,6,102,18,6,9,rock);box(x,6,111,10,6,5,rock);
      for(let r=0;r<5;r++)box(x-(r%2?4:0),12.2,34+r*14,r%2?13:17,.6,4,wood)}
    box(0,10,10,66,8,10,wood);
};
// ---------- batch 7 helpers ----------
const tile=[E.roofLight,E.roofDark,E.roofLight],young=[E.bush,E.leaf,E.bush],peach=[E.clayL,E.clayR,E.clayL],soil=[E.goldShade,E.woodLight,E.goldShade],bronze=[E.goldDome,E.goldShade,E.goldShine];
// Pitched clay-tile roof: ridge along x, with tile rows on the near slope.
function tiled(x,y,z,a,b,p){box(x,y,z,a,b,4,[E.roofLight,E.roofDark,E.roofDark]);box(x,y,z,a,b,4,tile,p);for(let i=1;i<4;i++){const t=i/4;box(x,y+b*(1-t)+.5,z+4+p*t-1,a,.8,1.4,flat(E.roofDark))}box(x,y,z+3+p,a,1.6,2.4,gold)}
function roman(x,y,z,a,b,h,p=16,w=hole,door=1){
  box(x,y,z,a+2,b+2,4,rock);box(x,y,z+4,a,b,h-4,wall);
  if(door)win(x-a*.3,y+b,z+4,6,Math.min(30,h*.6));
  win(x+a*.4,y+b,z+h*.52,4.5,12,w);winR(x+a,y,z+h*.52,5,12,w);
  tiled(x,y,z+h,a+4,b+4,p);
}
function col(x,y,z,h,r=3){box(x,y,z,r+1.6,r+1.6,3,rock);box(x,y,z+3,r,r,h-6,wall);box(x,y,z+h-3,r+1.6,r+1.6,3,rock)}
// Rounded slab: three overlapping boxes, then their tops, so no side face covers a top.
function rd(x,y,z,r,h,c){const q=[[r,r*.42],[r*.76,r*.76],[r*.42,r]];for(const[a,b]of q)box(x,y,z,a,b,h,c);for(const[a,b]of q)box(x,y,z+h,a,b,0,c)}
function pot(x,y,z,s,c){for(const[r,h,d]of[[7,3,0],[9.5,4,3],[11.5,11,7],[10,4,18],[8,3,22],[5.5,5,25],[7.5,3,30]])rd(x,y,z+d*s,r*s,h*s,c)}
function amphora(x,y,z,h,c){box(x,y,z,3,3,h*.2,c);box(x,y,z+h*.2,6.5,6.5,h*.45,c);box(x,y,z+h*.65,4,4,h*.12,c);box(x,y,z+h*.77,2.5,2.5,h*.16,c);box(x,y,z+h*.93,4,4,h*.07,c)}
function ringXZ(x,y,z,r,n,s,cs){for(let i=0;i<n;i++){const t=i/n*Math.PI*2;box(x+Math.cos(t)*r,y,z+Math.sin(t)*r-s,s,2.4,s*2,cs[i%cs.length])}}
function roundTop(x,y,z,s,c){rd(x,y,z,s,s*.7,c);rd(x,y,z+s*.7,s*.85,s*.45,c);rd(x,y,z+s*1.15,s*.5,s*.3,c)}
const FX=(L,y,s,c)=>{for(const[x,z]of L){box(x,y,z,s,2,s*2,c)}},FY=(L,x,s,c)=>{for(const[y,z]of L){box(x,y,z,2,s,s*2,c)}};
function town(n){
  const w=n>3?lit:hole;
  box(-12,-18,0,46,38,5,rock);
  roman(-14,-26,5,34,24,52,18,w);
  if(n>2){box(-14,-26,57,24,18,40,wall);for(const x of[-28,-14,0])win(x,-8,74,4.5,15,w);winR(10,-26,74,5,15,w);tiled(-14,-26,97,29,22,16)}
  for(const x of[-42,-24,-4,14])col(x,14,5,38);
  box(-14,8,43,35,11,4,clay);
  if(n>3)garland(-14,20.5,38,32,11);
  if(n>1)roman(43,-34,0,16,19,50,14,w);
  if(n>2)roman(-46,42,0,16,16,40,13,w);
  if(n>3){box(-8,44,0,8,8,14,rock);box(-8,44,14,6,6,.6,water);roman(40,38,0,18,15,42,13,w)}
}
function gather(n){
  const w=n>2?lit:hole;
  box(0,0,0,66,62,5,rock);
  roman(-14,-32,5,38,24,58,20,w,0);win(-14,-8,9,9,34);for(const x of[-40,12])win(x,-8,37,5,14,w);
  if(n>2){box(-14,-32,63,26,18,40,wall);for(const x of[-30,-14,2])win(x,-14,80,5,16,lit);winR(12,-32,80,5,16,lit);tiled(-14,-32,103,31,22,18)}
  if(n>1){roman(46,-36,5,16,20,60,14,w);roman(-46,24,5,15,26,44,17,w,0);winR(-31,36,9,7,24)}
  lowWall(-46,56,14,'u',18);
  for(const[x,y]of n>1?[[-20,14],[10,14],[40,14]]:[[-20,14],[10,14]])col(x,y,5,34);
  if(n>1)box(10,14,39,36,5,4,clay);
  box(10,36,5,20,12,1,clay);box(10,36,6,16,8.5,.5,gold);
  if(n>2){box(10,36,6.5,13,6,9,wood);box(10,36,15.5,14.5,7.5,2,linen);for(const x of[2,16])box(x,36,17.5,4,4,5,[E.goldShade,E.woodLight,E.goldDome]);box(9,36,17.5,2,2,8,gold)}
  for(const x of[-22,42]){col(x,56,5,30);if(n>2){box(x,56,35,5,5,4,clay);box(x,56,39,3.5,3.5,9,lit)}}
}
function light(n){
  box(0,0,0,56,56,10,rock);box(0,0,10,48,48,5,wall);
  bricks(0,0,15,38,38,54,4,5);win(-4,38,15,9,32);winR(38,0,42,6,14,n>2?lit:hole);
  box(0,0,69,42,42,6,rock);
  for(let i=0;i<4;i++)box(-4,50+i*3-6,Math.max(0,11-i*3),13,3,4,rock);
  if(n<2){for(const[x,y]of[[-26,-26],[26,-26],[-26,26]])box(x,y,75,7,7,12,wall);box(12,10,75,14,8,9,rock);return}
  bricks(0,0,75,27,27,56,4,4);win(0,27,90,5,16,n>2?lit:hole);winR(27,0,108,5,14,n>2?lit:hole);box(0,0,131,31,31,6,rock);
  if(n<3){for(const[x,y]of[[-20,-20],[20,-20],[-20,20]])box(x,y,137,5,5,9,wall);return}
  for(const[x,y]of[[-17,-17],[17,-17],[-17,17]])col(x,y,137,38,3);
  rd(0,0,137,14,8,clay);rd(0,0,145,11,8,gold);rd(0,0,153,8,9,bronze);rd(0,0,162,4,7,flat(E.goldShine));
  col(17,17,137,38,3);
  box(0,0,175,24,24,5,clay);box(0,0,180,18,18,6,tile);box(0,0,186,11,11,6,tile);box(0,0,192,3,3,12,gold);
}
function treasure(n){
  if(n>1)rd(4,8,0,56,2,flat(E.goldShade));
  pot(-36,-28,0,2.2,tile);pot(38,-34,0,1.8,peach);
  pot(0,0,0,3.6,tile);if(n<2)rd(0,0,118.8,19,0,hole);
  if(n>1){
    rd(0,0,117,20,5,gold);for(const[x,y]of[[-12,-6],[4,-12],[12,4],[-4,8]])rd(x,y,122,8,5,bronze);rd(2,0,128,8,5,flat(E.goldShine));box(-3,3,132,4,4,7,grape);
    // light showing through the cracks in the clay
    for(const[x,z,a,h]of[[-9,34,2,22],[-5,52,5,3],[-1,54,2,18],[4,30,2,14],[8,42,4,3],[12,44,2,20]])box(x,41,z,a,.6,h,flat(E.goldShine));
    for(const[y,z,b,h]of[[-8,40,2,24],[-3,38,5,3],[4,24,2,16],[10,48,2,16]])box(41,y,z,.6,b,h,flat(E.goldShine));
  }
  pot(-40,38,0,1.7,peach);
  if(n>1){for(const[x,y]of[[10,52],[24,46],[17,60],[46,18],[52,28],[-8,56]])rd(x,y,1,6,3,bronze);box(36,42,1,5,5,6,grape);box(-20,52,1,4,4,6,water)}
}
function gHouse(n){
  const w=n>2?lit:hole,crate=(x,y,c)=>{box(x,y,5,9,8,9,wood);box(x,y,14,10.5,9.5,3,gold);for(const[i,j]of[[-4,-4],[4,-4],[-4,4],[4,4]])box(x+i,y+j,17,3.8,3.8,6,c)};
  box(-6,-6,0,n>1?60:44,50,5,rock);
  roman(-18,-22,5,32,26,50,20,w);
  if(n>2){box(-18,-22,55,18,15,34,wall);win(-26,-7,70,4.5,13,lit);win(-10,-7,70,4.5,13,lit);winR(0,-22,70,4.5,13,lit);tiled(-18,-22,89,22,19,15)}
  if(n>1){roman(36,-30,5,17,22,42,16,w);
    for(const x of[-46,-13,20])box(x,18,5,2.5,2.5,44,wood);
    if(n>2)crate(-30,29,grape);
    for(const x of[-46,-13,20])box(x,40,5,2.5,2.5,44,wood);
    for(const y of[18,40])box(-13,y,49,38,2.2,3,wood);for(let i=0;i<8;i++)box(-46+i*9.5,29,52,2,15,3,woodL);
    for(const[x,y,a]of[[-34,24,14],[-6,32,13],[16,26,10]])box(x,y,55,a,9,7,leaf);if(n>2)for(const x of[-38,-22,-4,10])box(x,43,38,3.5,2,11,grape)}
  if(n>2){crate(38,8,clay);crate(42,30,gold)}else box(n>1?38:20,28,5,7,7,14,clay);
}
function armHome(n){
  const w=n>2?lit:hole;
  box(0,-4,0,64,56,6,rock);
  roman(-14,-30,6,38,24,60,20,w,0);win(-14,-6,10,9,36);for(const x of[-40,12])win(x,-6,38,5,15,w);
  if(n>2){box(-14,-30,66,28,18,42,wall);for(const x of[-32,-14,4])win(x,-12,84,5,16,lit);winR(14,-30,84,5,16,lit);tiled(-14,-30,108,33,22,18)}
  if(n>1){roman(45,-34,6,16,20,62,14,w);roman(-46,22,6,15,24,46,16,w,0)}
  for(const x of n>1?[-22,2,26,50]:[-46,-22,2,18])col(x,24,6,46,3.4);
  box(n>1?14:-14,18,52,n>1?42:38,13,5,rock);box(n>1?14:-14,18,57,n>1?39:35,10,4,clay);
  if(n>2){for(const x of[-10,38])box(x,32,22,7,.8,28,x<0?clay:grape),box(x,33,30,3,.6,10,gold)}
  for(let i=0;i<2;i++)box(4,54+i*4,0,26,3,4-i*2,wall);
}
function stand(top=1){box(0,0,0,30,24,7,wood);box(0,0,7,24,19,4,woodL);box(0,0,11,5,5,top?45:99,wood);if(top){box(0,0,52,17,11,16,woodL);box(0,0,68,23,14,24,woodL);box(0,0,92,18,11,6,woodL);box(0,0,98,6,6,8,wood);box(0,0,106,9,9,14,woodL)}}
function canopy(L){for(const[x,y,z,a,b,h]of L)box(x,y,z,a,b,h,leaf)}
Object.assign(S,{
  // --- new: Romans ---
  roadSide(){
    const s=[E.stoneShade,E.stoneShade,E.wallTop],o=[0,1.5,3,2,0,-2,-3,-1.5,0];
    for(let i=0;i<9;i++)box(o[i],i*18-72,0,13,9.2,2,s);
    for(let i=0;i<9;i++)for(const j of[-6,6])box(o[i]+j,i*18-72+(j>0?3:-1),2,4.6,j>0?5:7,.7,(i+j)%4?rock:flat(E.stone));
  },
  romeTown1(){town(1)},romeTown2(){town(2)},romeTown3(){town(3)},romeTown4(){town(4)},
  letterPost(){
    box(0,0,0,54,44,7,rock);
    box(0,-14,7,42,14,84,wood);
    for(let r=0;r<3;r++)for(let i=0;i<4;i++){const x=-30+i*20,z=17+r*24;win(x,0,z,8,18);if((r*3+i)%5!=1){box(x-3,1,z+1,3,1,6,linen);box(x+3,1,z+1,3,1,6,[E.goldDome,E.goldShade,E.goldShine]);if((r+i)%2)box(x,1.2,z+7,3,1,6,linen)}}
    for(const z of[24,52])winR(42,-14,z,9,18,[E.woodDeep,E.woodDeep,E.woodDeep]);
    tiled(0,-14,91,50,22,22);
    box(-6,28,7,30,11,26,woodL);box(-6,28,33,33,13,4,wood);
    box(-6,28,37,18,9,1.2,linen);for(let i=0;i<4;i++)box(-6,22+i*3.4,38.2,12-(i%2)*3,.7,.4,flat(E.woodDark));for(const x of[-26,14])box(x,28,37,2.6,10.5,5,linen);box(4,35,38.3,3.2,2.2,2,clay);
    box(40,26,7,9,8,20,clay);box(40,26,27,10,9,5,dark);box(40,34.5,17,3,.8,6,gold);
  },
  graftedOlive(){
    box(0,0,0,24,22,12,wood);box(-7,3,12,14,13,40,wood);box(9,-3,12,11,11,56,wood);
    box(-26,8,46,15,10,24,wood);box(28,-6,56,14,10,18,wood);
    box(-7,3,26,15.5,14.5,7,linen);box(26,-28,78,36,32,42,leaf);box(-30,-22,86,36,34,48,leaf);// grafted branches: younger, paler leaves, tied on with linen
    box(34,24,58,6,6,24,woodL);box(34,24,60,8,8,8,linen);box(-20,34,54,6,6,20,woodL);box(-20,34,56,8,8,8,linen);
    box(32,26,82,34,30,34,young);box(-26,32,76,32,28,34,young);box(0,-10,126,38,34,34,leaf);box(0,14,112,30,28,24,leaf);box(4,16,136,18,16,16,young);
    for(const[x,y,z]of[[-40,44,110],[-20,38,110],[-34,20,110],[20,40,116],[44,34,116],[30,14,116],[0,20,152],[12,10,152]])box(x,y,z,4.5,4.5,4.5,x%4?linen:red);
    for(const[x,z]of[[-50,86],[-34,80],[-14,92]])box(x,61,z,4.5,2,9,hole);for(const[x,z]of[[10,88],[28,98],[50,90]])box(x,57,z,4.5,2,9,hole);
    for(const[y,z]of[[6,90],[28,98],[44,88]])box(67,y,z,2,4.5,9,hole);for(const[x,z]of[[-16,118],[12,122]])box(x,43,z,4.5,2,9,hole);
  },
  romanArch(){
    for(const x of[-44,44]){box(x,0,0,20,18,8,rock);bricks(x,0,8,16,14,84,5,2);box(x,0,92,19,17,5,rock);if(x<0){box(-24,0,72,4,13,25,wall);box(-15,0,83,5,13,14,wall);box(15,0,83,5,13,14,wall);box(24,0,72,4,13,25,wall)}}
    box(0,0,97,62,15,20,wall);box(0,15,97,8,2,20,rock);box(0,0,117,66,19,6,rock);box(0,0,123,54,13,16,wall);for(let i=0;i<4;i++)box(-24+i*16,13.4,128,5,.5,6,flat(E.stoneShade));box(0,0,139,58,17,5,clay);
    ringXZ(-44,15.5,56,8,10,2.6,[leaf]);ringXZ(44,15.5,56,8,10,2.6,[leaf]);
  },
  cypress(){box(0,0,0,9,9,16,wood);let z=12;for(const[r,h]of[[17,26],[22,34],[21,34],[18,32],[14,28],[10,24],[6,18],[3,12]]){rd(0,0,z,r,h,leaf);z+=h-2}},
  pottersWheel(){
    box(0,0,0,58,46,5,wood);
    for(const y of[-30,-4])box(-42,y,5,12,11,3,rock);pot(-42,-30,8,1.5,tile);pot(-42,-2,8,1.2,peach);
    rd(8,-2,5,34,8,rock);box(8,-2,13,5,5,34,wood);rd(8,-2,47,24,6,woodL);
    rd(8,-2,53,12,4,tile);rd(8,-2,57,16,14,tile);rd(8,-2,71,13,8,tile);rd(8,-2,79,16,4,tile);rd(8,-2,83.2,12,0,hole);
    box(-28,36,5,14,8,14,wood);box(-28,36,19,15,9,3,woodL);box(-32,36,22,7,6,8,red);
    rd(34,36,5,11,12,wood);rd(34,36,17.2,8,0,water);
  },
  // --- new: 1 Corinthians ---
  tentShop(){
    box(0,0,0,64,52,6,rock);
    box(0,-40,6,60,8,78,wall);box(-54,0,6,7,42,78,wall);winR(-47,-8,40,8,16);
    for(const[x,c]of[[-34,clay],[-14,linen],[6,gold],[26,grape]]){box(x,-30,34,8.5,2,40,c);box(x,-27.8,44,8.5,.3,4,flat(E.foam))}box(-4,-30,74,46,2.5,3,wood);
    box(56,-44,6,3.5,3.5,78,wood);
    for(const[y,z,c]of[[-14,6,linen],[-2,6,clay],[-8,15,gold]])box(42,y,z,15,5.5,9,c);
    for(const x of[-34,14])box(x,14,6,4,12,26,wood);box(-10,14,32,34,16,5,woodL);
    box(-14,14,37,24,13,2,linen);box(-14,14,39,24,4,.5,clay);box(-14,29.6,20,24,.8,18,linen);box(14,10,37,5,5,8,dark);box(14,10,45,2,2,7,wood);
    box(36,34,6,17,12,2,linen,28);box(53.3,34,6,.5,4,1,dark,16);
    for(const x of[-58,58])box(x,46,6,3,3.5,78,wood);
    for(let i=0;i<8;i++)box(-56+i*16,-2,84,8,52,5,i%2?linen:clay);for(let i=0;i<8;i++)box(-56+i*16,51,73,8,1.5,12,i%2?linen:clay);
  },
  clothRack(){
    for(const x of[-58,58])box(x,-14,0,4,4,104,wood);box(0,-14,100,64,3.5,6,wood);
    for(const[x,c,s]of[[-37,dark,gold],[0,linen,clay],[37,clay,linen]]){box(x,-12,26,16,2,78,c);for(const z of[36,46,84])box(x,-9.8,z,16,.4,4,s);for(let i=0;i<5;i++)box(x-12+i*6,-12,20,1.2,1.2,6,c)}
    box(-24,30,0,26,12,12,wood);for(const[x,z,c]of[[-36,12,clay],[-14,12,linen],[-25,24,gold]])box(x,30,z,10,11,12,c);
    rd(30,30,0,15,16,wood);rd(30,30,16.2,11,0,grape);
  },
  gatheringHouse1(){gather(1)},gatheringHouse2(){gather(2)},gatheringHouse3(){gather(3)},
  breadOven(){
    box(0,0,0,58,50,14,rock);
    for(const[q,z,h]of[[42,14,22],[40,36,8],[36,44,7],[31,51,6],[24,57,5],[15,62,4]])rd(-8,-10,z,q,h,tile);box(-8,-10,70,7,7,18,dark);
    box(-8,32,14,18,1.5,30,rock);win(-8,33.5,14,13,24);win(-8,34.6,14,10,9,lit);win(-8,35.6,14,5,14,flat(E.goldShine));
    box(44,14,14,11,30,3,woodL);for(const y of[-4,12,28]){rd(44,y,17,9,3,gold);rd(44,y,20.2,5,0,flat(E.goldShade))}
    for(const[x,z]of[[-46,14],[-38,14],[-42,20]])box(x,42,z,4,7,6,wood);
  },
  wreathStand(){
    rd(0,0,0,38,9,rock);rd(0,0,9,30,7,wall);box(0,0,16,20,20,52,wall);for(const x of[-10,0,10])box(x,20,22,2.4,.6,40,rock);for(const y of[-10,0,10])box(20,y,22,.6,2.4,40,flat(E.stoneShade));box(0,0,68,26,26,7,rock);
    box(0,0,75,10,8,6,gold);ringXZ(0,0,118,30,22,6.5,[leaf,young]);
    box(-7,3,78,3,2,14,clay);box(7,3,78,3,2,14,clay);box(0,4,82,6,3,8,gold);
  },
  stoa(){
    box(0,0,0,68,44,7,rock);box(0,3,7,65,40,3,wall);
    box(0,-34,10,62,6,74,wall);for(const x of[-42,-14,14,42])win(x,-28,10,10,46);
    for(const[x,c,d]of[[-42,clay,gold],[-14,linen,clay],[14,gold,leaf],[42,grape,linen]]){box(x,-12,10,11,8,18,wood);for(const i of[-5,5]){box(x+i,-14,28,4.4,4.4,9,c);box(x+i,-6,28,4.4,3,6,d)}}
    for(const x of[-60,-30,0,30,60])col(x,32,10,72,4);
    box(0,32,82,66,7,7,rock);box(0,-2,89,68,42,4,wall);tiled(0,-2,93,70,44,30);
  },
  breadCup(){
    rd(0,0,0,30,8,wood);box(0,0,8,9,9,30,wood);rd(0,0,38,58,7,wood);rd(0,0,45,52,1.5,linen);
    box(-18,-6,46.5,24,17,5,wood);box(-18,-6,51.5,20,13,16,[E.goldShade,E.woodLight,E.goldDome]);box(-18,-6,67.5,14,8,5,gold);for(const x of[-28,-18,-8])box(x,-6,72.5,1.5,7,.6,flat(E.goldShade));
    rd(28,4,46.5,9,4,gold);box(28,4,50.5,3,3,12,gold);rd(28,4,62.5,13,16,gold);rd(28,4,78.7,9,0,grape);
    box(-2,30,46.5,10,8,1.5,clay);
  },
  gong(){
    for(const x of[-54,54]){box(x,0,0,9,22,8,wood);box(x,0,8,5,5,116,wood)}box(0,0,118,66,6,9,wood);for(const x of[-66,66])box(x,0,120,4,7,13,gold);
    for(const x of[-22,22])box(x,0,100,1.4,1.4,18,linen);
    disc(0,0,28,40,4,gold);disc(0,4.2,38,30,.6,[E.goldShade,E.goldShade,E.goldDome]);disc(0,5,46,22,.8,gold);disc(0,6,58,10,3,bronze);
    box(38,26,0,4,4,46,wood);box(38,26,46,9,9,16,linen);
  },
  // --- new: 2 Corinthians ---
  lighthouse1(){light(1)},lighthouse2(){light(2)},lighthouse3(){light(3)},
  treasureJars1(){treasure(1)},treasureJars2(){treasure(2)},
  bronzeMirror(){
    rd(0,0,0,34,8,wood);rd(0,0,8,24,5,woodL);box(0,0,13,6,6,34,gold);box(0,0,44,30,5,6,gold);for(const x of[-28,28])box(x,0,50,3.5,4,24,gold);
    disc(0,0,50,42,3,gold);disc(0,3.2,56,36,.6,water);for(const[x,z,h]of[[-16,84,22],[-9,74,34],[10,68,16]])box(x,4.2,z,2.4,.3,h,flat(E.foam));box(0,0,134,7,5,9,gold);
  },
  giftChest(){
    box(0,-32,30,52,4,44,wood);box(0,-28,34,46,.6,36,dark);
    box(0,0,0,54,34,34,wood);for(const x of[-40,0,40])box(x,34,0,4,1,34,gold);for(const y of[-20,20])box(54,y,0,1,4,34,gold);box(0,35,20,7,1.5,11,bronze);
    box(0,0,34,56,36,5,woodL);box(0,0,39,48,28,1,dark);
    for(const[x,y,z]of[[-32,-14,40],[-8,-16,40],[18,-12,40],[36,8,40],[-24,10,40],[4,10,40],[-10,-4,45],[16,2,45]])rd(x,y,z,12,6,bronze);
    box(34,-14,40,10,9,18,linen);box(34,-14,58,5,5,4,clay);box(-38,14,40,7,7,8,grape);
    box(-46,50,0,11,10,18,linen);box(-46,50,18,5,5,4,clay);box(-46,50,22,7,7,5,linen);
  },
  harbourCrane(){
    box(-14,0,0,50,34,8,rock);
    for(const y of[-22,22])box(-50,y,8,4,4,64,wood);
    disc(-26,-14,12,30,3,dark);disc(-26,-10.6,17,25,.6,wood);disc(-26,14,12,30,3,wood);disc(-26,17.6,18,24,.6,[E.woodDeep,E.woodDeep,E.wood]);box(-26,18.8,12,3,.6,60,woodL);box(-26,18.8,39,30,.6,6,woodL);
    box(14,0,8,8,8,104,wood);box(14,0,8,12,12,10,dark);
    for(let i=0;i<9;i++)box(-6+i*9,0,96+i*8,7,5,9,i%2?wood:woodL);
    for(let i=0;i<4;i++)box(14+i*7,0,82+i*10,4,3.5,11,dark);
    box(68,0,26,17,15,24,wood);for(const x of[60,76])box(x,15.6,26,2,.6,24,dark);box(68,0,50,18,16,4,gold);box(68,0,54,5,5,7,gold);box(68,0,61,1.3,1.3,99,linen);
  },
  amphoraRack(){
    box(0,0,0,60,30,6,wood);for(const y of[-14,14]){for(let i=0;i<5;i++)amphora(-46+i*23,y,6,y<0?84:72,i%2?peach:tile);box(0,y+8,34,60,2,5,woodL)}
    for(const x of[-58,58])box(x,22,0,3,3,44,wood);
  },
  wallBasket(){
    bricks(0,-14,0,64,18,140,8,7);box(0,-14,140,67,21,6,rock);for(const x of[-54,-18,18,54])box(x,-14,146,11,18,16,wall);
    win(4,4.4,96,15,30,rock);win(4,5.2,98,11,25);box(4,9,98,16,5,4,wood);
    box(-4,13,60,1.2,1.2,40,linen);box(12,13,60,1.2,1.2,40,linen);
    rd(4,18,36,20,8,wood);rd(4,18,44,22,9,gold);rd(4,18,53,23,7,wood);rd(4,18,60.2,18,0,dark);box(4,18,60,11,9,6,linen);
    for(const[x,h]of[[-52,34],[-44,22],[50,26]])box(x,5,0,5,2.5,h,leaf);
  },
  thornBush(){
    box(0,0,0,12,12,18,dark);box(-20,-16,12,28,26,40,leaf);box(24,-14,10,28,26,34,leaf);box(-14,26,8,28,22,32,leaf);box(28,24,6,24,22,26,leaf);box(2,2,44,28,26,26,leaf);
    for(const[x,y,z,h]of[[-40,-20,52,22],[-18,-30,52,28],[6,-14,70,28],[-10,10,70,18],[40,-22,44,24],[22,4,66,20],[-32,36,40,18],[36,30,32,20],[8,38,38,16]]){box(x,y,z,1.8,1.8,h,dark);box(x+4,y,z+h*.45,4,1.2,2.2,dark);box(x-3.5,y,z+h*.7,3.5,1.2,2.2,dark)}
    for(const[x,z]of[[-34,16],[-22,30],[-4,20],[12,14]])box(x,48.6,z,3,1.6,6,red);for(const[y,z]of[[-28,24],[-6,34],[12,14],[34,20]])box(52.5,y,z,1.6,3,6,red);box(-8,10,70,5,5,5,red);
  },
  // --- new: Galatians ---
  gardenBeds(){
    box(0,0,0,63,63,2,[E.stoneShade,E.stoneShade,E.wallTop]);
    for(let i=0;i<7;i++)for(const j of[-2.8,2.8]){box(j,i*18-54,2,2.6,7.5,.5,(i+j>0)%2?rock:flat(E.stone))}
    for(const x of[-34,34])for(const y of[-34,34]){box(x,y,2,28,28,1.6,rock);box(x,y,3.6,26,26,1,soil);for(let i=0;i<4;i++)box(x,y-18+i*12,4.6,23,1.6,.5,flat(E.woodLight))}
  },
  gardenHouse1(){gHouse(1)},gardenHouse2(){gHouse(2)},gardenHouse3(){gHouse(3)},
  sapling(){
    box(12,-8,0,2.5,2.5,92,woodL);box(0,0,0,4,4,64,wood);box(6,-4,44,8,3,4,linen);
    box(-12,8,46,14,12,16,young);box(12,-4,58,16,14,20,young);box(0,2,76,17,16,20,young);box(0,0,96,9,9,12,young);
  },
  pomegranateTree(){
    for(const[x,y]of[[-14,-6],[2,-10],[14,2],[-2,12]])box(x,y,0,5,5,62,wood);
    canopy([[-26,-24,42,34,32,46],[28,-24,46,32,30,42],[-24,28,36,34,28,44],[30,26,40,32,28,40],[0,-8,86,40,36,34],[2,6,118,24,22,16]]);
    const f=[[-48,50],[-32,64],[-12,48],[6,56]];FX(f,57,6.5,clay);FX(f.map(([x,z])=>[x,z+13]),57,2.4,gold);
    const g=[[24,48],[46,60]];FX(g,55,6.5,clay);FX(g.map(([x,z])=>[x,z+13]),55,2.4,gold);
    const h=[[2,62],[22,48],[42,62]];FY(h,63,6.5,clay);FY(h.map(([y,z])=>[y,z+13]),63,2.4,gold);
    FX([[-14,94],[14,98]],29,6,clay);
  },
  citronTree(){
    box(0,0,0,13,13,10,wood);box(0,0,10,9,9,60,wood);
    canopy([[0,0,62,44,42,26],[-4,-4,88,50,48,34],[0,0,122,40,38,28],[-2,-2,150,24,22,18]]);
    FX([[-28,66],[0,62],[26,68]],43,6,bronze);FX([[-42,96],[-18,104],[10,94],[34,104]],45,6.5,bronze);FY([[-26,68],[6,64]],45,6,bronze);FY([[-34,100],[-6,94],[22,102]],47,6.5,bronze);FX([[-18,130],[14,128]],39,6,bronze);FY([[-14,130],[14,134]],41,6,bronze);
  },
  apricotTree(){
    box(0,0,0,16,15,10,wood);box(0,0,10,11,10,46,wood);box(-24,8,46,14,8,20,wood);box(26,0,44,14,8,22,wood);
    canopy([[0,-30,66,58,28,28],[0,28,60,62,30,28],[0,-4,92,46,42,24],[2,-6,116,26,24,14]]);
    const a=[E.clayR,E.roofLight,E.clayT];
    FX([[-52,66],[-38,74],[-22,64],[-6,76],[10,66],[26,74],[42,64],[54,74]],59,4.8,a);FY([[4,66],[18,76],[34,66],[48,74]],63,4.8,a);FX([[-32,98],[-12,104],[10,98],[30,104]],39,4.8,a);FY([[-28,98],[-8,104],[14,98]],47,4.8,a);
  },
  almondTree(){
    box(0,0,0,12,12,10,wood);box(-3,2,10,8,8,54,dark);box(-22,6,56,14,6,18,dark);box(16,-6,52,12,6,20,dark);
    const p=[E.clayL,E.clayR,E.foam],q=[E.foam,E.cloth,E.foam];
    for(const[x,y,z,a,b,h,c]of[[-28,-22,72,28,26,30,p],[24,-28,70,28,26,32,q],[-26,26,66,26,24,28,q],[26,20,64,28,26,30,p],[0,-6,104,34,30,28,p],[-10,-12,132,20,18,18,q]])box(x,y,z,a,b,h,c);
    FX([[-42,72],[-26,82],[-10,70]],50,4,leaf);FX([[8,68],[26,80],[44,70]],46,4,leaf);FX([[-34,66],[-18,74],[16,66],[36,82]],50.5,3.4,wood);FY([[2,72],[20,82],[36,68]],54,3.6,wood);FX([[-20,112],[12,116]],24,4,wood);
  },
  melonPatch(){
    for(const[x,y,a,b]of[[-34,-30,26,22],[22,-36,30,18],[-30,24,28,24],[34,14,22,28],[4,46,22,14]])box(x,y,0,a,b,9,leaf);
    for(const[x,y]of[[-50,-40],[-20,-44],[6,-30],[46,-40],[-52,8],[-8,14],[50,38],[-14,48]])box(x,y,9,8,7,8,young);
    const mc=[E.goldDome,E.goldShade,E.goldDome],melon=(x,y,s)=>{rd(x,y,4,s*.8,s*.35,mc);rd(x,y,4+s*.35,s,s*.8,mc);rd(x,y,4+s*1.15,s*.75,s*.35,mc);for(const i of[-.45,0,.45]){box(x+i*s*.8,y+s+.3,5+s*.35,s*.09,.6,s*.8,flat(E.leafShade));box(x+s+.3,y+i*s*.8,5+s*.35,.6,s*.09,s*.8,flat(E.leafShade))}box(x,y,4+s*1.5,1.8,1.8,7,wood)};
    melon(-22,-18,19);melon(28,-20,16);melon(-34,30,15);
    melon(14,22,21);box(44,44,0,11,8,5,clay);box(44,44,5,10,7,5,red);for(const x of[38,44,50])box(x,44,10.2,1,1,1,dark);
  },
  gardenGate(){
    for(const x of[-46,46]){box(x,0,0,15,15,7,rock);bricks(x,0,7,12,12,74,5,2);box(x,0,81,15,15,5,clay)}
    for(const[x,h]of[[-54,30],[-38,20],[54,26]])box(x,14,0,4,4,h,leaf);
    box(-26,26,5,2.5,20,58,wood);for(const z of[14,48])box(-23,26,z,.8,20,4,dark);box(26,26,5,2.5,20,58,wood);for(const z of[14,48])box(29,26,z,.8,20,4,dark);
    for(const[x,z,a,h]of[[-46,86,17,16],[-30,96,14,18],[-10,106,14,18],[12,106,14,18],[32,96,14,18],[48,86,17,16]])box(x,0,z,a,12,h,leaf);
    for(const[x,z,c]of[[-50,92,clay],[-32,104,linen],[-12,112,gold],[10,116,clay],[30,104,linen],[48,92,gold]])box(x,13,z,3.6,2,7,c);
  },
  // --- new: Ephesians ---
  armouryHome1(){armHome(1)},armouryHome2(){armHome(2)},armouryHome3(){armHome(3)},
  armourStand(){stand()},
  armourBelt(){
    stand();box(0,0,58,20,13,30,linen);box(0,0,52,23,16,12,clay);for(const x of[-15,15])box(x,16.4,54,3,.6,8,gold);box(0,17,51,8,2,14,bronze);
    for(let i=0;i<6;i++){box(-19+i*7.6,16,26,3,1.4,26,i%2?clay:dark);box(-19+i*7.6,17.6,27,1.8,.5,4,gold)}for(let i=0;i<3;i++){box(23,-10+i*9,26,1.4,3.4,26,i%2?clay:dark)}
  },
  armourBreastplate(){
    stand();box(0,0,40,27,17,16,bronze);for(let i=0;i<7;i++)box(-24+i*8,18,26,3.4,1.4,16,i%2?clay:dark);for(let i=0;i<3;i++)box(28,-10+i*10,26,1.4,4,16,clay);
    box(0,0,56,31,19,40,bronze);box(0,0,96,24,16,9,bronze);for(const x of[-13,13]){box(x,19.5,74,11,1.4,18,gold);box(x,20.4,78,8,.6,11,flat(E.goldShine))}box(0,19.5,58,1.2,.8,34,flat(E.goldShade));for(const x of[-9,9])box(x,19.5,58,6,.8,12,flat(E.goldShine));
    for(const x of[-27,27])box(x,0,92,9,14,14,clay);box(0,0,105,10,9,5,linen);box(0,0,110,9,9,12,woodL);
  },
  armourShoes(){
    for(const x of[-40,40])box(x,0,0,6,24,26,wood);box(0,0,26,54,28,7,woodL);
    for(const x of[-23,23]){box(x,2,33,14,25,6,dark);box(x,-12,39,13,11,34,clay);for(const z of[46,56,66])box(x,-.8,z,13,.6,4,flat(E.goldShine));box(x,14,39,13,4,9,clay);box(x,22,39,13,3,6,clay);box(x,-12,73,14,12,4,gold);box(x,-12,77,9,8,.5,hole)}
  },
  armourShield(){
    box(0,-6,0,38,26,7,wood);for(const x of[-22,22])box(x,-14,7,4,4,80,wood);box(0,-14,84,30,4,6,wood);box(0,14,7,34,6,6,woodL);
    box(0,4,13,36,5,104,gold);box(0,9.4,18,31,.8,94,clay);box(0,10.4,20,3,.6,90,gold);box(0,10.4,62,29,.6,6,gold);disc(0,11,50,15,2,bronze);disc(0,13.4,58,7,2.4,flat(E.goldShine));
    for(const x of[-20,20])for(const z of[34,92])box(x,10.6,z,5,.6,5,gold);
  },
  armourHelmet(){
    box(0,0,0,30,24,7,wood);box(0,0,7,24,19,4,woodL);box(0,0,11,5,5,34,wood);box(0,0,45,17,15,8,woodL);
    box(-24,2,49,4,22,42,gold);box(-2,-6,53,22,18,38,gold);box(0,12.5,53,20,1,36,hole);
    box(24,2,49,4,22,42,gold);
    box(-19,21,49,7,3.5,30,gold);box(19,21,49,7,3.5,30,gold);box(0,21,66,3,3.5,22,gold);
    box(0,0,85,31,27,9,bronze);box(0,0,94,28,24,14,gold);box(0,0,108,23,20,8,gold);box(0,0,116,15,14,5,bronze);
    box(0,-2,121,4,24,5,bronze);for(let i=0;i<7;i++)box(0,-29+i*9,[108,124,126,126,126,120,110][i],6,4.7,[34,24,27,28,26,24,20][i],i%2?tile:clay);
  },
  armourSword(){
    box(0,0,0,40,24,9,wood);box(0,0,9,34,18,5,woodL);for(const x of[-26,26])box(x,-4,14,4,5,62,wood);box(0,-4,72,34,5,6,wood);box(0,-4,30,34,4,5,wood);
    box(0,5,14,3,2,10,water);box(0,5,24,7,3,70,[E.waterShine,E.water,E.foam]);box(0,8.2,26,1.2,.4,66,flat(E.sea));
    box(0,5,94,24,6,7,gold);box(0,5,101,5,5,24,clay);for(const z of[106,113,120])box(0,5,z,5.6,5.6,2,gold);rd(0,5,125,9,9,bronze);
    box(24,12,14,6,4,46,dark);box(24,16.4,18,6,.6,4,gold);box(24,16.4,50,6,.6,6,gold);
  },
  cornerstone(){
    for(const[x,y]of[[36,-38],[36,-8]])box(x,y,0,20,14,16,wall);
    for(const[x,y]of[[-48,-24],[-18,-24]])box(x,y,0,14,20,16,wall);
    box(22,-22,0,38,34,26,rock);box(22,-22,26,34,30,20,wall);box(22,8.4,31,22,.6,10,rock);box(56.4,-22,31,.6,20,10,flat(E.stoneShade));box(22,-22,46,30,26,2,rock);
    for(const[x,y]of[[-48,32],[-20,38]])box(x,y,0,13,11,14,rock);box(24,38,0,17,2.5,3,wood);box(8,46,0,2.5,14,3,wood);
  },
  armourBench(){
    for(const x of[-48,48])for(const y of[-18,14])box(x,y,0,4,4,34,wood);box(0,0,12,46,16,4,wood);box(-22,0,16,12,10,12,clay);box(12,0,16,16,9,6,dark);
    box(0,0,34,58,26,7,woodL);box(-34,-4,41,12,9,6,dark);box(-34,-4,47,7,6,8,dark);box(-34,-4,55,18,9,8,rock);
    box(6,4,41,14,12,2,bronze);disc(6,0,43,13,2,bronze);box(36,-10,41,3,3,20,wood);box(36,-10,61,9,5,8,rock);
    for(const[x,c]of[[30,clay],[44,dark]])box(x,14,41,5,8,3,c);
    rd(-36,44,0,13,16,wood);rd(-36,44,16.2,9.5,0,water);
  }
});
// ---------- batch 8 helpers ----------
const ripe=[E.dome,E.domeShade,E.domeShine],stoneF=flat(E.stoneShade),byDepth=L=>L.sort((a,b)=>a[0]+a[1]-b[0]-b[1]);
function lydia(n){
  const w=n>2?lit:hole;
  box(0,0,0,66,60,5,rock);
  roman(-20,-30,5,40,24,62,20,w,0);win(-20,-6,9,9,34);for(const x of[-46,8])win(x,-6,44,5,13,w);
  if(n>2){box(-20,-30,67,28,18,40,wall);for(const x of[-38,-20,-2])win(x,-12,82,5,16,lit);winR(8,-30,82,5,16,lit);tiled(-20,-30,107,33,22,18)}
  if(n>1){flatHouse(44,-32,5,18,22,72);if(n>2){for(const[x,y]of[[30,-50],[58,-50],[30,-14]])box(x,y,84,2,2,28,wood);box(44,-26,84,10,8,9,wood);box(44,-26,93,11,9,3,grape);box(58,-14,84,2,2,28,wood);for(let i=0;i<4;i++)box(29+i*10,-32,112,5,23,4,i%2?linen:grape)}}
  if(n>1){
    box(-22,10,5,30,8,20,wood);box(-22,10,25,32,10,3,woodL);for(const[x,c]of[[-44,grape],[-29,linen],[-14,grape],[1,red]]){box(x,10,28,6,7,6,c);box(x,10,34,5,6,5,c==grape?linen:grape)}
    for(const x of[-58,16])box(x,32,5,2.5,2.5,44,wood);
    for(let i=0;i<7;i++)box(-57+i*12,13,49,6,20,4,i%2?linen:grape);for(let i=0;i<7;i++)box(-57+i*12,33.5,41,6,1.2,9,i%2?linen:grape);
  }
  box(46,30,5,9,9,17,clay);box(46,30,22,5,5,5,clay);box(46,30,27,7,7,3,clay);
  if(n>2){box(30,44,5,8,8,10,clay);box(30,44,15,9,9,12,leaf);box(30,44,27,5,5,5,ripe)}
}
function prison(n){
  box(0,0,0,64,54,7,rock);bricks(-4,-8,7,52,38,66,6,4);
  for(const x of[-38,32]){win(x,30,42,9,18);for(const i of[-5,0,5])box(x+i,31,42,1,.6,18,stoneF)}
  for(const y of[-26,8]){winR(48,y,42,8,18);for(const i of[-4,0,4])box(49,y+i,42,.6,1,18,stoneF)}
  box(-4,31,7,17,1,42,rock);win(-4,32,7,13,38,n>1?lit:hole);
  if(n<2){box(-4,33,7,12.5,1,37,wood);for(const z of[13,24,35])box(-4,34.2,z,12.5,.6,3,hole);box(5,35,22,2.4,1,6,gold)}
  box(-4,-8,73,56,42,7,rock);box(-4,-8,80,48,34,.5,wall);
  for(const x of[-50,-20,10,42])box(x,-44,80,8,5,11,wall);for(const y of[-12,20])box(-54,y,80,5,8,11,wall);
  for(const y of[-14,14])box(46,y,80,5,8,11,wall);for(const x of[-44,-14,16,44])box(x,28,80,8,5,11,wall);
  if(n>1){box(10,45,7,1.6,12,36,wood);for(const z of[13,24,34])box(12,45,z,.5,12,3,hole);
    for(const[x,y]of[[-26,42],[-21,45],[-16,43],[-31,45],[-12,47]])box(x,y,7,3,1.4,2,stoneF);box(-36,44,7,5,4,5,dark);box(-8,45,7,5,4,5,dark);box(-4,43,7,9,7,.4,flat(E.goldShine))}
}
function hill(n){
  const w=n>2?lit:hole;
  for(const[c,a,z]of[[0,64,0],[-10,53,14],[-20,41,28],[-30,28,42]])box(c,c,z,a,a,14,leaf);
  // a lane of steps climbs the front of the hill
  for(let i=0;i<9;i++)box(6-i*1.4,62-i*6.4,0,8,3.6,Math.min(56,6+i*6.1),rock);
  roman(-34,-34,56,18,16,n>1?48:34,14,w);
  if(n>2){box(-34,-34,104,12,11,26,wall);win(-40,-23,111,3.4,12,lit);win(-28,-23,111,3.4,12,lit);winR(-22,-34,111,3.4,12,lit);tiled(-34,-34,130,16,15,12)}
  if(n>1)roman(12,-42,42,13,13,34,11,w);
  if(n>1)flatHouse(-44,12,42,11,12,30);
  if(n>1){roman(35,-20,28,12,13,32,11,w)}else box(30,-30,28,10,12,12,rock);
  if(n>2)flatHouse(50,-46,14,10,10,30);
  roman(-32,34,28,13,12,30,11,w);
  if(n>2){flatHouse(-48,50,14,9,9,26);roman(-22,56,14,12,8,24,9,w)}
  if(n>2)roman(38,20,14,14,14,32,11,w);
  for(const[x,y,z]of byDepth([[54,-14,14],[24,2,28],[52,48,14],[30,54,14],[-54,30,28]])){if(n<3||z>14||y>40)box(x,y,z,6,6,9,leaf),box(x,y,z+9,4,4,5,x>40?clay:gold)}
}
function rooted(n){
  const s=n>1?1:.62,r=(x,y,a,b,h)=>box(x*s,y*s,0,a*s,b*s,h*s,wood);
  for(const q of byDepth([[-34,-8,18,7,16],[-56,-14,10,5,9],[-6,-34,7,18,16],[-12,-56,5,10,9],[-24,-24,12,12,18]]))r(...q);
  r(0,0,24,24,20);box(0,0,20*s,17*s,17*s,24*s,wood);
  for(const q of byDepth([[34,-10,18,7,16],[56,-16,10,5,9],[72,-10,8,4,5],[-10,34,7,18,16],[-18,56,5,10,9],[-12,72,4,8,5],[28,28,13,13,18],[46,40,9,8,11],[40,54,6,9,8],[20,48,6,12,10],[60,46,8,5,6]]))r(...q);
  box(0,0,44*s,13*s,13*s,46*s,wood);
  for(const[x,z,h]of[[-6,24,34],[5,30,40]])box(x*s,17.4*s,z*s,1.6*s,.5,14*s,dark);
  if(n>1){box(-28,8,72,20,8,20,wood);box(28,0,68,20,8,22,wood);
    const k=.87;canopy([[-34,-34,90,38,36,44],[34,-36,86,36,34,42],[-36,34,84,38,34,42],[0,0,128,54,52,36],[36,34,82,38,36,44],[-6,-8,164,38,36,28],[-8,-10,192,20,18,14]].map(([x,y,z,a,b,h])=>[x*k,y*k,z,a*k,b*k,h]));
    for(const[x,y,z]of[[20,71,96],[48,71,108],[-20,69,98],[-50,69,106],[0,53,140],[26,53,148]])box(x*k,y*k,z,5,1.6,7,gold);for(const[y,z]of[[14,96],[36,110],[56,98]])box(75*k,y*k,z,1.6,5,7,gold)}
  else canopy([[-12,-12,50,26,24,28],[14,-10,48,24,24,26],[0,14,46,28,24,28],[0,0,76,24,22,20]]);
}
function robe(x,y,z,c,s){box(x,y,z,8,2,44,c);box(x,y,z+34,14,2.4,11,c);box(x,y+2.3,z+22,8,.6,4,s);box(x,y+2.3,z,8,.6,4,s);box(x,y,z+45,4,1.6,2,s)}
function row(n){
  const w=n>2?lit:hole,U=[[-68,54,0],[-24,46,1],[20,70,0],[66,48,1]],on=n>2?[0,1,2,3]:n>1?[0,1,2]:[1,2];
  const x0=U[on[0]][0]-23,x1=U[on.at(-1)][0]+22;box((x0+x1)/2,2,0,(x1-x0)/2,30,5,rock);
  for(const i of on){const[x,h,g]=U[i];
    box(x,-4,5,20,22,h,wall);win(x-8,18,5,6,28,[E.woodDeep,E.woodDeep,E.woodDeep]);win(x+9,18,20,4.5,12,w);winR(x+20,-4,5+h*.5,5,12,w);
    if(h>60){for(const j of[-9,8])win(x+j,18,52,4.5,13,w)}
    if(g)tiled(x,-4,5+h,22,26,18);else{box(x,-4,5+h,22,25,6,clay);box(x,-4,10+h,18,21,2,rock);if(n>2){box(x-8,-8,12+h,6,6,9,clay);box(x-8,-8,21+h,7,7,8,leaf)}}
    if(n>2){box(x+1,20,31,2,2,2,wood);box(x+1,21,22,3,3,9,lit);box(x-8,24,36,9,6,3,i%2?clay:grape)}
  }
}
function lampPost(on){
  rd(0,0,0,20,7,rock);rd(0,0,7,13,6,wall);box(0,0,13,4,4,118,wood);box(0,0,44,6,6,5,gold);box(0,0,122,40,4,6,wood);
  for(const x of[-32,32]){box(x,0,114,1.4,1.4,8,dark);box(x,0,108,11,11,5,clay);
    box(x,0,84,9,9,24,on?lit:[E.window,E.woodDeep,E.window]);if(on){box(x,9.2,88,5,.6,15,flat(E.goldShine));box(x+9.2,0,88,.6,5,15,flat(E.goldShine))}
    for(const[i,j]of[[-9,9],[9,9],[9,-9]])box(x+i,j,84,1.4,1.4,24,wood);box(x,0,79,11,11,5,clay)}
  box(0,0,128,8,8,8,gold);if(on){rd(0,0,136,13,5,clay);rd(0,0,141,10,8,bronze);rd(0,0,149,7,9,gold);box(0,0,158,3.5,3.5,10,flat(E.goldShine))}else{rd(0,0,136,13,5,clay);rd(0,0,141.2,9,0,hole)}
}
function shop(n){
  const w=n>2?lit:hole;
  box(0,0,0,66,60,6,rock);
  box(-12,-54,6,50,5,72,wall);box(-58,-26,6,4,28,72,wall);
  for(const x of[-44,18])win(x,-49,52,6,14,w);
  if(n>1){box(-12,-48,40,34,1,3,wood);
    // tools on the back wall
    box(-34,-46,24,1.6,1,18,wood);box(-34,-46,20,6,1.6,6,rock);box(-20,-46,20,1.6,1,22,wood);box(-17,-46,18,5,1.2,9,rock);box(-4,-46,34,12,1,4,rock);box(-14,-46,32,3,1.4,8,wood);box(14,-46,20,1.8,1,22,wood);box(14,-46,18,7,1,3,wood)}
  box(-14,-26,24,32,12,5,wood);for(const x of[-42,14])box(x,-24,6,3.5,10,18,wood);
  if(n>1){box(-32,-26,29,9,7,9,clay);box(-10,-26,29,14,5,5,woodL);box(10,-26,29,5,5,10,gold)}
  if(n>1){box(50,-32,6,14,26,56,wall);win(50,-6,6,7,30);winR(64,-40,34,5,12,w);winR(64,-20,34,5,12,w);if(n<3){box(50,-32,62,16,29,6,clay);box(50,-32,67,12,25,2,rock)}else{box(50,-32,62,14,26,32,wall);win(50,-6,74,6,13,lit);winR(64,-40,74,5,13,lit);winR(64,-20,74,5,13,lit);tiled(50,-32,94,16,28,18)}}
  for(const x of[-56,-26,4,32])box(x,2,6,3.5,3.5,72,wood);
  box(-12,2,74,50,5,7,wood);
  if(n<2){for(let i=0;i<5;i++)box(-54+i*21,-26,81,3,32,5,woodL)}
  else{box(-12,-26,79,50,30,3,wall);tiled(-12,-26,82,54,34,26)}
  if(n>2){for(const x of[-41,-11,18]){box(x,4,64,1,1,10,wood);box(x,4,54,5,5,10,lit)}
    box(30,38,6,20,12,4,wood);box(24,36,10,10,9,12,woodL);box(42,40,10,7,7,8,gold)}
  box(-44,38,6,12,12,14,wood);box(-44,38,20,10,10,6,gold);if(n>1){box(-14,42,6,14,5,5,woodL);box(-10,42,11,14,5,5,wood)}
}
function teach(n){
  const w=n>2?lit:hole;
  box(0,0,0,66,62,6,rock);
  box(-14,-54,6,48,5,68,wall);box(-58,-27,6,4,28,68,wall);
  // scroll shelves along the back of the open hall
  box(-14,-46,6,38,4,56,wood);for(let r=0;r<(n>1?3:2);r++)for(let i=0;i<6;i++){const x=-45+i*12.4,z=12+r*17;win(x,-42,z,5,13);if(n>1||(i+r)%2){box(x-2,-41,z+1,2,.8,5,linen);box(x+2.4,-41,z+1,2,.8,5,gold);if(n>1)box(x,-41,z+6,2,.8,5,(i+r)%2?linen:clay)}}
  box(-14,-16,6,34,14,1.4,clay);box(-14,-16,7.4,29,10,.5,gold);
  box(-14,-20,8,20,8,16,wood);box(-14,-20,24,23,10,3,woodL);box(-14,-20,27,15,7,1.4,linen);for(const x of[-30,2])box(x,-20,27,2.4,8,5,linen);
  if(n>1)roman(50,-30,6,14,26,58,15,w);
  for(const x of[-54,-27,0,27])col(x,4,6,68,3.6);
  box(-14,4,74,48,7,7,rock);box(-14,-26,81,48,30,3,wall);tiled(-14,-26,84,54,36,24);
  if(n>2){box(-14,-28,100,30,18,36,wall);for(const x of[-34,-14,6])win(x,-10,115,5.5,16,lit);winR(16,-28,115,6,16,lit);tiled(-14,-28,136,35,23,18)}
  if(n>2)for(const x of[-40,-13,14]){box(x,6,64,1,1,10,wood);box(x,6,54,5,5,10,lit)}
  for(let i=0;i<2;i++)box(-14,18+i*6,0,30,4,6-i*3+3,wall);
  if(n>1){for(const x of[-46,-14,18]){box(x,44,6,12,6,9,wood);box(x,44,15,13,7,3,x==-14?linen:clay)}}
  if(n>2){box(50,24,6,8,8,13,clay);box(50,24,19,10,10,14,leaf);box(50,24,33,6,6,8,leaf);box(52,50,6,6,6,10,clay);box(52,50,16,8,8,8,ripe)}
}
Object.assign(S,{
  // --- new: Philippians ---
  riverBend(){
    const o=[4,2,0,-3,-4,-2,1,4,5],bank=[E.leafShade,E.leafShade,E.stone];
    for(let i=0;i<9;i++)box(i*20-80,o[i],0,10.3,32,2,bank);
    for(let i=0;i<9;i++)box(i*20-80,o[i],2,10.3,25,.4,flat(E.water));
    for(const[x,y,l]of[[-74,-10,11],[-50,10,14],[-26,-12,12],[-4,6,15],[18,-14,11],[36,12,13],[58,-8,12],[76,14,9],[-72,20,9],[6,20,10]])box(x,y,2.4,l*.6,1,.4,flat(E.waterShine)),box(x+l*.5,y+3.4,2.4,l*.4,1,.4,flat(E.waterShine));
    for(const[x,y,a]of[[-84,-24,5],[-58,-26,7],[-12,-32,6],[24,-31,8],[68,-24,6],[-66,32,7],[-30,28,5],[12,25,8],[50,31,6],[82,34,5]])box(x,y,2,a,a*.8,3,rock);
  },
  lydiaHouse1(){lydia(1)},lydiaHouse2(){lydia(2)},lydiaHouse3(){lydia(3)},
  prison1(){prison(1)},prison2(){prison(2)},
  prayerSpot(){
    rd(0,0,0,62,3,rock);rd(0,0,3,44,.6,wall);
    const seat=[[-46,-14,8,14,grape],[-34,-36,12,10,linen],[-10,-48,15,8,clay],[20,-46,14,8,gold],[-46,18,8,13,gold]];
    for(const[x,y,a,b,c]of byDepth(seat)){box(x,y,3,a,b,16,rock);box(x,y,19,a+1,b+1,3,wall);box(x,y,22,a-2,b-2,4,c)}
    rd(0,0,3.6,17,8,rock);rd(0,0,11.6,13,5,wall);box(0,0,16.6,13,8,1.2,linen);for(const x of[-13,13])box(x,0,16.6,2.4,9,5,linen);for(let i=0;i<3;i++)box(0,-4+i*4,17.8,9,.7,.4,flat(E.woodDark));
    for(const[x,y,c]of byDepth([[42,8,clay],[28,34,grape],[-8,42,linen]])){box(x,y,3.6,11,10,2,c);box(x,y,5.6,8,7,1,c==linen?gold:linen)}
  },
  dyeVats(){
    for(const[x,y,r,h,c]of[[-34,-26,24,34,ripe],[26,-32,22,28,red],[14,24,27,30,grape]]){
      rd(x,y,0,r+3,5,rock);rd(x,y,5,r,h,wood);rd(x,y,5+h*.3,r+1.4,4,gold);rd(x,y,5+h*.8,r+1.4,4,gold);rd(x,y,5+h+.2,r-5,0,c);
      if(r>25){box(x-6,y-4,5+h,2,2,46,woodL);box(x+8,y+4,5+h-1,8,6,8,ripe);box(x+8,y+4,12+h,6,4,5,ripe)}}
    box(-40,34,0,15,13,9,wood);for(const[x,y,z]of[[-46,30,9],[-36,30,9],[-42,40,9],[-32,39,9],[-40,34,15]])rd(x,y,z,5.4,6,(x+y)%3?linen:red);
  },
  purpleCloth(){
    for(const x of[-60,60])box(x,-14,0,4,4,108,wood);box(0,-14,104,66,3.5,6,wood);
    for(const[x,c,s]of[[-42,grape,linen],[-14,linen,ripe],[14,grape,gold],[42,ripe,linen]]){box(x,-12,34,12.5,2,74,c);for(const z of[40,92])box(x,-9.8,z,12.5,.4,4,s)}
    box(-14,26,0,30,14,5,wood);for(const[x,z,c]of[[-30,5,grape],[-4,5,linen],[-30,14,linen],[-4,14,ripe],[-17,23,grape]])box(x,26,z,12,12,9,c);
    rd(38,28,0,14,14,wood);rd(38,28,14.2,10.5,0,grape);
  },
  footBridge(){
    const z=i=>20*Math.sin(i/8*Math.PI);
    for(const y of[-68,68])if(y<0)box(0,y,0,28,10,9,rock);
    for(let i=0;i<9;i+=2)box(-20,-64+i*16,z(i)+6,3,3,28,wood);for(let i=0;i<9;i++)box(-20,-64+i*16,z(i)+30,2.4,8.2,4,woodL);
    for(let i=0;i<9;i++)box(0,-64+i*16,z(i),22,8.1,7,i%2?wood:[E.wood,E.woodDark,E.goldDome]);
    box(0,70,0,28,10,8,rock);
    for(let i=0;i<9;i+=2)box(20,-64+i*16,z(i)+6,3,3,28,wood);for(let i=0;i<9;i++)box(20,-64+i*16,z(i)+30,2.4,8.2,4,woodL);
  },
  willowTree(){
    const ring=[];for(let i=0;i<22;i++){const t=i/22*Math.PI*2,r=i%2?56:47;ring.push([Math.cos(t)*r,Math.sin(t)*r,i])}byDepth(ring);
    const strand=([x,y,i])=>{const l=[74,58,88,66][i%4];box(x,y,128-l,7,7,l,i%2?leaf:young);box(x,y,120-l,4.5,4.5,9,i%2?leaf:young)};
    ring.filter(q=>q[0]+q[1]<0).forEach(strand);
    box(0,0,0,20,18,12,wood);box(-3,2,12,14,13,46,wood);box(4,0,58,12,11,62,wood);
    rd(0,0,120,58,18,leaf);rd(0,0,138,48,16,leaf);rd(0,0,154,32,12,leaf);
    ring.filter(q=>q[0]+q[1]>=0&&!(q[2]%6==4)).forEach(strand);
  },
  // --- new: Colossians ---
  hilltown1(){hill(1)},hilltown2(){hill(2)},hilltown3(){hill(3)},
  rootedTree1(){rooted(1)},rootedTree2(){rooted(2)},
  robeLine(){
    for(const x of[-62,62])box(x,-8,0,4,4,96,wood);box(0,-8,88,64,1.4,2.4,linen);
    for(const[x,c,s]of[[-44,linen,clay],[-15,clay,linen],[15,ripe,linen],[44,gold,clay]])robe(x,-6,38,c,s);
    box(-16,28,0,22,15,14,wood);box(-16,28,14,24,17,4,gold);box(-22,26,18,12,11,7,linen);box(-6,30,18,9,10,8,red);
    for(const x of[24,38]){box(x,30,0,5,11,3,dark);box(x,34,3,5,2,4,clay)}
  },
  woolBaskets(){
    for(const[x,y,c,s]of byDepth([[-32,-22,linen,1],[28,-28,red,.9],[4,26,ripe,1.05]])){
      rd(x,y,0,23*s,10*s,wood);rd(x,y,10*s,26*s,12*s,gold);rd(x,y,22*s,28*s,5*s,wood);
      const z=27*s;for(const[i,j]of[[-10,-10],[10,-10],[-10,10],[10,10]])rd(x+i*s,y+j*s,z,11*s,12*s,c);rd(x,y,z+12*s,12*s,11*s,c)}
    box(-44,38,0,8,8,3,wood);box(-44,38,3,2,2,40,woodL);rd(-44,38,12,9,14,linen);box(46,20,0,10,9,8,linen);box(46,20,8,7,6,5,linen);
  },
  saltTable(){
    for(const x of[-44,44])for(const y of[-24,24])box(x,y,0,4,4,34,wood);box(0,0,34,54,34,6,woodL);box(0,0,40,40,34.5,1,linen);box(0,34.6,26,40,.6,14,linen);
    rd(-14,-8,41,19,7,tile);rd(-14,-8,48,17,2,rock);rd(-14,-8,50,14,6,flat(E.foam));rd(-14,-8,50,14,6,linen);rd(-14,-8,56,9,6,linen);rd(-14,-8,62,4,5,linen);
    box(26,-10,41,9,8,20,clay);box(26,-10,61,6,5,6,clay);box(26,-10,67,8,7,3,clay);
    box(18,18,41,13,8,9,[E.goldShade,E.woodLight,E.goldDome]);box(18,18,50,8,5,4,gold);box(-28,20,41,2,9,2,wood);box(-28,28,41,4,4,3,wood);
  },
  terraceGarden(){
    box(0,0,0,64,54,16,rock);box(0,0,16,60,50,1,soil);
    for(const x of[-40,-14,12,38])for(const y of[28,42]){box(x,y,17,8,4,9,leaf);box(x,y,26,4,3,5,(x+y)%4?clay:gold)}
    for(let i=0;i<6;i++)box(-53+i*21,54,3+(i%2)*6,9,.6,5,stoneF);
    box(0,-18,17,60,32,18,rock);box(0,-18,35,56,28,1,soil);for(let i=0;i<6;i++)box(-50+i*20,14,20+(i%2)*7,8.5,.6,5,stoneF);
    for(const x of[-40,-14,12,38])for(const y of[-34,-8]){box(x,y,36,2,2,30,wood);box(x,y,48,9,7,22,leaf);box(x,y+7.5,48,3,1,9,ripe);box(x+9.4,y,50,1,3,9,ripe)}
  },
  // --- new: 1 Thessalonians ---
  lampStreet(){
    const s=[E.stoneShade,E.stoneShade,E.wallTop];box(0,0,0,92,25,2,s);
    for(let i=0;i<9;i++)for(let j=0;j<4;j++)box(i*20-81+(j%2?1:-1),j*10-15,2,9,4.4,.5,(i*2+j)%5==0?stoneF:(i+j)%3?rock:flat(E.stone));
    for(const y of[-23,23])for(let i=0;i<8;i++)box(i*23-80.5,y,2,10.6,2,2.4,rock);
  },
  streetHomes1(){row(1)},streetHomes2(){row(2)},streetHomes3(){row(3)},
  streetLamp1(){lampPost(0)},streetLamp2(){lampPost(1)},
  trumpetStand(){
    box(0,0,0,50,20,7,wood);box(0,0,7,44,14,4,woodL);
    for(const x of[-30,26]){box(x,0,11,4,4,50,wood);for(const y of[-9,9])box(x,y,58,3,3,18,wood);box(x,0,58,4,11,5,wood)}
    box(-72,0,66,3,5,10,gold);box(-24,0,68,48,4,8,bronze);for(const x of[-44,-6,20])box(x,0,67,3,5.4,10,clay);
    // round bell, opening towards the viewer
    const ring=(x,t,q,c)=>{for(const[a,b]of[[1,.42],[.76,.76],[.42,1]])box(x,0,72-q*b,t,q*a,q*b*2,c)};
    for(const[x,q]of[[28,6],[34,8],[40,11],[46,15],[51,20]])ring(x,3.2,q,bronze);ring(54.6,.2,16,hole);
  },
  cradle(){
    for(const x of[-40,40]){box(x,0,0,4,20,5,wood);for(const y of[-26,26])box(x,y,3,4,8,6,wood);box(x,0,5,4,14,10,wood)}
    box(0,0,14,48,24,6,wood);box(0,-24,20,48,3,24,wood);box(-46,0,20,3,24,50,wood);
    box(0,0,20,44,21,8,linen);box(-30,0,28,12,15,7,linen);box(10,0,28,32,20,6,ripe);box(-18,0,28,5,20,8,linen);for(const x of[2,20,36])box(x,0,34,2,20,.6,flat(E.foam));
    box(0,24,20,48,3,16,woodL);for(const x of[-30,-10,10,30])box(x,27.2,24,5,.5,8,wood);box(46,0,20,3,24,22,wood);
    box(-34,0,66,15,26,5,wood);box(-34,0,71,12,20,5,woodL);
    for(const x of[-26,-34])box(x,27,52,1,1,14,linen);box(-26,27,46,3,3,7,clay);box(-34,27,44,3,3,7,gold);
  },
  travelPack(){
    for(const x of[-46,40])box(x,-6,0,6,16,22,rock);box(-3,-6,22,56,20,6,wall);
    box(-28,-6,28,20,13,30,wood);box(-28,-6,58,21,14,5,dark);box(-28,8,42,15,1.4,20,dark);box(-28,9.6,42,4,1,6,gold);
    box(-28,-6,63,24,9,11,ripe);for(const x of[-44,-12])box(x,-6,62.5,2,9.8,12,linen);
    box(14,-6,28,10,9,20,red);box(14,-6,48,5,5,7,red);box(14,-6,55,3,3,5,wood);box(38,-4,28,10,8,7,[E.goldShade,E.woodLight,E.goldDome]);
    box(52,18,0,2.6,2.6,126,wood);box(48,18,122,7,2.6,5,wood);box(52,18,60,3.4,3.4,8,clay);
    for(const x of[-18,0]){box(x,32,0,6,12,3,dark);box(x,28,3,6,2,4,clay);box(x,38,3,6,2,3,clay)}
  },
  fountain(){
    rd(0,0,0,62,6,rock);rd(0,0,6,52,20,wall);rd(0,0,26,55,5,rock);rd(0,0,31.2,45,0,water);for(const[x,y]of[[-26,8],[22,-20],[-6,30],[30,14]])box(x,y,31.4,7,1.2,.4,flat(E.foam));
    rd(0,0,31,13,6,rock);box(0,0,37,7,7,38,wall);rd(0,0,75,12,4,rock);rd(0,0,79,26,7,wall);rd(0,0,86.2,21,0,water);
    box(0,0,86,5,5,16,wall);rd(0,0,102,8,6,gold);
    for(const[x,y]of[[-22,22],[25,6],[6,25]])box(x,y,32,1.8,1.8,50,flat(E.waterShine));for(const[x,y]of[[-22,22],[25,6],[6,25]])rd(x,y,31.6,6,0,flat(E.foam));
  },
  // --- new: 2 Thessalonians ---
  workshop1(){shop(1)},workshop2(){shop(2)},workshop3(){shop(3)},
  carpenterBench(){
    for(const x of[-52,52])for(const y of[-20,16])box(x,y,0,5,5,38,wood);box(0,0,12,50,18,4,wood);box(-28,0,16,16,10,8,woodL);box(20,0,16,14,11,14,clay);
    box(0,0,38,62,28,8,woodL);box(-58,30,34,4,4,14,dark);
    box(8,-14,46,48,6,5,[E.goldShade,E.woodLight,E.goldDome]);
    box(-26,8,46,17,6,5,wood);box(-34,8,51,3,3,8,dark);box(-20,8,51,4,4,4,wood);box(-40,8,46,4,4,3,rock);
    box(16,12,46,15,2,2,wood);box(33,12,46,5,5,8,dark);
    for(const[x,y]of[[-6,16],[2,20],[-2,10]])box(x,y,46,4,3,3,linen);for(const[x,y]of[[-22,44],[-10,40],[-14,48],[2,44]])box(x,y,0,5,4,3,linen);
    box(44,8,46,9,9,1,rock);box(50,8,47,2,8,6,rock);
  },
  toolRack(){
    box(0,-6,0,60,20,6,wood);for(const x of[-54,54])box(x,-10,6,4,4,104,wood);box(0,-11,14,50,2,88,woodL);box(0,-10,108,60,6,6,wood);
    // saw
    box(-36,-8,42,3,1,42,rock);box(-41,-8,42,2,1,38,rock);box(-38,-7.6,84,6,1.6,9,wood);
    // hammer, axe, set square, chisels
    box(-16,-8,36,2,1.4,44,wood);box(-16,-8,78,9,2.6,10,rock);
    box(8,-8,30,2,1.4,60,wood);box(14,-8,74,7,1.6,16,rock);box(20,-8,72,2,1.4,20,flat(E.foam));
    box(34,-8,46,2,1.2,44,gold);box(41,-8,46,8,1.2,4,gold);
    for(const[x,h]of[[-6,16],[26,20]]){box(x,-8,34,1.6,1.2,h,rock);box(x,-8,34+h,2.4,1.8,12,clay)}
    box(-28,6,6,20,8,14,wood);box(-28,6,20,17,6,.5,dark);for(const[x,h]of[[-40,18],[-32,24],[-24,16],[-16,22]]){box(x,6,18,1.6,1.6,h,wood);box(x,6,18+h,3,2.4,5,rock)}
    rd(30,6,6,11,12,clay);rd(30,6,18.2,7.5,0,hole);
  },
  sawHorse(){
    for(const x of[-34,34]){for(const y of[-22,22])box(x,y,0,4,5,18,wood);for(const y of[-12,12])box(x,y,16,4,5,20,wood);box(x,0,34,5,10,6,woodL)}
    for(const x of[-34,34])for(const y of[-13,13])box(x,y,38,3.4,3,14,wood);
    box(0,0,40,72,11,20,[E.window,E.woodDeep,E.wood]);box(72.4,0,42,.5,9,16,woodL);box(73,0,46,.4,5,8,wood);box(73.4,0,48.5,.3,2,3,dark);
    box(12,4,46,1,28,20,rock);box(12,34,48,2.6,5,22,wood);box(12,11.6,40,1.8,.6,14,hole);
    for(const[x,y]of[[6,34],[18,40],[4,46],[22,28]])box(x,y,0,5,4,2.4,gold);box(-24,44,0,20,6,10,wood);box(-3.6,44,1,.5,5,8,woodL);
  },
  grindstone(){
    box(0,0,0,48,30,5,wood);for(const x of[-26,26]){box(x,-18,5,5,4,50,wood)}box(0,-18,20,30,3,5,wood);
    disc(0,-4,20,38,7,rock);disc(0,3.4,32,26,.5,stoneF);disc(0,4,50,8,4,wood);box(0,12,55,3,10,6,dark);
    for(const x of[-26,26])box(x,16,5,5,4,50,wood);box(0,16,20,30,3,6,wood);
    box(0,24,55,3,3,6,dark);box(0,24,38,3,3,18,dark);box(0,30,38,3,6,5,woodL);
    box(38,24,5,8,8,14,wood);box(38,24,19,6,6,.4,water);
  },
  forge(){
    box(0,0,0,64,54,6,rock);
    bricks(-20,-20,6,36,28,34,4,4);box(-20,-20,40,39,31,5,clay);box(-20,-20,45,28,20,.5,dark);
    box(-20,-44,45,32,6,48,wall);box(-50,-22,45,5,26,48,wall);
    for(const[x,y,c,h]of[[-32,-26,clay,16],[-14,-28,gold,22],[-26,-12,gold,14],[-8,-14,clay,18],[-20,-20,flat(E.goldShine),28]])box(x,y,45.5,6,6,h,c);
    for(const[x,y]of[[-38,-6],[-22,-4],[-6,-6],[4,-24]])box(x,y,45.5,6,5,6,dark);
    box(-20,-24,93,38,28,6,clay);box(-20,-24,99,28,20,12,wall);box(-20,-24,111,18,14,22,wall);box(-20,-24,133,21,17,5,clay);
    for(const x of[-20])win(x,8,10,13,18,lit),win(x,8.8,10,8,12,flat(E.goldShine));
    box(38,-26,6,14,16,8,wood);box(38,-26,14,12,14,4,clay);box(38,-26,18,13,15,3,dark);box(38,-26,21,12,14,5,clay);box(38,-26,26,14,16,4,wood);
    rd(26,30,6,14,20,wood);box(26,30,26,9,7,6,rock);box(26,30,32,7,5,6,stoneF);box(26,30,38,19,8,9,rock);box(48,30,40,5,5,5,rock);
    box(20,30,47,2,10,3,wood);box(20,38,47,6,4,7,dark);
    rd(-34,34,6,14,16,wood);rd(-34,34,22.2,10,0,water);
  },
  loom(){
    for(const x of[-52,52]){box(x,0,0,6,24,7,wood);box(x,0,7,5,5,122,wood)}box(0,0,122,60,6,8,woodL);box(0,0,114,52,7,7,clay);box(0,0,24,50,4,5,wood);
    for(let i=0;i<16;i++)box(-41+i*5.5,2,29,.9,.8,86,linen);
    box(0,3,74,43,1.6,40,linen);for(const[z,h,c]of[[78,5,clay],[88,8,ripe],[101,5,gold]])box(0,4.8,z,43,.4,h,c);
    box(4,5,68,30,2,4,wood);box(0,7,52,54,3,4,wood);
    for(let i=0;i<8;i++)box(-38.5+i*11,3,14,4,3,11,i%2?clay:red);
    box(-26,34,0,18,12,10,wood);for(const[x,c]of[[-36,clay],[-26,ripe],[-16,gold]])rd(x,34,10,5.6,9,c);
  },
  lumberRack(){
    for(const x of[-46,46]){box(x,-26,0,4,4,84,wood);box(x,0,0,4,30,5,wood)}
    const L=[woodL,wood,[E.goldShade,E.woodLight,E.goldDome]];for(let r=0;r<4;r++)for(let j=0;j<4;j++)box((r*3+j*5)%7-3,-18+j*11.4,5+r*10,66,5.3,9.4,L[(r+j*2)%3]);
    for(let j=0;j<3;j++)box(j*3-4,-16+j*11.4,45,60,5.3,8,L[(j+1)%3]);for(const x of[-46,46])box(x,28,0,4,4,62,wood);
    for(const[y,z]of[[42,0]]){box(-14,y,z,40,8,15,[E.window,E.woodDeep,E.wood]);box(26.4,y,z+1.5,.5,6.4,12,woodL);box(27,y,z+4.5,.4,3,6,wood)}
  },
  handCart(){
    disc(-10,-28,0,24,3,dark);box(-10,0,20,3,32,5,wood);
    box(-6,0,28,46,24,6,wood);box(-6,-23,34,46,2,20,woodL);box(-51,0,34,2,24,20,woodL);
    sack(-34,-8,34);sack(-10,-10,34);box(18,-8,34,14,12,26,clay);box(18,-8,60,10,8,5,clay);sack(-22,10,34);box(8,12,34,12,8,14,wood);box(8,12,48,10,6,7,gold);
    box(-6,23,34,46,2,14,woodL);box(39,0,34,2,24,14,woodL);for(const x of[-36,-6,24])box(x,25.2,34,2,.5,14,wood);
    disc(-10,28,0,24,3,wood);disc(-10,31.4,5,19,.5,[E.woodDeep,E.woodDeep,E.wood]);box(-10,32,3,2.6,.6,42,woodL);box(-10,32,21.4,20,.6,5,woodL);disc(-10,33,18,6,2,gold);
    for(const y of[-14,14])box(60,y,30,24,2.4,4,wood);box(84,0,30,2.4,18,4,wood);box(66,14,0,2.4,2.4,30,wood);
  },
  // --- new: 1 Timothy ---
  teacherHouse1(){teach(1)},teacherHouse2(){teach(2)},teacherHouse3(){teach(3)},
  scrollTable(){
    box(0,0,0,66,46,2,clay);box(0,0,2,61,41,.6,gold);box(0,0,2.6,57,37,.5,clay);
    for(const x of[-42,42]){box(x,0,3,6,22,7,wood);box(x,0,10,5,8,30,wood);box(x,0,36,6,22,6,wood)}box(0,0,18,38,4,6,wood);
    box(0,0,42,60,30,8,woodL);box(0,0,50,40,21,1.4,linen);
    for(let c=0;c<3;c++)for(let i=0;i<6;i++)box(-25+c*25,-14+i*5.4,51.4,9-(i*c)%3,1,.4,flat(E.woodDark));
    for(const x of[-44,44]){for(const y of[-27,27])if(y<0)box(x,y,53,2.4,5,5,gold);box(x,0,50,5.6,23,11,linen);box(x,27,53,2.4,5,5,gold)}
    box(-6,-26,50,5,3.5,8,dark);box(-6,-26,58,1,1,18,linen);box(14,-26,50,5,3.5,6,clay);box(14,-26,56,2,2,7,lit);box(26,-26,50,5,3.5,6,clay);box(26,-26,56,2,2,7,lit);
  },
  scrollShelf(){
    box(0,0,0,52,24,7,wood);box(0,-6,7,46,15,112,wood);
    for(let r=0;r<4;r++)for(let i=0;i<4;i++){const x=-33+i*22,z=13+r*26;win(x,9,z,9,21);for(const[a,b,c]of[[-5,0,linen],[1,0,gold],[6,0,linen],[-2,7,clay],[4,7,linen],[1,14,gold]])if((r*5+i*3+a+b)%4)box(x+a,10,z+b,2.6,1,6,c)}
    for(const z of[18,46,74])winR(46,-6,z,9,20,[E.woodDeep,E.woodDeep,E.woodDeep]);
    box(0,-6,119,50,19,6,woodL);box(-24,-6,125,10,9,16,clay);box(-24,-6,141,6,6,5,clay);for(const[x,z]of[[8,125],[24,125],[16,133]])box(x,-6,z,7,12,8,linen);
    rd(30,34,0,14,22,tile);rd(30,34,22,11,4,clay);for(const[x,y,h]of[[25,31,20],[34,31,26],[28,39,16],[36,38,18]])box(x,y,24,3,3,h,linen);
  },
  readingBench(){
    for(const y of[-34,26]){for(const x of[-46,46])box(x,y,0,5,11,18,wood);box(0,y,18,58,14,6,woodL);
      for(const[x,c]of y<0?[[-36,clay],[0,ripe],[36,gold]]:[[-36,gold],[36,clay]])box(x,y,24,13,11,5,c)}
    box(0,26,24,14,9,1.4,linen);for(const x of[-14,14])box(x,26,24,3,10,6,linen);for(let i=0;i<3;i++)box(0,21+i*5,25.4,9,.8,.4,flat(E.woodDark));
  },
  prayerMats(){
    for(const[x,y,c,d]of byDepth([[-34,-34,clay,gold],[30,-34,ripe,linen],[-34,30,gold,clay],[30,30,linen,ripe]])){
      box(x,y,0,26,19,2,c);box(x,y,2,21,14,.5,d);box(x,y,2.5,15,8.5,.5,c);for(let i=0;i<6;i++)box(x+27.5,y-15+i*6,0,2,1.2,1.2,linen);box(x-17,y,3,5,10,5,d)}
    rd(0,-2,0,9,6,rock);rd(0,-2,6,6.5,5,clay);box(0,-2,11,2.6,2.6,9,lit);
  },
  truthPillar(){
    box(0,0,0,50,50,12,rock);for(const[x,y]of[[-25,50],[25,50]])box(x,y+.2,2,22,.6,8,wall);for(const y of[-25,25])box(50.2,y,2,.6,22,8,stoneF);box(0,0,12,40,40,9,wall);box(0,0,21,31,31,8,rock);
    rd(0,0,29,24,7,wall);rd(0,0,36,20,112,wall);for(const x of[-10,0,10])box(x,20.2,40,1.6,.5,104,stoneF);for(const y of[-10,0,10])box(20.2,y,40,.5,1.6,104,flat(E.goldShade));
    rd(0,0,148,23,5,gold);rd(0,0,153,26,8,wall);box(0,0,161,30,30,8,rock);box(0,0,169,34,34,6,wall);
    rd(0,0,175,17,5,clay);rd(0,0,180,13,8,bronze);rd(0,0,188,8,9,gold);box(0,0,197,3.5,3.5,11,flat(E.goldShine));
  },
  threshingOx(){
    const c=[E.cloth,E.clothShade,E.foam],p=wood;
    rd(-4,0,0,66,3,rock);rd(-4,0,3,58,3,gold);for(const[x,y]of[[-44,-20],[-20,-44],[26,-40],[-46,14],[44,10],[-24,44],[10,46],[32,34]]){box(x,y,6,9,2,1.4,bronze);box(x+3,y+4,6,2,7,1.2,flat(E.goldShade))}
    for(const x of[-38,18])for(const y of[-13,13]){box(x,y,5,6,6,6,dark);box(x,y,11,6,6,30,c)}
    box(-53,0,30,2.4,2.4,42,c);box(-53,0,22,4,4,10,dark);
    box(-10,0,38,42,20,36,c);box(-26,20.2,46,14,.5,22,flat(E.wood));box(4,20.2,38,8,.5,14,flat(E.wood));box(-26,0,74,14,14,.4,flat(E.woodLight));
    box(20,0,74,13,14,9,c);box(20,0,83,8,9,.4,flat(E.woodLight));
    box(38,0,58,9,12,28,c);
    // head, horns and ears
    box(50,-19,84,4,7,5,p);box(48,-15,92,3.4,4,5,woodL);box(48,-20,95,3,3,14,woodL);
    box(54,0,66,13,12,28,c);box(70,0,64,7,10,16,red);for(const y of[-5,5])box(77.2,y,71,.4,2,3,hole);box(67.2,0,82,.4,5,12,flat(E.wood));
    box(57,12.3,80,2.6,.5,5,hole);box(67.4,-9,82,.4,1.8,5,hole);box(67.4,9,82,.4,1.8,5,hole);
    box(50,19,84,4,7,5,p);box(48,15,92,3.4,4,5,woodL);box(48,20,95,3,3,14,woodL);
    box(-38,50,6,6,6,14,gold);box(-38,50,20,3.4,3.4,3,clay);box(-38,50,23,8,8,12,bronze);
  },
  scrollChest(){
    box(0,-30,36,54,4,46,wood);box(0,-25.8,40,47,.5,38,dark);for(const x of[-34,34])box(x,-25,36,4,.6,46,gold);
    box(0,0,0,56,32,36,wood);for(const x of[-42,42])box(x,32.2,0,5,.8,36,gold);for(const y of[-20,20])box(56.2,y,0,.8,5,36,gold);
    box(0,0,36,58,34,5,woodL);box(0,0,41,50,27,.6,dark);
    for(const[x,y,z,c]of[[-34,0,41,linen],[-20,0,41,linen],[-6,0,41,gold],[8,0,41,linen],[22,0,41,clay],[36,0,41,linen],[-26,0,52,linen],[-10,0,52,ripe],[6,0,52,linen],[24,0,52,linen]]){box(x,y,z,6,22,11,c);box(x,y+22.2,z+3,2.6,3,5,gold);box(x,y+8,z+11,6.2,2,.4,clay)}
    box(0,33,16,10,2,16,bronze);box(0,35.2,21,2,.4,6,hole);
  }
});
// ---------- batch 9 helpers ----------
const white=[E.cloth,E.clothShade,E.foam],silver=[E.water,E.sea,E.waterShine],iron=[E.window,E.woodDeep,E.woodDark];
function book(x,y,z,a,b,c){box(x,y,z,a,b,1.8,c);box(x,y,z+1.8,a-1.4,b-1.2,5,linen);box(x,y,z+6.8,a,b,1.8,c)}
function roll(x,y,z,a,c){box(x,y,z,a,4,7,linen);box(x+a*.2,y,z,2,4.4,7.4,c)}
function room(n){
  const w=n>2?lit:hole,H=n>1?104:72,R=n>1?4:3;
  box(0,0,0,66,60,6,rock);
  box(-60,-9,6,5,50,H,wall);box(4,-54,6,60,5,H,wall);
  winR(-55,20,34,10,26,n>1?lit:hole);box(-54,20,31,2,12,3,wood);
  // scroll shelves fill the back wall
  box(8,-45,6,50,4,R*21+5,wood);
  for(let r=0;r<R;r++)for(let i=0;i<6;i++){const x=-32+i*16,z=10+r*21;win(x,-41,z,6.6,17);if(n>1||(i*2+r)%3==0){box(x-3.4,-40,z,2.6,.8,6,linen);box(x+2.6,-40,z,2.6,.8,6,(i+r)%3?gold:clay);if(n>1)box(x-.4,-40,z+6,2.6,.8,6,(i+r)%2?linen:grape)}}
  if(n<2){box(-30,-8,6,12,10,16,wood);box(-30,-8,22,13.5,11.5,3,gold);box(14,10,6,20,9,5,woodL);box(18,12,11,18,9,5,wood);return}
  for(const x of[22,36])box(x,-34,6,1.6,1.6,80,woodL);for(let i=0;i<7;i++)box(29,-34,15+i*10.5,7,1.4,2,woodL);
  box(-8,8,6,40,26,1.4,grape);box(-8,8,7.4,35,21,.5,linen);box(-8,8,7.9,31,17,.4,grape);
  for(const x of[-32,12])box(x,2,8,3,10,20,wood);box(-10,2,28,30,14,4,woodL);box(-12,2,32,14,8,1.4,linen);for(const x of[-27,3])box(x,2,32,2.6,9,5,linen);book(12,0,32,6,7,clay);
  box(-10,30,8,9,7,13,wood);box(-10,30,21,10,8,3,clay);
  if(n>2){
    box(60,-7,6,3,3,H,wood);
    box(0,-32,H+6,66,29,6,rock);box(-1,-32,H+12,66,31,5,clay);box(0,-32,H+17,63,26,1,wall);
    roman(-26,-34,H+18,28,18,38,18,lit);
    for(const[x,y]of[[20,-50],[56,-50],[20,-12]])box(x,y,H+18,2,2,32,wood);
    box(38,-34,H+18,11,8,8,wood);box(38,-34,H+26,12,9,3,grape);box(56,-12,H+18,2,2,32,wood);
    for(let i=0;i<5;i++)box(20+i*9.2,-31,H+50,4.6,22,4,i%2?linen:grape);
    box(6,-8,72,1,1,H-66,wood);box(6,-8,60,6,6,12,lit);box(6,-8,72,7,7,3,clay);
    box(52,40,6,8,8,12,clay);box(52,40,18,10,10,14,leaf);box(52,40,32,6,6,7,ripe);
  }
}
// A whitewashed Cretan house with a flat roof.
function cube(x,y,z,a,b,h,w,d=water){
  box(x,y,z,a,b,h,white);win(x-a*.35,y+b,z,4.4,Math.min(20,h*.62),[E.dome,E.domeShade,E.dome]);win(x+a*.45,y+b,z+h*.5,3,8,w);winR(x+a,y,z+h*.45,3.4,9,w);
  box(x,y,z+h,a+1.6,b+1.6,4,white);box(x,y,z+h+4,a-1.6,b-1.6,.6,rock);
}
function crete(n){
  const w=n>2?lit:hole;
  for(const[c,a,z]of[[0,62,0],[-14,46,14],[-28,31,28]]){box(c,c,z,a,a,14,rock);for(let i=0;i<4;i++){const s=a/4.6;box(c-a+s*.8+i*2.3*s*.92,c+a+.1,z+3+(i%2)*5,s*.6,.5,4,stoneF);box(c+a+.1,c-a+s*.8+i*2.3*s*.92,z+3+((i+1)%2)*5,.5,s*.6,4,flat(E.goldShade))}}
  const L=[[-36,-36,42,18,17,n>1?46:32,1],[18,-42,28,12,13,30,2],[-42,18,28,13,12,28,1],[18,-10,28,12,13,34,3],[-10,18,28,13,12,34,2],[48,-44,14,11,13,26,3],[-44,48,14,13,11,24,3],[48,-10,14,11,14,30,2],[-10,48,14,13,11,28,3],[47,42,14,12,12,24,1]];
  for(const[x,y,z,a,b,h,k]of byDepth(L.filter(q=>q[6]<=n))){cube(x,y,z,a,b,h,w);
    if(z>40&&n>2){cube(x-4,y-4,z+h+4,11,10,22,lit);box(x+13,y+8,z+h+4,3.6,3.6,6,clay);box(x+13,y+8,z+h+10,4.6,4.6,6,leaf)}
    if(n>2&&k==2){box(x,y+b+4,z+h*.68,a,5,2.4,grape);box(x,y+b+9.2,z+h*.55,a,.6,4,linen)}}
  for(let i=0;i<7;i++)box(24,62-i*4.2,0,6.5,2.2,14+i*2.1,white);
  for(const[x,y,z,c]of byDepth([[36,14,14,ripe],[10,40,14,gold],[4,6,28,ripe],[56,20,14,clay]]))if(n>1||x>30){box(x,y,z,4,4,6,clay);box(x,y,z+6,5,5,6,leaf);box(x,y,z+12,3.4,3.4,4,c)}
}
function jarTall(x,y,s,c,band){for(const[r,h,d,k]of[[9,8,0,c],[14,10,8,c],[18,8,18,band],[20,16,26,c],[19,6,42,band],[17,12,48,c],[12,6,60,c],[15,5,66,band]])rd(x,y,d*s,r*s,h*s,k);rd(x,y,71.1*s,10*s,0,hole)}
function basket(x,y,s,c){rd(x,y,0,20*s,9*s,wood);rd(x,y,9*s,24*s,10*s,gold);rd(x,y,19*s,26*s,4*s,wood);rd(x,y,23.1*s,22*s,0,flat(c[1]))}
function hall(n){
  const w=n>2?lit:hole,H=n>1?66:0;
  for(let i=0;i<3;i++)box(0,0,i*5,66-i*4,60-i*4,5,i%2?wall:rock);
  box(-6,-16,15,46,32,H||24,wall);
  if(n<2){box(-6,-16,39,40,26,.3,rock);for(const[x,y]of[[-34,-36],[20,-36],[-40,2]])box(x,y,39.3,11,9,9,rock)}
  if(n<2){for(const[x,y]of byDepth([[-46,40],[-15,40],[16,40],[47,40],[47,8],[47,-26]])){box(x,y,15,7,7,5,rock);rd(x,y,20,5.4,x==16||x==-46?26:14,wall)}box(-6,16.2,15,11,.6,22,hole);box(10,56,10,12,5,8,wall);return}
  win(-6,16,15,11,44,w);for(const x of[-36,24])win(x,16,34,7,22,w);for(const y of[-30,-4])winR(40,y,34,6,20,w);
  for(const x of[-22,10])box(x,17,15,3,2,46,rock);box(-6,17,61,20,2,5,rock);
  for(const[x,y]of byDepth([[-46,40],[-15,40],[16,40],[47,40],[47,10],[47,-20],[47,-46]])){box(x,y,15,7,7,4,rock);rd(x,y,19,4.6,H-8,wall);box(x,y,15+H-4,7,7,4,gold)}
  if(n>2){const c=[grape,clay,ripe];for(let i=0;i<3;i++){const x=-30.5+i*31;box(x,40,34,7.5,1,46,c[i]);box(x,41.2,40,7.5,.4,4,linen);box(x,41.2,58,3.4,.4,7,gold);box(x,40,31,3.6,1,4,gold)}
    for(const[y,k]of[[-33,gold],[-5,clay],[25,grape]]){box(47,y,34,1,7,46,k);box(48.2,y,40,.4,7,4,linen);box(48.2,y,58,.4,3.2,7,linen)}}
  box(0,-2,15+H,56,52,8,rock);for(let i=0;i<7;i++)box(-45+i*15,50.2,17+H,4,.6,4,stoneF);for(let i=0;i<7;i++)box(56.2,-44+i*14,17+H,.6,4,4,flat(E.goldShade));
  if(n<3){box(0,-2,23+H,50,46,2,wall);return}
  if(n<4){tiled(0,-2,23+H,60,56,26);return}
  box(0,-2,23+H,60,56,5,clay);box(0,-2,28+H,56,52,2,rock);
  box(0,-4,30+H,42,36,30,wall);for(const x of[-30,-10,10,30])win(x,32,38+H,5,16,lit);for(const y of[-26,-4,18])winR(42,y,38+H,5,16,lit);
  tiled(0,-4,60+H,48,42,28);
  for(const[x,y]of[[-50,46],[50,46],[50,-46]]){box(x,y,30+H,4,4,8,gold);box(x,y,38+H,3,3,8,flat(E.goldShine))}
}
// A standing banner. mark() stitches its picture on the cloth.
function faith(c,trim,mark){
  rd(0,-4,0,24,6,rock);rd(0,-4,6,17,5,wall);box(0,-4,11,4,4,132,wood);box(0,-4,143,6,6,6,gold);
  box(0,0,130,38,3,5,wood);for(const x of[-38,38])box(x,0,129,3,4,7,gold);
  box(0,2,44,32,1.4,86,c);box(0,3.6,120,32,.4,5,trim);box(0,3.6,48,32,.4,5,trim);
  for(let i=0;i<4;i++)box(-24+i*16,2,36,5,1.4,8,i%2?c:trim);
  mark((x,z,a,h,k)=>box(x,4,z,a,.5,h,k));
}
function well(n){
  if(n>2){box(0,0,0,64,60,4,rock);for(let i=0;i<5;i++)for(let j=0;j<5;j++)if((i*2+j)%3==0)box(-50+i*25,-46+j*23,4,11,10,.4,wall)}
  const z=n>2?4:0;rd(0,-6,z,46,6,rock);
  if(n>1)for(const[x,y]of[[-34,-36],[34,-36]])box(x,y,z+6,4,4,88,wood);
  else for(const x of[-32])box(x,-6,z+6,4,4,70,wood);
  rd(0,-6,z+6,27,22,wall);for(const[x,q]of[[-14,10],[4,18],[16,9]])box(x,14.6,z+q,5,.6,5,stoneF);rd(0,-6,z+28,31,6,rock);rd(0,-6,z+34.2,22,0,n>1?water:hole);
  if(n<2){box(32,-6,z+6,4,4,70,wood);box(0,-6,z+74,38,4,6,wood);box(0,-6,z+44,1,1,30,linen);rd(0,-6,z+34.4,9,11,wood);rd(0,-6,z+45.6,6.5,0,water);box(-20,42,0,12,8,9,rock);box(6,46,0,9,8,7,rock);return}
  box(0,-6,z+66,34,4,5,woodL);box(0,-6,z+48,1,1,20,linen);rd(0,-6,z+38,9,11,wood);rd(0,-6,z+49.2,6.5,0,water);
  // trough that feeds the garden
  box(-6,42,z,30,9,14,rock);box(-6,42,z+14,26,5.6,.5,water);
  for(const[x,y]of[[-34,24],[34,24]])box(x,y,z+6,4,4,88,wood);
  box(0,-6,z+92,40,36,5,wood);tiled(0,-6,z+97,48,44,34);
  if(n>2){
    for(const[x,q,a]of[[-34,60,8],[-32,74,11],[-24,84,9],[-12,87,8],[4,86,9]]){box(x,30,z+q,a,4,10,leaf)}for(const x of[-30,-16,2])box(x,34.5,z+80,3,1.6,9,ripe);
    box(20,30,z+76,1,1,14,wood);box(20,30,z+64,5,5,12,lit);box(20,30,z+76,6,6,3,clay);
    pot(46,30,z,.95,tile);pot(46,8,z,.7,peach);box(48,-36,z,9,14,14,wood);box(48,-36,z+14,10,15,3,gold);
    box(-48,40,z,7,7,9,clay);box(-48,40,z+9,9,9,12,leaf);box(-48,40,z+21,5,5,5,gold);
  }
}
function beds(n){
  const c=[[-34,-34],[34,-34],[-34,34],[34,34]];
  c.forEach(([x,y],k)=>{box(x,y,0,24,22,6,wood);box(x,y,6,25,23,2,woodL);box(x,y,8,22,20,.6,soil);
    for(let j=0;j<3;j++)for(let i=0;i<4;i++){const a=x-16.5+i*11,b=y-12+j*12;
      if(n<2){box(a,b,8.6,2,2,5,leaf);box(a,b,13,3.4,3.4,2,young);continue}
      if(k==0){box(a,b,8.6,1.6,1.6,13,leaf);box(a,b,20,3,3,10,gold)}
      if(k==1){box(a,b,8.6,5,5,9,leaf);box(a,b,17,3.4,3.4,5,i%2?clay:red)}
      if(k==2){rd(a,b,8.6,5.8,7,young);rd(a,b,15.8,3.6,4,leaf)}
      if(k==3){box(a,b,8.6,4.6,4.6,14,leaf);box(a+1,b+4.8,11,2.6,.8,7,ripe)}}});
}
Object.assign(S,{
  // --- new: 2 Timothy ---
  scrollRoom1(){room(1)},scrollRoom2(){room(2)},scrollRoom3(){room(3)},
  tileFloor(){
    box(0,0,0,63,63,2,[E.stoneShade,E.stoneShade,E.wallTop]);
    for(let i=0;i<7;i++)for(let j=0;j<7;j++){const e=i%6==0||j%6==0;box(-51+i*17,-51+j*17,2,8,8,.5,e?flat((i+j)%2?E.clayT:E.stone):(i+j)%2?rock:flat(E.goldShine))}
    box(0,0,2.6,14,14,.4,flat(E.clayL));box(0,0,3,9,9,.4,rock);
  },
  cloakPeg(){
    for(const x of[-58,58]){box(x,-14,0,6,14,6,wood);box(x,-14,6,4.4,4.4,122,wood)}
    box(0,-14,112,64,4,12,wood);box(0,-14,124,68,7,5,woodL);for(const x of[-40,0,42])box(x,-7,117,2.4,6,4,gold);
    // the cloak: hood, shoulders and a long full skirt, open down the front
    box(0,-6,26,30,8,46,tile);box(0,-6,72,27,7.4,18,tile);box(0,-6,90,22,7,9,tile);box(0,-6,99,11,6.4,16,tile);
    box(0,2.4,26,5,.5,64,linen);for(const x of[-22,-13,13,22])box(x,2.4,32,1.3,.4,40-Math.abs(x)*.4,flat(E.roofDark));
    box(0,2.6,26,30.4,.6,5,gold);box(0,1.8,88,7,1.6,6,gold);box(0,.8,101,7,.5,9,hole);
    box(-41,-6,78,9,4,24,wood);box(-41,-1.8,86,9.6,1,16,dark);box(-41,-6,102,1.2,1.2,16,wood);box(-41,-.8,90,2,.6,4,gold);
    box(43,-6,66,6,2.4,52,grape);for(const z of[72,80])box(43,-3.4,z,6,.4,4,linen);
    box(0,36,0,46,13,4,wood);for(const x of[-36,36])box(x,36,4,4,11,5,wood);box(0,36,9,48,14,4,woodL);
    book(-32,36,13,11,10,clay);book(-31,35,21.6,10,9,ripe);
    for(const y of[29,40])roll(3,y,13,15,clay);roll(3,35,20,15,clay);book(34,36,13,10,10,dark)
  },
  uprightScroll(){
    rd(0,0,0,58,6,rock);box(0,0,6,48,16,8,wood);
    for(const x of[-42,42]){box(x,0,14,3,3,128,wood)}
    rd(-42,0,22,8,104,linen);box(0,1,26,36,1.4,96,linen);
    for(let i=0;i<9;i++)for(const x of[-16,16])box(x,2.6,34+i*9,12-((i*3+x)%4),.4,2.6,flat(i==8?E.roofDark:E.wood));
    box(0,2.6,30,.7,.4,86,flat(E.clothShade));
    rd(42,0,22,8,104,linen);for(const x of[-42,42]){rd(x,0,15,10,7,gold);rd(x,0,126,10,6,gold);box(x,0,132,4.6,4.6,14,wood);box(x,0,146,5.6,5.6,4,gold)}
  },
  vesselShelf(){
    box(0,-28,0,58,14,56,wood);box(0,-28,56,60,15,4,woodL);box(0,0,0,58,14,32,wood);box(0,0,32,60,15,4,woodL);box(0,28,0,58,14,10,wood);box(0,28,10,60,15,4,woodL);
    for(const[x,c]of[[-36,bronze],[0,silver],[36,bronze]])pot(x,-28,60,1,c);
    rd(-38,0,36,12,6,woodL);rd(-38,0,42,14,5,wood);pot(-6,0,36,.85,tile);rd(18,0,36,8,4,silver);box(18,0,40,2.4,2.4,10,silver);rd(18,0,50,10,9,silver);rd(42,0,36,11,14,wood);
    pot(-38,28,14,.7,peach);rd(-10,28,14,12,8,tile);rd(-10,28,22.2,8.5,0,hole);pot(18,28,14,.75,tile);rd(42,28,14,10,5,woodL);rd(42,28,19,12,4,wood);
  },
  scrollJars(){
    for(const[x,y,s,c,o]of[[-28,-24,1.2,tile,1],[32,-24,.95,peach,0],[10,28,1,tile,1]]){
      for(const[r,h,d,k]of[[12,5,0,c],[16,9,5,c],[18,7,14,c],[18.4,4,21,linen],[18.6,20,25,c],[18.4,4,45,linen],[17,6,49,c],[13,5,55,c],[10,5,60,c],[14,5,65,c]])rd(x,y,d*s,r*s,h*s,k);
      if(o){rd(x,y,70.2*s,10*s,0,hole);for(const[i,j,h]of[[-4,-4,24],[4,-2,30],[0,5,20]]){box(x+i,y+j,70*s,3.4,3.4,h,linen);box(x+i,y+j,70*s+h*.5,3.8,3.8,3,j>0?clay:ripe)}}else{rd(x,y,70*s,15*s,4,tile);rd(x,y,70*s+4,5*s,6,tile)}}
    box(-34,40,0,12,9,6,clay);box(-34,40,6,5,4,5,clay);roll(44,38,0,15,clay)
  },
  bookTable(){
    for(const x of[-46,46])for(const y of[-22,22])box(x,y,0,4.4,4.4,34,wood);box(0,0,10,46,20,3,wood);roll(-20,-4,13,16,clay);roll(-18,8,13,16,gold);book(24,2,13,12,10,ripe);
    box(0,0,34,56,30,6,woodL);
    book(-36,-10,40,13,12,clay);book(-36,-9,48.6,12,11,ripe);book(-35,-10,57.2,11,10,gold);
    // an open book
    box(4,2,40,25,15,2,dark);box(-8,2,42,11.6,13,3.4,linen);box(16,2,42,11.6,13,3.4,linen);for(let i=0;i<5;i++)for(const x of[-8,16])box(x,-7+i*4.4,45.4,8,.8,.3,flat(E.woodDark));box(4,2,42,.8,13.4,3.8,clay);
    for(const y of[-14,-4])roll(44,y,40,8,clay);roll(44,-9,47,8,grape);box(38,20,40,4.6,4.6,7,dark);box(38,20,47,1,1,17,linen);
  },
  brazier(){
    rd(0,0,0,40,5,rock);for(const[x,y]of[[-18,-18],[20,-16],[-16,20],[18,18]])box(x,y,5,3.4,3.4,34,iron);rd(0,0,16,20,3,iron);
    rd(0,0,36,24,8,iron);rd(0,0,44,31,9,iron);rd(0,0,53,34,4,bronze);rd(0,0,57.2,28,0,hole);
    for(const[x,y]of[[-14,-10],[14,-8],[-10,14],[13,14]])box(x,y,57,8,6,6,dark);
    for(const[x,y,h,c]of[[-10,-10,26,clay],[10,-8,32,gold],[-8,9,28,gold],[10,10,22,clay],[0,0,42,flat(E.goldShine)]])box(x,y,61,6,6,h,c);
    box(-36,34,0,16,7,7,wood);box(-34,36,7,15,6,6,woodL);
  },
  // --- new: Titus ---
  creteVillage1(){crete(1)},creteVillage2(){crete(2)},creteVillage3(){crete(3)},
  creteBay(){
    const L=[34,54,64,70,72,70,60,46],o=[-10,-6,-2,2,4,4,0,-6],sand=flat(E.goldShine);
    L.forEach((w,i)=>box(o[i],i*16-56,0,w,8.2,2,[E.goldShade,E.goldShade,E.goldShine]));
    L.forEach((w,i)=>{if(i&&i<7)box(o[i],i*16-56,2,w-9,8.2,.3,flat(E.foam))});
    L.forEach((w,i)=>{if(i&&i<7)box(o[i],i*16-56,2.3,w-13,8.2-(i==1||i==6?2:0),.3,flat(E.water))});
    for(const[x,y,l]of[[-30,-32,12],[14,-26,14],[-44,-8,10],[6,-4,16],[44,-10,10],[-24,14,14],[36,18,13],[-6,34,12]]){box(x,y,2.6,l*.6,1.2,.3,flat(E.waterShine));box(x+l*.6,y+3.6,2.6,l*.4,1.2,.3,flat(E.waterShine))}
    for(const[x,y,a,h]of[[-62,-20,7,8],[-60,-6,5,5],[58,34,8,9],[46,48,5,5],[-46,46,6,6]])box(x,y,2,a,a*.8,h,rock);
  },
  stonePier(){
    for(let i=0;i<7;i++){box(0,-66+i*20,0,22,10.2,18,i%2?rock:wall);for(const z of[4,11])box(22.1,-66+i*20+(z>5?4:-3),z,.5,4,4,stoneF)}
    box(0,-6,18,24,71,3,rock);for(let i=0;i<8;i++)box(i%2?-9:9,-66+i*17,21,8,6,.4,wall);
    for(const y of[-60,-16,28])box(19,y,21,4,4,13,wood);
    box(-12,-52,21,9,9,14,wood);box(-12,-52,35,10,10,3,gold);amphora(-14,-28,21,30,tile);amphora(-4,-22,21,26,peach);sack(-10,2,21);
    box(0,52,21,8,8,6,rock);box(0,52,27,3,3,36,wood);box(0,52,63,8,8,4,clay);box(0,52,67,6,6,13,lit);box(0,52,80,8,8,4,clay);
  },
  elderChairs(){
    box(0,0,0,66,40,6,rock);box(0,-4,6,62,32,5,wall);
    for(const[x,c,h]of[[-40,clay,44],[0,ripe,56],[40,gold,44]]){
      box(x,-24,11,15,3,h+14,wood);box(x,-21,h-6,10,.6,18,woodL);box(x,-24,h+25,17,4,4,woodL);
      box(x,-6,11,15,16,16,wood);box(x,-6,27,13,14,5,c);for(const i of[-14,14]){box(x+i,-6,27,2.4,15,12,wood);box(x+i,-5,39,3,17,3,woodL)}}
    box(0,26,11,13,6,1.4,clay);box(-20,26,11,3,3,3,rock);box(20,26,11,3,3,3,rock);
    for(const x of[-20,20]){box(x,26,14,1.8,1.8,66,wood);box(x+3,26,80,5,1.8,4,wood);box(x+7,26,74,1.8,1.8,8,wood)}
  },
  olivePress(){
    rd(0,0,0,60,5,rock);rd(-4,-6,5,42,14,wall);rd(-4,-6,19,46,6,rock);rd(-4,-6,25.2,38,0,flat(E.leafShade));for(const[x,y]of[[-28,-10],[-16,14],[8,18],[20,-4],[14,-24]])box(x,y,25.4,4,4,3.4,hole);
    box(-4,-6,25,5,5,50,wood);disc(-4,8,25,22,7,flatTop);disc(-4,15.4,41,6,.6,dark);
    box(2,2,68,58,3.4,6,wood);box(-4,12,46,2.6,8,3,wood);box(58,2,56,3,3,14,wood);
    box(36,24,8,4,10,4,wood);rd(34,42,5,12,13,tile);rd(34,42,18.2,9,0,gold);
    basket(-38,40,.62,[0,E.leafShade]);for(const[x,y]of[[-44,36],[-34,37],[-38,46]])box(x,y,14,3.6,3.6,4,hole);
  },
  creteJars(){jarTall(-32,-20,1.45,tile,gold);jarTall(30,-26,1.2,peach,ripe);jarTall(14,30,1.05,tile,linen);rd(-30,40,0,13,8,peach);rd(-30,40,8.2,10,0,hole)},
  goat(){
    const c=[E.woodLight,E.wood,E.goldDome];
    for(const x of[-30,18])for(const y of[-11,11]){box(x,y,0,4.6,4.6,7,dark);box(x,y,7,4.4,4.4,34,c)}
    box(-6,0,38,36,16,30,c);box(-8,0,68,24,12,4,linen);box(-10,16.3,38,18,.5,14,flat(E.foam));box(-43,0,58,3,4,14,dark);
    box(32,0,56,9,10,34,c);
    box(38,-9,102,3.4,3.4,12,iron);box(34,-9,112,3.4,3.4,12,iron);box(28,-9,120,5,3,6,iron);
    box(42,0,80,13,10,22,c);box(58,0,80,6,7,13,linen);box(56,0,66,3,4,14,linen);box(48,10.3,92,2.2,.5,4.6,hole);box(64.2,0,87,.5,3,4,dark);
    box(32,14,92,4,6,5,c);box(38,9,102,3.4,3.4,12,iron);box(34,9,112,3.4,3.4,12,iron);box(28,9,120,5,3,6,iron);
  },
  washPool(){
    box(0,0,0,64,58,6,rock);box(0,-44,6,54,8,66,wall);box(0,-44,72,58,11,6,clay);box(0,-44,78,50,7,3,rock);for(const x of[-36,36])win(x,-36,24,9,30,[E.stone,E.stoneShade,E.stone]);
    box(0,-35,20,16,2,38,rock);rd(0,-33,48,8,6,gold);
    box(0,4,6,52,36,16,wall);box(0,4,22,55,39,4,rock);box(0,4,26,45,29,.4,water);
    for(const x of[-3.4,3.4])box(x,-24,26,2.4,1.8,26,flat(E.waterShine));box(0,-22,26.4,13,5,.5,flat(E.foam));
    for(const[x,y,l]of[[-28,4,8],[24,-6,9],[-6,18,10],[30,20,7]])box(x,y,26.4,l,1.2,.3,flat(E.waterShine));
    box(-30,48,6,18,6,8,rock);box(30,48,6,14,7,6,wood);for(const[z,c]of[[12,linen],[17,ripe],[22,linen]])box(30,48,z,12,6.4,5,c);
    pot(-52,42,6,.7,tile);
  },
  // --- new: Philemon ---
  welcomeHouse(){
    box(0,0,0,65,62,6,rock);
    roman(-8,-28,6,40,26,60,20,lit,0);
    // wide open door with light spilling out
    box(-8,-2,6,17,1.4,46,rock);win(-8,-.6,6,13,42,lit);win(-8,.4,6,8,34,flat(E.goldShine));box(-22,12,6,1.8,13,40,wood);for(const z of[14,34])box(-20,12,z,.5,13,3,dark);box(-20,21,26,1.2,1.6,4,gold);
    box(-8,18,6,14,20,.5,flat(E.goldShine));for(const x of[-38,20])win(x,-2,34,6,18,lit);
    box(-8,-28,66,30,20,42,wall);for(const x of[-28,-8,12])win(x,-8,82,5.4,18,lit);winR(22,-28,82,5.4,18,lit);tiled(-8,-28,108,35,25,22);
    box(-8,0,60,20,8,4,wood);for(let i=0;i<5;i++)box(-24+i*8,6.6,64,1.2,1.2,11,wood);box(-8,6.6,75,20,1.6,3,woodL);for(const x of[-22,6])box(x,3,64,5,3,8,leaf),box(x,3,72,3.4,2.6,4,ripe);
    garland(-8,2.4,54,24,9);
    roman(47,-34,6,14,20,58,14,lit);
    // vine-shaded porch
    for(const x of[-60,-30])box(x,14,6,2.6,2.6,46,wood);box(-46,30,6,12,10,9,wood);box(-46,30,15,13,11,4,grape);for(const x of[-60,-30])box(x,46,6,2.6,2.6,46,wood);
    for(const y of[14,46])box(-45,y,52,20,2.4,3,wood);for(let i=0;i<5;i++)box(-61+i*8,30,55,2,20,3,woodL);for(const[x,y,a]of[[-54,22,11],[-38,36,12],[-52,42,9]])box(x,y,58,a,9,7,leaf);for(const x of[-58,-46,-34])box(x,50,42,3.4,2,10,ripe);
    for(let i=0;i<2;i++)box(-6,58+i*4,0,20,3,6-i*3,wall);
    box(28,10,6,6,6,9,clay);box(28,10,15,7.4,7.4,11,leaf);box(28,10,26,4.6,4.6,5,red);box(30,50,6,6,6,9,clay);box(30,50,15,7.4,7.4,11,leaf);box(30,50,26,4.6,4.6,5,gold);
    box(54,18,6,7,20,10,wood);box(54,18,16,8,21,3,clay);
  },
  welcomePath(){
    [[-4,-74,13],[5,-52,12],[-5,-30,14],[4,-7,13],[-4,16,14],[5,39,13],[-3,62,14]].forEach(([x,y,r],i)=>{rd(x,y,0,r,2.4,i%2?rock:wall)});
    for(const[x,y,c]of[[-22,-62,gold],[22,-40,clay],[-24,-14,ripe],[22,8,gold],[-23,34,clay],[23,54,ripe]]){box(x,y,0,5,4,4,leaf);box(x,y,4,3,3,3,c)}
  },
  guestBed(){
    for(const[x,y]of[[-54,-34],[54,-34],[-54,34]])box(x,y,0,4,4,98,wood);
    box(0,0,8,54,34,12,wood);box(-55,0,20,3,34,26,wood);box(0,0,20,50,31,9,linen);box(-34,0,29,13,24,9,linen);box(-30,0,38,10,20,4,white);
    box(16,0,29,34,32,6,grape);box(-15,0,29,5,32.4,7.4,linen);box(16,32.4,14,34,.8,18,grape);for(const x of[0,16,32])box(x,33.4,14,2,.4,18,flat(E.foam));for(const x of[0,16,32])box(x,0,35,2,32,.4,flat(E.foam));
    box(54,34,0,4,4,98,wood);
    for(const[x,y,a,b]of[[0,-34,56,3],[-54,0,3,36],[54,0,3,36],[0,34,56,3]])box(x,y,94,a,b,4,wood);
    for(let i=0;i<7;i++)box(-48+i*16,0,98,8,38,3,i%2?linen:grape);for(let i=0;i<7;i++)box(-48+i*16,38.4,90,8,.8,9,i%2?linen:grape);for(let i=0;i<5;i++)box(56.8,-30+i*15,90,.8,7.5,9,i%2?grape:linen);
  },
  footWash(){
    rd(-2,2,0,52,3,rock);box(-24,-26,3,20,14,20,wood);box(-24,-26,23,22,16,4,woodL);box(-24,-26,27,18,13,4,ripe);
    pot(28,-30,3,1.35,tile);
    rd(4,18,3,23,8,peach);rd(4,18,11,28,8,tile);rd(4,18,19.2,23,0,water);for(const[x,y]of[[-4,12],[10,22]])box(x,y,19.4,6,1.2,.3,flat(E.foam));
    box(44,8,3,8,8,16,wood);box(44,8,19,10,12,5,linen);box(44,20.4,8,8,.8,14,linen);box(44,21.4,11,8,.3,3,ripe);
    for(const x of[-40,-29]){box(x,26,3,4.4,10,3,dark);box(x,29,6,4.4,2,4,clay)}
  },
  welcomeTable(){
    box(0,0,0,64,50,1.6,red);box(0,0,1.6,58,44,.5,linen);
    for(const x of[-22,22]){box(x,-34,2,15,8,8,wood);box(x,-34,10,16,9,5,ripe)}
    for(const x of[-38,38])for(const y of[-14,14])box(x,y,2,4,4,24,wood);box(0,0,26,46,20,5,woodL);box(0,0,31,22,20.6,1,linen);box(0,20.8,18,22,.6,13,linen);
    rd(0,0,32,13,3,gold);box(-3,-2,35,7,5,7,woodL);box(5,3,35,6,5,6,[E.goldShade,E.woodLight,E.goldDome]);
    for(const x of[-32,30]){rd(x,-6,31,8,3,peach);box(x-2,-6,34,3,3,3,ripe);box(x+3,-5,34,3,3,3,gold);rd(x,10,31,4.4,9,bronze)}pot(18,-10,32,.5,tile);
    for(const x of[-22,22]){box(x,34,2,15,8,8,wood);box(x,34,10,16,9,5,x<0?clay:gold)}
  },
  sealedLetter(){
    rd(0,0,0,42,6,rock);rd(0,0,6,28,5,wall);rd(0,0,11,15,42,wall);for(const x of[-8,0,8])box(x,15.2,14,1.4,.4,36,stoneF);rd(0,0,53,24,5,rock);
    box(0,0,58,46,30,6,woodL);box(0,0,64,40,24,2,grape);
    box(0,0,66,32,18,3,linen);box(0,-6,69,32,.8,.5,flat(E.clothShade));box(0,6,69,32,.8,.5,flat(E.clothShade));for(const x of[-16,16])box(x,0,69,1.4,18,.7,flat(E.wood));rd(0,1,69,7.5,2.4,clay);rd(0,1,71.4,4,1.2,red);
  },
  brotherBench(){
    for(const x of[-46,46])box(x,0,0,6,16,20,rock);box(0,0,20,60,20,6,woodL);box(0,-18,26,60,3,34,wood);for(const z of[34,46])box(0,-14.8,z,54,.5,5,woodL);
    for(const[x,c]of[[-30,clay],[30,ripe]]){box(x,1,26,20,16,6,c);box(x,-12,32,15,4,20,c);box(x,-7.6,38,15,.5,5,linen)}
    box(0,3,26,8,11,7,wood);for(const y of[-2,8])rd(0,y,33,4,8,bronze);
    for(const x of[-52,52]){box(x,28,0,7,7,11,clay);box(x,28,11,9,9,12,leaf);box(x,28,23,5.4,5.4,6,x<0?gold:red)}
  },
  // --- new: Hebrews ---
  faithHall1(){hall(1)},faithHall2(){hall(2)},faithHall3(){hall(3)},faithHall4(){hall(4)},
  mosaicCourt(){
    box(0,0,0,63,63,2,[E.stoneShade,E.stoneShade,E.wallTop]);
    for(let i=0;i<10;i++)for(let j=0;j<10;j++){const e=Math.min(i,j,9-i,9-j);if(e==1)continue;box(-54+i*12,-54+j*12,2,5.4,5.4,.4,e==0?flat((i+j)%2?E.clayL:E.goldShine):(i+j)%2?rock:flat(E.stone))}
    for(const[a,b]of[[44,3],[3,44]])for(const s of[-42,42])a>b?box(0,s,2,a,b,.5,flat(E.water)):box(s,0,2,a,b,.5,flat(E.water));
    for(const[a,b]of[[24,8],[8,24],[17,17]])box(0,0,2.5,a,b,.4,flat(E.domeShine));for(const[a,b]of[[15,5],[5,15],[10.6,10.6]])box(0,0,3,a,b,.4,flat(E.goldDome));box(0,0,3.5,5,5,.4,flat(E.foam));
  },
  anchorStand(){
    box(0,0,0,58,34,8,rock);box(0,0,8,50,26,8,wall);box(0,0,16,44,20,3,rock);
    // arms rise in steps from the crown, then the flukes
    for(const s of[-1,1])for(const[x,z,a,h]of[[12,22,8,11],[25,28,7,12],[36,37,6,14],[43,49,5,16]])box(s*x,0,z,a,5,h,iron);
    for(const s of[-1,1]){box(s*43,0,64,9,7,6,iron);box(s*43,0,70,5,5,8,iron);box(s*43,0,78,2.4,2.4,6,iron)}
    box(0,0,19,7,6,112,iron);box(0,0,19,10,7,12,iron);
    box(0,0,106,38,6,9,wood);for(const x of[-34,34])box(x,0,105,3.4,7,11,gold);box(0,0,104,9,8,13,gold);
    ringXZ(0,0,144,12,12,3.4,[iron]);
    for(const z of[90,96])box(0,0,z,8.6,7.6,4,linen);
    box(14,16,19,22,3,4,linen);box(34,12,19,3,7,4,linen);rd(-26,14,19,9,4,linen);rd(-26,14,23,6,4,linen);
  },
  arkBanner(){faith(ripe,gold,b=>{b(0,70,20,5,wood);b(0,75,24,7,wood);b(0,82,14,9,woodL);b(0,91,17,3,clay);b(-6,84,2,5,hole);b(6,84,2,5,hole);for(const x of[-18,-6,6,18])b(x,64,4,3,flat(E.water));b(14,102,4,3,flat(E.foam));b(17,105,2,3,flat(E.foam))})},
  starBanner(){faith([E.domeShade,E.domeShade,E.dome],linen,b=>{const g=flat(E.goldShine);b(0,82,3,22,g);b(0,90,11,6,g);b(0,87,7,12,g);for(const[x,z]of[[-20,106],[-8,110],[14,108],[22,98],[-22,86],[-14,68],[4,64],[20,72],[-22,60]])b(x,z,2,4,flat(E.goldDome))})},
  seaBanner(){faith(clay,linen,b=>{for(const s of[-1,1]){b(s*20,58,9,46,flat(E.water));b(s*14,58,4,34,flat(E.sea));b(s*24,100,5,8,flat(E.waterShine));for(const z of[66,78,90])b(s*20,z,6,1.6,flat(E.foam))}b(0,58,8,3,flat(E.goldShine));b(0,64,1.6,44,wood);b(3,106,4,3,wood)})},
  wallBanner(){faith(gold,clay,b=>{b(0,60,24,34,rock);for(const x of[-20,-4,12])b(x+4,94,4,7,rock);for(const[x,z]of[[-16,66],[6,66],[-6,76],[16,78],[-18,86],[4,86]])b(x,z,5,4,flat(E.stoneShade));b(8,74,5,12,hole);b(8,62,1.4,14,flat(E.roofDark));b(11,60,1.4,10,flat(E.roofDark))})},
  crownStand(){
    rd(0,0,0,38,6,rock);rd(0,0,6,28,6,wall);rd(0,0,12,18,46,wall);for(const x of[-8,0,8])box(x,18.2,16,1.4,.4,38,stoneF);rd(0,0,58,27,6,rock);
    box(0,0,64,25,25,10,ripe);for(const[x,y]of[[-24,24],[24,24],[24,-24]])box(x,y,67,3.4,3.4,4,gold);
    const q=[];for(let i=0;i<12;i++){const t=i/12*Math.PI*2;q.push([Math.cos(t)*17,Math.sin(t)*17,i])}
    for(const[x,y,i]of byDepth(q)){box(x,y,74,5,5,11,bronze);if(i%2==0){box(x,y,85,3.2,3.2,10,bronze);box(x,y,95,3.4,3.4,4,i%4?clay:grape)}}
  },
  restSeat(){
    box(0,0,0,62,38,5,rock);box(0,-26,5,56,4,54,wood);
    for(const x of[-46,46])for(const y of[-14,18])box(x,y,5,4,4,12,wood);box(0,2,17,54,24,7,woodL);box(0,2,24,51,22,8,linen);
    box(-42,2,32,9,20,14,ripe);box(42,2,32,9,20,14,ripe);for(const[x,c]of[[-20,clay],[2,gold],[24,grape]]){box(x,-14,32,10,5,18,c);box(x,-8.8,38,10,.4,4,linen)}
    box(8,10,32,16,14.6,2.4,clay);box(8,24.8,16,16,.8,18,clay);box(8,25.8,18,16,.3,4,gold);
    box(-52,-26,59,3,5,42,wood);box(52,-26,59,3,5,42,wood);for(let i=0;i<7;i++)box(-51+i*17,-8,98,8.6,26,4,i%2?linen:clay);for(let i=0;i<7;i++)box(-51+i*17,18.4,91,8.6,.8,9,i%2?linen:clay);
  },
  milkTable(){
    for(const x of[-34,34])for(const y of[-22,22])box(x,y,0,4,4,28,wood);box(0,0,28,44,30,5,woodL);box(0,0,33,43,12,.8,linen);
    pot(-20,-12,34,1.3,linen);rd(16,-12,34,14,6,tile);rd(16,-12,40,16,4,tile);rd(16,-12,44.2,12.5,0,linen);
    rd(-22,18,33,8,9,peach);rd(-22,18,42.2,6,0,linen);box(12,16,33,20,10,3,wood);for(const x of[2,14,25])box(x,16,36,5.4,7,8,x==14?gold:[E.goldShade,E.woodLight,E.goldDome]);
  },
  titheBaskets(){
    basket(-28,-26,1.1,[0,E.goldShade]);for(let i=0;i<9;i++){const x=-44+(i%3)*15,y=-40+(i/3|0)*14;box(x,y,24,2,2,22,gold);box(x,y,44,3.6,3.6,11,bronze)}
    basket(32,-22,1,[0,E.roofDark]);for(const[x,y,z,c]of[[22,-32,22,clay],[38,-34,22,ripe],[24,-14,22,ripe],[42,-16,22,clay],[32,-24,32,red]])rd(x,y,z,8.4,11,c);
    basket(4,34,.95,[0,E.goldShade]);for(const[x,y,z]of[[-6,26,21],[14,26,21],[-4,44,21],[14,42,21],[4,34,28]]){rd(x,y,z,8,5,bronze);rd(x,y,z+5,8,4,gold)}
  },
  incenseAltar(){
    box(0,0,0,46,46,8,rock);box(0,0,8,34,34,6,bronze);box(0,0,14,28,28,66,bronze);
    for(const x of[-14,14])box(x,28.2,22,10,.5,48,flat(E.goldShine));for(const y of[-14,14])box(28.2,y,22,.5,10,48,flat(E.goldDome));
    box(0,0,80,33,33,7,bronze);box(0,0,87,26,26,.5,hole);for(const[x,y]of[[-28,-28],[28,-28],[-28,28]])box(x,y,87,5,5,14,gold);
    for(const[x,y]of[[-10,-8],[10,-6],[-6,10],[10,10]])box(x,y,87.5,7,6,6,x>0?clay:dark);
    for(const[x,y,z,r]of[[0,0,96,11],[-4,-3,110,9],[3,2,123,7],[-1,0,135,5]])rd(x,y,z,r,8,white);
    box(28,28,87,5,5,14,gold);for(const y of[-37,37])if(y>0)box(0,y,46,44,2.4,4,wood);
  },
  openCurtain(){
    box(0,0,0,62,26,7,rock);for(const x of[-52,52])box(x,-6,7,6,6,6,gold);
    box(0,-10,7,44,1,112,flat(E.goldShine));box(0,-8.6,7,30,.4,104,flat(E.goldDome));box(0,-7.8,7,18,.4,92,flat(E.foam));
    for(const x of[-52,52]){rd(x,-6,13,5,108,bronze)}box(0,-6,121,62,7,8,bronze);box(0,-6,129,64,9,3,gold);
    // two halves drawn back and tied
    for(const s of[-1,1]){for(let i=0;i<4;i++){box(s*(44-i*7),0,70,3.6,3,51,i%2?grape:ripe)}for(let i=0;i<3;i++)box(s*(46-i*6),0,7,3.2,3,63,i%2?grape:ripe);box(s*41,.6,66,10,4,6,gold)}
    for(let i=0;i<9;i++)box(-44+i*11,3.4,112,5.4,.8,9,i%2?linen:clay);box(0,14,7,20,8,.5,flat(E.goldShine));
  },
  finishLine(){
    box(0,0,0,66,42,2,flat(E.goldShade));for(const y of[-26,0,26])box(0,y,2,66,1.4,.5,flat(E.foam));for(let i=0;i<8;i++)for(let j=0;j<2;j++)box(-8+j*9,-36.7+i*10.5,2,4.4,5.2,.6,(i+j)%2?flat(E.foam):flat(E.wood));
    const post=y=>{rd(-3,y,2,10,6,rock);box(-3,y,8,4,4,104,wood);box(-3,y,112,6,6,5,gold)};
    post(-40);box(-3,0,100,3,38,6,wood);for(let i=0;i<6;i++)box(.6,-31+i*12.4,82,.8,6.2,20,i%2?linen:clay);
    box(-3,0,46,.8,38,5,ripe);post(40);
    for(let i=0;i<10;i++){const t=i/10*Math.PI*2;box(3,Math.cos(t)*11,64+Math.sin(t)*11,2,3.6,7,leaf)}
  },
  // --- new: James ---
  wellHouse1(){well(1)},wellHouse2(){well(2)},wellHouse3(){well(3)},
  gardenChannels(){
    box(0,0,0,63,63,2,[E.leafShade,E.leafShade,E.stone]);
    for(const x of[-1,1])for(const y of[-1,1]){box(x*34,y*34,2,24,24,.6,soil);for(let i=0;i<4;i++)box(x*34,y*34-17+i*11.4,2.6,21,2.4,.6,flat(E.wood))}
    for(const s of[-61,61]){box(0,s,2,61,1.6,2,rock);box(s,0,2,1.6,61,2,rock)}
    box(0,0,2,59,8,.4,rock);box(0,0,2,8,59,.4,rock);box(0,0,2.5,59,4.6,.3,flat(E.water));box(0,0,2.5,4.6,59,.3,flat(E.water));rd(0,0,2.4,15,.4,rock);rd(0,0,3,11,0,flat(E.water));
    for(const[x,y]of[[-40,0],[-22,1],[28,-1],[46,1]])box(x,y,2.9,5,1,.3,flat(E.waterShine));for(const[x,y]of[[0,-44],[1,-26],[-1,26],[1,44]])box(x,y,2.9,1,5,.3,flat(E.waterShine));
  },
  herbBeds1(){beds(1)},herbBeds2(){beds(2)},
  careBaskets(){
    for(const x of[-48,48])box(x,-24,0,4,10,24,wood);box(0,-24,24,58,16,5,woodL);
    for(const[x,z,c]of[[-38,29,ripe],[-38,36,linen],[-38,43,clay],[-38,50,linen]])box(x,-24,z,15,12,7,c);
    box(4,-24,29,17,12,3,wood);for(const[x,z]of[[-6,32],[6,32],[16,32],[0,40],[11,40]])box(x,-24,z,5.4,8,8,z>35?gold:[E.goldShade,E.woodLight,E.goldDome]);pot(42,-24,29,.9,tile);
    basket(-26,26,.95,[0,E.woodDark]);for(const[x,y,c]of[[-36,18,linen],[-18,18,clay],[-34,34,grape],[-16,34,linen]])box(x,y,21,8,7,10,c);
    basket(30,28,.9,[0,E.leafShade]);for(const[x,y,z,c]of[[22,20,20,clay],[38,20,20,leaf],[22,36,20,gold],[38,36,20,ripe],[30,28,28,clay]])rd(x,y,z,7.4,9,c);
  },
  shipRudder(){
    box(0,0,0,58,34,6,wood);box(0,0,6,52,28,3,woodL);
    for(const x of[-44,8]){box(x,-12,9,4,5,66,dark)}box(-18,-12,75,34,6,6,dark);
    // steering oar: broad blade, long shaft and a small tiller
    box(-18,-2,12,20,3,52,gold);box(-18,-2,64,14,3,7,gold);box(-18,1.2,14,2,.5,54,flat(E.woodLight));for(const z of[22,50])box(-18,1.6,z,20.4,.6,4,iron);
    box(-18,-2,71,4.4,4.4,72,woodL);box(-18,-2,80,6,6,7,clay);box(-18,-2,134,6,6,6,clay);box(1,-2,127,22,3,5.4,wood);box(24,-2,126,3.6,4,7.6,gold);
    // the ship it steers
    box(32,14,9,3,8,7,wood);box(32,14,16,18,6,4,dark);box(32,14,20,22,8,6,wood);box(32,14,26,24,9,2.6,gold);box(54,14,28,3,5,9,gold);box(12,14,28,4,7,7,wood);
    box(32,14,28,1.4,1.4,42,wood);box(32,16,38,15,.8,26,linen);box(32,17,48,15,.3,6,grape);box(32,15.4,64,16,1.6,2.4,wood)
  },
  rainCistern(){
    box(-6,-6,0,58,52,6,rock);box(-14,-26,6,38,24,54,wall);win(-36,-2,18,6,28);tiled(-14,-26,60,44,30,20);
    box(-14,6,60,46,3,4,wood);box(-14,6,64,46,1.6,.5,water);box(34,6,24,3,3,38,clay);
    rd(26,24,6,28,30,wall);rd(26,24,36,31,5,rock);rd(26,24,41.2,24,0,water);for(const[x,y]of[[18,20],[34,30]])box(x,y,41.4,6,1.2,.3,flat(E.foam));
    box(33,10,41,2,2,12,flat(E.waterShine));
    for(const[x,z]of[[12,14],[32,24],[40,12]])box(x,51.8,z,4,.5,5,stoneF);pot(-22,32,6,.9,tile);rd(-44,34,6,11,12,wood);rd(-44,34,18.2,8,0,water);
  },
  gardenArbor(){
    for(const[x,y]of[[-46,-26],[46,-26]])box(x,y,0,4.4,4.4,90,wood);
    box(0,-20,0,34,9,16,rock);box(0,-20,16,36,11,5,woodL);box(-16,-20,21,13,9,4,clay);box(16,-20,21,13,9,4,ripe);
    for(let i=0;i<5;i++)box(-36+i*18,-26,26,1.2,1.2,60,woodL);
    for(const[x,y]of[[-46,26],[46,26]])box(x,y,0,4.4,4.4,90,wood);
    for(const y of[-26,26])box(0,y,88,58,3.4,5,wood);for(let i=0;i<7;i++)box(-48+i*16,0,93,2.4,36,4,woodL);
    for(const[x,y,a,b,h]of[[-32,-16,24,18,10],[26,-16,28,18,12],[-4,0,24,20,15],[-34,18,20,16,11],[30,20,24,16,11]])box(x,y,97,a,b,h,leaf);
    for(const[x,h]of[[-50,34],[-42,22],[42,26],[50,40]])box(x,31,88-h,4.6,2,h,leaf);for(const[x,z]of[[-30,72],[-12,76],[8,72],[26,76]]){box(x,31,z,5,3.4,13,ripe);box(x,31,z-5,2.6,2,5,ripe)}
    for(const x of[-46,46]){box(x,34,0,8,6,8,leaf);box(x,34,8,5,4,5,x<0?gold:clay)}
  }
});
// ---------- batch 10 helpers ----------
// Colourful cut stones in a running bond on the two visible sides.
function stones(x,y,z,a,b,h,n,m){
  const C=[wall,rock,peach,linen,gold,wall,ripe,rock,linen,peach,wall],rows=Math.round(h/9),rh=h/rows;
  box(x,y,z,a,b,h,[E.goldShade,E.woodLight,E.wallTop]);
  for(let r=0;r<rows;r++)for(let s=0;s<2;s++){
    const k=s?m:n,w=(s?b:a)*2/k,o=r%2;
    for(let i=0;i<k+o;i++){
      const p=o?Math.max(0,i-.5):i,q=o?Math.min(k,i+.5):i+1,c=C[(r*4+i*3+s*5)%11],mid=(p+q)/2*w,half=(q-p)/2*w-.7;
      if(s)box(x+a,y-b+mid,z+r*rh+.6,.7,half,rh-1.3,c);else box(x-a+mid,y+b,z+r*rh+.6,half,.7,rh-1.3,c)}}
}
// Pitched roof in any colour. c: tile faces, d: tile-row lines.
function roofC(x,y,z,a,b,p,c,d){box(x,y,z,a,b,4,[c[0],c[1],c[1]]);box(x,y,z,a,b,4,[c[0],c[1],c[0]],p);for(let i=1;i<4;i++){const t=i/4;box(x,y+b*(1-t)+.5,z+4+p*t-1,a,.8,1.4,flat(d))}box(x,y,z+3+p,a,1.6,2.4,gold)}
function doorway(x,y,z,a,h,c){box(x,y,z,a+3,1,h+4,rock);win(x,y+1,z,a,h-4,c);win(x,y+1,z+h-4,a-2.4,4,c)}
function flame(x,y,z,s){box(x,y,z,5*s,5*s,7*s,clay);box(x,y,z+7*s,3.6*s,3.6*s,7*s,gold);box(x,y,z+14*s,1.8*s,1.8*s,6*s,flat(E.goldShine))}
function lamb(x,y,s){const b=(i,j,z,a,c,h,f)=>box(x+i*s,y+j*s,z*s,a*s,c*s,h*s,f);
  for(const i of[-9,9])for(const j of[-5,5])b(i,j,0,2.2,2.2,9,wood);b(0,0,8,15,10,15,white);b(0,0,23,11,7,3,white);b(17,0,15,5,5.4,11,wood);b(15,0,24,5,6,4,white);b(18,5.6,20,1.2,.4,2.4,hole)}
function plant(x,y,z,c){box(x,y,z,6,6,9,clay);box(x,y,z+9,7.4,7.4,10,leaf);box(x,y,z+19,4.6,4.6,5,c)}
function living(n){
  box(0,0,0,66,62,6,rock);
  if(n<4){
    const H=n<2?18:n<3?54:81;
    stones(-8,-44,6,46,5,H,6,1);stones(-49,-8,6,5,31,H,1,4);
    if(n<2){box(-30,-20,6,12,9,9,peach);box(-6,-14,6,9,8,9,ripe)}
    if(n>2)for(let i=0;i<5;i++)box(-44+i*18,-11,87,2.6,39,4,wood);
    stones(33,-8,6,5,31,H,1,4);
    if(n<2){stones(-34,23,6,20,5,18,3,1);stones(22,23,6,16,5,18,2,1)}
    else{stones(-8,23,6,46,5,H,6,1);doorway(-14,28,6,9,36,hole);if(n>2)for(const x of[-38,16])win(x,28.6,46,5,16)}
    if(n==2){for(const[x,c]of[[-46,linen],[-30,gold],[18,peach],[32,ripe]])box(x,23,60,6,5,8,c)}
    if(n==3){for(const x of[-48,28]){box(x,46,6,2,2,84,woodL)}box(-10,46,52,42,8,3,wood);for(const[x,c]of[[-26,peach],[-10,linen],[4,ripe]])box(x,46,55,6,5,7,c);box(-10,-11,91,3,40,4,woodL)}
    for(const[x,y,c]of byDepth([[54,-34,peach],[54,-14,linen],[54,8,gold],[-46,50,ripe],[52,44,peach],[30,52,linen]]))if(n<3||x>40)box(x,y,6,8,6,8,c);
    return}
  stones(-12,-14,6,42,34,72,6,5);
  box(-22,20,6,14,1.2,45,rock);win(-22,21.4,6,9,33,dark);win(-22,21.4,39,6,5,dark);box(-15,22.4,22,1.2,.6,3,gold);for(const x of[4,22]){box(x,20.8,32,7,.8,22,wood);win(x,21.8,34,5,18,flat(E.goldShine))}for(const y of[-34,4]){box(30.8,y,46,.8,7,20,dark);winR(31.8,y,48,5,16,lit)}
  roofC(-12,-14,78,48,40,26,ripe,E.domeShade);
  stones(-12,-18,92,24,18,40,4,3);for(const x of[-22,-3]){box(x,.8,106,7,.8,21,wood);win(x,1.8,108,5,17,flat(E.goldShine))}box(12.8,-18,106,.8,7,21,dark);winR(13.8,-18,108,5,17,lit);roofC(-12,-18,132,29,23,18,ripe,E.domeShade);
  box(-12,-18,154,5,5,8,gold);box(-12,-18,162,2,2,12,gold);
  stones(46,-24,6,15,24,45,2,3);box(46,.8,22,7,.8,19,wood);win(46,1.8,24,5,15,flat(E.goldShine));box(61.8,-24,24,.8,8,19,dark);winR(62.8,-24,26,6,15,lit);roofC(46,-24,51,19,28,16,ripe,E.domeShade);
  for(let i=0;i<2;i++)box(-22,26+i*7,6,15,4,6-i*3,wall);
  for(const[x,y,c]of[[-46,32,red],[4,34,gold],[46,20,red],[-46,50,gold]])plant(x,y,6,c);
  box(34,44,6,20,7,9,wood);box(34,44,15,21,8,3,woodL);
}
function lampBig(x,y,z,s,on){
  const b=(i,j,k,a,c,h,f)=>box(x+i*s,y+j*s,z+k*s,a*s,c*s,h*s,f),r=(k,q,h,f)=>rd(x,y,z+k*s,q*s,h*s,f);
  b(-27,0,9,3,3.4,16,tile);b(-22,0,23,7,3.4,4,tile);b(-22,0,7,6,3.4,4,tile);
  r(0,11,4,tile);r(4,17,6,tile);r(10,20,5,linen);r(15,19,6,tile);r(21,13,3,tile);r(24.2,7,0,hole);
  b(23,0,11,9,6.4,8,tile);b(32,0,14,6,6.4,8,tile);b(32,0,22,4,4,.3,hole);
  if(on)flame(x+32*s,y,z+22*s,s*1.7);
}
function lampHill(n){
  rd(0,0,0,80,14,rock);rd(-7,-7,14,64,14,wall);rd(-14,-14,28,48,14,rock);
  for(const[x,y,z]of[[-34,68,4],[-14,79.6,6],[36,60,5],[60,34,4],[79.6,-12,6]])box(x,y,z,5,.5,4,stoneF);
  for(let i=0;i<9;i++)box(-14,33+i*5.6,0,11,3,42-i*4.6,i%2?wall:linen);
  if(n>1)for(const[x,y,z]of byDepth([[36,-12,28],[-40,30,28],[12,30,28],[52,14,14],[-46,48,14],[18,56,14]])){box(x,y,z,4,4,12,rock);box(x,y,z+12,6,6,3,clay);if(n>1)flame(x,y,z+15,.62)}
  rd(-14,-14,42,34,5,wall);
  if(n>2)for(const[x,y]of[[-48,-14],[-14,-48]])col(x,y,47,84,4);
  rd(-14,-14,47,17,10,rock);rd(-14,-14,57,23,4,gold);lampBig(-19,-14,61,.86,n>1);
  if(n>2){for(const[x,y]of[[20,-14],[-14,20]])col(x,y,47,84,4);const o=-14;rd(o,o,131,40,6,rock);rd(o,o,137,37,5,gold);rd(o,o,142,33,10,ripe);rd(o,o,152,29,9,ripe);rd(o,o,161,22,8,ripe);rd(o,o,169,13,6,ripe);box(o,o,175,4,4,8,gold);box(o,o,183,9,3,4,gold);box(o,o,179,3,3,15,flat(E.goldShine))}
}
// The house that brightens. Each chapter lights more windows.
function bright(n){
  const cream=[E.cloth,E.clothShade,E.foam];
  const pane=(x,y,z,a,h,k)=>{box(x,y,z-2,a+2,.8,h+4,wood);win(x,y+1,z,a,h,k>n?hole:flat(E.goldShine));if(k<=n)win(x,y+1.8,z+3,a*.5,h-8,flat(E.foam))},paneR=(x,y,z,b,h,k)=>{box(x,y,z-2,.8,b+2,h+4,dark);winR(x+1,y,z,b,h,k>n?hole:lit);if(k<=n)winR(x+1.8,y,z+3,b*.5,h-8,flat(E.goldShine))};
  box(0,0,0,66,62,6,rock);
  box(-10,-14,6,40,32,54,cream);
  box(-14,18,6,12,1,42,wood);win(-14,19.2,6,9,37,n>1?flat(E.goldShine):hole);if(n>1)win(-14,20,6,5,28,flat(E.foam));pane(-37,18,26,6,20,1);pane(14,18,26,8,20,2);paneR(30,-32,26,6,20,1);paneR(30,-4,26,6,20,2);
  if(n<3)roofC(-10,-14,60,46,38,28,gold,E.goldShade);
  else{
    box(-10,-14,60,44,36,5,gold);box(-10,-18,65,34,26,42,cream);for(const[x,k]of[[-32,3],[-10,3],[12,4]])pane(x,8,76,6,22,k);for(const[y,k]of[[-32,3],[-8,4]])paneR(24,y,76,6,22,k);
    if(n<5)roofC(-10,-18,107,40,32,24,gold,E.goldShade);
    else{box(-10,-18,107,38,30,5,gold);box(-10,-18,112,34,26,2,cream);
      for(const[x,y]of[[-26,-34],[6,-34],[-26,-2]])box(x,y,114,2.6,2.6,34,wood);box(-10,-18,114,12,12,32,flat(E.goldShine));box(-10,-18,114,8,13,30,lit);box(6,-2,114,2.6,2.6,34,wood);
      box(-10,-18,148,21,21,5,gold);roundTop(-10,-18,153,17,gold);box(-10,-18,176,2.4,2.4,14,flat(E.goldShine));box(-10,-18,181,8,2.4,4,flat(E.goldShine))}
  }
  if(n>3){box(48,-22,6,14,24,40,cream);pane(48,2,22,6,16,4);paneR(62,-22,22,8,16,4);roofC(48,-22,46,17,27,16,gold,E.goldShade)}
  if(n>1)for(const x of[-28,0]){box(x,21,38,1.4,3,2,wood);box(x,23,28,3.4,3.4,10,lit);box(x,23,38,4.2,4.2,2.4,clay)}
  box(-14,30,6,14,8,3,wall);if(n>4){box(-14,34,9,10,14,.4,flat(E.goldShine))}
  if(n>2){plant(-44,30,6,gold);plant(22,30,6,red)}
  if(n>3){plant(50,16,6,gold);plant(-44,50,6,red)}
  if(n>4){for(const[x,y]of[[58,36],[38,56]]){box(x,y,6,5,5,20,rock);box(x,y,26,7,7,3,clay);flame(x,y,29,.8)}}
}
function thatched(x,y,z,a,b,n,h){for(let i=0;i<n;i++){const t=i/n;box(x,y,z+i*h,a*(1-t*.62),b*(1-t*.8),h+.4,i%2?[E.goldShade,E.woodLight,E.goldDome]:gold)}box(x,y,z+n*h,a*.42,b*.2,4,wood)}
function dove(x,y,z,s){box(x,y,z,7*s,4*s,6*s,white);box(x-8*s,y,z+3*s,4*s,3*s,2*s,linen);box(x+7*s,y,z+5*s,3.2*s,3.2*s,8*s,white);box(x+11.4*s,y,z+8*s,1.6*s,1.2*s,1.6*s,gold);box(x-1*s,y+4.2*s,z+2.4*s,5*s,.5*s,3*s,flat(E.clothShade))}
Object.assign(S,{
  // --- new: 1 Peter ---
  livingHouse1(){living(1)},livingHouse2(){living(2)},livingHouse3(){living(3)},livingHouse4(){living(4)},
  stoneYard(){
    const C=[wall,rock,peach,linen,rock,gold,wall,ripe,linen,rock,peach];
    box(0,0,0,63,63,2,[E.goldShade,E.goldShade,E.wallTop]);
    for(let r=0;r<7;r++){const o=r%2;for(let i=0;i<4+o;i++){const p=o?Math.max(0,i-.5):i,q=o?Math.min(4,i+.5):i+1;box(-60+(p+q)/2*30,-51+r*17,2,(q-p)*15-1,7.4,.6,flat(C[(r*4+i*3)%11][2]))}}
  },
  goldFire(){
    rd(0,0,0,50,6,rock);box(-6,-10,6,30,24,30,wall);win(-6,14,8,14,20);for(const[x,h]of[[-13,12],[-5,16],[2,11]])box(x,15,9,3.4,.6,h,x<-8?clay:lit);
    box(-6,-10,36,34,28,5,rock);for(const[x,y]of[[-22,-22],[10,-22],[-22,2],[10,2]])box(x,y,41,7,6,6,dark);
    for(const[x,y]of[[-20,-10],[8,-20],[8,0]])flame(x,y,44,.9);
    rd(-6,-10,44,13,5,iron);rd(-6,-10,49,17,13,iron);rd(-6,-10,62,19,4,iron);rd(-6,-10,66.2,15,0,flat(E.goldShine));rd(-8,-11,66.4,7,0,flat(E.foam));
    for(const[x,y,z]of[[34,-6,6],[34,12,6],[34,3,13]]){box(x,y,z,10,7,6,bronze)}
    box(-18,38,6,16,5,4,wood);box(-18,38,10,2.6,14,3,iron);
  },
  stoneLift(){
    box(0,0,0,58,30,5,wood);for(const x of[-46,46]){box(x,0,5,5,5,122,wood);box(x,0,5,9,9,6,dark)}
    box(0,0,122,56,6,9,woodL);disc(0,0,104,9,6,flatTop);box(0,0,113,2,2,10,iron);
    for(const x of[-9,9])box(x,2,62,1,1,44,linen);
    box(0,0,40,20,15,20,peach);box(0,15.2,43,16,.5,14,flat(E.clayT));for(const x of[-11,11]){box(x,0,39.6,1.4,15.8,21.2,linen)}
    box(-26,20,5,11,8,10,ripe);box(26,20,5,12,8,10,linen);box(24,20,15,9,7,8,gold);
  },
  arkModel(){
    rd(0,0,0,76,5,rock);rd(0,0,5,71,3,flat(E.water));for(const[x,y,l]of[[-46,30,10],[20,48,12],[54,8,8],[-10,58,9]])box(x,y,8,l,1.4,.4,flat(E.foam));
    [[40,14],[46,18],[51,21],[55,23]].forEach(([a,b],i)=>{box(0,0,7+i*8,a,b,8.2,i%2?woodL:wood)});
    for(const s of[-1,1]){box(s*57,0,31,5,16,14,wood);box(s*60,0,43,4,11,9,woodL)}
    box(0,0,39,56,24,4,woodL);box(0,-2,43,40,16,25,wood);for(let i=0;i<5;i++)win(-30+i*15,14,50,4,10,i==2?lit:hole);winR(40,-2,48,6,14,lit);
    roofC(0,-2,68,46,22,18,[E.goldDome,E.goldShade,E.goldShine],E.goldShade);
    box(4,24,14,9,1,24,dark);for(let i=0;i<5;i++)box(4,27+i*5,19-i*4,8,2.8,2.4,woodL);
    lamb(-34,38,.62);lamb(-28,54,.62);dove(20,-2,92,1);box(31,-2,100,3,1,4,leaf);
  },
  flock(){
    rd(0,0,0,76,4,[E.leafShade,E.leafShade,E.bush]);
    lowWall(6,-50,50,'u',20);lowWall(-50,6,50,'v',20);box(-50,-50,0,7,7,24,rock);
    lamb(-24,-24,1.15);lamb(22,-30,1);lamb(-26,22,1);
    box(16,8,4,2.6,2.6,112,wood);box(20,8,114,6,2.6,5,wood);box(26,8,106,2.6,2.6,12,wood);box(22,8,102,3,2.6,4,wood);
    lamb(34,24,1.2);box(-4,48,4,16,8,7,wood);box(-4,48,11,13,5,.4,water);
  },
  lionRock(){
    rd(0,0,0,70,12,rock);rd(-4,-4,12,58,10,wall);
    const c=[E.goldDome,E.goldShade,E.goldShine];
    box(-48,0,56,4,2.6,5,c);box(-53,0,56,2.6,2.6,24,c);box(-53,0,80,4,4.6,8,dark);
    for(const x of[-36,14])for(const y of[-9,9]){box(x,y,22,5.4,5,26,c);box(x+3,y,22,7,5.4,5,c)}
    box(-14,0,46,32,14,22,c);
    box(19,0,42,8,20,40,wood);box(27,0,38,5,17,46,dark);box(21,0,82,7,13,6,wood);
    for(const y of[-13,13])box(30,y,76,3,4,8,c);
    box(36,0,48,7,12,28,c);box(46,0,48,6,8,11,linen);box(52.2,0,54,.6,4,4,hole);box(52.2,0,49,.6,5,3,red);
    for(const y of[-7,7])box(43.2,y,64,.6,2.4,5,hole);
  },
  // --- new: 2 Peter ---
  lampHill1(){lampHill(1)},lampHill2(){lampHill(2)},lampHill3(){lampHill(3)},
  nightPath(){
    const P=[[-74,-25],[-56,-14],[-36,-12],[-14,-20],[6,-32],[28,-34],[46,-20],[48,2],[34,20],[26,38],[38,52],[56,54]];
    for(const[x,y]of P)rd(x,y,0,25,1.2,flat(E.domeShade));
    for(const[x,y]of P)rd(x,y,1.4,19,.4,flat(E.dome));
    for(const i of[2,5,8,11])rd(P[i][0],P[i][1],2,18,.3,flat(E.goldDome));for(const i of[2,5,8,11])rd(P[i][0],P[i][1],2.5,11,.3,flat(E.goldShine));
    P.forEach(([x,y],i)=>{if(i%3!=2)rd(x,y,2,10,.6,flat(E.domeShine))});
  },
  pathLamp(){
    rd(0,0,0,44,6,rock);rd(0,0,6,30,6,wall);box(0,0,12,14,14,64,rock);for(const z of[26,46])box(0,14.2,z,8,.5,5,stoneF);for(const z of[34,56])box(14.2,0,z,.5,8,5,flat(E.goldShade));
    box(0,0,76,24,24,7,wall);lampBig(-6,0,83,1.45,1);
  },
  virtueSteps(){
    const C=[rock,linen,peach,gold,clay,ripe,[E.water,E.sea,E.waterShine],red];
    for(let i=7;i>=0;i--){box(56-i*16,0,0,8,30,10+i*11,rock);box(56-i*16,0,10+i*11,8.6,32,5,C[i]);box(56-i*16,30.4,3,5,.5,4+i*11,flat(E.stoneShade))}
    box(-56,0,92,7,7,10,wall);flame(-56,0,102,1.3);
  },
  brightMountain(){
    const c=[[62,rock],[53,wall],[44,rock],[36,wall],[28,linen],[20,white],[12,white]];
    c.forEach(([r,k],i)=>rd(-i*1.5,-i*1.5,i*17,r,17,k));
    for(const[x,y,z]of[[36,30,17],[50,-10,17],[-20,44,17],[8,36,34],[34,2,34]])box(x,y,z,6,6,8,leaf);
    rd(-10,-10,119,8,6,flat(E.goldShine));
    for(const[a,z]of[[0,134],[-20,130],[20,130],[-34,118],[34,118]])box(-10+a*.7,-10-a*.7,z,2.2,2.2,a?9:14,gold);
    for(let i=0;i<6;i++)box(-2+((i%2)*9),62-i*8,i*14,6,3,5,gold);
  },
  morningStar(){
    rd(0,0,0,42,6,rock);rd(0,0,6,28,6,ripe);box(0,0,12,5,5,60,wood);box(0,0,40,7,7,5,gold);box(0,0,72,9,6,5,gold);
    // a four-pointed star, built up in rows
    [3,5,8,12,18,38,18,12,8,5,3].forEach((w,i)=>box(0,0,78+i*8,w,5,8.2,gold));
    [[94,3],[102,6],[110,10],[118,24],[126,10],[134,6],[142,3]].forEach(([z,w])=>box(0,5.2,z,w,.5,8.2,flat(z==118?E.foam:E.goldShine)));
    for(const[x,z]of[[-26,146],[26,146],[-26,92],[26,92]])box(x,0,z,3,3,6,gold);
  },
  drySpring(){
    rd(0,0,0,70,6,rock);box(-18,-34,6,34,12,50,wall);box(-34,-34,56,14,12,14,rock);box(6,-34,56,10,12,7,rock);
    for(const[x,z]of[[-40,14],[-22,38],[4,28],[-6,12]])box(x,-21.8,z,6,.5,5,stoneF);
    box(-12,-18,34,5,6,5,clay);box(-12,-12,35,3,.6,3,hole);
    rd(0,14,6,42,14,rock);rd(0,14,20.2,35,0,flat(E.goldShade));
    for(const[x,y,a,b]of[[-10,10,14,1],[4,14,1,12],[12,22,12,1],[-14,20,1,9],[16,6,1,8]])box(x,y,20.5,a,b,.3,flat(E.woodDark));
    box(50,-20,6,3,3,34,woodL);box(56,-20,30,7,2,3,woodL);box(44,-20,24,6,2,3,woodL);box(54,-20,38,2,2,9,woodL);
    pot(-52,22,6,.8,tile);box(38,50,6,9,5,5,clay);box(52,42,6,5,5,4,clay);
  },
  signpost(){
    rd(0,0,0,36,6,rock);box(0,0,6,5,5,134,wood);box(0,0,140,7,7,5,gold);
    box(24,3,108,32,3,18,woodL);box(58,3,111,4,3,12,woodL);box(24,6.2,115,20,.5,3,dark);box(24,6.2,120,14,.5,2.4,dark);box(62,3,130,1,1,1,wood);
    box(-24,3,78,28,3,17,wood);box(-54,3,82,4,3,9,wood);for(const[x,z]of[[-34,84],[-20,88]])box(x,6.2,z,7,.5,2.4,hole);
    box(44,3,94,1,1,14,wood);box(44,3,80,7,7,14,lit);box(44,3,94,8,8,3,clay);
    box(-20,20,6,10,8,8,rock);box(20,20,6,5,5,8,leaf);box(20,20,14,3.4,3.4,4,ripe);
  },
  sundial(){
    rd(0,0,0,58,6,rock);rd(0,0,6,44,6,wall);rd(0,0,12,24,34,rock);for(const x of[-9,9])box(x,24.2,16,2,.5,26,stoneF);
    rd(0,0,46,52,8,wall);rd(0,0,54.2,44,0,flat(E.goldShine));rd(0,0,54.6,36,0,flat(E.wallTop));
    for(let i=0;i<12;i++){const t=i/12*Math.PI*2;box(Math.cos(t)*40,Math.sin(t)*40,54.8,3,3,1,i%3?wood:clay)}
    box(14,12,55,20,5,.3,flat(E.goldShade));
    for(let i=0;i<7;i++)box(-14+i*4.6,0,55,2.4,2.6,46-i*6.4,bronze);
  },
  newEarth(){
    rd(0,0,0,72,12,ripe);rd(0,0,12,76,5,gold);rd(0,0,17,70,3,[E.leafShade,E.leafShade,E.bush]);
    for(let i=0;i<8;i++)box(-44+i*12,14+(i%2)*4+i*3,20.2,7,8,.3,flat(E.water));
    for(let i=0;i<13;i++){const t=i/12*Math.PI;box(Math.cos(t)*56,-20,20+Math.sin(t)*96,5,3,9,i%2?ripe:[E.dome,E.domeShade,E.dome])}
    for(const[a,q]of[[2,3],[4,4],[6,5],[8,4],[10,3]]){const t=a/12*Math.PI;box(Math.cos(t)*56,-16,22+Math.sin(t)*96,q,.6,q*1.6,flat(E.goldShine))}
    box(-10,-16,20,7,7,26,wood);rd(-10,-16,46,26,16,leaf);rd(-10,-16,62,18,12,leaf);for(const[x,z]of[[-22,50],[-4,54],[-14,64]])box(x,z>60?2:10,z,4,.8,6,gold);
    for(const[x,y,c]of[[36,-20,red],[46,-2,gold],[-46,0,red],[-20,46,gold],[4,54,ripe],[-40,28,ripe]]){box(x,y,20,3,3,6,leaf);box(x,y,26,5,5,5,c)}
  },
  // --- new: 1 John ---
  brightHouse1(){bright(1)},brightHouse2(){bright(2)},brightHouse3(){bright(3)},brightHouse4(){bright(4)},brightHouse5(){bright(5)},
  glowGround(){
    rd(0,0,0,83,1,flat(E.goldDome));rd(0,0,1.2,75,.4,flat(E.goldShine));rd(0,0,1.8,56,.4,flat(E.wallTop));rd(0,0,2.4,38,.4,flat(E.foam));
    for(let i=0;i<12;i++){const t=(i+.5)/12*Math.PI*2;rd(Math.cos(t)*66,Math.sin(t)*66,2,5,.6,i%2?flat(E.foam):gold)}
    for(let i=0;i<8;i++){const t=i/8*Math.PI*2;box(Math.cos(t)*48,Math.sin(t)*48,2.4,3.4,3.4,.6,flat(E.goldDome))}
  },
  lanternArch(){
    for(const x of[-52,52]){box(x,0,0,10,10,8,rock);box(x,0,8,4.6,4.6,102,wood)}
    for(let i=0;i<9;i++){const t=i/8*Math.PI;box(Math.cos(Math.PI-t)*52,0,108+Math.sin(t)*30,8,5,8,wood)}
    for(const[x,z,h]of[[-32,92,36],[0,84,54],[32,92,36]]){box(x,0,z+22,1,1,h-22,dark);box(x,0,z,8,8,20,lit);box(x,8.2,z+3,4.4,.6,13,flat(E.goldShine));box(8.2+x,0,z+3,.6,4.4,13,flat(E.goldShine));box(x,0,z+20,10,10,4,clay);box(x,0,z-3,9,9,3,clay)}
    for(const x of[-52,52]){box(x,12,0,8,6,8,leaf);box(x,12,8,5,4,5,gold)}
  },
  oilStand(){
    for(const x of[-40,40])for(const y of[-20,20])box(x,y,0,4,4,36,wood);box(0,0,10,42,20,3,wood);box(0,0,36,50,28,5,woodL);box(0,0,41,20,28.6,1,ripe);box(0,28.8,22,20,.6,19,ripe);
    pot(-30,-6,41,1.25,tile);pot(32,-8,41,1,bronze);
    // horn of oil on its rest
    box(0,0,42,14,5,5,wood);[[-15,58,4],[-10,53,5],[-3,50,6],[5,50,7],[13,53,8]].forEach(([x,z,r])=>box(x,0,z,5,r,r*1.6,linen));box(19,0,55,2,9,14,gold);
    rd(-28,18,41,9,4,bronze);rd(-28,18,45.2,7,0,flat(E.goldShine));for(const x of[-22,0,22])amphora(x,2,13,20,x?peach:tile);
    rd(30,16,41,8,3,clay);flame(30,16,44,.7);
  },
  childSwing(){
    for(const x of[-50,50]){box(x,-22,0,4,4,116,wood);box(x,22,0,4,4,116,wood);box(x,0,112,5,28,6,wood);box(x,0,48,3,22,4,woodL)}
    box(0,0,118,58,5,7,woodL);
    for(const[x,z,c]of[[-22,30,clay],[20,36,ripe]]){for(const i of[-10,10])box(x+i,0,z+4,1,1,84,linen);box(x,0,z,13,8,4,wood);box(x,0,z+4,11,7,2.4,c)}
    for(let i=0;i<5;i++)box(-36+i*18,6,108,5,.8,9,[clay,gold,linen,ripe,clay][i]);
    rd(12,44,0,9,5,red);rd(12,44,5,11,8,linen);rd(12,44,13,8,5,red);box(-22,44,0,7,7,11,gold);box(-36,46,0,6,6,10,ripe);box(-28,45,11,6,6,9,clay);
  },
  heartGarden(){
    rd(0,0,0,82,5,[E.leafShade,E.leafShade,E.bush]);
    for(let j=0;j<13;j++)for(let i=0;i<13;i++){
      const x=-60+i*10,y=-60+j*10,p=(x-y)/62,q=(12-x-y)/62,k=p*p+q*q-1;
      if(k*k*k-p*p*q*q*q<0){const e=(i+j)%3;box(x,y,5,4.6,4.6,5+e,leaf);box(x,y,10+e,4.2,4.2,5,e==1?red:e?clay:tile)}}
  },
  threeWitnesses(){
    box(0,0,0,64,34,6,rock);box(0,0,6,58,28,4,wall);
    for(const[x,h]of[[-40,54],[0,68],[40,54]]){rd(x,-2,10,14,6,rock);rd(x,-2,16,10,h,wall);rd(x,-2,16+h,17,6,rock)}
    rd(-40,-2,76,9,3,peach);rd(-40,-2,79,17,9,peach);rd(-40,-2,88.2,14,0,water);box(-40,-2,88.4,6,1.4,.3,flat(E.foam));
    box(0,-2,90,3,3,5,gold);dove(0,-2,94,1.7);
    rd(40,-2,76,9,3,bronze);box(40,-2,79,3,3,9,bronze);rd(40,-2,88,12,14,bronze);rd(40,-2,102.2,9.5,0,red);
    for(const x of[-20,20]){box(x,24,10,5,5,6,leaf);box(x,24,16,3.6,3.6,4,gold)}
  },
  // --- new: 2 John ---
  ladyCottage(){
    box(0,0,0,64,60,5,rock);
    box(-6,-14,5,42,32,48,linen);for(const x of[-46,-22,14,34])box(x,18.2,5,2,.6,48,woodL);for(const y of[-42,-14,14])box(36.2,y,5,.6,2,48,wood);
    box(-4,19,5,13,1,38,rock);win(-4,20,5,9.6,30,ripe);win(-4,20,35,6.6,4,ripe);box(2,20.8,19,1.2,.6,2.4,gold);
    for(const x of[-34,24]){win(x,18.8,24,6.4,16,lit);box(x,19.6,31,6.4,.4,1.6,wood);box(x,22,17,9,4,6,wood);for(const i of[-6,0,6])box(x+i,22,23,2.8,3.4,5,i?red:gold)}
    winR(36.8,-28,24,6.4,16,lit);winR(36.8,2,24,6.4,16,lit);
    box(-32,-32,53,8,8,72,rock);box(-32,-32,125,10,10,4,clay);
    thatched(-6,-14,51,54,44,9,6.4);
    box(6,16,74,11,11,18,linen);win(6,27,77,5,11,lit);thatched(6,16,92,16,16,4,5);
    // roses climbing by the door
    for(const[x,z,a]of[[-19,5,3.4],[-20,16,3],[-18,27,3.6],[-14,38,4],[-4,43,8],[7,40,4],[12,29,3.4],[12,17,3]])box(x,22,z,a,2.4,10,leaf);
    for(const[x,z,c]of[[-20,12,red],[-17,24,clay],[-17,37,red],[-8,46,clay],[2,47,red],[9,42,clay],[12,27,red]])box(x,25,z,2.8,1.4,5,c);
    box(-4,30,5,13,7,3,wall);
    box(48,-20,5,9,24,8,soil);for(let i=0;i<4;i++){box(48,-36+i*11,13,6,4,7,leaf);box(48,-36+i*11,20,4.4,3,5,[red,gold,ripe,clay][i])}
    for(const[x,c]of[[-46,red],[-32,gold],[-20,ripe],[14,clay],[28,gold],[42,red]]){box(x,38,5,5.4,5,8,leaf);box(x,38,13,4,4,5,c)}
    box(-44,52,5,12,5,9,wood);box(-44,52,14,13,6,2.4,woodL);
  },
  flowerLawn(){
    rd(0,0,0,82,2,[E.leafShade,E.leafShade,E.bush]);rd(0,0,2.2,70,.4,flat(E.leaf));
    [[-40,-54],[-34,-36],[-24,-18],[-8,-4],[8,10],[18,28],[26,46],[40,60]].forEach(([x,y],i)=>rd(x,y,2.8,12,.8,i%2?flat(E.wallTop):flat(E.stone)));
    const C=[red,gold,ripe,linen,clay];
    for(let i=0;i<34;i++){const x=((i*37)%121)-60,y=((i*53)%117)-58;if(Math.abs(x*1.25-y+2)<30||x*x+y*y>4600)continue;box(x,y,2.6,2.6,2.6,2,leaf);box(x,y,4.6,3.4,3.4,1.6,C[i%5])}
  },
  roseArch(){
    for(const x of[-44,44]){box(x,0,0,9,9,6,rock);box(x,0,6,4,8,92,white)}
    for(let i=0;i<9;i++){const t=i/8*Math.PI;box(Math.cos(Math.PI-t)*44,0,92+Math.sin(t)*34,10,11,13,leaf)}
    for(const[x,z]of[[-50,14],[-40,34],[-50,54],[-42,74],[50,20],[40,42],[50,62],[42,80]])box(x,8,z,6,4,14,leaf);
    [[-50,22],[-40,44],[-48,64],[-42,86],[-46,102],[-36,118],[-20,130],[0,134],[20,130],[36,118],[46,102],[42,86],[50,68],[40,50],[50,28]].forEach(([x,z],i)=>box(x,12.4,z,4,1.6,7,i%3?red:clay));
    for(const x of[-32,-22,-12,12,22,32])box(x,2,6,2.4,1.6,Math.abs(x)>25?40:Math.abs(x)>15?36:33,white);
    for(const x of[-22,22])for(const z of[14,30])box(x,4,z,13,1,3.4,linen);box(9,5,24,2,1,3,gold);
  },
  toyYard(){
    box(0,0,0,60,46,1.6,ripe);box(0,0,1.6,54,40,.5,linen);box(0,0,2.2,46,32,.4,gold);
    // a little wooden horse on wheels
    box(-22,-14,8,24,10,4,clay);for(const x of[-38,-6])disc(x,-3,2,6.6,2,flatTop);for(const x of[-34,-10])for(const y of[-19,-9])box(x,y,12,2.6,2.6,14,woodL);
    box(-22,-14,26,17,7,13,woodL);box(-22,-14,39,7,7.6,3,ripe);box(-8,-14,34,5,5,20,woodL);box(-2,-14,46,9,5,9,woodL);box(-12,-14,38,2,3,18,dark);box(-1,-8.8,50,1.2,.4,2.4,hole);box(-40,-14,30,2,2,10,dark);
    for(const[x,y,z,c]of[[30,-18,2,red],[44,-16,2,gold],[36,-17,14,ripe],[36,-17,26,clay]])box(x,y,z,6,6,12,c);
    rd(30,22,2,8,5,ripe);rd(30,22,7,11,8,linen);rd(30,22,15,8,5,ripe);
    // a doll
    box(-20,26,2,8,6,14,red);box(-20,26,16,5,4,9,peach);box(-20,25,24,6,5,4,wood);box(4,28,2,5,5,9,gold);box(12,34,2,4,4,8,clay);
  },
  inkTable(){
    for(const x of[-44,44])for(const y of[-22,22])box(x,y,0,4,4,36,wood);box(0,0,28,46,24,4,wood);box(0,0,36,54,30,5,woodL);
    box(-8,2,41,26,18,1,linen);for(let i=0;i<4;i++)box(-10,-9+i*6,42.2,18-(i==3?8:0),.9,.3,flat(E.woodDark));
    box(36,-12,41,8,8,3,rock);box(36,-12,44,6,6,11,dark);box(36,-12,55,4,4,.3,hole);box(36,-12,55,1.2,1.2,26,gold);box(38,-12,72,3,1,14,white);
    roll(-36,-20,41,14,clay);roll(-34,-20,48,12,gold);box(38,14,41,8,8,3,gold);box(38,14,44,3.4,3.4,15,linen);flame(38,14,59,.55);
    box(4,48,0,16,9,18,wood);box(4,48,18,18,11,4,ripe);
  },
  faceChairs(){
    box(0,0,0,64,42,1.6,ripe);box(0,0,1.6,58,36,.5,linen);
    const seat=(x,s,c)=>{if(s>0)box(x-13,0,2,3,15,62,wood);for(const i of[-10,10])for(const j of[-11,11])box(x+i,j,2,2.4,2.4,18,wood);box(x,0,20,14,15,5,woodL);box(x,0,25,12,13,4,c);if(s>0)box(x-9.6,0,34,.6,11,20,c);else{box(x+13,0,2,3,15,62,wood);for(const z of[34,46])box(x+16.2,0,z,.5,11,5,woodL)}};
    seat(-38,1,red);
    rd(0,0,2,12,4,wood);box(0,0,6,4,4,22,wood);rd(0,0,28,18,4,woodL);for(const x of[-7,7])rd(x,3,32,4,7,bronze);pot(0,-8,32,.55,tile);
    seat(38,-1,gold);
  },
  doveCote(){
    rd(0,0,0,40,6,rock);box(0,0,6,8,8,56,wood);for(const[x,y]of[[16,0],[0,16]])box(x,y,48,x?10:3,y?10:3,5,wood);
    rd(0,0,62,34,6,woodL);rd(0,0,68,27,48,white);
    for(const z of[74,96])for(const x of[-10,10]){win(x,27,z,4.4,12);box(x,29,z-2,5.4,3,2,wood)}for(const z of[74,96])winR(27,0,z,4.4,12);
    rd(0,0,116,35,6,clay);rd(0,0,122,28,8,tile);rd(0,0,130,20,8,tile);rd(0,0,138,11,8,tile);box(0,0,146,3,3,8,gold);
    dove(-14,34,68,.9);dove(18,26,68,.9);dove(0,0,154,1);dove(-14,42,0,1);
  },
  watchGate(){
    for(const x of[-58,58])box(x,0,0,8,8,64,rock);for(const x of[-58,58])box(x,0,64,10,10,5,clay);
    for(const z of[14,42])box(0,-1,z,50,2,5,wood);for(let i=0;i<9;i++){const h=i==0||i==8?48:i%2?56:60;box(-46+i*11.5,1.6,4,4.6,2,h,i%2?woodL:wood)}
    box(0,4.4,30,14,1.4,5,iron);box(0,5.8,26,5,1.6,13,gold);box(0,7.6,30,1.4,.4,5,hole);
    box(58,0,69,3,3,34,wood);box(50,0,100,12,3,4,wood);box(42,0,94,1,1,6,dark);rd(42,0,84,6,9,bronze);
    box(-58,0,69,6,6,4,clay);flame(-58,0,73,.8);
    for(const x of[-30,26]){box(x,14,0,9,6,9,leaf);box(x,14,9,6,4,5,x<0?red:gold)}
  },
  flowerBarrow(){
    disc(-34,-14,0,15,3,flatTop);box(-6,0,16,34,20,4,wood);box(-6,0,20,38,23,14,woodL);box(-6,23.2,24,34,.5,3,dark);box(-6,0,34,35,20,.4,soil);
    for(let i=0;i<5;i++)for(let j=0;j<3;j++){const x=-34+i*14,y=-13+j*13,h=9+((i*2+j)%3)*5;box(x,y,34,5,4.6,h,leaf);box(x,y,34+h,6,5.4,7,[red,gold,ripe,clay,linen][(i+j*2)%5])}
    disc(-26,25,0,15,3,flatTop);disc(-26,28.4,10,4.6,.6,dark);box(26,18,0,3,3,17,wood);for(const y of[-16,16])box(50,y,24,20,2.4,4,wood);
  },
  // --- new: 3 John ---
  guestHouse(){
    const w=lit,p=[E.clayL,E.clayR,E.clayT];
    box(0,0,0,65,62,5,rock);
    // sleeping wing at the back, taller
    box(-20,-34,5,42,22,112,p);for(const z of[74,94])for(const x of[-48,-28,-8,10]){box(x,-12,z-2,6.4,.8,16,wood);win(x,-11,z,4.6,12,flat(E.goldShine))}for(const z of[74,94])for(const y of[-44,-26]){box(22,y,z-2,.8,6.4,16,dark);winR(23,y,z,4.6,12,w)}
    box(-20,-34,117,45,25,5,wood);box(-20,-34,122,42,22,2,rock);for(const[x,y]of[[-58,-52],[18,-52],[-58,-16]])box(x,y,124,2,2,28,wood);
    for(const[x,c]of[[-42,clay],[-12,ripe]]){box(x,-34,124,11,8,6,wood);box(x,-34,130,11,8,3,c)}box(18,-16,124,2,2,28,wood);
    for(let i=0;i<8;i++)box(-56+i*10.3,-34,152,5.2,22,3,i%2?linen:clay);for(let i=0;i<8;i++)box(-56+i*10.3,-11.6,144,5.2,.8,8,i%2?linen:clay);
    // front hall with a balcony over the open porch
    box(-20,2,5,42,16,54,p);win(-46,18,5,7,32,hole);box(-14,18,5,16,1,40,rock);win(-14,19,5,12.6,35,lit);win(-14,19.8,5,7,27,flat(E.goldShine));win(12,18,22,5.4,16,w);winR(22,2,24,6,16,w);
    for(const x of[-58,-34,8])box(x,36,5,2.8,2.8,54,wood);
    box(-24,20,59,40,20,5,woodL);for(let i=0;i<10;i++)box(-60+i*8,38,64,1.3,1.3,13,wood);box(-24,38,77,38,1.8,3,wood);for(let i=0;i<4;i++)box(14.6,8+i*9,64,1.3,1.3,13,wood);box(14.6,20,77,1.8,19,3,wood);
    for(const x of[-50,-26,0]){box(x,30,64,6,5,8,clay);box(x,30,72,7,6,8,leaf)}
    // stable bay on the right
    box(48,-26,5,14,28,4,soil);box(47,-52,5,15,2.4,50,p);for(const y of[-24,2])box(62,y,5,2.6,2.6,46,wood);box(34,2,5,2.6,2.6,46,wood);
    box(46,-40,9,10,7,14,gold);roofC(46,-24,51,20,32,16,gold,E.goldShade);
    // hanging lamps and the sign
    for(const x of[-46,-4]){box(x,38,46,1,1,10,dark);box(x,38,34,5,5,12,lit);box(x,38,46,6,6,3,clay)}
    box(26,42,5,3,3,78,wood);box(38,42,78,15,2,4,wood);for(const x of[31,47])box(x,42,72,1,1,6,dark);box(39,42,54,12,2,18,woodL);box(39,44.2,58,3,.5,10,ripe);box(36,44.4,58,8,.4,3,flat(E.goldShine));
    box(-14,48,5,16,9,1.4,clay);box(-14,48,6.4,12,6,.4,linen);
    plant(-44,50,5,red);plant(52,26,5,gold);box(56,48,5,7,7,14,wood);box(56,48,19,8,8,2.4,gold);
  },
  guestRoad(){
    box(0,0,0,18,65,1.6,[E.goldShade,E.goldShade,E.goldShine]);
    for(let i=0;i<9;i++){const y=-58+i*14.4,o=i%2?-3:3;box(-9+o*.6,y,1.6,8.4-Math.abs(o)*.3,6,.7,flat(i%3?E.stone:E.wallTop));box(9+o*.6,y,1.6,7-Math.abs(o)*.3,6,.7,flat(i%3==1?E.wallTop:E.stoneShade))}
    for(const y of[-52,-20,14,46]){box(-22,y,0,3.4,4,4,rock);box(22,y+8,0,3.4,4,4,rock)}
    for(const[x,y,c]of[[-26,-34,red],[27,0,gold],[-27,30,gold],[26,38,red]]){box(x,y,0,3,3,4,leaf);box(x,y,4,2.6,2.6,3,c)}
  },
  packCamel(){
    const c=[E.goldDome,E.woodLight,E.goldShine];
    for(const x of[-34,18])for(const y of[-11,11]){box(x,y,0,6,6,5,dark);box(x,y,5,4.2,4.2,50,c)}
    box(-49,0,44,2.4,2.4,24,wood);box(-8,0,52,40,16,26,c);
    box(-10,0,78,26,17,3,ripe);box(-10,16.6,56,17,.8,25,ripe);for(const z of[60,69])box(-10,17.6,z,17,.4,3.4,gold);
    box(-10,0,81,19,12,9,c);box(-10,0,90,13,9,8,c);box(-10,0,98,7,6,6,c);
    box(-34,18,56,9,6,20,woodL);box(-34,24.2,68,9,.5,3,dark);box(14,18,58,8,6,17,clay);box(14,24.2,62,8,.5,3,linen);
    box(36,0,62,8,7,14,c);box(43,0,70,6,6,22,c);box(48,0,90,6,6,34,c);box(56,0,120,14,8,14,c);box(70,0,118,5,7,10,linen);
    for(const y of[-6,6])box(47,y,133,2.4,2.4,6,c);box(57,8.4,127,2,.5,4,hole);box(62,0,121,2,8.6,3.4,red);box(48,0,98,7,7,4,red);box(48,7.6,91,3,1,7,gold);
  },
  stewPot(){
    rd(0,0,0,50,5,rock);for(const[x,y]of[[-26,-12],[14,-26],[-12,20],[22,12]])box(x,y,5,9,8,7,rock);
    for(const[x,y]of[[-10,-8],[8,4],[-6,10]])box(x,y,5,11,4,5,dark);flame(-4,0,8,1.2);flame(10,-6,8,.9);
    for(const[x,y]of[[-34,-34],[34,-20]])for(let i=0;i<8;i++)box(x*(1-i/8.6),y*(1-i/8.6),5+i*14.5,2.4,2.4,15,wood);
    box(0,0,84,1.4,1.4,40,iron);rd(0,0,36,17,6,iron);rd(0,0,42,25,20,iron);rd(0,0,62,27,4,iron);rd(0,0,66.2,22,0,flat(E.roofLight));for(const[x,y,c]of[[-8,-4,leaf],[6,4,gold],[4,-10,leaf]])box(x,y,66.4,4,4,1.4,c);box(12,6,66,1.6,1.6,30,woodL);
    for(let i=0;i<8;i++)box(-16*(1-i/8.6)*1.6,36*(1-i/8.6),5+i*14.5,2.4,2.4,15,wood);box(0,0,119,5,5,5,linen);
    for(const[x,y]of[[34,30],[18,42]]){rd(x,y,5,8,4,tile);rd(x,y,9.2,6,0,gold)}
  },
  bunkBeds(){
    for(const[x,y]of[[-54,-28],[54,-28],[-54,28]])box(x,y,0,4,4,112,wood);
    for(const[z,c,d]of[[14,clay,gold],[64,ripe,linen]]){
      box(0,0,z,56,30,6,wood);box(0,0,z+6,52,27,6,linen);box(-38,0,z+12,11,20,6,white);box(12,0,z+12,40,28,4,c);box(12,28.2,z+2,40,.6,13,c);for(const x of[-10,12,34])box(x,28.9,z+2,3,.4,13,d);for(const x of[-10,12,34])box(x,0,z+16,3,28,.3,d);box(-27,0,z+12,3,28.4,4.6,linen)}
    box(54,28,0,4,4,112,wood);box(0,-28,100,54,3,5,wood);
    for(const x of[26,42])box(x,34,0,2,2,84,woodL);for(let i=0;i<6;i++)box(34,34,10+i*13,7,1.6,2.4,woodL);
    box(-26,46,0,13,8,12,wood);box(-26,46,12,14,9,3,gold);
  },
  sendTable(){
    for(const x of[-48,48])for(const y of[-20,20])box(x,y,0,4,4,30,wood);box(0,0,30,58,28,5,woodL);box(0,0,35,20,28.6,.8,clay);box(0,28.8,18,20,.6,17,clay);
    for(const[x,y,z]of[[-44,-12,35],[-28,-12,35],[-36,-12,43]])box(x,y,z,7,9,8,[E.goldShade,E.woodLight,E.goldDome]);
    box(-34,14,35,14,7,5,ripe);box(-34,14,40,4,4,5,linen);
    // water skin, bag of coins and packed bundles
    rd(2,-6,36,12,16,woodL);rd(2,-6,52,8,6,wood);box(2,-6,58,3,3,7,dark);box(2,6,40,1.4,1,14,gold);
    rd(6,16,36,6,8,linen);box(6,16,44,2.6,2.6,4,gold);
    box(38,-6,35,14,14,15,clay);box(38,-6,35,3,14.6,15.6,linen);box(38,-6,50.8,14.4,3,.4,linen);box(38,-6,51,4,4,5,gold);
    rd(38,18,35,8,4,gold);for(const[x,y,c]of[[34,16,red],[42,16,ripe],[38,21,red]])box(x,y,39,3.4,3.4,5,c);
    box(-26,42,0,16,9,14,ripe);box(-26,42,0,3,9.6,14.6,linen);box(16,44,0,13,8,11,gold);box(16,44,0,2.6,8.6,11.6,wood);
  },
  milestone(){
    rd(0,0,0,40,6,rock);rd(0,0,6,28,5,wall);box(0,0,11,18,13,84,rock);box(0,0,95,15,11,7,rock);box(0,0,102,9,8,5,rock);
    box(0,13.2,74,11,.5,14,flat(E.wallTop));for(const[x,z,h]of[[-5,76,10],[0,76,10],[5,76,10]])box(x,13.8,z,1.2,.4,h,flat(E.woodDark));
    for(let i=0;i<4;i++)box(i%2?-2:0,13.2,60-i*9,11-(i%2)*2,.5,3,flat(E.goldShade));
    box(-22,18,11,7,6,8,leaf);box(-22,18,19,4,4,4,red);box(22,14,11,6,6,6,leaf);box(22,14,17,4,4,4,gold);box(10,34,0,8,6,6,rock);
  },
  staffRack(){
    box(0,0,0,56,18,6,wood);for(const x of[-50,50])box(x,0,6,4.4,4.4,98,wood);box(0,0,98,58,5,7,woodL);box(0,0,40,48,4,5,wood);
    for(const[x,h,c]of[[-34,112,woodL],[-22,124,wood],[-10,108,gold]]){box(x,6,6,2,2,h,c);box(x,6,6+h,3.4,3.4,5,c==wood?gold:wood)}
    for(const x of[12,34])box(x,6,92,2,4,4,gold);
    box(12,8,50,8,3,42,clay);box(12,8,40,10,3.4,12,clay);box(12,11.6,44,10,.4,3,gold);box(12,11.2,56,1,.4,32,flat(E.roofDark));
    box(34,8,62,7,3,30,ripe);box(34,8,52,8,3.4,12,ripe);box(34,11.6,55,8,.4,3,linen);
    for(const x of[-34,-16]){box(x-3,26,0,3.4,8,2.4,dark);box(x+5,26,0,3.4,8,2.4,dark);box(x-3,28,2.4,3.4,2,3,clay);box(x+5,28,2.4,3.4,2,3,clay)}
    rd(24,30,0,15,3,gold);rd(24,30,3,8,7,gold);rd(24,30,3.2,8.4,2.4,clay);
  },
  hitchTrough(){
    for(const x of[-54,54])box(x,-22,0,4.4,4.4,56,wood);box(0,-22,46,60,4,6,woodL);for(const x of[-22,20]){box(x,-22,45,3,5,8,linen);box(x,-17,26,1,1,20,linen)}
    box(-14,6,0,40,16,22,rock);for(const x of[-42,-20,2])box(x,22.2,7,6,.5,6,stoneF);box(-14,6,22,42,18,4,wall);box(-14,6,26.2,37,13,0,water);for(const x of[-30,-6])box(x,8,26.4,8,1.4,.3,flat(E.foam));
    box(44,10,0,15,15,20,gold);for(const y of[2,18])box(44,y,0,15.6,1.4,20.6,wood);box(44,10,20,11,12,8,[E.goldShade,E.goldShade,E.goldDome]);
    rd(4,42,0,9,11,wood);rd(4,42,11.2,7,0,water);
  }
});
// ---------- batch 11 helpers ----------
const lawn=[E.leafShade,E.leafShade,E.bush],shine=flat(E.goldShine),pearl=flat(E.foam),night=[E.dome,E.domeShade,E.dome];
// Fruit tree with a rounded crown. c: fruit colour.
function fruitTree(x,y,z,s,c){
  box(x,y,z,4*s,4*s,24*s,wood);rd(x,y,z+22*s,21*s,13*s,leaf);rd(x,y,z+35*s,16*s,10*s,leaf);rd(x,y,z+45*s,9*s,6*s,leaf);
  for(const[i,k]of[[-6,26],[5,30]])box(x+i*s,y+21*s,z+k*s,2.6*s,.8,5*s,c);for(const[i,k]of[[-5,29],[5,25]])box(x+21*s,y+i*s,z+k*s,.8,2.6*s,5*s,c);box(x-3*s,y+16*s,z+38*s,2.4*s,.8,4.6*s,c);
}
function cloud(x,y,z,s,c=white){rd(x,y,z,26*s,9*s,c);rd(x-12*s,y+4*s,z+7*s,15*s,9*s,c);rd(x+8*s,y-2*s,z+8*s,18*s,12*s,c)}
function star(x,y,z,s,c=gold){[1,2.2,3.8,6,3.8,2.2,1].forEach((w,i)=>box(x,y,z+i*2.4*s,w*s,1.8*s,2.5*s,c));box(x,y+2*s,z+5*s,2.4*s,.4,7*s,pearl)}
// Eden: a raised garden round the tree of life.
function eden(n){
  rd(0,0,0,84,9,[E.goldShade,E.woodLight,E.goldShade]);rd(0,0,9,80,4,lawn);
  rd(-16,-16,13,52,13,rock);for(const x of[-28,-10])box(x,36.2,16,5,.5,4,stoneF);for(const y of[-26,-6])box(36.2,y,18,.5,5,4,stoneF);rd(-16,-16,26,49,4,lawn);
  if(n<2){for(const[x,y,z]of byDepth([[-16,-16,30],[-36,-6,30],[4,-30,30],[-50,40,13],[46,-44,13],[10,60,13],[62,8,13]])){box(x-3,y,z,2,2,6,leaf);box(x+3,y,z,2,2,9,leaf)}return}
  for(const[x,y,c]of byDepth([[-52,-20,gold],[-20,-52,clay],[-44,-40,ripe]])){box(x,y,30,3,3,5,leaf);box(x,y,35,4.4,4.4,4,c)}
  // back trees on the upper terrace
  if(n>4){fruitTree(-52,-28,30,.8,clay);fruitTree(-28,-52,30,.8,gold)}
  const s=[0,0,.42,.62,.86,1,1.2][n],X=-18,Y=-18,Z=30;
  box(X,Y,Z,11*s,11*s,5,wood);box(X,Y,Z+4,7*s,7*s,46*s,wood);box(X+7*s,Y+2*s,Z+26*s,9*s,3*s,6*s,wood);box(X-2*s,Y+9*s,Z+30*s,3*s,8*s,6*s,wood);
  rd(X,Y,Z+44*s,47*s,20*s,leaf);rd(X,Y,Z+64*s,40*s,17*s,leaf);rd(X,Y,Z+81*s,30*s,14*s,leaf);rd(X,Y,Z+95*s,18*s,10*s,leaf);
  if(n>2){const F=n>5?gold:n>3?clay:linen;for(const[i,k]of[[-14,48],[0,54],[13,47]]){box(X+i*s,Y+47*s,Z+k*s,3.6*s,1,7*s,F);box(X+47*s,Y-i*s,Z+(k+2)*s,1,3.6*s,7*s,F)}for(const[i,k]of[[-26,50],[26,52]])box(X+i*s,Y+36*s,Z+k*s,3.4*s,1,6.6*s,F);for(const[i,k]of[[-9,67],[8,70]]){box(X+i*s,Y+40*s,Z+k*s,3.4*s,1,6.6*s,F);box(X+40*s,Y-i*s,Z+k*s,1,3.4*s,6.6*s,F)}for(const i of[-6,7])box(X+i*s,Y+30*s,Z+85*s,3*s,1,6*s,F)}
  if(n>5)star(X,Y,Z+104*s,1.5);
  // the river springs up and runs out over both terraces
  for(let i=0;i<4;i++)box(6+i*5.4,6+i*5.4,30,5.6,5.6,.6,flat(E.water));box(25,25,13,6,6,17.6,water);box(28,32.2,15,1,.4,13,pearl);box(32.2,27,17,.4,1,11,pearl);
  for(let i=0;i<5;i++)box(33+i*7.4,33+i*7.4,13,8,8,.6,flat(E.water));for(let i=0;i<4;i++)box(36+i*8,33+i*8,13.8,3,1,.2,pearl);box(64,64,0,6,6,13.6,water);box(67,70.2,2,1,.4,10,pearl);box(70.2,66,3,.4,1,8,pearl);
  const T=[[-34,58,.92,clay,3],[60,-34,.92,gold,3],[-60,30,.8,ripe,4],[30,-62,.8,clay,4],[4,70,.72,gold,5],[72,6,.72,ripe,5]];
  for(const[x,y,q,c,m]of byDepth(T))if(n>=m)fruitTree(x,y,13,q,c);
  const W=[[-14,62,red],[20,60,ripe],[62,20,red],[56,-10,gold],[-48,50,gold],[48,-48,ripe],[30,70,gold],[70,30,ripe],[44,66,red],[66,46,gold]];
  for(const[x,y,c]of byDepth(W).slice(0,n*2-1)){box(x,y,13,2.6,2.6,4,leaf);box(x,y,17,3.8,3.8,3.6,c)}
}
function palmAt(x,y,z,s){for(let i=0;i<7;i++)box(x,y,z+i*11*s,(6-i*.35)*s,(6-i*.35)*s,11*s,i%2?wood:woodL);const h=z+77*s;for(const[i,j]of[[-1,0],[0,-1]])box(x+i*18*s,y+j*18*s,h,i?16*s:6*s,j?16*s:6*s,6*s,leaf);box(x,y,h,9*s,9*s,11*s,leaf);for(const[i,j]of[[1,0],[0,1]]){box(x+i*18*s,y+j*18*s,h,i?14*s:6*s,j?14*s:6*s,6*s,leaf);box(x+i*32*s,y+j*32*s,h-9*s,5*s,5*s,11*s,leaf)}}
// The holy city, in ten steps.
function pearlGate(p,s){s?(box(59,p,34,1,10,32,gold),box(60,p,34,1,7,26,pearl),box(60,p,60,1,4.6,4,pearl),box(61,p,34,.6,4,20,shine)):(box(p,59,34,10,1,32,gold),box(p,60,34,7,1,26,pearl),box(p,60,60,4.6,1,4,pearl),box(p,61,34,4,.6,20,shine))}
function holy(n){
  if(n<2){rd(0,0,0,80,10,rock);rd(-3,-3,10,64,10,wall);rd(-6,-6,20,46,10,linen);cloud(-18,-10,30,1.1);cloud(22,-16,30,.8);cloud(-8,18,30,.8);star(0,0,62,3.2);return}
  box(0,0,0,63.5,63.5,4,rock);
  [[E.water,E.sea,E.waterShine],ripe,leaf,gold,clay,[E.dome,E.domeShade,E.domeShine],[E.waterShine,E.water,E.foam],red].slice(0,n<3?4:8).forEach((c,i)=>{const a=62.6-i*.4;box(0,0,4+i*3.75,a,a,3.8,c);if(i%2)for(const k of[-48,-16,16,48]){box(k,a,4.6+i*3.75,3,.4,2.6,pearl);box(a,k,4.6+i*3.75,.4,3,2.6,flat(E.waterShine))}});
  const F=n<3?19:34;box(0,0,F,58,58,.4,shine);
  const H=n<4?0:n<5?22:44;
  if(n<4){for(let i=0;i<5;i++)for(let j=0;j<5;j++)if((i+j)%2)box(-46+i*23,-46+j*23,F+.4,9,9,.4,flat(E.goldDome));return}
  box(0,-54,34,58,5,H,linen);box(-54,0,34,5,58,H,linen);if(n>4){box(0,-54,34+H,59,6,5,gold);box(-54,0,34+H,6,59,5,gold)}
  if(n>6){
    const C=[E.goldDome,E.goldShade,E.goldShine];
    const tower=(x,y,a,h,t)=>{box(x,y,34,a,a,h,C);for(let z=44;z<30+h-8;z+=20){win(x-a*.45,y+a,z,2.4,9,shine);win(x+a*.45,y+a,z,2.4,9,shine);winR(x+a,y,z,2.6,9,pearl)}box(x,y,34+h,a+2,a+2,4,linen);t?(roundTop(x,y,38+h,a*.95,t),box(x,y,38+h+a*1.35,1.6,1.6,8,shine)):0};
    for(const q of byDepth([[-38,-38,11,92,ripe],[-10,-42,11,72,gold],[-42,-10,11,72,gold],[20,-40,10,60,ripe],[-40,20,10,60,ripe],[42,-38,8,48,gold],[-38,42,8,48,gold]]))tower(...q);
    if(n>7){
    box(-6,-6,34,22,22,84,linen);for(const z of[46,72,96])for(const o of[-12,0,12]){win(-6+o,16,z,3,13,shine);winR(16,-6+o,z,3,13,flat(E.goldDome))}box(-6,-6,118,25,25,5,gold);
    if(n<9){}else if(n<10){box(-6,-6,123,16,16,22,C);box(-6,-6,145,18,18,4,linen);roundTop(-6,-6,149,16,gold);star(-6,-6,170,1.5)}
    else{box(-6,-6,123,20,20,3,lawn);box(-6,-6,126,5,5,24,wood);rd(-6,-6,148,34,14,leaf);rd(-6,-6,162,29,12,leaf);rd(-6,-6,174,20,10,leaf);rd(-6,-6,184,11,7,leaf);const f=[red,gold,ripe];[[-10,151],[2,155],[12,150]].forEach(([o,z],i)=>{box(-6+o,28,z,2.8,1,6,f[i]);box(28,-6-o,z+1,1,2.8,6,f[2-i])});[[-7,165],[6,167]].forEach(([o,z],i)=>{box(-6+o,23,z,2.6,1,5.4,f[i+1]);box(23,-6-o,z,1,2.6,5.4,f[i])});star(-6,-6,191,2.2);
      box(17,-6,38,.8,3.4,80,flat(E.water));box(18,-6,40,.4,1,74,pearl)}
    }
    if(n>8)for(const q of byDepth([[40,-14,8,34,0],[-14,42,8,34,0],[36,18,8,26,ripe],[16,38,8,26,ripe],[40,42,7,20,gold]]))tower(...q);
    if(n>9)box(38,-1,34.6,22,4,.4,flat(E.water));
  }
  box(0,54,34,58,5,H,linen);box(54,0,34,5,58,H,linen);
  if(n>4){box(0,54,34+H,59,6,5,gold);box(54,0,34+H,6,59,5,gold)}
  if(n<6){for(const k of[-36,0,36]){box(k,59,34,7,.6,H,gold);box(59,k,34,.6,7,H,gold)}return}
  for(const k of[-36,0,36]){pearlGate(k,0);pearlGate(k,1)}
  for(const[x,y]of[[54,-54],[-54,54],[54,54]]){box(x,y,34,8,8,H+14,linen);box(x,y,48+H,9.5,9.5,4,gold);if(n>6){roundTop(x,y,52+H,8,x==y?ripe:gold)}}
  if(n>9){box(62.5,0,33,2,4.6,2,water);box(63.4,0,0,2,4.6,34,water);box(65.6,1,2,.4,1.2,30,pearl)}
}
// A round bed of flowers. on: in bloom.
function bloomBed(on,A,B){
  rd(0,0,0,66,4,lawn);rd(0,0,4,56,3,soil);
  for(let j=0;j<5;j++)for(let i=0;i<5;i++){const x=-40+i*20+(j%2)*4,y=-40+j*20;if(Math.abs(x)+Math.abs(y)>66)continue;const h=on?12+((i*2+j)%3)*6:7;box(x,y,7,3,3,h,leaf);if(on){const c=(i+j)%2?A:B;box(x,y,7+h,8,8,6,c);box(x,y,13+h,3.4,3.4,2.4,c==gold?linen:gold)}else box(x,y,14,3.6,3.6,3.6,(i+j)%2?A:B)}
}
function lifeTreeTop(x,y,z,s,F){
  box(x,y,z,9*s,9*s,5,wood);box(x,y,z+4,6*s,6*s,40*s,wood);rd(x,y,z+36*s,44*s,17*s,leaf);rd(x,y,z+53*s,38*s,15*s,leaf);rd(x,y,z+68*s,28*s,12*s,leaf);rd(x,y,z+80*s,16*s,8*s,leaf);
  [[-14,40],[0,45],[13,39]].forEach(([i,k],n)=>{box(x+i*s,y+44*s,z+k*s,3.8*s,1,7*s,F[n%F.length]);box(x+44*s,y-i*s,z+(k+2)*s,1,3.8*s,7*s,F[(n+1)%F.length])});
  [[-24,41],[24,42]].forEach(([i,k],n)=>{box(x+i*s,y+34*s,z+k*s,3.6*s,1,6.6*s,F[(n+2)%F.length]);box(x+34*s,y-i*s,z+k*s,1,3.6*s,6.6*s,F[(n+3)%F.length])});
  [[-9,56],[9,58]].forEach(([i,k],n)=>{box(x+i*s,y+38*s,z+k*s,3.4*s,1,6.6*s,F[(n+1)%F.length]);box(x+38*s,y-i*s,z+k*s,1,3.4*s,6.6*s,F[(n+2)%F.length])});
}
function lamps7(n){
  rd(0,0,0,80,5,rock);rd(0,0,5,72,3,ripe);const L=[];for(let i=0;i<7;i++){const t=(i/6*200-55)*Math.PI/180;L.push([Math.cos(t)*48,Math.sin(t)*48,i])}
  for(const[x,y,i]of byDepth(L)){box(x,y,8,9,9,4,gold);box(x,y,12,5,5,4,gold);box(x,y,16,2.2,2.2,54,gold);box(x,y,38,4.4,4.4,5,gold);box(x,y,68,8,8,5,gold);if(i<n)flame(x,y,72,1.05)}
}
Object.assign(S,{
  // --- new: Genesis ---
  eden1(){eden(1)},eden2(){eden(2)},eden3(){eden(3)},eden4(){eden(4)},eden5(){eden(5)},eden6(){eden(6)},
  edenLawn(){box(0,0,0,63,63,1.4,lawn);for(const[x,y,a,b]of[[-40,40,14,9],[42,-38,12,10],[46,20,9,12],[14,48,13,8],[50,50,8,8],[-50,6,8,12],[8,-50,12,8]])box(x,y,1.5,a,b,0,flat(E.leaf))},
  edenStream(){const P=[[-56,-56],[-46,-46],[-36,-36],[-26,-26],[-16,-16],[-6,-6],[4,3],[14,11],[24,20]];for(const[x,y]of P)rd(x,y,0,12,1,flat(E.goldShade));for(const[x,y]of P)rd(x,y,1.2,9.4,.3,flat(E.water));P.forEach(([x,y],i)=>{if(i%2)box(x,y,1.7,4,.9,.2,pearl)})},
  youngTree(){box(0,0,0,7,7,46,wood);rd(0,0,40,34,20,leaf);rd(0,0,60,26,16,leaf);rd(0,0,76,15,10,leaf);for(const[x,z]of[[-8,46],[7,51]]){box(x,34,z,2.6,.8,5,linen);box(34,-x,z,.8,2.6,5,linen)}},
  knowledgeTree(){rd(0,0,0,62,4,lawn);for(const[x,y,a,b]of[[17,2,11,5],[2,17,5,11],[-15,4,10,5],[4,-15,5,10]])box(x,y,4,a,b,5,wood);lifeTreeTop(0,0,4,1.42,[clay,ripe]);for(const[x,y,c]of[[-34,34,ripe],[34,-30,ripe],[40,16,gold],[10,44,gold]]){box(x,y,4,2.6,2.6,5,leaf);box(x,y,9,4,4,4,c)}},
  bedBuds(){bloomBed(0,young,linen)},bedRose(){bloomBed(1,red,clay)},bedGold(){bloomBed(1,gold,linen)},bedPurple(){bloomBed(1,ripe,linen)},
  edenDeer(){deer(-14,-22,0);const b=(i,j,z,a,c,h,f)=>box(24+i,34+j,z,a,c,h,f);for(const i of[-12,11])for(const j of[-5,5])b(i,j,0,2.2,2.2,22,dark);b(0,0,21,17,8,16,wood);b(-3,8,23,11,.4,5,linen);b(15,0,33,4.4,4.4,18,wood);b(20,0,48,8,5,9,wood);b(27,0,48,2,4,5,dark);for(const j of[-6,6])b(14,j,54,2,3,4,wood)},
  gentleLion(){
    const c=[E.goldDome,E.goldShade,E.goldShine];rd(0,0,0,70,3,lawn);
    box(-46,-2,3,14,3,5,c);box(-58,-2,3,4,4.6,7,dark);box(-16,-8,3,34,16,26,c);box(-30,10,3,13,6,10,c);
    box(20,-8,6,9,21,42,wood);box(28,-8,3,6,18,50,dark);box(22,-8,48,7,14,6,wood);for(const y of[-23,7])box(31,y,44,3,4,8,c);
    box(37,-8,14,7,13,28,c);box(47,-8,14,5,8,12,linen);box(52.2,-8,21,.6,4,4,hole);for(const y of[-15,-1])box(44.2,y,30,.6,2.4,5,hole);for(const y of[-20,6])box(42,y,3,14,5,7,c);
    lamb(-8,36,1.1);box(26,40,3,2.6,2.6,5,leaf);box(26,40,8,4,4,4,red)
  },
  edenElephant(){
    const c=[E.stone,E.stoneShade,E.wallTop],k=flat(E.goldShade);
    for(const x of[-36,10])for(const y of[-15,15]){box(x,y,0,9,8,34,c);box(x+9.1,y,0,.4,6,4,k)}
    box(-53,0,40,2,2.4,24,c);box(-12,0,30,40,24,44,c);box(-12,0,74,32,18,7,c);
    box(24,-22,44,5,6,34,c);box(38,0,48,18,18,36,c);box(38,0,84,13,13,5,c);box(24,23,42,12,4,38,c);box(24,27.2,46,8,.5,28,peach);
    box(60,0,46,6,6,24,c);box(62,0,16,5,5,32,c);box(69,0,12,8,5,7,c);for(const y of[-10,10])box(62,y,44,8,2.4,4,linen);box(48,18.4,66,2.4,.5,5,hole);
    box(76,0,16,3,3,9,leaf)
  },
  edenGiraffe(){
    const c=[E.goldDome,E.goldShade,E.goldShine];
    for(const x of[-26,14])for(const y of[-9,9]){box(x,y,0,4.4,4.4,5,dark);box(x,y,5,3.6,3.6,62,c)}
    box(-36,0,52,1.8,1.8,28,dark);box(-6,0,64,29,14,28,c);for(const[x,z]of[[-26,70],[-12,80],[4,69],[14,82],[-4,86]])box(x,14.2,z,5,.5,6,wood);
    [[18,88],[21,104],[24,120],[27,136],[30,152],[33,168]].forEach(([x,z],i)=>{box(x-8,0,z+2,2.4,2.6,15,wood);box(x,0,z,7.4,7,17,c);box(x+(i%2?2:-2),7.2,z+5,3,.5,6,wood)});
    box(42,0,182,15,8,14,c);box(59,0,182,4,6.6,9,linen);for(const y of[-4,4]){box(34,y,196,1.6,1.6,9,c);box(34,y,205,2.4,2.4,4,dark)}for(const y of[-10,10])box(31,y,190,3,4,4,c);box(46,8.4,189,2,.5,4,hole)
  },
  edenDoves(){rd(0,0,0,46,4,lawn);box(-6,-6,4,20,16,14,rock);box(8,10,4,13,11,8,wall);dove(-8,-6,18,1.6);dove(14,12,12,1.4);dove(-24,30,4,1.3)},
  edenDucks(){rd(0,0,0,74,3,lawn);rd(0,0,3.2,64,0,flat(E.waterShine));rd(0,0,3.5,56,0,flat(E.water));
    for(const[x,y,q,c]of[[-16,-18,1.2,white],[16,4,1.2,white],[-20,28,.8,gold]]){const b=(i,j,z,a,d,h,f)=>box(x+i*q,y+j*q,4+z*q,a*q,d*q,h*q,f);b(0,0,0,15,9,10,c);b(-15,0,6,4,5,7,c);b(12,0,10,4.4,4.4,18,c);b(15,0,26,7,5.4,8,c);b(23.4,0,27,3,3,3,clay);b(17,5.6,30,1.2,.3,2,hole)}
    for(const[x,y]of[[34,-28],[36,34]]){rd(x,y,4,10,1,leaf);box(x,y,5,4,4,4,red);box(x,y,9,2,2,2,gold)}
    for(const[x,y,h]of[[-52,-6,34],[-48,6,26],[6,-52,30]]){box(x,y,3,1.8,1.8,h,leaf);box(x,y,3+h,2.6,2.6,9,wood)}},
  edenButterflies(){for(const[x,y,z,c]of[[-34,0,66,ripe],[0,-14,104,clay],[30,10,76,gold],[4,30,44,linen]]){box(x-8,y,z+2,6,1.2,11,c);box(x-6,y,z-5,4,1.2,7,c);box(x,y,z-5,1.6,1.8,19,dark);box(x+8,y,z+2,6,1.2,11,c);box(x+6,y,z-5,4,1.2,7,c)}for(const[x,y,c]of[[-26,14,red],[6,34,ripe],[24,-8,gold]]){box(x,y,0,2.6,2.6,16,leaf);box(x,y,16,6,6,6,c)}},
  fourRivers(){
    const P=[[-56,-56],[-46,-46],[-36,-36]],A=[[-24,-38],[-10,-42],[4,-46],[17,-48],[29,-50],[41,-52],[50,-53]],B=[[-24,-22],[-10,-14],[6,-10],[20,-2],[34,4],[48,6],[62,4]],C=[[-22,-10],[-14,4],[-10,18],[-2,32],[4,46],[6,62]],D=[[-38,-24],[-42,-10],[-46,4],[-48,17],[-50,29],[-52,41],[-53,50]];
    const L=[...P,...A,...B,...C,...D];
    for(const[x,y]of L)rd(x,y,0,12,1,flat(E.goldShade));for(const[x,y]of L)rd(x,y,1.2,9.4,.3,flat(E.water));L.forEach(([x,y],i)=>{if(i%2)box(x,y,1.7,4,.9,.2,pearl)});
  },
  // --- new: Jude ---
  keepersTower(){
    rd(0,0,0,84,8,rock);rd(-4,-4,8,74,9,wall);rd(-8,-8,17,60,8,rock);
    const o=-10;let z=25;[[42,44],[38,44],[34,42]].forEach(([r,h],i)=>{rd(o,o,z,r,h,i%2?wall:linen);for(let k=0;k<4;k++)for(const q of[-.28,.05,.3])if((k+(q>0?1:0))%2)box(o+q*r,o+r,z+3+k*10,4,.4,5,stoneF),box(o+r,o+q*r,z+5+k*10,.4,4,5,flat(E.clothShade));rd(o,o,z+h-3,r+3,4,clay);z+=h});
    box(o,33,25,10,1.4,34,rock);win(o,34.6,25,7,28,wood);win(o,34.8,53,5,4,wood);box(o+4,35.6,37,1,.5,3,gold);
    for(const[r,k]of[[38,84],[34,126]]){box(o,o+r+.4,k,5.6,.8,16,wood);win(o,o+r+1.2,k+2,4,12,shine);box(o+r+.4,o,k,.8,5.6,16,dark);winR(o+r+1.2,o,k+2,4,12,lit)}
    // gallery with a guard rail all the way round
    rd(o,o,z,48,5,woodL);for(const[x,y]of[[-46,-18],[-18,-46]])box(o+x,o+y,z+5,1.6,1.6,14,wood);
    rd(o,o,z+5,22,5,rock);rd(o,o,z+10,17,30,lit);for(const k of[-7,0,7]){box(o+k,o+17,z+12,1,1,26,wood);box(o+17,o+k,z+12,1,1,26,dark)}box(o,o+17.6,z+15,5,.4,20,pearl);box(o+17.6,o,z+15,.4,5,20,shine);
    rd(o,o,z+40,24,4,gold);rd(o,o,z+44,20,8,clay);rd(o,o,z+52,14,7,clay);rd(o,o,z+59,7,6,clay);star(o,o,z+65,1.3);
    for(const k of[-18,-6,6,18]){box(o+k,o+46,z+5,1.6,1.6,14,wood);box(o+46,o+k,z+5,1.6,1.6,14,dark)}box(o-32,o+34,z+5,1.6,1.6,14,wood);box(o+34,o-32,z+5,1.6,1.6,14,dark);box(o+32,o+34,z+5,1.6,1.6,14,wood);
    box(o,o+46,z+18,20,1.8,2.6,woodL);box(o+46,o,z+18,1.8,20,2.6,wood);box(o+26,o+35,z+18,9,1.8,2.6,woodL);box(o+35,o+26,z+18,1.8,9,2.6,wood);box(o-26,o+35,z+18,9,1.8,2.6,woodL);box(o+35,o-26,z+18,1.8,9,2.6,wood);
    // railed steps to the door
    for(let i=0;i<4;i++)box(o,57+i*7,0,13,3.8,23-i*4.6,i%2?wall:linen);for(const x of[-16,16])for(let i=0;i<4;i++){box(o+x,57+i*7,0,1.6,1.6,38-i*4.6,wood);box(o+x,57+i*7,37-i*4.6,1.8,4,2.6,woodL)}
    for(const[x,y,c]of[[44,38,red],[58,20,gold],[-52,46,ripe],[-40,58,red],[30,54,gold]]){box(x,y,8,4,4,6,leaf);box(x,y,14,5,5,4,c)}
  },
  wildWaves(){
    rd(0,0,0,84,1.4,flat(E.goldShade));rd(0,0,1.6,82,1.4,flat(E.water));rd(4,4,3.2,60,.3,flat(E.sea));
    for(const[x,y,l]of[[-50,-20,14],[-20,-48,12],[-26,4,16],[14,-22,14],[46,-30,12],[-46,40,10],[-2,34,16],[36,12,14],[14,62,12],[58,34,8]]){box(x,y,3.5,l,3,2.4,flat(E.waterShine));box(x+3,y+1,5.9,l*.7,1.8,1.6,pearl)}
  },
  wanderStars(){rd(0,0,0,48,6,rock);rd(0,0,6,34,6,night);box(0,0,12,4,4,70,wood);box(0,0,60,34,3,4,wood);box(-20,0,84,16,3,4,wood);for(const[x,z,l,s]of[[-32,34,26,1.5],[-8,20,40,1.2],[20,36,24,1.7],[34,14,46,1]]){box(x,0,z+15*s,.8,.8,l+4,linen);star(x,0,z,s)}star(-34,0,68,1);star(0,0,86,2.4);for(const[x,y]of[[-20,28],[24,20]])star(x,y,12,.7,ripe)},
  dryCloud(){rd(0,0,0,56,5,[E.goldShade,E.goldShade,E.wallTop]);for(const[x,y,a,b]of[[-10,10,18,1],[6,-8,1,18],[20,22,14,1],[-24,-14,1,12]])box(x,y,5.2,a,b,.2,flat(E.woodDark));box(-20,24,5,14,8,5,wood);box(-20,24,10,11,5.6,.2,hole);cloud(0,0,86,1.75,[E.cloth,E.clothShade,E.foam]);for(const[x,z]of[[-32,64],[-8,56],[18,62]])box(x,8,z,1.2,1.2,8,flat(E.clothShade))},
  bareTrees(){rd(0,0,0,66,5,soil);const t=(x,y,s)=>{const b=(i,z,a,h,c=dark)=>box(x+i*s,y,5+z*s,a*s,3.6*s,h*s,c);box(x,y,5,9*s,9*s,5*s,dark);
    for(const[i,z]of[[-9,46],[-15,54],[-21,62],[-27,70]])b(i,z,4,9);b(-31,78,2.4,18);b(-20,70,2.2,20);b(0,0,6,64);b(0,64,4.4,26);b(-3,90,2.6,20);for(const[i,z]of[[7,52],[13,60],[19,68]])b(i,z,4,9);b(23,76,2.6,20);b(12,68,2.2,16);b(6,84,2.4,16)};
    t(-20,-22,1.05);t(24,22,.8);for(const[x,y,c]of[[-34,28,clay],[-10,40,gold],[38,-20,clay],[2,2,gold],[52,6,clay],[-50,4,gold]])box(x,y,5,4,3,1.4,c)},
  fireRescue(){
    rd(0,0,0,68,5,rock);rd(-20,-20,5,34,5,dark);for(const[x,y]of[[-30,-14],[-12,-30],[-16,-12]])box(x,y,10,13,4,6,wood);flame(-28,-28,12,2);flame(-6,-26,12,1.5);flame(-26,-4,12,1.5);flame(-14,-14,14,2.5);
    for(const x of[14,34])box(x,34,5,2.4,2.4,86,woodL);for(let i=0;i<7;i++)box(24,34,14+i*11,9,1.8,3,wood);
    for(const[x,y]of[[-34,40],[-14,50]]){rd(x,y,5,9,14,wood);rd(x,y,12,9.6,3,iron);rd(x,y,19.2,7,0,water)}box(50,-10,5,3,3,60,wood);box(50,8,54,2,18,3,wood);box(50,18,14,3,9,40,ripe);box(50,18,20,3.4,9.4,4,gold)},
  gloryDoor(){
    rd(0,0,0,74,5,rock);for(let i=0;i<6;i++)box(-16,42-i*9,5,26,5,6+i*7,i%2?linen:wall);
    for(const x of[-44,12])for(let i=0;i<6;i++)if(i%2==0)box(x,42-i*9,5,2,2,26+i*7,gold);
    box(-16,-24,5,32,16,42,wall);for(const x of[-40,8]){box(x,-12,47,6,6,70,white);box(x,-12,117,8,8,5,gold)}box(-16,-14,47,18,2,66,shine);box(-16,-11.8,47,11,.6,56,pearl);box(-16,-12,117,34,8,7,gold);box(-16,-12,124,26,6,6,white);star(-16,-12,132,2.4);for(const[x,z]of[[-52,112],[24,104]])star(x,-12,z,1);
    for(const[x,y,c]of[[36,20,red],[44,2,gold],[30,38,ripe],[-54,34,gold]])plant(x,y,5,c)},
  faithShields(){box(0,0,0,58,20,6,wood);for(const x of[-52,52])box(x,-6,6,4,4,76,wood);for(const z of[28,70])box(0,-6,z,54,3,5,woodL);for(const[x,c,d]of[[-30,ripe,gold],[4,clay,linen],[36,gold,red]]){[[6,8],[11,8],[14,24],[11,8],[6,6]].reduce((z,[w,h])=>(box(x,2,z,w,3,h,c),z+h),18);box(x,5.6,24,2,.6,38,d);box(x,5.6,42,9,.6,4,d);box(x,6.4,40,3,1,8,shine)}box(-20,32,0,22,7,3,clay);roll(-20,32,3,16,ripe)},
  watchBell(){rd(0,0,0,50,6,rock);for(const x of[-32,32])box(x,0,6,4.6,4.6,92,wood);roofC(0,0,98,44,20,20,clay,E.goldDome);box(0,0,88,30,3,5,woodL);box(0,0,82,2,2,8,iron);[[8,6],[11,8],[13,12],[17,5]].reduce((z,[r,h])=>(rd(0,0,z-h,r,h,bronze),z-h),82);box(0,0,44,3,3,8,iron);box(0,0,26,.8,.8,20,linen);box(-18,30,6,16,7,8,wood);box(-18,30,14,18,8,3,ripe)},
  // --- new: Revelation ---
  holyCity1(){holy(1)},holyCity2(){holy(2)},holyCity3(){holy(3)},holyCity4(){holy(4)},holyCity5(){holy(5)},holyCity6(){holy(6)},holyCity7(){holy(7)},holyCity8(){holy(8)},holyCity9(){holy(9)},holyCity10(){holy(10)},
  sevenLamps1(){lamps7(4)},sevenLamps2(){lamps7(7)},
  lifeTree(){rd(0,0,0,54,3,lawn);lifeTreeTop(0,0,3,1.35,[red,gold,ripe,clay])},
  goldStreet(){const P=[[-60,-66],[-48,-64],[-36,-60],[-26,-52],[-16,-42],[-6,-32],[4,-22],[14,-10],[22,2],[28,16],[34,30],[42,42],[52,52],[62,60]];for(const[x,y]of P)rd(x,y,0,24,1.2,gold);for(const[x,y]of P)rd(x,y,1.4,15,.4,shine);P.forEach(([x,y],i)=>{if(i%2)rd(x,y,2,7,.3,flat(E.goldDome))})},
  patmosSea(){rd(0,0,0,84,1.4,flat(E.goldShine));rd(0,0,1.6,80,1.2,flat(E.water));for(const[x,y,l]of[[-52,-18,12],[-14,-54,12],[34,-44,12],[60,-8,9],[-58,30,9],[-30,56,12],[20,62,12],[56,34,10],[4,-28,10],[40,14,9]])box(x,y,3,l,1.4,.3,pearl)},
  patmos(){
    rd(0,0,0,76,3,flat(E.waterShine));rd(0,0,3,70,10,rock);rd(-8,-8,13,54,22,wall);rd(-14,-14,35,42,20,rock);rd(-20,-20,55,26,12,wall);rd(-20,-20,67,18,4,lawn);
    box(-10,46,13,17,1,34,stoneF);box(-10,47,13,14,1,28,hole);box(-10,47,41,9,1,5,hole);flame(-18,42,13,.8);
    box(24,48,13,3,3,13,wood);box(6,54,13,3,3,13,wood);box(15,51,26,15,9,3,woodL);box(15,51,29,11,6,.8,linen);box(15,51,29.9,7,.8,.2,dark);box(26,48,29,1,1,11,white);
    palmAt(54,-22,13,.62);for(const[x,y]of[[50,24],[-50,30]])box(x,y,13,7,6,8,leaf)},
  riverOfLife(){
    const P=[[-60,-66],[-48,-64],[-36,-60],[-26,-52],[-16,-42],[-6,-32],[4,-22],[14,-10],[22,2],[28,16],[34,30],[42,42],[52,52],[62,60]];
    for(const[x,y]of P)rd(x,y,0,24,1.2,gold);for(const[x,y]of P)rd(x,y,1.4,15,.4,flat(E.water));P.forEach(([x,y],i)=>{if(i%2)box(x-3,y+2,2,6,1.2,.3,pearl);else box(x+4,y-3,2,3,.8,.3,flat(E.waterShine))});
    P.forEach(([x,y],i)=>{if(i%3==1){box(x-14,y+14,1.4,2.6,2.6,1,shine);box(x+14,y-14,1.4,2.6,2.6,1,shine)}})}
});
// ---------- batch 12 helpers ----------
const ash=[E.clothShade,E.stoneShade,E.cloth],sandy=[E.goldShade,E.goldShade,E.wallTop],blue=[E.water,E.sea,E.waterShine],granite=[E.clayL,E.clayR,E.clayT],terra=[E.roofLight,E.roofDark,E.clayT];
// Blocky hill made of square columns. hf(i,j): height, cf(k,i,j): colour of layer k. Only the visible part of each column is drawn.
function vox(x,y,z,N,c,L,hf,cf){
  const h=[];for(let i=0;i<=N;i++){h[i]=[];for(let j=0;j<=N;j++)h[i][j]=i<N&&j<N?Math.max(0,hf(i,j)):0}
  const o=(N-1)*c;
  for(let s=0;s<2*N-1;s++)for(let i=0;i<N;i++){const j=s-i;if(j<0||j>=N||!h[i][j])continue;const lo=Math.min(h[i+1][j],h[i][j+1],h[i][j]-1);
    for(let k=Math.floor(lo/L);k*L<h[i][j];k++)box(x-o+i*2*c,y-o+j*2*c,z+k*L,c,c,Math.min(L,h[i][j]-k*L),cf(k,i,j,(k+1)*L>=h[i][j]))}
}
function sinai(n){
  rd(0,0,0,84,6,sandy);
  const g=[0,.14,.26,.38,.5,.62,.74,.87,1,1,1][n],N=9;
  const bump=(i,j)=>((i*7+j*11+i*j*3)%5)*5;
  vox(-6,-6,6,N,8,13,(i,j)=>{const a=i-3.4,b=j-3.4,d=Math.sqrt(a*a+b*b)/5.2;if(d>1.02)return 0;const peak=Math.pow(1-d*.93,1.15)*176+bump(i,j);return Math.max(7,Math.round(peak*g/6.5)*6.5)},
    (k,i,j,top)=>{const path=(i==j&&i>4)||(i==j+1&&i>4&&i<8);return path&&top?[E.stone,E.stoneShade,E.foam]:k%4==3?rock:(k+i+j)%7==0?terra:granite});
  if(n>7){const q=n>9?1.12:n>8?1:.8;cloud(-44,16,104,q);if(n>8)cloud(18,-46,112,q);if(n>9){cloud(18,26,78,.86)}}
  if(n>9){const z=172;flame(-22,-22,z,2.3);flame(-36,-14,z-14,1.3);flame(-12,-34,z-12,1.3)}
}
// The sea. on: opened, with a dry path through the middle.
function redSea(on){
  if(!on){rd(0,0,0,84,3,flat(E.goldShine));rd(0,0,3.1,79,6,water);for(const[x,y,l]of[[-50,-22,12],[-14,-50,11],[24,-36,12],[-52,26,10],[-20,10,14],[18,4,12],[-10,54,12],[34,38,12],[60,-6,9]]){box(x,y,9.2,l,1.4,.3,pearl)}return}
  rd(0,0,0,84,3,flat(E.goldShine));
  for(let i=0;i<8;i++){const y=-70+i*20,w=[24,37,46,50,50,46,39,24][i]*.55;const x=-22-w;box(x,y,3,w,10,30+(i%2)*5,blue);box(-25,y,33+(i%2)*5,4,10,6,white);box(-34-(i%3)*9,y+2,33.1+(i%2)*5,7,1.4,.3,pearl)}
  for(let i=0;i<8;i++)box(0,-70+i*20,3,20,10,.8,i%2?[E.stoneShade,E.stoneShade,E.goldShine]:flat(E.wallTop));for(const[x,y]of[[-8,-46],[7,-14],[-6,22],[9,52]])box(x,y,3.9,4,3,2,rock);
  for(let i=0;i<8;i++){const y=-70+i*20,w=[24,37,43,43,41,36,28,19][i]*.55;const x=22+w;box(x,y,3,w,10,9+(i%2)*3,blue);box(24,y,12+(i%2)*3,4,10,4,white);box(38+(i%3)*9,y+2,12.1+(i%2)*3,7,1.4,.3,pearl)}
}
// Tent with its ridge along x and the opening on the right-hand end.
function campTent(x,y,z,a,b,h,c,s){
  box(x,y,z,a,b,5,c);box(x,y,z+5,a,b,1,[c[0],c[1],c[0]],h);
  for(let i=1;i<4;i++){const t=i/4;box(x,y+b*(1-t)+.4,z+6+h*t-1,a,.7,2.4,s)}
  for(let i=0;i<5;i++){const t=i/5;box(x+a+.4,y,z+h*.13*i,.6,b*.42*(1-t),h*.14,hole)}
  box(x+a,y,z+h+4,1.6,1.6,7,wood);box(x-a,y,z+h+4,1.6,1.6,7,wood);
}
function acacia(n){
  if(n<2){box(0,0,0,5,5,44,wood);box(8,0,30,7,2.4,4,wood);rd(0,0,44,26,9,young);rd(-2,-2,53,16,7,young);return}
  box(0,0,0,8,8,34,wood);for(const[i,j]of[[-1,0],[0,-1]])for(let k=0;k<4;k++)box(i*(8+k*7),j*(8+k*7),34+k*9,6,6,11,wood);box(0,0,34,6,6,52,wood);for(const[i,j]of[[1,0],[0,1]])for(let k=0;k<4;k++)box(i*(8+k*7),j*(8+k*7),34+k*9,6,6,11,wood);
  rd(0,0,74,60,11,leaf);rd(-3,-3,85,48,10,leaf);rd(-6,-6,95,26,8,leaf);
}
function tablets(on,broken){
  vox(0,0,0,5,11,8,(i,j)=>{const d=Math.hypot(i-2,j-2);return d>2.5?0:d>1.5?10:22},(k,i,j)=>(k+i+j)%3?rock:wall);
  if(broken){for(const[x,y,z,a,h]of[[-20,2,22,11,20],[14,2,22,11,13],[-32,34,10,10,5],[4,40,10,9,5],[34,22,10,8,6],[24,38,8,5,4]])box(x,y,z,a,y>10?7:4,h,rock);for(const[x,z]of[[-20,34],[-20,27],[14,28]])box(x,6.2,z,7,.5,2.6,flat(E.window));return}
  for(const x of[-15,15]){const c=on?[E.wallTop,E.stone,E.foam]:rock;box(x,2,22,12.4,4,44,c);box(x,2,66,9,4,6,c);box(x,2,72,5,4,4,c);for(let i=0;i<5;i++)box(x,6.2,58-i*8,8-(i%2)*2,.5,2.6,on?flat(E.goldShade):flat(E.window))}
  if(on){star(0,0,82,1.6);star(-34,0,64,.8);star(34,0,60,.8)}
}
function gifts(n){
  box(0,0,0,50,40,2,ripe);box(0,0,2,45,35,.5,linen);
  box(-20,-16,2.6,15,11,16,wood);box(-20,-16,18.6,13,9,4,gold);for(const[x,y]of[[14,-20],[30,-14]])rd(x,y,2.6,8,14,gold);
  if(n>1){box(-20,-16,22.6,9,6,6,gold);rd(14,-20,16.7,6,9,gold);rd(30,-14,16.7,6,7,silver);for(let i=0;i<4;i++)box(28,14,2.6+i*7,13-i,10,6.8,[red,ripe,blue,linen][i]);for(let i=0;i<3;i++)box(-24,14+i*7,2.6,20,3,6,woodL);box(-24,17,8.6,18,5,5,wood)}
  else{box(28,14,2.6,13,10,7,red);box(28,14,9.6,12,10,7,ripe);box(-22,18,2.6,18,3,6,woodL)}
}
function sheafAt(x,y,z,s){box(x,y,z,7*s,7*s,16*s,gold);box(x,y,z+16*s,5*s,5*s,4*s,clay);box(x,y,z+20*s,8*s,8*s,9*s,gold);for(const[i,j,h]of[[-6,-6,9],[6,-6,12],[-6,6,11],[0,0,15],[6,6,8]])box(x+i*s,y+j*s,z+29*s,2.6*s,2.6*s,h*s,[E.goldShine,E.goldDome,E.foam])}
// Rows of grain. k: 0 bare stubble, 1 shoots, 2 green, 3 ripe.
function rows(x,y,z,a,b,m,k,t=1){
  box(x,y,z,a,b,3,soil);const w=b/m;
  for(let j=0;j<m;j++){const Y=y-b+w+j*2*w;
    if(k==3){box(x,Y,z+3,a-2,w*.62,17*t,gold);const q=Math.max(3,Math.round(a/6));for(let i=0;i<q;i++)box(x-a+a/q+i*2*a/q,Y,z+3+17*t,a/q*.55,w*.5,(4+((i+j)%2)*4)*t,[E.goldShine,E.goldDome,E.foam])}
    else if(k==2)box(x,Y,z+3,a-2,w*.4,11,[E.leaf,E.leafShade,E.bush]);
    else{const q=Math.max(3,Math.round(a/7));for(let i=0;i<q;i++)k?box(x-a+a/q+i*2*a/q,Y,z+3,2.4,2.4,(6+((i+j)%2)*3)*(t<1?.6:1),leaf):(i*3+j*2)%4&&box(x-a+a/q+i*2*a/q,Y,z+3,1.6,1.6,3+((i+j)%3)*2,dark)}}
}
function locust(x,y,z,s){box(x,y,z,8*s,2.6*s,4*s,young);box(x+8*s,y,z+1*s,3*s,2.6*s,5*s,leaf);box(x-3*s,y,z+4*s,8*s,2*s,2.4*s,gold);box(x-6*s,y+2.6*s,z-1*s,1.4*s,1*s,9*s,wood);box(x+10*s,y+2.8*s,z+3*s,1*s,.4,1.6*s,hole)}
// ---- the tabernacle, with its near side open ----
function tent8(n){
  box(0,0,0,63,32,5,rock);box(0,2,5,59,27,1,flat(E.wallTop));
  const H=n>1?64:16;
  for(let i=0;i<8;i++){box(-52.5+i*15,-26,5,6.6,3,4,bronze);if(n>1||i%2==0)box(-52.5+i*15,-26,9,n>1?7.3:2.4,2,H-4,n>1?gold:wood)}
  for(let j=0;j<3;j++){box(-59,-17+j*17,5,3,7,4,bronze);if(n>1)box(-59,-17+j*17,9,2,8.3,H-4,gold)}
  if(n>1)for(const z of[24,46])box(0,-23.6,z,58,.6,2.4,shine);
  if(n>3){// the ark behind the veil
    for(const y of[-12,14])box(-40,y,16,17,1.2,1.6,shine);box(-40,1,10,11,9,13,gold);box(-40,1,23,12,10,2,shine);for(const x of[-48,-32]){box(x,1,25,2.4,4,9,gold);box(x+(x<-40?4:-4),1,33,5,5,2,shine)}
    box(-19,0,6,1.2,24,60,ripe);for(const z of[14,54])box(-17.6,0,z,.4,23,2.4,gold);}
  if(n>5){// lampstand, bread table and incense altar
    const X=6,Y=-14;box(X,Y,6,7,5,3,gold);box(X,Y,9,1.6,1.6,30,gold);for(const o of[6,12,18]){box(X,Y,16+(18-o)*.7,o,1.4,2.2,gold);for(const s of[-1,1])box(X+s*o,Y,18+(18-o)*.7,1.3,1.3,22-(18-o)*.7,gold)}for(let i=-3;i<=3;i++){box(X+i*6,Y,40,2,2,2.4,gold);box(X+i*6,Y,42.4,1.2,1.2,5,clay)}
    box(-6,8,6,5,5,20,gold);box(-6,8,26,6.4,6.4,3,shine);rd(-6,8,29,3.6,6,white);rd(-7,7,36,2.6,6,white);
    for(const x of[20,44])box(x,10,6,1.6,1.6,14,gold);box(32,8,20,15,8,3,gold);for(const x of[25,38])for(let i=0;i<3;i++)box(x,8,23+i*4,5,6,3.6,[E.goldShade,E.woodLight,E.goldDome])}
  if(n>2)for(const x of[-58,-19,20,58]){box(x,29,5,3.4,3.4,4,bronze);box(x,29,9,2.2,2.2,60,gold)}
  else for(const x of[-58,58])box(x,29,5,3,3,4,bronze);
  if(n>2)for(const y of[-24,0])box(59,y,9,2.2,2.2,60,gold);
  if(n>7)for(let i=0;i<5;i++)box(60.6,-19+i*10,9,1,5,58,i==2?ripe:linen);
  if(n>2)box(0,29,66,60,2,3,shine);
  if(n>4){box(0,1,69,62,32,4,linen);if(n<7)for(let i=0;i<7;i++)box(-54+i*18,33.4,62,6,.8,9,linen)}
  if(n>6){box(0,1,73,63,33,5,dark);box(0,1,78,63,32,5,wood);box(0,1,83,60,29,3,[E.wood,E.woodDark,E.woodLight]);for(let i=0;i<7;i++)box(-54+i*18,34.4,60,8.6,.8,18,linen);for(const x of[-58,-19,20])box(x+3,33,14,4,1.2,46,linen),box(x+3,34.4,32,4.6,.6,3,gold)}
  if(n>7){cloud(-28,-4,92,1.25);cloud(12,4,96,.9);flame(-24,-2,112,1.4)}
}
function bronzeAltar(on){
  box(0,0,0,50,50,5,rock);for(let i=0;i<3;i++)box(48-i*7,0,5,4,16,6+i*6,rock);
  box(-6,0,5,34,34,40,bronze);for(let k=-24;k<=24;k+=12){box(-6+k,34.4,8,2,.5,30,flat(E.woodLight));box(28.4,k,8,.5,2,30,flat(E.wood))}
  box(-6,0,45,38,38,5,[E.woodLight,E.wood,E.goldDome]);box(-6,0,50,31,31,.4,hole);for(const[i,j]of[[-34,-34],[34,-34],[-34,34]])box(-6+i,j,50,4,4,12,gold);
  for(const[x,y]of[[-16,-14],[4,-12],[-10,8],[8,12]])box(x-4,y,50.4,14,4,5,wood);
  if(on){flame(-18,-14,55,1.8);flame(6,-12,55,1.6);flame(-14,12,55,1.5);flame(-4,0,56,2.6)}
  box(28,34,50,4,4,12,gold);
}
function basin(on){rd(0,0,0,48,6,rock);if(on)rd(0,0,6.2,34,0,flat(E.waterShine));rd(0,0,6.3,24,8,bronze);rd(0,0,14,11,22,bronze);rd(0,0,36,26,7,bronze);rd(0,0,43,38,10,bronze);rd(0,0,53,41,4,gold);rd(0,0,57.2,35,0,on?flat(E.water):hole);if(on)for(const[x,y]of[[-12,-6],[8,8]])box(x,y,57.4,9,1.4,.3,pearl)}
function linenWall(v){const b=(p,q,z,a,c,h,f)=>v?box(q,p,z,c,a,h,f):box(p,q,z,a,c,h,f);
  for(let i=0;i<4;i++){b(-47+i*31.4,0,6,14.6,1,34,linen);b(-47+i*31.4,1.2,13,14.6,.4,2,flat(E.clothShade))}b(0,0,39,62.6,1.6,2.4,wood);
  for(let i=0;i<5;i++){const p=-62+i*31;b(p,1,0,4,4,5,bronze);b(p,1,5,2.2,2.2,38,wood);b(p,1,43,3,3,4,gold)}}
// ---- the farmstead ----
function farm(n){
  rd(0,0,0,84,5,n>1?lawn:sandy);
  const lt=n>2?shine:hole;
  const H=n>1?48:42;box(-18,-24,5,42,32,H,wall);
  for(const[x,z]of[[-50,14],[-30,30],[4,12],[14,34],[-6,40]])win(x,8,5+z,5,5,rock);for(const[y,z]of[[-44,12],[-8,32]])winR(24,y,5+z,5,5,flat(E.stoneShade));
  doorway(-12,8,5,9,32,n>1?dark:hole);win(-42,8,26,6,13,lt);if(n>1){win(-42,9,22,8,3,wood)}win(12,8,26,5,12,lt);winR(24,-24,24,7,13,lt);
  if(n>3){box(-22,-28,53,34,25,30,wall);for(const x of[-42,-22,-2]){win(x,-3,62,5,13,shine);win(x,-2,59,7,2.6,wood)}winR(12,-28,62,6,13,lit);thatch(-22,-28,83,40,31,28);box(-46,-40,96,5,5,22,rock);box(-46,-40,118,6.4,6.4,3,clay)}
  else{thatch(-18,-24,5+H,47,37,n>1?34:28);if(n<2){for(const[x,y,z]of[[-40,-6,60],[6,-10,57]])box(x,y,z,8,3,3,hole)}}
  if(n>2){box(44,-34,5,19,24,28,wall);box(44,-9.6,5,11,.8,21,dark);box(44,-8.8,5,.8,.5,21,flat(E.woodDeep));winR(63,-34,14,6,11,lt);thatch(44,-34,33,21,27,16)}
  if(n>3){for(const x of[-54,18])box(x,34,5,2.6,2.6,36,wood);box(-18,22,41,42,14,4,wood);box(-18,22,45,43,15,8,leaf);box(-30,22,53,20,10,6,leaf);for(const x of[-46,-28,-8,10])box(x,37,34,4,2,9,ripe)}
  if(n>1){pot(-40,42,5,.9,tile);pot(-26,48,5,.7,clay)}else box(-40,40,5,7,6,8,rock);
  if(n>1)sheafAt(32,26,5,.6);if(n>2){sheafAt(46,16,5,.6);sheafAt(50,32,5,.6)}
  if(n>3){plant(4,46,5,red);plant(20,52,5,gold);plant(-58,30,5,ripe);box(-10,56,5,12,5,5,woodL)}
}
function townGate(n){
  box(0,0,0,63,24,5,rock);
  for(const x of[-46,46])bricks(x,-2,5,16,18,66,6,2);
  box(0,-14,5,30,3,54,hole);for(const x of[-15,15])box(x,-10,5,14,1.6,50,n>1?woodL:dark);
  box(0,-2,57,31,18,14,wall);
  for(const x of[-46,46]){box(x,-2,71,18,20,5,rock);for(const i of[-11,11])for(const j of[-13,13])box(x+i,-2+j,76,5,5,8,wall)}for(const x of[-20,0,20])for(const j of[-15,11])box(x,j,71,5,4,8,wall);
  if(n>1){for(const x of[-46,46]){box(x,18,30,8,.8,32,x<0?ripe:clay);box(x,18.8,38,5,.5,4,gold)}for(const x of[-46,46]){box(x,30,5,14,6,10,rock);box(x,30,15,15,7,3,wall)}}
}
function threshFloor(){rd(0,0,0,80,4,rock);rd(0,0,4,70,1.6,flat(E.goldShine));for(let i=0;i<9;i++){const t=i/9*6.28;box(Math.cos(t)*62,Math.sin(t)*62,5,8,6,5,rock)}
  rd(-12,-12,5.6,38,10,gold);rd(-12,-12,15.6,28,9,gold);rd(-12,-12,24.6,17,8,gold);rd(-12,-12,32.6,8,5,gold);
  box(34,-16,5.6,2,2,50,wood);box(34,-16,55,2,12,3,wood);for(const k of[-10,0,10])box(34,-16+k,58,1.6,1.6,14,woodL);box(-8,44,5.6,8,7,12,linen);box(-8,44,17.6,4,4,3,wood);box(12,46,5.6,8,7,12,linen);box(12,46,17.6,4,4,3,wood);box(44,18,5.6,12,9,3,ripe);box(44,18,8.6,9,6,4,linen)}
function ruthField(k){rd(0,0,0,84,2,lawn);
  if(k<4)rows(0,0,2,56,56,6,k);else{rows(-24,0,2,32,56,6,3);rows(33,0,2,23,56,6,0);for(const[x,y]of[[24,-36],[42,-8],[24,18],[42,42]])sheafAt(x,y,5,1.05)}}
// ---- Job ----
function jobHouse(n){
  box(0,0,0,63.4,63,5,n>1?rock:sandy);
  if(n<3){
    for(const[x,y,a,b,h]of[[-30,-56,26,5,34],[14,-56,14,5,18],[42,-56,10,5,40],[-56,-30,5,22,26],[-56,8,5,12,14],[-56,40,5,16,30]])box(x,y,5,a,b,h*(n>1?1.1:1),wall);
    if(n<2){for(const[x,y,a,b,h]of byDepth([[-30,-26,16,12,12],[-4,-34,10,12,18],[20,-20,14,12,9],[-34,8,12,12,16],[2,6,16,14,13],[34,10,12,12,8],[-12,36,14,11,9],[26,40,10,10,6]]))box(x,y,5,a,b,h,(x+y)%4?wall:rock);for(const[x,y,z,a,b]of[[-10,-10,22,34,3],[10,14,19,3,30],[-24,24,17,26,3]])box(x,y,z,a,b,4,dark);box(8,-12,24,8,7,6,clay)}
    else{for(let i=0;i<4;i++)for(let j=0;j<3;j++)box(22+i*2,28+j*2,5+j*7,16-j*3,12-j*2,7,j%2?rock:wall);for(let i=0;i<3;i++)box(-24,30+i*8,5,24,3,6,i%2?wood:woodL);box(-24,34,11,22,6,5,woodL)}
    return}
  // main house
  const h=n>3?50:24,X=-22,Y=-28;
  box(X,Y,5,38,32,h,wall);doorway(X,Y+32,5,10,Math.min(36,h),n>4?dark:hole);
  if(n>3){for(const x of[-48,4])win(x,4,30,5,14,n>9?shine:hole);for(const y of[-46,-14])winR(16,y,28,5,14,n>9?lit:hole)}
  if(n<5){box(X,Y,5.1+h,33,27,0,hole);box(X,Y+20,5.1+h,33,7,0,flat(E.woodDark))}
  if(n>4){box(X,Y,55,41,35,6,clay);box(X,Y,61,37,31,2,rock)}else if(n>3)for(let i=0;i<5;i++)box(-52+i*15,Y,55,2.6,34,4,wood);
  if(n>7){box(X-4,Y-4,63,27,23,36,wall);for(const x of[-40,-26,-12])win(x,-9,74,4,14,n>9?shine:hole);winR(1,-32,74,5,14,n>9?lit:hole);roofC(X-4,Y-4,99,33,29,24,[E.dome,E.domeShade,E.domeShine],E.domeShade);for(const x of[2,12])plant(x,-2,63,x>5?gold:red)}
  if(n>5){box(40,-38,5,21,22,40,wall);win(40,-16,5,8,24,dark);winR(61,-38,24,6,12,n>9?lit:hole);box(40,-38,45,23,24,5,clay);box(40,-38,50,20,21,2,rock);if(n>8){for(const[x,y]of[[24,-20],[56,-20],[56,-54]])box(x,y,52,2,2,26,wood);box(40,-38,78,22,23,3,linen);for(const x of[28,40,52])box(x,-38,81,3,23,.4,ripe)}}
  if(n>6){box(-40,32,5,20,22,32,wall);win(-40,54,14,6,14,n>9?shine:hole);winR(-20,34,5,7,24,dark);box(-40,32,37,23,25,5,clay);box(-40,32,42,19,21,2,rock);for(const[x,y]of[[-52,46],[-28,46]])plant(x,y,44,x<-40?ripe:red)}
  if(n>8){rd(18,26,5,22,4,rock);rd(18,26,9.2,17,0,flat(E.water));box(18,26,9,3,3,14,rock);rd(18,26,23,7,3,blue);palmAt(44,8,5,.62)}
  if(n>9){box(22,54,5,24,6,8,woodL);box(22,54,13,25,7,1,linen);for(const[x,c]of[[6,gold],[16,ripe],[28,red],[38,gold]])box(x,54,14,4,4,5,c)}
  if(n>6)for(const x of[-10])box(x,60,5,7,3,16,wall);if(n>6){box(56,60,5,7,3,16,wall);box(60,38,5,3,22,16,wall);box(60,-8,5,3,8,16,wall)}
}
function ashHeap(n){
  rd(0,0,0,74,3,n>2?lawn:ash);const g=[0,1,.72,.5,.34][n];
  vox(-4,-4,3,7,9,8,(i,j)=>{const d=Math.hypot(i-3,j-3)/3.5;return d>1?0:Math.max(5,((1-d)*62+((i*5+j*3)%4)*3)*g)},(k,i,j,t)=>n>3?(t?lawn:soil):n>2&&t&&(i+j)%3==0?lawn:(k+i+j)%4?ash:rock);
  if(n<3){for(const[x,y,z]of[[-34,26,5],[30,-22,5],[10,38,5]])box(x,y,z,9,2.4,3,dark);box(38,30,3,8,7,2,tile);box(45,36,3,4,5,5,clay)}
  if(n==3)for(const[x,y,z]of[[-30,30,8],[34,-8,8],[16,34,8],[36,26,4]]){box(x-3,y,z,1.8,1.8,9,leaf);box(x+3,y,z,1.8,1.8,6,leaf)}
  if(n>3){for(const[x,y,z,c]of byDepth([[-44,12,6,red],[-24,38,6,gold],[2,48,5,ripe],[26,36,6,red],[46,10,5,gold],[38,-22,6,ripe],[8,14,22,gold],[-14,22,18,red],[22,-4,18,ripe]])){box(x,y,z,2.6,2.6,9,leaf);box(x,y,z+9,7,7,5,c);box(x,y,z+14,3,3,2,c==gold?linen:gold)}}
}
function hopeTree(n){rd(0,0,0,n>1?46:36,3,n>1?lawn:soil);rd(0,0,3,16,24,wood);rd(0,0,27.1,13,0,flat(E.goldDome));rd(0,0,27.3,7,0,flat(E.woodLight));for(const[x,y,a,b]of[[20,6,10,4],[4,20,4,10],[-18,14,7,4]])box(x,y,3,a,b,7,wood);
  const L=n>1?[[-6,-4,34],[6,2,46],[-2,8,28]]:[[4,4,16]];for(const[x,y,h]of L){box(x,y,27,2,2,h,leaf);box(x+4,y,27+h*.5,4,2,4,young);box(x-4,y,27+h*.7,4,2,4,young);box(x,y,27+h,4,4,5,young);if(n>1){rd(x,y,20+h,11,8,young)}}}
function lambAt(x,y,z,s){const b=(i,j,k,a,d,h,f)=>box(x+i*s,y+j*s,z+k*s,a*s,d*s,h*s,f);
  for(const i of[-9,9])for(const j of[-5,5])b(i,j,0,2.2,2.2,9,wood);b(0,0,8,15,10,15,white);b(0,0,23,11,7,3,white);b(17,0,15,5,5.4,11,wood);b(15,0,24,5,6,4,white);b(18,5.6,20,1.2,.4,2.4,hole)}
function fold(n){
  rd(0,0,0,84,3,lawn);for(let i=0;i<5;i++)box(-44+i*24,-54,3,11.6,5,22,i%2?wall:rock);for(let i=0;i<5;i++)box(-54,-44+i*24,3,5,11.6,22,i%2?wall:rock);
  const L=[[-22,-26,1.1],[18,-30,1.05],[-28,14,1.1],[14,8,1.15],[46,-10,1],[-6,46,1.05],[40,36,1.1]].slice(0,[0,1,4,7][n]);for(const[x,y,s]of byDepth(L))lambAt(x,y,3,s)
  if(n>1){box(54,-52,3,12,8,9,wood);box(54,-52,12,9,5,.4,water)}
}
function brook(k){const P=[[-66,-22],[-54,-14],[-42,-8],[-28,-6],[-14,-8],[0,-6],[13,0],[26,8],[40,12],[54,12],[66,16]];for(const[x,y]of P)rd(x,y,0,15,1,k?[E.leafShade,E.leafShade,E.stone]:rock);for(const[x,y]of P)rd(x,y,1.2,k>1?11.4:k?6:10,.3,flat(k?E.water:E.goldShade));
  P.forEach(([x,y],i)=>{if(k){if(i%2)box(x,y+1,1.7,4,.9,.2,pearl)}else if(i%2)box(x,y,1.6,4,3,1.6,rock);else box(x,y,1.6,5,.6,.1,flat(E.woodDark))})}
Object.assign(S,{
  // --- new: Exodus ---
  sinai1(){sinai(1)},sinai2(){sinai(2)},sinai3(){sinai(3)},sinai4(){sinai(4)},sinai5(){sinai(5)},sinai6(){sinai(6)},sinai7(){sinai(7)},sinai8(){sinai(8)},sinai9(){sinai(9)},sinai10(){sinai(10)},
  redSea1(){redSea(0)},redSea2(){redSea(1)},
  desertTrail(){const P=[[-64,30],[-54,22],[-43,15],[-31,10],[-19,6],[-7,2],[5,-3],[17,-8],[29,-14],[41,-21],[52,-29],[62,-38]];for(const[x,y]of P)rd(x,y,0,17,1,flat(E.goldShade));for(const[x,y]of P)rd(x,y,1.2,14,.3,flat(E.wallTop));P.forEach(([x,y],i)=>{if(i%2)box(x+(i%4-2)*2,y+4,1.6,3.4,2.4,1.4,rock)})},
  reedBasket(){rd(0,0,0,60,2,flat(E.waterShine));rd(0,0,2.1,54,.4,flat(E.water));for(const[x,y,h]of[[-36,-14,50],[-24,-28,62],[-8,-36,46],[14,-34,56]]){box(x,y,2,2,2,h,leaf);box(x,y,2+h,3.4,3.4,13,wood)}
    rd(6,8,3,28,12,wood);rd(6,8,15,31,5,gold);rd(6,8,20.2,25,0,hole);box(2,6,20.4,17,12,5,linen);box(-8,6,25.4,6,9,3,white);box(8,8,25.4,10,11,1.6,blue);for(const[x,y,h]of[[-34,34,30],[-24,42,40]]){box(x,y,2,2,2,h,leaf);box(x,y,2+h,3.2,3.2,10,wood)}},
  burningBush(){rd(0,0,0,58,5,rock);for(const[i,j]of[[-1,0],[0,-1],[1,0],[0,1]])for(let k=0;k<3;k++)box(i*(6+k*8),j*(6+k*8),5+k*9,3,3,13,dark);box(0,0,5,5,5,42,dark);
    for(const[x,y,z,s]of byDepth([[-26,-8,24,17],[-8,-26,24,17],[24,-4,22,16],[-4,24,22,16],[4,4,36,20]]))rd(x,y,z,s,14,leaf);flame(-24,-6,38,1.7);flame(-4,-22,40,1.9);flame(24,-2,36,1.5);flame(4,4,50,2.7);flame(-4,26,34,1.4);
    box(38,34,5,4,7,4,wood);box(28,42,5,4,7,4,wood)},
  passoverLamb(){lamb(-34,2,1.6);lamb(38,8,1.25)},
  cloudPillar(){rd(0,0,0,40,4,sandy);for(let i=0;i<8;i++){const r=17+[6,2,0,2,0,3,6,10][i],o=[0,3,-2,2,-3,1,-1,0][i];rd(o,-o,4+i*21,r,21.4,i%2?white:linen)}for(const[x,z]of[[-7,18],[8,46],[-5,84],[7,116]]){box(x,20,z,3.6,1,15,gold);box(x,21,z+3,1.6,.6,8,shine)}for(const[y,z]of[[4,32],[-6,68],[5,102]]){box(20,y,z,1,3.6,15,clay);box(21,y,z+3,.6,1.6,8,gold)}},
  elimPalms(){rd(0,0,0,82,3,lawn);palmAt(-44,-34,3,1.15);palmAt(-2,-52,3,.95);rd(6,8,3,46,3,rock);rd(6,8,6.2,40,0,flat(E.water));for(const[x,y,l]of[[-10,0,9],[18,18,10],[20,-8,7]])box(x,y,6.4,l,1.3,.3,pearl);palmAt(-46,28,3,.9);for(const[x,y]of[[52,-22],[58,6],[-6,62]])box(x,y,3,6,6,10,leaf)},
  mannaGround(){rd(0,0,0,56,1.4,flat(E.wallTop));for(let i=0;i<26;i++){const x=((i*37)%90)-45,y=((i*53)%90)-45;if(Math.abs(x)+Math.abs(y)<66)box(x,y,1.5,3,2.6,1.6,pearl)}},
  waterRock(){rd(0,0,0,66,4,sandy);vox(-14,-14,4,5,10,11,(i,j)=>{const d=Math.hypot(i-1.4,j-1.4);return d>3.2?0:Math.max(12,112-d*34+((i*3+j*5)%3)*7)},(k,i,j)=>(k+i*2+j)%4?granite:rock);
    rd(26,30,4,28,.6,flat(E.water));box(4,37.4,4,5,1,40,water);box(4,38.6,6,1.4,.4,34,pearl);box(37,2,4,1,4,28,water);for(const[x,y]of[[20,34],[36,22]])box(x,y,4.8,7,1.2,.3,pearl)},
  tentTan(){campTent(0,0,0,48,34,58,[E.goldDome,E.goldShade,E.goldShine],flat(E.woodLight))},tentLinen(){campTent(0,0,0,48,34,58,linen,flat(E.roofLight))},tentDark(){campTent(0,0,0,48,34,58,[E.woodLight,E.wood,E.goldDome],flat(E.goldShine))},
  meetingTent(){rd(0,0,0,66,3,sandy);campTent(0,0,3,46,36,66,ripe,flat(E.goldDome));for(const x of[-46,46])star(x,0,82,.9);box(56,-20,3,2,2,60,wood);cloud(4,0,96,.95)},
  lawTablets1(){tablets(0)},lawTablets2(){tablets(1)},brokenTablets(){tablets(0,1)},acaciaYoung(){acacia(1)},acaciaTree(){acacia(2)},
  twelvePillars(){rd(0,0,0,74,4,sandy);const L=[];for(let i=0;i<12;i++){const t=i/12*6.283+.26;L.push([Math.cos(t)*54,Math.sin(t)*54,i])}for(const[x,y,i]of L.filter(q=>q[0]+q[1]<=0).sort((a,b)=>a[0]+a[1]-b[0]-b[1]))box(x,y,4,5,5,32+(i%3)*5,i%2?rock:wall);box(0,0,4,24,20,9,rock);box(0,0,13,22,18,9,wall);box(0,0,22,20,16,9,rock);flame(0,0,31,1.6);for(const[x,y,i]of L.filter(q=>q[0]+q[1]>0).sort((a,b)=>a[0]+a[1]-b[0]-b[1]))box(x,y,4,5,5,30+(i%3)*5,i%2?rock:wall)},
  goldGifts1(){gifts(1)},goldGifts2(){gifts(2)},
  // --- new: Leviticus ---
  tabernacle1(){tent8(1)},tabernacle2(){tent8(2)},tabernacle3(){tent8(3)},tabernacle4(){tent8(4)},tabernacle5(){tent8(5)},tabernacle6(){tent8(6)},tabernacle7(){tent8(7)},tabernacle8(){tent8(8)},
  courtFloor(){box(0,0,0,63.6,63.6,1,[E.goldShade,E.goldShade,E.wallTop]);box(0,-2,1.1,61,9,0,flat(E.goldShine));for(const[x,y]of[[-42,38],[-10,46],[24,34],[44,-34],[8,-44],[-34,-48],[46,46]])box(x,y,1.1,6,4,0,flat(E.goldShine))},
  courtWallU(){linenWall(0)},courtWallV(){linenWall(1)},
  courtGate(){for(let i=0;i<4;i++)box(0,-46.5+i*31,6,1.4,15,52,i==1||i==2?ripe:linen);for(let i=0;i<4;i++)for(const z of[18,38])box(1.8,-46.5+i*31,z,.5,15,3,gold);box(0,0,58,1.8,62,3,wood);for(let i=0;i<5;i++){box(1,-62+i*31,0,4.4,4.4,5,bronze);box(1,-62+i*31,5,2.6,2.6,58,wood);box(1,-62+i*31,63,3.6,3.6,5,gold)}},
  bronzeAltar1(){bronzeAltar(0)},bronzeAltar2(){bronzeAltar(1)},bronzeBasin1(){basin(0)},bronzeBasin2(){basin(1)},
  grainOffering(){rd(0,0,0,50,3,linen);rd(-14,-12,3,22,7,wood);rd(-14,-12,10,24,4,gold);rd(-14,-12,14.2,19,7,[E.goldShine,E.goldDome,E.foam]);rd(-14,-12,21.4,10,5,[E.goldShine,E.goldDome,E.foam]);pot(24,-8,3,.95,tile);for(const[x,y]of[[-4,26],[14,24]]){rd(x,y,3,9,4,[E.goldShade,E.woodLight,E.goldDome]);rd(x,y,7.2,5,1.4,gold)}},
  firstSheaf(){sheafAt(-10,-10,0,2.3);sheafAt(30,22,0,1.5)},
  // --- new: Joel ---
  joelFarm1(){joelFarm(1)},joelFarm2(){joelFarm(2)},joelFarm3(){joelFarm(3)},
  bareFig(){box(0,0,0,9,9,5,dark);box(0,0,5,6.4,6.4,26,dark);
    const limb=(i,j,z,n,m,t)=>{for(let k=0;k<n;k++){const w=t*(1-k/n*.6);box(i*(3+k*m),j*(3+k*m),z+k*7,w+1.6,w+1.6,8.4,dark);if(k>1&&k%2==0){const s=k%4?1:-1;for(let q=1;q<4;q++)box(i*(3+k*m)+(j?s*q*3.6:0),j*(3+k*m)+(i?s*q*3.6:0),z+k*7+q*5,1.7,1.7,6,dark)}}};
    limb(-1,0,26,8,5,4.4);limb(0,-1,24,8,5,4.4);limb(-.45,-.45,30,10,4,4.6);limb(1,0,24,8,4.6,4.4);limb(0,1,26,8,4.6,4.4);
    for(const[x,y]of[[-22,20],[18,24],[30,-8]])box(x,y,0,4,3,1.6,clay)},
  barePosts(){for(let j=0;j<4;j++){const y=-42+j*28;for(const x of[-48,0,48])box(x,y,0,3,3,40,wood);box(0,y,34,50,1.6,2,dark);for(const x of[-26,22]){box(x,y,0,2.4,2.4,24,dark);box(x+5,y,18,5,1.6,2.4,dark)}}},
  locustSwarm(){const L=[[-60,0,40],[-34,-20,78],[-40,14,112],[-10,-10,54],[-14,10,140],[6,-24,100],[16,12,70],[26,-8,128],[40,-20,48],[44,10,96],[60,-6,74],[2,30,24],[-24,30,8],[34,34,2],[56,20,150]];for(const[x,y,z]of L)locust(x,y,z,1.35)},
  rainCloud(){for(const[x,y,h]of[[-46,-8,46],[-26,6,64],[-8,-14,40],[8,14,58],[26,-6,44],[44,8,60],[-34,26,38],[20,34,36],[-6,40,52]])box(x,y,112-h,1.6,1.6,26,blue);cloud(0,0,118,2,[E.waterShine,E.water,E.foam])},
  wineVats(){rd(0,0,0,80,4,rock);for(const[x,y,c]of byDepth([[-36,-14,ripe],[28,-40,gold],[6,24,ripe]])){rd(x,y,4,25,22,clay);rd(x,y,26,27,5,tile);rd(x,y,31.2,22,2.4,c);box(x-4,y+27,10,4,1,24,c);box(x+27,y+3,14,1,4,20,c)}amphora(48,4,4,36,wall);amphora(58,20,4,32,wall);amphora(-44,34,4,34,wall)},
  dryStream(){brook(0)},fullStream(){brook(2)},
  // --- new: Ruth ---
  ruthFarm1(){farm(1)},ruthFarm2(){farm(2)},ruthFarm3(){farm(3)},ruthFarm4(){farm(4)},bethlehemGate1(){townGate(1)},bethlehemGate2(){townGate(2)},
  threshFloor(){threshFloor()},grainShoots(){ruthField(1)},grainGreen(){ruthField(2)},grainRipe(){ruthField(3)},grainCut(){ruthField(4)},
  farmLane(){const P=[[-60,-54],[-50,-46],[-40,-38],[-30,-29],[-21,-19],[-13,-8],[-5,3],[4,13],[14,22],[25,30],[36,37],[48,43],[60,50]];for(const[x,y]of P)rd(x,y,0,15,1,flat(E.stoneShade));for(const[x,y]of P)rd(x,y,1.2,12.4,.3,flat(E.wallTop));P.forEach(([x,y],i)=>{if(i%2)box(x+(i%4-2)*2,y,1.6,4,3,.6,rock)})},
  barleyShawl(){box(0,0,0,48,40,2,ripe);box(0,0,2,42,34,1,linen);rd(0,0,3,28,8,gold);rd(0,0,11,19,7,gold);rd(0,0,18,9,5,gold);for(const[x,y]of[[-44,36],[44,-36],[44,36]])box(x,y,2,6,5,5,ripe)},
  // --- new: Job ---
  jobHouse1(){jobHouse(1)},jobHouse2(){jobHouse(2)},jobHouse3(){jobHouse(3)},jobHouse4(){jobHouse(4)},jobHouse5(){jobHouse(5)},jobHouse6(){jobHouse(6)},jobHouse7(){jobHouse(7)},jobHouse8(){jobHouse(8)},jobHouse9(){jobHouse(9)},jobHouse10(){jobHouse(10)},
  ashHeap1(){ashHeap(1)},ashHeap2(){ashHeap(2)},ashHeap3(){ashHeap(3)},ashHeap4(){ashHeap(4)},hopeStump1(){hopeTree(1)},hopeStump2(){hopeTree(2)},jobFold1(){fold(1)},jobFold2(){fold(2)},jobFold3(){fold(3)},
  smallStream(){brook(1)},bareField(){ruthField(0)},
  carvedRock(){vox(-8,-8,0,5,12,12,(i,j)=>{const d=Math.hypot(i-1.6,j-1.6);return d>3?0:i<4&&j<4&&d<2.6?84-((i+j)%3)*7:22},(k,i,j)=>(k+i*2+j)%4?wall:rock);box(-8,29.4,22,26,1,44,linen);for(let i=0;i<5;i++)box(-8-(i%2)*4,30.6,58-i*8,20-(i%2)*4,.5,2.8,flat(E.window));box(28,34,0,9,7,8,rock)},
  oxPair(){const o=(x,y,c)=>{for(const i of[-26,18])for(const j of[-9,9]){box(x+i,y+j,0,4.6,4.6,5,dark);box(x+i,y+j,5,4.4,4.4,22,c)}box(x-4,y,26,34,14,26,c);box(x+14,y,52,11,10,6,c);box(x+36,y,38,9,9,20,c);box(x+48,y,36,5,7,11,linen);for(const j of[-1,1]){box(x+34,y+j*11,56,2.6,4,3,linen);box(x+34,y+j*14,59,2.2,2.2,8,linen)}box(x+38,y+9.2,48,1.6,.4,3,hole)};o(-4,-24,[E.woodLight,E.wood,E.goldDome]);box(20,0,60,4,34,5,dark);o(-4,24,[E.clayL,E.clayR,E.clayT])}
});
function joelFarm(n){
  rd(0,0,0,84,4,n>1?lawn:soil);
  // storehouse at the back
  const X=-34,Y=-34;box(X,Y,4,30,28,n>1?46:30,wall);
  if(n<2){box(X,Y,34.1,25,23,0,hole);box(X-26,Y-4,34,4,24,14,wall);box(X-6,Y-25,34,20,3,9,wall);for(const[x,y]of[[-46,-10],[-10,-2],[-24,2]])box(x,y,4,8,6,7,rock);win(X,Y+28,4,10,24,hole);box(X+6,Y+4,40,3,30,4,dark);box(X-2,Y-4,46,26,3,4,dark)}
  else{win(X,Y+28,4,12,30,hole);if(n>2){for(const[x,z]of[[-41,4],[-28,4],[-35,14]])box(x,-4,z,7,6,10,gold)}else win(X,Y+28,4,12,30,dark);win(X,Y+28,38,5,8,n>2?shine:hole);winR(X+30,Y,20,6,14,n>2?lit:hole);roofC(X,Y,50,35,33,26,clay,E.roofDark)}
  const k=[0,0,1,3][n];
  rows(38,-34,4,26,28,4,k,.4);rows(-34,38,4,28,26,4,k,.4);rows(34,34,4,28,28,4,k,.4);
  if(n>2){sheafAt(2,-8,4,.5);sheafAt(-6,4,4,.5)}
}
// ---------- batch 13 helpers ----------
// Golden ten-stringed lyre, seen on its left-hand face. s: size.
function lyre(x,y,z,s,lit13){
  const c=gold;box(x,y,z,17*s,7*s,5*s,wood);box(x,y,z+5*s,21*s,6*s,20*s,c);box(x,y,z+25*s,17*s,5*s,4*s,c);box(x,y+6*s,z+11*s,6*s,.5,8*s,dark);
  for(const[o,h]of[[-20,27],[-24,34],[-27,42],[-28,50],[-27,58],[-25,66],[-26,74]]){box(x+o*s,y,z+h*s,3.6*s,4*s,8.4*s,c)}
  for(let i=0;i<10;i++)box(x+(-15.7+i*3.5)*s,y,z+29*s,.55*s,.6,49*s,flat(E.foam));
  for(const[o,h]of[[20,27],[24,34],[27,42],[28,50],[27,58],[25,66],[26,74]]){box(x+o*s,y,z+h*s,3.6*s,4*s,8.4*s,c)}
  box(x,y,z+78*s,32*s,4*s,5*s,wood);for(const o of[-32,32])box(x+o*s,y,z+77*s,3*s,5*s,7*s,c);
  if(lit13)for(const[o,w]of[[-16,ripe],[0,red],[16,ripe]]){box(x+o*s,y+4*s,z+(o?74:71)*s,4*s,2*s,7*s,leaf);box(x+o*s,y+6*s,z+(o?75:72)*s,2.6*s,.6,4*s,w)}
}
// The singing hill: three round terraces, a great harp and a ring of columns.
function songHill(n){
  rd(0,0,0,84,12,rock);for(const x of[-28,-8,12,30])box(x-3,84,4,5,.4,4,stoneF);for(const y of[-26,-4,16])box(84,y,5,.4,5,4,stoneF);rd(0,0,12,81,4,lawn);
  if(n<2){for(const[x,y]of[[-30,-30],[-44,10],[12,-44],[4,6],[30,30],[-10,48],[50,-6]]){box(x-3,y,16,2,2,6,leaf);box(x+3,y,16,2,2,9,leaf)}return}
  const tuft=(x,y,z,c)=>{box(x,y,z,6,6,6,leaf);box(x,y,z+6,4,4,4,c)};
  if(n>7)for(const[x,y,c]of byDepth([[70,-28,gold],[-28,70,ripe]]))tuft(x,y,16,c);
  rd(-8,-8,16,62,14,wall);for(const x of[-26,8])box(x,54.2,21,5,.4,4,stoneF);for(const y of[-26,6])box(54.2,y,22,.4,5,4,stoneF);rd(-8,-8,30,59,4,lawn);
  if(n>7)for(const[x,y,c]of byDepth([[43,-32,red],[-34,43,red]]))tuft(x,y,34,c);
  if(n>2){
    rd(-16,-16,34,42,12,rock);rd(-16,-16,46,40,4,linen);
    const col=[],R=33;for(let i=0;i<9;i++){const t=(225-88+i*22)*Math.PI/180;col.push([-16+Math.cos(t)*R,-16+Math.sin(t)*R,i])}
    if(n>5){const h=n>6?64:26;for(const[x,y]of byDepth(col)){box(x,y,50,5,5,4,rock);box(x,y,54,3.2,3.2,h,linen);if(n>6)box(x,y,54+h,5,5,3,gold)}
      if(n>6){const L=[];for(let i=0;i<25;i++){const t=(225-92+i*7.66)*Math.PI/180;L.push([-16+Math.cos(t)*R,-16+Math.sin(t)*R,i])}
        for(const[x,y]of byDepth(L.slice()))box(x,y,121,5.4,5.4,6,linen);if(n>9)for(const[x,y]of byDepth(L.slice()))box(x,y,127,5,5,3,gold);
        if(n>7)for(const[x,y,i]of byDepth(L.slice()))if(i%2)box(x+2,y+2,115-(i%4==1?3:0),4,4,7,i%4==1?ripe:leaf)}}
    if(n>3)lyre(-10,-10,50,n>8?1.02:.94,n>9);
    if(n>8)for(const[x,y]of byDepth([[18,-22],[-24,18]])){box(x,y,50,4,4,10,rock);flame(x,y,60,.8)}
  }
  if(n>4){
    // water down the left-hand side, steps up the right-hand side
    const w=flat(E.water),f=(y,z,h)=>{box(-8,y,z,9,1.4,h,water);box(-11,y+1.6,z+1,1.4,.3,h-2,pearl);box(-4,y+1.6,z+3,1.2,.3,h-5,pearl)};
    f(26.4,34,14);box(-8,40,34,9,13.6,.5,w);box(-5,44,34.6,1,4,.2,pearl);f(54.4,16,18.4);box(-8,69,16,9,14.6,.5,w);box(-11,72,16.6,1,4,.2,pearl);f(84.4,0,16.4);
    for(let i=0;i<3;i++)box(29+i*5,-16,34,3,11,12-i*4,rock);for(let i=0;i<4;i++)box(57+i*5,-10,16,3,12,14.4-i*3.6,rock);for(let i=0;i<4;i++)box(87+i*4.4,-4,0,2.6,13,12.8-i*3.2,rock);
  }
  if(n>7)for(const[x,y,z,c]of byDepth([[36,24,34,gold],[20,38,34,ripe],[60,34,16,red],[34,60,16,gold],[62,62,16,ripe]].filter(q=>q[0]+q[1]<110)))tuft(x,y,z,c);
  if(n>8)for(const[x,y]of byDepth([[48,48],[72,16],[16,72]])){box(x,y,16,3.4,3.4,12,rock);flame(x,y,28,.62)}
}
// Clump of flowers. k 0 shoots, 1 buds, 2 open.
function clump(k,A,B,C){
  for(const[x,y,h,i]of byDepth([[-24,-20,30,0],[16,-28,36,1],[-32,18,26,2],[0,0,40,3],[30,8,28,4],[2,32,30,5]])){
    const q=k?h:h*.5;box(x,y,0,4,4,q,leaf);if(!k){box(x+5,y,0,3,3,q*.6,young);continue}
    if(k<2)box(x,y,q,6,6,8,i%2?young:A);else{const c=C&&i%3==1?C:i%3==2?B:A;box(x,y,q,15,15,10,c);box(x,y,q+10,6.5,6.5,4,c==gold?linen:gold)}
  }
}
function flowAlong(P,r,edge,c,deep){for(const[x,y,k=1]of P)rd(x,y,0,(r+3.4)*k,1,edge);for(const[x,y,k=1]of P)rd(x,y,1.2,r*k,.3,flat(c));if(deep)for(const[x,y,k=1]of P)if(k>1)rd(x,y,1.6,r*k*.55,.1,flat(E.waterShine));}
function cedar(s,n){box(0,0,0,6*s,6*s,24*s,wood);for(let i=0;i<n;i++){const t=i/n,r=(46-38*t)*s;rd(0,0,(20+i*15)*s,r,6*s,leaf);rd(0,0,(26+i*15)*s,r*.68,9*s,leaf)}}
// The mountain of the Lord: a stepped hill that turns green, with a path, a waterfall and a house on top.
function lordsHill(n){
  rd(0,0,0,84,5,n>5?lawn:sandy);
  const g=[0,.14,.25,.36,.47,.58,.69,.79,.89,1,1,1,1][n],N=9,gr=[0,0,0,0,0,1,3,5,7,99,99,99,99][n];
  vox(-6,-6,5,N,8,10,(i,j)=>{if(Math.abs(i-j)>7)return 0;const d=Math.max(Math.hypot(i-3.5,j-3.5)-.8,0)/(2.7+2.2*g);if(d>1.02)return 0;const h=(1-d)*122+((i*5+j*3)%3-1)*5*(d>.02?1:0);return Math.max(10,Math.round(h*g/10)*10)},
    (k,i,j,top)=>{const way=(i==j&&i>3),fall=(j==3||j==2)&&i>4&&n>6;if(way&&top)return[E.stone,E.stoneShade,E.foam];if(fall)return j==3?blue:(top&&k<gr?lawn:sandy);if(top&&k<gr)return(i*3+j)%4?lawn:[E.leaf,E.leafShade,E.leaf];return k%3==1?rock:(k+i+j)%5==0?granite:sandy});
  const Z=5+Math.round(122*g/10)*10,X=-14,Y=-14;
  if(n==9)for(const[x,y]of[[-24,-14],[-6,-24],[-14,-2]])box(X+x*.3,Y+y*.3,Z,7,7,6,linen);
  if(n>9){
    // the house of the Lord: plain stone walls, a flat gold-edged roof and two gold pillars
    const h=n>10?46:18;box(X,Y,Z,24,24,5,rock);box(X-3,Y-3,Z+5,18,18,h,linen);
    if(n>10){win(X-3,Y+15,Z+5,6,24,n>11?shine:dark);for(const o of[-12,12])win(X-3+o,Y+15,Z+26,2.4,10,n>11?shine:hole);for(const o of[-9,5])winR(X+15,Y-3+o,Z+20,2.8,14,n>11?lit:hole);
      box(X-3,Y-3,Z+5+h,20.5,20.5,5,gold);box(X-3,Y-3,Z+10+h,18,18,4,linen);for(const o of[-13,9]){box(X-3+o,Y+17,Z+5,2.4,2.4,34,gold);box(X-3+o,Y+17,Z+39,3.6,3.6,4,clay)}}
    if(n>11){box(X-3,Y-3,Z+14+h,11,11,10,linen);box(X-3,Y-3,Z+24+h,12.6,12.6,4,gold);flame(X-3,Y-3,Z+28+h,1.1)}
  }
  if(n>7)for(const[x,y,z,c]of byDepth([[-30,64,5,red],[8,70,5,gold],[44,52,5,ripe],[66,34,5,red],[72,-20,5,gold]].slice(0,(n-7)*2))){box(x,y,z,3,3,7,leaf);box(x,y,z+7,6,6,5,c);box(x,y,z+12,2.6,2.6,2,linen)}
}
const HP=[[-62,-62],[-50,-51],[-38,-39],[-26,-26],[-14,-14],[-2,-1],[11,11],[24,23],[36,36],[49,48],[61,61]];
function highway(k){
  for(const[x,y]of HP)rd(x,y,0,k?19:15,1,k>1?lawn:flat(E.goldShade));for(const[x,y]of HP)rd(x,y,1.2,k?14.4:11,.3,flat(k?E.stone:E.wallTop));
  if(k)HP.forEach(([x,y],i)=>{box(x-5,y+5,1.6,4.6,4.2,.8,i%2?linen:rock);box(x+5,y-5,1.6,4.6,4.2,.8,i%2?rock:linen)});else HP.forEach(([x,y],i)=>{if(i%2)box(x+(i%4-2)*2,y,1.6,3.4,2.4,1.4,rock)});
  if(k>1)HP.forEach(([x,y],i)=>{const c=[red,gold,ripe][i%3];for(const o of[-1,1]){box(x+o*13,y-o*13,1.6,1.6,1.6,3,leaf);box(x+o*13,y-o*13,4.6,3,3,2.6,c)}});
}
// The temple by the river, in eleven steps. The door faces right, where the water runs out.
function riverTemple(n){
  box(0,0,0,63,63,7,rock);for(const k of[-44,-14,16,44]){box(k,63,2,6,.4,3,stoneF);box(63,k,2,.4,6,3,stoneF)}
  if(n<3){for(let i=0;i<4;i++)for(let j=0;j<4;j++)if((i*3+j)%4)box(-45+i*30,-45+j*30,7,13,13,.6,(i+j)%2?flat(E.stoneShade):flat(E.wallTop));
    if(n<2)for(const[x,y,a,b,h]of byDepth([[-46,-50,12,7,26],[-52,-14,6,12,16],[-14,-44,12,6,10],[-20,-8,9,9,12],[14,-22,12,8,7],[-34,28,8,12,9],[6,18,10,8,14],[42,2,8,10,6],[28,42,10,7,8],[-6,46,8,8,5]]))box(x,y,7,a,b,h,(x+y)%3?wall:rock);
    else for(const[x,y]of[[-44,-44],[-20,-46],[-46,-20]])for(let i=0;i<3;i++)box(x,y,7+i*7,10-i*2,8-i,7,i%2?wall:rock);
    return}
  box(0,0,7,60,60,.6,flat(E.wallTop));
  const H=n<4?9:n<5?18:26;
  box(0,-57,7,60,4,H,wall);box(-57,0,7,4,60,H,wall);if(n>4){box(0,-57,7+H,61,5,3,rock);box(-57,0,7+H,5,61,3,rock)}
  if(n>4){box(-18,-14,7.6,38,30,5,rock);box(-18,-14,12.6,35,27,4,linen);for(let i=0;i<3;i++)box(20+i*5,-14,7.6,3,13,7.5-i*2.5,rock)}
  if(n>6){
    const h=n>7?66:34;
    box(-26,-14,16.6,25,21,h,linen);for(const z of n>7?[30,56]:[30])for(const x of[-42,-26,-10]){win(x,7,z,3.4,13,n>8?shine:hole)}
    if(n>7){box(-26,-14,82.6,28,24,5,gold);for(const x of[-46,-32,-18,-4])box(x,-14,87.6,3,24,4,linen)}
    const p=n>7?82:22;box(6,-14,16.6,8,23,p,wall);winR(14,-14,16.6,9,Math.min(p-4,44),n>8?lit:dark);if(n>7){box(6,-14,98.6,10,25,5,gold);winR(14.2,-14,68,4,14,n>8?shine:hole);box(6,-14,103.6,7,21,3,linen)}
    if(n>7)for(const y of[-31,3]){box(18,y,16.6,3,3,50,gold);box(18,y,66.6,4.6,4.6,5,clay)}
    if(n>10){for(const y of[-28,0]){box(6,y,106.6,3,3,7,gold)}box(6,-14,106.6,8,14,8,linen);box(6,-14,114.6,9.6,15.6,4,gold)}
    if(n>10)for(const x of[-42,-26,-10]){box(x,7.6,20,1.4,.4,7,wood);box(x,7.6,26,4,.4,3,leaf)}
  }
  if(n>8){box(-18,38,7.6,17,13,5,rock);box(-18,38,12.6,13,10,10,rock);box(-18,38,22.6,15,12,3,linen);flame(-18,38,25.6,1.15)}
  if(n>9){box(41,-14,7.7,22,7,.5,flat(E.water));for(const x of[30,46,56])box(x,-12+(x%3)*2,8.3,4,.8,.2,pearl)}
  // front walls, with a gate on each side
  const fw=(p,l)=>{box(p,57,7,l,4,H,wall);if(n>4)box(p,57,7+H,l+.6,5,3,rock)},rw=(p,l)=>{box(57,p,7,4,l,H,wall);if(n>4)box(57,p,7+H,5,l+.6,3,rock)};
  rw(-46,15);if(n>9){box(62,-14,0,2.4,8,8.4,water);box(64.6,-16,1,.3,1.2,6,pearl)}rw(n>5?35:26.5,n>5?26:34.5);fw(-38,22);fw(38,22);
  if(n<6){return}
  for(const y of[-29,1]){box(57,y,7,6,5,40,linen);box(57,y,47,7,6,4,gold)}if(n>6){box(57,-14,41,5,12,6,linen)}
  for(const x of[-14,14]){box(x,57,7,5,6,40,linen);box(x,57,47,6,7,4,gold)}box(0,57,41,12,5,6,linen);
}
const RV=[[-62,-52,.62],[-50,-51,.66],[-37,-49,.72],[-24,-45,.78],[-12,-38,.84],[-3,-28,.9],[3,-16,.96],[7,-3,1.02],[10,11,1.08],[14,25,1.14],[20,38,1.2],[28,50,1.25],[37,61,1.28],[46,71,1.28]];
function templeRiver(k){
  flowAlong(k>1?RV:RV.map(([x,y,q])=>[x,y,q*.85]),k>1?17:15,k>1?lawn:rock,k>1?E.water:E.goldShade,k>1);
  if(k<2)RV.forEach(([x,y],i)=>{if(i%2)box(x+(i%4-2)*3,y,1.6,5,3.4,1.6,rock)});
  if(k==1)for(const[x,y,q]of RV)rd(x,y,1.7,7*q,.2,flat(E.water));
  if(k>1){RV.forEach(([x,y],i)=>{if(i%2)box(x+(i%4-2)*3,y,2,5,.9,.2,pearl)});for(const[x,y,c]of[[2,-6,gold],[12,18,clay],[24,46,gold]]){box(x,y,2,4.4,2,1.6,c);box(x-5.4,y,2,1.6,2.8,1.8,c)}}
}
function bone(x,y,l,u){const b=(o,p,a,c,h)=>u?box(x+p,y+o,3,c,a,h,linen):box(x+o,y+p,3,a,c,h,linen);b(0,0,l,1.8,3);for(const o of[-l,l])for(const p of[-2.6,2.6])b(o,p,2.4,2.2,4.4)}
function ribs(x,y){box(x,y,3,19,2,3.4,linen);for(let i=0;i<4;i++){const o=-14+i*9;box(x+o,y-9,3,1.6,1.8,13,linen);box(x+o,y-5,15,1.6,5,2.6,linen);box(x+o,y+4,15,1.6,5,2.6,linen);box(x+o,y+9,3,1.6,1.8,13,linen)}}
// Valley floor. on: green again.
function boneValley(on){
  rd(0,0,0,82,3,on?lawn:sandy);
  if(!on){for(const[x,y,a,b]of[[-40,30,12,1],[20,-52,1,12],[46,30,10,1]])box(x,y,3,a,b,.2,flat(E.goldDome));bone(-44,-34,11);bone(8,-58,9,1);ribs(-14,-14);bone(44,-30,10,1);bone(-54,16,9,1);bone(20,14,12);ribs(36,40);bone(-22,42,11);bone(-2,64,9)}
  else{const F=[red,gold,ripe,linen];for(const[x,y,i]of byDepth([[-50,-22,0],[-34,-44,1],[-10,-56,2],[14,-46,3],[44,-34,0],[-60,6,2],[-28,-14,3],[0,-22,0],[28,-12,1],[58,-4,2],[-44,30,1],[-14,14,2],[12,8,3],[40,18,0],[-26,48,0],[2,40,1],[26,42,2],[50,44,3],[6,66,0]])){box(x,y,3,2.6,2.6,7+(i%2)*4,leaf);box(x,y,10+(i%2)*4,6,6,5,F[i]);box(x,y,15+(i%2)*4,2.6,2.6,2,i==1?linen:gold)}}
}
function wolfAt(x,y,z){const c=[E.stoneShade,E.woodLight,E.stone];box(x-22,y+4,z,11,3,4,c);box(x,y,z,20,9,15,c);box(x+8,y+13,z,9,3.4,5,c);box(x+22,y,z+8,8,8,13,c);box(x+31,y,z+9,5,4.4,6,c);box(x+36.2,y,z+13,.6,2,2.2,dark);for(const j of[-5,5])box(x+21,y+j,z+21,2.4,2,5,c);box(x+27,y+8.2,z+15,1.3,.4,2.2,dark)}
// The tree beside the water, full of fruit.
function waterTree(){
  for(const[x,y,a,b]of[[22,4,14,6],[4,22,6,14],[-19,6,12,6],[6,-19,6,12]])box(x,y,0,a,b,6,wood);box(0,0,0,14,14,8,wood);box(0,0,8,10,10,78,wood);box(12,2,56,12,4.4,8,wood);box(2,12,62,4.4,12,8,wood);
  const T=z=>z+18;rd(0,0,T(64),58,20,leaf);rd(0,0,T(84),50,19,leaf);rd(0,0,T(103),38,16,leaf);rd(0,0,T(119),23,11,leaf);
  const F=[clay,gold,ripe];[[-18,69],[-2,75],[15,68]].forEach(([i,k],n)=>{box(i,58,T(k),5,1,9,F[n%3]);box(58,-i,T(k+2),1,5,9,F[(n+1)%3])});[[-35,70],[35,71]].forEach(([i,k],n)=>{box(i,44,T(k),4.6,1,8.6,F[(n+2)%3]);box(44,-i,T(k),1,4.6,8.6,F[n%3])});
  [[-12,89],[10,92]].forEach(([i,k],n)=>{box(i,50,T(k),4.4,1,8,F[(n+1)%3]);box(50,-i,T(k),1,4.4,8,F[(n+2)%3])});for(const i of[-7,8]){box(i,38,T(107),4,1,7.4,F[i>0?0:1]);box(38,-i,T(107),1,4,7.4,F[i>0?2:0])}
}
Object.assign(S,{
  // --- new: Psalms ---
  songHill1(){songHill(1)},songHill2(){songHill(2)},songHill3(){songHill(3)},songHill4(){songHill(4)},songHill5(){songHill(5)},songHill6(){songHill(6)},songHill7(){songHill(7)},songHill8(){songHill(8)},songHill9(){songHill(9)},songHill10(){songHill(10)},
  songBed(){rd(0,0,0,84,3,rock);rd(0,0,3,75,1.4,lawn)},
  songStream(){const P=[[-34,-62],[-32,-50],[-27,-38],[-20,-26],[-11,-15],[-2,-4],[6,8],[13,21],[18,34],[22,47],[25,60]];flowAlong(P,12,lawn,E.water);P.forEach(([x,y],i)=>{if(i%2)box(x,y,1.7,.9,4,.2,pearl)})},
  songShoots(){clump(0)},songBuds(){clump(1,linen)},songRed(){clump(2,clay,red)},songGold(){clump(2,gold,linen)},songPurple(){clump(2,ripe,grape)},songWhite(){clump(2,linen,gold)},songMixed(){clump(2,red,gold,ripe)},
  smallHarp(){box(0,0,0,24,12,8,rock);lyre(0,0,8,1,0)},
  cedarYoung(){cedar(.62,3)},cedarTall(){cedar(1.15,6)},
  // --- new: Isaiah ---
  lordsHill1(){lordsHill(1)},lordsHill2(){lordsHill(2)},lordsHill3(){lordsHill(3)},lordsHill4(){lordsHill(4)},lordsHill5(){lordsHill(5)},lordsHill6(){lordsHill(6)},lordsHill7(){lordsHill(7)},lordsHill8(){lordsHill(8)},lordsHill9(){lordsHill(9)},lordsHill10(){lordsHill(10)},lordsHill11(){lordsHill(11)},lordsHill12(){lordsHill(12)},
  highway1(){highway(0)},highway2(){highway(1)},highway3(){highway(2)},
  plainStump(){rd(0,0,0,36,3,soil);rd(0,0,3,16,24,wood);rd(0,0,27.1,13,0,flat(E.goldDome));rd(0,0,27.3,7,0,flat(E.woodLight));for(const[x,y,a,b]of[[20,6,10,4],[4,20,4,10],[-18,14,7,4]])box(x,y,3,a,b,7,wood)},
  wolfLamb(){rd(0,0,0,70,3,lawn);wolfAt(0,-30,3);lambAt(-14,32,3,1.15);for(const[x,y,c]of[[-52,2,red],[52,4,gold],[36,36,ripe]]){box(x,y,3,2,2,5,leaf);box(x,y,8,4,4,4,c)}},
  // --- new: Ezekiel ---
  riverTemple1(){riverTemple(1)},riverTemple2(){riverTemple(2)},riverTemple3(){riverTemple(3)},riverTemple4(){riverTemple(4)},riverTemple5(){riverTemple(5)},riverTemple6(){riverTemple(6)},riverTemple7(){riverTemple(7)},riverTemple8(){riverTemple(8)},riverTemple9(){riverTemple(9)},riverTemple10(){riverTemple(10)},riverTemple11(){riverTemple(11)},
  templeRiver1(){templeRiver(0)},templeRiver2(){templeRiver(1)},templeRiver3(){templeRiver(2)},
  boneValley1(){boneValley(0)},boneValley2(){boneValley(1)},
  // --- new: Psalm 1 ---
  waterTree(){waterTree()},
  psalmSpring(){box(0,0,0,63,63,1.4,lawn);rd(20,30,1.4,27,3,rock);rd(20,30,4.5,22,.3,flat(E.water));box(6,18,4.5,9,8,9,rock);box(4,16,13.5,6,5,5,rock);box(12,26.2,4.8,3,1,8,water);for(const[x,y,l]of[[26,32,5],[16,40,4],[32,24,3]])box(x,y,5,l,.9,.2,pearl)},
});
// ---------- batch 14 helpers ----------
// Draws the listed pieces from back to front. Each entry: [x, y, drawing].
function pile(L){for(const[,,f]of byDepth(L.slice()))f()}
// Small tent for the great camp. c: cloth, s: stripe.
function tinyTent(x,y,z,c,s){box(x,y,z,11,9,3,c);box(x,y,z+3,11,9,1,[c[0],c[1],c[0]],17);box(x,y+4.8,z+11,11,.6,1.8,s);for(let i=0;i<3;i++)box(x+11.3,y,z+i*4,.5,4.4*(1-i/3),4,hole)}
// Tall tribe standard. on: with its gold star.
function standard(x,y,z,h,c,on){box(x,y,z,1.8,1.8,h,wood);box(x+10,y,z+h-24,9,1,20,c);box(x+10,y+1.2,z+h-24,9,.3,3,gold);if(on)box(x+10,y+1.2,z+h-15,3.4,.3,6,c==gold?clay:gold);box(x,y,z+h,3,3,3.4,gold)}
// The camp of the twelve tribes, with the tabernacle in the middle, in ten steps.
function tribeCamp(n){
  box(0,0,0,63,63,5,sandy);box(0,0,5,60,60,.4,flat(E.wallTop));
  for(const[x,y]of[[-54,-54],[54,-52],[-52,54],[20,54]])box(x,y,5.4,4,3,2,rock);
  const lanes=()=>{box(0,0,5.4,7,58,.3,flat(E.stone));box(0,0,5.4,58,7,.3,flat(E.stone))};if(n>7)lanes();
  const sides=[[ [44,-30],[44,0],[44,30],gold,[E.goldDome,E.goldShade,E.goldShine],flat(E.woodLight)],[[-30,46],[0,46],[30,46],clay,linen,flat(E.roofLight)],[[-47,-24],[-47,6],[-47,34],ripe,[E.woodLight,E.wood,E.goldDome],flat(E.goldShine)],[[-24,-47],[6,-47],[34,-47],leaf,linen,flat(E.leaf)]];
  const L=[],put=(x,y,f)=>L.push([x,y,f]);
  sides.forEach(([a,b,d,c,cloth,st],k)=>{
    if(n<k+3){if(!k)put(44,0,()=>tinyTent(44,0,5,cloth,st));return}
    for(const[x,y]of[a,b,d])put(x,y,()=>tinyTent(x,y,5,cloth,st));
    const p=[[58,46],[-52,58],[-58,-44],[46,-58]][k],q=[p[0]-(k%3?0:6),p[1]];put(q[0],q[1],()=>standard(q[0],q[1],5,n>7?(k==2?96:66):46,c,n>7));
    if(n>7)for(const[x,y]of[a,b,d])put(x-8,y+13,()=>{box(x-8,y+13,5,1,1,22,wood);box(x-4,y+13,18,4,.7,8,c)});
  });
  put(0,0,()=>{
    if(n<2){box(-4,8,5.4,9,2.4,3,dark);box(-4,8,5.4,2.4,9,3,wood);flame(-4,8,8,.9);return}
    // linen court, with the holy tent inside
    box(0,0,5.4,30,24,3,rock);box(0,0,8.4,28,22,.4,flat(E.goldShine));
    box(0,-22,8.4,29,1,15,linen);box(-28,0,8.4,1,22,15,linen);for(const o of[-28,-9,9,28])box(o,-22,8.4,1.4,1.4,18,gold);
    const h=n>4?30:24;box(-10,-4,8.8,16,12,h,n>4?gold:linen);box(-10,-4,8.8+h,17.4,13.4,4,n>5?dark:linen);if(n>5)box(-10,-4,12.8+h,15.4,11.4,1.6,wood);
    if(n>4)for(const o of[-19,-1])box(-10+o+10,8.2,8.8,2,.6,h,linen);
    box(6.4,-4,8.8,.7,8,h-3,ripe);for(const y of[-12,4])box(8,y,8.8,1.6,1.6,h,gold);
    if(n>8){box(17,8,8.8,6,6,7,bronze);flame(17,8,15.8,.8)}
    box(0,22,8.4,29,1,9,linen);for(const o of[-28,-9,9,28])box(o,22,8.4,1.4,1.4,11,gold);for(const s of[-14,14])box(28,s,8.4,1,8,9,linen);
  });
  if(n<7)return pile(L);
  pile(L);
  // the cloud that rests over the tent, brighter and wider with each step
  const cl=cloud;
  if(n<8){cl(-10,-4,54,.72);return}
  if(n<9){cl(-22,4,54,.78);cl(4,-12,56,.86);return}
  if(n>9)rd(-10,-4,50,27,5,gold);
  cl(-28,8,n>9?56:54,.72);cl(10,-24,n>9?56:54,.72);cl(-10,-6,n>9?62:58,.98);
  if(n>9)star(-8,8,86,.9);
}
const snakeC=[E.roofLight,E.roofDark,E.clayT];
// Bronze snake on a pole. on: with the snake.
function serpent(on){
  rd(0,0,0,48,4,sandy);rd(0,0,4,32,6,rock);rd(0,0,10,20,6,wall);
  box(0,0,16,5,5,on?122:60,wood);if(!on){box(26,20,4,20,4,5,woodL);box(-24,28,4,9,7,6,clay);box(-24,28,10,6,4,4,gold);return}
  // coils climb the pole, front faces only where they pass in front
  for(let i=0;i<5;i++){const z=34+i*18;box(-9,1,z+6,4,8,8,snakeC);box(0,9,z,13,4,8,snakeC);box(9,1,z+9,4,8,8,snakeC);box(0,9,z+3,11,4.4,1.6,gold)}
  box(-9,4,124,4,6,14,snakeC);box(-4,6,136,9,6,9,snakeC);box(5,6,143,5,6,18,snakeC);box(14,6,158,15,8,12,snakeC);box(12,6,170,10,6,3,gold);box(20,14.2,163,2,.5,3.6,hole);box(29.2,9,163,.5,2,3.6,hole);box(34,6,160,5,1.4,2,clay);
  box(14,10,30,9,3.4,5,snakeC);box(24,10,28,4,2.4,4,snakeC);
}
// The river Jordan, corner to corner. k: 0 low banks, 1 full, 2 with a dry crossing.
const JR=[[-54,53],[-46,44],[-38,36],[-28,29],[-18,21],[-8,12],[2,3],[11,-7],[20,-17],[29,-26],[39,-34],[47,-43],[54,-52]];
function jordan(k){
  for(const[x,y]of JR)rd(x,y,0,k?13.4:11,1,k?lawn:flat(E.goldShade));for(const[x,y]of JR)rd(x,y,1.2,k?10.4:9,.3,flat(k?E.water:E.waterShine));
  JR.forEach(([x,y],i)=>{if(i%2)box(x-2,y+1,1.7,3.6,.8,.2,pearl)});
  if(k)for(const[x,y]of[[-44,58],[-24,38],[4,17],[23,-4],[43,-26]]){box(x,y,1,.8,.8,6,leaf);box(x+2.4,y,1,.8,.8,4.4,leaf);box(x-2.2,y,1,.8,.8,5,leaf);box(x,y,7,1.1,1.1,2.6,wood)}
}
// Mount Nebo: a broad hill with a path that turns back and forth up to a lookout, in ten steps.
const NP=[[8,8,1],[7,8,1],[6,8,2],[5,8,3],[4,8,4],[3,8,5],[3,7,6],[4,7,6],[5,7,7],[6,6,7],[7,5,7],[7,4,8],[6,4,9],[5,4,10],[4,4,11],[3,4,12]];
function nebo(n){
  rd(0,0,0,84,5,n>3?lawn:sandy);
  const g=[0,.12,.26,.4,.55,.7,.85,1,1,1,1][n],way=[0,0,0,3,5,8,11,16,16,16,16][n],m={};NP.forEach(([i,j,h],q)=>m[i+'_'+j]=[h,q]);
  const top=(i,j)=>i>0&&i<4&&j>0&&j<4;
  vox(-6,-6,5,9,8,10,(i,j)=>{if(Math.abs(i-j)>6)return 0;const p=m[i+'_'+j],d=Math.hypot(i-2,j-2);let h=p?p[0]*10:top(i,j)?130:128-d*15.5+((i*5+j*3)%3-1)*5;return Math.max(d>8?0:10,Math.round(h*g/10)*10)},
    (k,i,j,t)=>{const p=m[i+'_'+j];if(t&&p&&p[1]<way)return[E.stone,E.stoneShade,E.foam];if(t&&top(i,j)&&n>7)return[E.stone,E.stoneShade,E.wallTop];if(t&&k<(n>8?9:n>5?6:n>3?3:0))return(i*3+j)%4?lawn:young;return k%4==2?rock:(k*2+i+j)%5==0?ash:sandy});
  const X=-38,Y=-38,Z=5+Math.round(13*g)*10;
  if(n>7){// the lookout: a paved top with a low wall, a stone seat and a tree
    box(X,Y,Z,25,25,3,rock);box(X,Y,Z+3,23,23,.4,flat(E.foam));box(X,Y-22,Z+3,25,3,9,wall);box(X-22,Y,Z+3,3,25,9,wall);
    if(n>8){box(X-8,Y-8,Z+3,4.4,4.4,30,wood);rd(X-8,Y-8,Z+30,24,9,leaf);rd(X-10,Y-10,Z+39,18,8,leaf);rd(X-11,Y-11,Z+47,10,6,leaf)}else box(X-8,Y-8,Z+3,2.4,2.4,16,young);
    if(n>9){box(X+4,Y+11,Z+3,11,4.4,6,rock);box(X+4,Y+11,Z+9,12,5,2,linen);box(X+1,Y+11,Z+11,6,5.2,2,ripe);box(X+18,Y+6,Z+3,1.2,1.2,32,wood);box(X+20,Y+6,Z+34,3,1.2,2,wood)}
    for(const o of n>9?[-18,-9,9,18]:[-18,18]){box(X+o,Y+22,Z+3,3.4,3,9,wall)}for(const o of n>9?[-18,-9,18]:[-18,18])box(X+22,Y+o,Z+3,3,3.4,9,wall);
    if(n>9){box(X-14,Y+22,Z+12,9,3.4,2.4,rock);box(X+14,Y+22,Z+12,9,3.4,2.4,rock);box(X+22,Y-14,Z+12,3.4,9,2.4,rock);}
  }
  if(n>5)for(const[x,y,c]of byDepth([[72,-14,gold],[30,72,red],[-22,76,ripe],[78,22,ripe]].slice(0,n>8?4:2))){box(x,y,5,2.6,2.6,7,leaf);box(x,y,12,5.4,5.4,5,c);box(x,y,17,2.4,2.4,2,linen)}
}
// Tall whitewashed stones with the law written on them.
function lawStones(n){rd(0,0,0,58,4,rock);const L=[[-26,-14,66],[6,-24,82],[30,4,58]].slice(0,n>1?3:1);for(const[x,y,h]of byDepth(L)){box(x,y,4,13,7,h,linen);box(x,y,4+h,10,5.4,5,linen);for(let i=0;i<Math.floor(h/10)-1;i++)box(x,y+7.2,12+i*10,9-(i%3)*1.6,.4,2.6,flat(E.window))}
  if(n>1){box(-8,32,4,20,13,14,rock);box(-8,32,18,17,10,5,wall);flame(-8,32,23,1)}}
// Jericho, in nine steps: the walls go up, fall in chapter 6, and turn into a garden round the gate and Rahab's house.
function jericho(n){
  const G9=n>5;rd(0,0,0,84,6,G9?lawn:sandy);rd(0,0,6,76,6,rock);rd(0,0,12.1,72,0,flat(n>6?E.bush:E.wallTop));
  const z=12,H=[0,10,28,50,58][n]||0,K=48,up=n<5,cren=(x,y)=>box(x,y,z+H,4.4,4.4,7,wall);
  const seg=(x,y,a,b)=>{if(H>20)bricks(x,y,z,a,b,H,Math.round(H/9),Math.min(a,b)<8&&b>a?2:5);else box(x,y,z,a,b,H,rock)};
  const house=(x,y,a,b,h,k)=>{box(x,y,z,a,b,h,wall);win(x-a*.4,y+b,z+h*.45,3,8,hole);winR(x+a,y,z+h*.45,3,8,hole);box(x,y,z+h,a+2,b+2,4,k?clay:rock);box(x,y,z+h+4,a-1,b-1,1,rock)};
  const rubble=L=>{for(const[x,y,a,b,h,q=0]of byDepth(L))box(x,y,z+q,a,b,h,(x*3+y)%4?wall:rock)};
  const palmy=(x,y,s)=>palmAt(x,y,z,s);
  // back walls
  if(up){seg(0,-K,K+4,6);seg(-K,0,6,K+4);if(n>3){for(const o of[-44,-28,-12,4,20,36])cren(o,-K);for(const o of[-28,-12,4,20,36])cren(-K,o)}}
  else if(n<7)rubble([[-46,-44,10,8,26],[-30,-48,9,6,16],[-12,-46,12,7,9],[10,-50,8,6,13],[28,-46,10,8,7],[-48,-24,7,10,15],[-46,-2,8,9,8],[-50,18,6,9,12],[-44,36,8,8,6]]);
  else{rubble([[-46,-46,10,8,24],[-30,-48,9,6,14],[-48,-26,7,10,13],[2,-50,12,5,7],[-50,10,5,12,7]]);palmy(-24,-28,n>8?1.15:n>7?.95:.7);if(n>7)palmy(8,-34,n>8?.95:.7)}
  // inside
  if(n==3)house(-16,-14,15,12,30);
  if(n==4)for(const[x,y,a,b,h,k]of byDepth([[-24,-24,14,12,58,1],[6,-26,13,11,46,0],[-26,4,12,12,44,0],[2,2,14,12,36,1]]))house(x,y,a,b,h,k);
  if(n==5)rubble([[-20,-18,10,8,14],[2,-24,8,10,9],[-24,8,9,8,8],[-2,2,12,9,11],[8,-6,7,6,18],[-10,24,9,6,6],[20,-10,8,7,8]]);
  if(n>6){if(n>7){rd(-12,2,z,17,4,rock);rd(-12,2,z+4.2,13,0,flat(E.water));box(-12,2,z+4,2.4,2.4,10,rock);rd(-12,2,z+14,5.4,2.4,blue)}
    for(const[x,y,c]of byDepth([[-34,20,red],[-32,-8,gold],[8,-12,ripe],[-14,30,gold],[14,6,red],[2,24,ripe]].slice(0,n>7?6:3))){box(x,y,z,2.6,2.6,7,leaf);box(x,y,z+7,6,6,5,c);box(x,y,z+12,2.6,2.6,2,c==gold?linen:gold)}}
  // right-hand wall, with Rahab's house standing on it
  const rahab=()=>{const h=n>2?50:28;bricks(K,-22,z,9,17,h,5,3);if(n<3){box(K,-22,z+h,12,19,18,wall);winR(K+12,-22,z+h+5,4,8,hole);box(K,-22,z+h+18,14,21,4,clay);box(K+12.6,-22,z+h-16,.6,1.6,20,clay);return}
    box(K,-22,z+h,12,19,32,wall);box(K,-22,z+h+32,14.4,21.4,5,clay);box(K,-22,z+h+37,11,18,1.4,rock);win(K-4,-2.8,z+h+11,3.4,11,n>8?shine:hole);const w=n>8?lit:hole;winR(K+12,-30,z+h+10,4,12,w);winR(K+12,-13,z+h+10,4,12,w);
    // the red cord
    box(K+13,-13,z+h+8,1,5.4,2.4,wood);box(K+13.6,-13,z+h-36,.8,1.8,45,[E.roofDark,E.roofDark,E.roofLight]);box(K+13.8,-13,z+h-39,1,2.8,4,clay);
    if(n>7){for(const y of[-34,-24])plant(K-3,y,z+h+38,y<-30?red:ripe);box(K,-12,z+h+38,1.4,1.4,18,wood);box(K,-33,z+h+38,1.4,1.4,18,wood);box(K,-22,z+h+56,13,16,2.6,linen)}};
  if(n>1){if(up)seg(K,-45,6,7);rahab()}else seg(K,-22,6,24);
  if(up){seg(K,24,6,28);if(n>3)for(const o of[4,20,36])cren(K,o)}
  else rubble(n>6?[[50,18,8,9,14],[56,36,8,7,6]]:[[48,8,8,8,20],[50,26,9,8,12],[60,18,8,9,6],[46,42,9,8,8],[62,36,7,7,5]]);
  // front wall and the great gate
  const gate=()=>{const h=[0,14,34,62,72,72,72,72,72,72][n],T=(x)=>{bricks(x,K,z,12,11,h,Math.max(2,Math.round(h/11)),2);if(n>2){box(x,K,z+h,14,13,5,rock);if(n>3)for(const i of[-9,9])for(const j of[-8,8])box(x+i,K+j,z+h+5,4,4,7,wall)}};
    T(-28);if(n>2){box(-4,K-3,z,13,2,44,hole);if(n<6)for(const o of[-6.4,6.4]){box(-4+o,K+1,z,6,1.4,42,dark);for(const q of[10,28])box(-4+o,K+2.6,z+q,6,.4,2.4,bronze)}else{box(-4,K-.8,z,12,.6,40,flat(E.goldShine));for(const o of[-12,12])box(-4+o,K+8,z,1.4,7,40,woodL)}
      box(-4,K,z+44,13,9,18,wall);box(-4,K+9.2,z+50,8,.4,6,rock)}T(20);
    if(n>8){garland(-4,K+10,z+46,13,7);for(const x of[-28,20]){box(x,K+11.4,z+30,6,.7,28,x<0?ripe:gold);box(x,K+12.2,z+37,3.4,.4,4,x<0?gold:clay)}}};
  if(up){seg(-46,K,7,6);gate();seg(42,K,10,6);if(n>3){cren(-48,K);cren(42,K)}}
  else{rubble([[-50,46,8,8,n>6?10:18]]);gate();rubble([[42,50,9,7,n>6?9:18],[40,60,7,5,5]])}
  if(n==5)rubble([[-42,62,8,6,7,-6],[-14,68,9,6,6,-6],[14,66,8,6,8,-6],[66,-4,7,8,6,-6]]);
  if(n>5){for(const[x,y]of[[-58,50],[56,52]])box(x,y,6,7,6,8,leaf);if(n>7)for(const[x,y,c]of byDepth([[-40,66,red],[34,70,gold],[72,18,ripe],[70,-22,gold]])){box(x,y,6,2.6,2.6,7,leaf);box(x,y,13,6,6,5,c)}}
}
// The land marked out for the twelve tribes. k: 0 boundary stones, 1 green, 2 ripe.
function tribeFields(k){
  box(0,0,0,63,63,2,k?lawn:sandy);
  for(let j=0;j<4;j++)for(let i=0;i<3;i++){const x=-41+i*41,y=-46.5+j*31,q=(i+j*2)%4;
    box(x,y,2,18,13,1.4,soil);if(k<1){for(let r=0;r<3;r++)box(x,y-8+r*8,3.4,16,1,.5,flat(E.wood));continue}
    const c=k<2?[leaf,young,leaf,young][q]:[gold,leaf,[E.goldShine,E.goldDome,E.foam],young][q];
    for(let r=0;r<3;r++){box(x,y-8+r*8,3.4,16.6,2.4,k<2?5:8,c);if(k>1&&q%2)for(const o of[-11,-3,5,13])box(x+o,y-8+r*8,11.4,2,2,3,q>2?ripe:clay)}}
  for(let j=0;j<5;j++)for(let i=0;i<4;i++)if((i+j)%2||k<1)box(-60.5+i*40.4,-60.5+j*30.3,2,2.4,2.4,8,rock);
}
function twelveStones(n){rd(0,0,0,52,3,n>1?lawn:sandy);const L=[];for(let i=0;i<12;i++){const t=i/12*6.283+.2;L.push([Math.cos(t)*37,Math.sin(t)*37,i])}for(const[x,y,i]of byDepth(L)){const h=20+(i*5%4)*6;const c=[rock,wall,granite][i%3];box(x,y,3,8.4-(i%2),7+(i%3)*.8,h,c);box(x-1,y-1,3+h,5.6,5,5,c)}}
function hornAt(x,y,z,s){[[0,0,3],[5,1,3.6],[11,3,4.4],[17,7,5.4],[22,13,6.8]].forEach(([o,h,r])=>box(x+o*s,y,z+h*s,3.6*s,r*.6*s,r*1.5*s,o>20?gold:[E.stone,E.stoneShade,E.goldShine]))}
// The judges' hilltop: stone terraces, Deborah's palm and two watchtowers, in eight steps.
function tower(x,y,z,s,f,on){
  const H=62*s;bricks(x,y,z,17*s,17*s,H,6,2);win(x,y+17*s+.6,z,5*s,16*s,on?dark:hole);winR(x+17*s+.6,y,z+34*s,3*s,10*s,on?lit:hole);win(x+2,y+17*s+.6,z+38*s,3*s,10*s,on?shine:hole);
  box(x,y,z+H,21*s,21*s,5*s,wood);if(!f)return;for(const i of[-17,17])for(const j of[-17,17])if(i+j<30)box(x+i*s,y+j*s,z+H+5*s,2*s,2*s,26*s,woodL);if(on)flame(x,y,z+H+5*s,1.1*s);box(x+17*s,y+17*s,z+H+5*s,2*s,2*s,26*s,woodL);
  for(const j of[19]){box(x,y+j*s,z+H+13*s,19*s,1*s,3*s,wood);box(x+j*s,y,z+H+13*s,1*s,19*s,3*s,wood)}thatch(x,y,z+H+31*s,22*s,22*s,16*s)}
function bigPalm(x,y,z,s){for(let i=0;i<9;i++){const r=(8.4-i*.42)*s;box(x+i*.5*s,y-i*.5*s,z+i*11*s,r,r,8*s,i%2?wood:woodL);box(x+i*.5*s,y-i*.5*s,z+(i*11+8)*s,r+1.4*s,r+1.4*s,3*s,dark)}
  const X=x+4*s,Y=y-4*s,Z=z+99*s,F=[[-1,0],[0,-1],[-.72,-.72],[.75,-.75],[-.75,.75],[1,0],[0,1],[.72,.72]];
  box(X,Y,Z-4*s,8*s,8*s,10*s,leaf);for(const[i,j]of F)for(let k=0;k<5;k++){const w=(k>3?5:8)*s,d=6+k*9.6;box(X+i*d*s,Y+j*d*s,Z+([4,9,8,2,-8][k])*s,Math.max(w,Math.abs(i)*6.4*s),Math.max(w,Math.abs(j)*6.4*s),(k>3?10:6)*s,(k+(i>0))%2?leaf:lawn)}
  box(X,Y,Z+10*s,8*s,8*s,5*s,young);for(const[i,j]of[[12,4],[4,12],[13,13]])box(X+i*s,Y+j*s,Z-13*s,4.4*s,4.4*s,12*s,i==j?clay:[E.roofDark,E.woodDark,E.roofLight])}
function judgesHill(n){
  const T=(x,y,z,a,h)=>{bricks(x,y,z,a,a,h,2,Math.round(a/8));box(x,y,z+h,a,a,3,lawn)};
  if(n<2){rd(0,0,0,84,5,lawn);vox(-8,-8,5,7,9,7,(i,j)=>Math.max(0,Math.round((40-Math.hypot(i-2.6,j-2.6)*9)/7)*7),(k,i,j,t)=>t?lawn:(k+i+j)%3?rock:wall);return}
  box(0,0,0,63,63,3,lawn);T(-4,-4,3,56,12);
  T(-14,-14,18,40,14);
  if(n>2){T(-24,-24,35,27,12);if(n<4){box(-26,-26,50,3,3,20,wood);for(const[i,j]of[[-1,0],[0,-1],[1,0],[0,1]])box(-26+i*8,-26+j*8,66,7,7,5,leaf)}}
  // steps up the left-hand side
  if(n>2){for(let i=0;i<4;i++)box(-24,5+i*3.4,35,8,2,12-i*3,rock);for(let i=0;i<5;i++)box(-16,28+i*3.4,18,8,2,15-i*3,rock);for(let i=0;i<4;i++)box(-8,54+i*2.4,3,9,1.4,12-i*3,rock)}
  const A=[];
  if(n>3)A.push([-26,-26,()=>bigPalm(-27,-27,50,n>4?1.12:.8)]);
  if(n>3)A.push([-12,-10,()=>{box(-9,-14,50,9,8,7,rock);box(-9,-20,57,9,2,12,rock);box(-9,-13,57,8,6,2,ripe)}]);
  if(n>5)A.push([26,-32,()=>tower(27,-32,21,.62,n>6,n>7)]);
  if(n>6)A.push([-34,30,()=>tower(-40,28,18,.52,1,n>7)]);
  if(n>4)for(const[x,y,z,c]of[[14,14,35,red],[18,-2,35,gold],[2,18,35,ripe],[44,20,18,gold],[44,-4,18,ripe],[24,44,18,red],[8,46,18,gold]].slice(0,n>6?7:4))A.push([x+20,y+20,()=>{box(x,y,z,2.6,2.6,6,leaf);box(x,y,z+6,6,6,5,c);box(x,y,z+11,2.6,2.6,2,c==gold?linen:gold)}]);
  if(n>7)for(const[x,y,z]of[[-12,42,18],[2,42,18],[42,42,18]])A.push([x+30,y+30,()=>{box(x,y,z,3,3,10,rock);flame(x,y,z+10,.6)}]);
  pile(A);
}
// Winepress cut in the rock. on: with Gideon's wheat hidden in it.
function winepress(on){rd(0,0,0,74,3,lawn);box(-6,-6,3,50,44,14,rock);box(-6,-6,17,50,44,3,wall);box(-14,-14,20.1,32,26,0,flat(on?E.goldDome:E.domeShade));box(-14,-39,20,34,2,6,rock);box(-47,-14,20,2,27,6,rock);box(-14,13,20,34,2,6,rock);box(19,-14,20,2,27,6,rock);
  if(on){for(const[x,y]of[[-30,-24],[-6,-22],[-24,0]])sheafAt(x,y,20,.72);box(6,-4,20,8,5,6,gold);box(8,4,20,1.4,1.4,34,wood);box(8,4,52,8,1.4,3,wood)}else for(const[x,y]of[[-30,-24],[-12,-20],[2,-28],[-26,-2],[-4,0],[8,-10]])box(x,y,20,5,5,6,ripe);
  box(44,14,3,16,18,8,rock);box(44,14,11.2,12,14,0,flat(E.domeShade));box(26,8,14,10,3,4,wood);pot(30,46,3,.7,tile);if(!on)pot(10,54,3,.55,clay)}
// Threshing floor with Gideon's fleece. k: 0 bare, 1 with the fleece wet with dew and the bowl.
function fleeceFloor(k){rd(0,0,0,82,3,lawn);rd(0,0,3,74,4,rock);rd(0,0,7,64,1.4,flat(E.goldShine));for(let i=0;i<10;i++){const t=i/10*6.28;if(Math.cos(t)+Math.sin(t)<.3)box(Math.cos(t)*66,Math.sin(t)*66,7,8,7,6,i%2?rock:wall)}
  rd(-28,-28,8.4,26,9,gold);rd(-28,-28,17.4,18,8,gold);rd(-28,-28,25.4,10,7,gold);
  if(k){const Z=8.6;for(const[x,y,a,b]of[[-6,2,5,5],[34,2,5,5],[-6,38,5,5],[34,38,5,5],[36,20,8,5]])box(x,y,Z,a+3,b+3,5,linen);rd(14,20,Z,28,8,white);rd(14,20,Z+8,20,4,linen);rd(10,16,Z+12,11,3,white);for(const[x,y,z]of[[-2,14,8],[8,34,8],[26,30,8],[30,12,8],[12,6,12],[20,22,12],[6,20,15]])box(x,y,Z+z,2.4,2.4,2.4,blue)}
  if(k){box(54,-22,8.4,11,11,7,wood);box(54,-22,15.6,8,8,0,flat(E.water))}else{box(48,-26,8.4,2,2,44,wood);box(48,-26,50,2,11,3,wood);for(const o of[-9,0,9])box(48,-26+o,53,1.6,1.6,11,woodL)}}
// Gideon's three hundred: torches in jars and a ram's horn.
function torchJars(){rd(0,0,0,62,3,sandy);for(const[x,y,s]of byDepth([[-30,-20,1],[4,-34,1.1],[-8,8,1.05],[-34,24,.9]])){pot(x,y,3,s,(x+y)%4?tile:clay);flame(x,y,3+33*s,1.15*s)}hornAt(14,30,3,1.5);box(38,-6,3,7,2,4,tile);box(30,2,3,3,5,5,clay)}
// Wild honey in the rocks, with bees and a full bowl.
function honeyRock(){rd(0,0,0,58,3,lawn);vox(-6,-6,3,5,9,9,(i,j)=>{const d=Math.hypot(i-1.6,j-1.6);return d>3?0:Math.max(9,58-d*18)},(k,i,j)=>(k+i*2+j)%4?rock:wall);
  for(const[x,z]of[[-18,14],[-6,14],[6,14],[-12,23],[0,23],[-6,32]])box(x,24,z,5.4,1.4,8,(x+z)%4?gold:[E.goldShade,E.woodLight,E.goldDome]);for(const[x,z]of[[-12,6],[4,4]])box(x,25,z,1.8,1,10,shine);rd(8,36,3,14,5,wood);rd(8,36,8.2,11,1.4,gold);
  for(const[x,y,z]of[[-30,30,40],[26,18,52],[34,-10,34],[-4,28,58]]){box(x,y,z,2.6,1.8,2.6,gold);box(x+1.4,y,z,.8,1.9,2.6,dark);box(x,y,z+2.6,1.4,2.8,1,white)}}
// Two great pillars, one of them broken.
function twoPillars(){box(0,0,0,60,40,4,rock);box(0,0,4,56,36,3,wall);const P=(x,y,h,t)=>{rd(x,y,7,17,5,rock);for(let i=0;i<Math.floor(h/12);i++)rd(x,y,12+i*12,12.4,11.4,linen);if(t)rd(x,y,12+h,17,6,rock)};P(-28,-10,96,1);P(24,-10,36);box(22,-8,48,7,6,6,linen);box(30,-14,48,4,5,9,wall);
  for(const[x,y,a,b,h]of byDepth([[4,24,16,8,13],[36,22,9,8,9],[-26,26,8,6,7],[50,6,7,8,7]]))box(x,y,7,a,b,h,(x%4)?linen:wall);box(4,24,20,16,5,2,flat(E.foam))}
// The house of the Lord at Shiloh: stone walls under a great cloth roof, in nine steps.
function shiloh(n){
  box(0,0,0,63,63,5,n>3?lawn:sandy);box(-8,-10,5,50,42,3,rock);
  if(n>3){for(let i=0;i<5;i++)box(-14,38+i*5.4,5,11,2.4,.8,i%2?linen:rock)}
  const X=-12,Y=-18,z=8,A=42,B=28,H=[0,0,14,42,42,46,46,46,46,46][n];
  // court wall at the back
  if(n>6){box(0,-58,5,60,3,18,wall);box(-58,0,5,3,60,18,wall);box(0,-58,23,61,4,3,rock);box(-58,0,23,4,61,3,rock)}
  if(n<2){for(const[x,y]of[[-50,-44],[26,-44],[-50,6],[26,6]])box(x,y,z,4,4,34,wood);box(X,Y,z,A,B,1,flat(E.wallTop));for(let i=0;i<3;i++)box(20,34+i*7,5,18,2.8,5,i%2?wood:woodL);box(-34,40,5,12,9,9,rock);box(-34,40,14,9,7,7,wall);return}
  bricks(X,Y,z,A,B,H,Math.max(2,Math.round(H/9)),5);
  if(n<3)box(X,Y,z+H,A-5,B-5,0,flat(E.wallTop));
  if(n>2){
    const on=n>7;for(const x of[-44,18]){win(x,Y+B+.7,z+15,4,16,on?shine:hole);win(x,Y+B+.9,z+12,5.6,2.4,rock)}for(const y of[-34,-8]){winR(X+A+.7,y,z+15,4,16,on?lit:hole)}
    box(X-2,Y+B+1,z,13,1.4,38,rock);win(X-2,Y+B+2.6,z,9,33,hole);
    // the lamp of God, seen through the door
    box(X-2,Y+B+3,z,3.4,.6,9,gold);box(X-2,Y+B+3,z+9,4.6,.6,3,gold);flame(X-2,Y+B+4,z+12,.62);
  }
  if(n==3||n==4){box(X,Y,z+H+.1,A-4,B-4,0,hole);if(n>3){for(let i=0;i<6;i++)box(-47+i*14,Y,z+H,2.4,B+3,4,wood);box(X,Y,z+H+4,A+3,2.4,3,woodL)}}
  if(n>4){
    // cloth roof: ridge along x, with stripes from step 6
    const rz=z+H,a=A+7,b=B+8,p=38;box(X,Y,rz,a,b,4,linen);box(X,Y,rz+4,a,b,1,[E.cloth,E.clothShade,E.cloth],p);
    if(n>5)for(let i=0;i<4;i++){const o=-a+a/4+i*a/2,w=a/9;for(let q=0;q<16;q++){const t=(q+.5)/16;box(X+o,Y+b*(1-t),rz+4+p*t-1,w,b/32+.5,2.4,i%2?ripe:red)}}
    for(const i of[-1,1])box(X+i*a,Y,rz+p+3,1.8,1.8,9,wood);if(n>8)for(const i of[-1,0,1])box(X+i*a,Y,rz+p+(i?12:5),3.6,3.6,5,gold);
    for(let i=0;i<8;i++)box(X-a+a/8+i*a/4,Y+b+.4,rz-5,a/8-.8,.8,9,n>5?(i%2?linen:ripe):linen);
    for(let i=0;i<5;i++)box(X+a+.4,Y-b+b/5+i*b*.4,rz-5,.8,b/5-.8,9,n>5?(i%2?linen:ripe):linen);
  }
  if(n>5)for(const o of[-15,11]){box(X+o,Y+B+6,z,3,3,42,gold);box(X+o,Y+B+6,z+42,4.4,4.4,5,clay)}
  if(n>6){// side rooms for Eli and Samuel
    box(46,-34,5,12,18,26,wall);winR(58,-34,12,5,10,n>7?lit:hole);win(46,-16,5,5,18,dark);box(46,-34,31,14,20,4,clay);box(46,-34,35,11,17,1.4,rock)}
  if(n>7){box(40,8,5,2.4,2.4,16,wood);rd(40,8,19,14,8,leaf);rd(39,7,27,9,6,leaf);box(-44,24,5,9,8,10,bronze);flame(-44,24,15,.9)}
  if(n>6){const w=(x,l)=>{box(x,58,5,l,3,13,wall);box(x,58,18,l+.6,4,3,rock)},r=(y,l)=>{box(58,y,5,3,l,13,wall);box(58,y,18,4,l+.6,3,rock)};
    r(24,34);w(-43,17);w(29,29);for(const x of[-25,-3]){box(x,58,5,4.4,4.4,24,linen);box(x,58,29,5.4,5.4,4,gold);if(n>8)flame(x,58,33,.6)}}
  if(n>8)for(const[x,y,c]of byDepth([[14,42,red],[26,36,gold],[38,40,ripe]]))plant(x,y,5,c);
}
// The Valley of Elah. on: with water and the five smooth stones.
const EV=[[54,-51],[49,-41],[41,-31],[32,-21],[23,-11],[14,0],[6,11],[-1,23],[-8,35],[-16,46],[-26,56]];
function elahBrook(k){for(const[x,y]of EV)rd(x,y,0,k?13.6:11,1,k?lawn:rock);for(const[x,y]of EV)rd(x,y,1.2,k?10:9,.3,flat(k?E.water:E.goldShade));EV.forEach(([x,y],i)=>{if(i%2)k?box(x-2,y+3,1.7,3.4,.8,.2,pearl):box(x,y,1.6,3.6,2.6,1.6,rock)});
  if(k)for(const[x,y]of byDepth([[19,-6],[11,3],[20,5],[7,14],[15,13]])){rd(x,y,1.7,4.2,2.2,white);rd(x,y,3.9,2.8,.8,linen)}}
// Goliath's empty armour on a stand, with his spear and shield.
function giantArmour(){rd(0,0,0,50,4,rock);box(0,0,4,6,6,60,wood);box(0,0,58,30,5,5,wood);box(0,0,24,22,14,9,dark);box(0,0,32,21,13,34,bronze);for(let i=0;i<3;i++)for(let j=0;j<4;j++)box(-14+j*9.4,13.4,35+i*10,3.8,.5,7,i%2?gold:bronze);for(const x of[-26,26])box(x,0,56,8,10,10,bronze);box(0,0,66,8,8,6,wood);box(0,0,72,13,12,18,bronze);box(0,12.4,76,8,.6,7,hole);box(0,0,90,10,9,5,bronze);box(0,-2,95,3,9,12,clay);
  box(40,-4,4,2.4,2.4,132,wood);box(40,-4,136,5,2.4,8,bronze);box(40,-4,144,3.4,2,8,gold);box(40,-4,152,1.6,1.4,6,shine);rd(-34,28,4,8,4,wood);box(-30,26,6,19,3,40,wood);box(-30,29.4,9,16,.6,34,bronze);box(-30,30.4,22,6,.8,9,gold)}
// The ark coming home on a new cart.
function arkCart(){const wheel=(x,y)=>disc(x,y,0,15,2,dark),hub=(x,y)=>box(x,y+2.2,11,4,1,8,gold);
  box(-8,0,20,42,20,5,wood);for(const y of[-19,19])box(-8,y,25,42,1.4,5,woodL);box(46,0,20,14,2.4,3.4,wood);
  box(-10,0,25,24,12,22,gold);for(const x of[-27,-10,7])box(x,12.2,29,5,.5,14,shine);box(-10,0,47,26,14,3,shine);
  for(const x of[-28,8]){const s=x<0?1:-1;box(x,0,50,3.4,6,17,gold);box(x+s*6,0,62,7,7,2.6,shine);box(x,0,67,2.6,3,5,gold)}box(-10,15,34,38,1.4,2.6,dark);
  for(const x of[-30,14]){wheel(x,22);hub(x,22)}}
function ebenezer(){rd(0,0,0,52,4,lawn);rd(0,0,4,34,6,rock);[[20,34],[18,30],[14,20]].reduce((z,[r,h],i)=>{rd(-2+i,-2+i,z,r,h,i%2?wall:rock);return z+h},10);box(-2,20,40,9,.6,2.6,flat(E.window));box(-2,20,48,7,.6,2.6,flat(E.window));for(const[x,y,c]of[[-34,26,ripe],[32,20,gold],[6,40,red]]){box(x,y,4,2.4,2.4,7,leaf);box(x,y,11,5.4,5.4,5,c)}}
// Shepherd's things: staff, sling, bag and smooth stones.
function slingStand(){rd(0,0,0,48,3,lawn);rd(-10,-8,3,24,14,rock);rd(-10,-8,17,20,6,wall);box(-16,-8,23,9,8,10,woodL);box(-16,-8,33,10,9,3,wood);box(4,-10,23,9,5,2,dark);box(4,-2,23,3,5,2,wood);for(const[x,y]of byDepth([[18,20],[26,14],[10,28],[22,28],[32,22]]))rd(x,y,3,5.4,4,white);box(-36,16,3,2,2,86,wood);for(const[o,z]of[[3,88],[8,91],[13,88],[14,81]])box(-36+o,16,z,3.4,2,5,wood)}
Object.assign(S,{
  // --- new: Numbers ---
  tribeCamp1(){tribeCamp(1)},tribeCamp2(){tribeCamp(2)},tribeCamp3(){tribeCamp(3)},tribeCamp4(){tribeCamp(4)},tribeCamp5(){tribeCamp(5)},tribeCamp6(){tribeCamp(6)},tribeCamp7(){tribeCamp(7)},tribeCamp8(){tribeCamp(8)},tribeCamp9(){tribeCamp(9)},tribeCamp10(){tribeCamp(10)},
  snakePole1(){serpent(0)},snakePole2(){serpent(1)},
  spyGrapes(){rd(0,0,0,50,3,sandy);for(const x of[-44,44]){box(x,0,3,3,3,62,wood);box(x,0,3,8,6,4,rock)}box(0,0,62,54,3,5,woodL);const g=[[3,7],[4,8],[4,8],[3,8],[2,8],[1,8]];g.forEach(([m,q],r)=>{for(let i=0;i<m;i++)for(const y of[-6,5])box((i-(m-1)/2)*9.4,y,48-r*8,4.4,5,q,(i+r+(y>0))%3?ripe:grape)});box(-4,4,56,15,8,5,leaf);box(12,6,60,7,6,4,young);for(const[x,c]of[[-28,clay],[28,gold]]){box(x,2,46,1,1,14,wood);rd(x,2,36,8,11,c);box(x,2,47,3,3,3,leaf)}},
  buddingStaff(){rd(0,0,0,42,4,rock);rd(0,0,4,30,5,ripe);rd(0,0,9,14,8,gold);box(0,0,17,3.4,3.4,96,wood);for(const[x,y,z,c]of[[-9,0,50,leaf],[9,2,64,leaf],[-8,3,82,leaf],[7,0,96,leaf]]){box(x*.6,y,z,5,1.8,3,wood);box(x*1.3,y,z,5,5,6,c)}for(const[x,y,z]of[[-15,2,60],[16,4,74],[-14,5,92],[13,2,106],[0,2,114]]){box(x,y,z,6,6,6,white);box(x,y+1,z+6,2.6,2.6,2,gold)}box(16,8,40,4,4,7,gold);box(-14,8,34,4,4,7,gold)},
  silverTrumpets(){box(0,0,0,40,26,5,wood);box(0,0,5,36,22,3,ripe);for(const x of[-28,28]){box(x,0,8,3,3,38,wood);box(x,0,46,4.4,4.4,4,gold)}for(const[y,z]of[[-8,42],[10,24]]){box(-6,y,z,34,2.4,4.4,silver);for(let i=0;i<4;i++)box(29+i*4,y,z-1-i*1.6,2.4,3+i*1.6,6.4+i*3.2,silver);box(-41,y,z-.6,2,3,5.6,gold);box(6,y,z-1,2,3.4,6.4,gold)}},
  quailFlock(){const q=(x,y,z,s)=>{for(const o of[-2,3])box(x+o*s,y,z,.9*s,.9*s,4*s,gold);box(x,y,z+4*s,9*s,6*s,8*s,dark);box(x-9*s,y,z+7*s,4*s,4*s,4*s,wood);box(x-1*s,y+6*s,z+6*s,6*s,.6,4*s,woodL);box(x+8*s,y,z+10*s,4.4*s,4.4*s,7*s,woodL);box(x+13*s,y,z+12*s,2*s,1.4*s,2*s,gold)};for(const[x,y,s]of byDepth([[-34,-26,1.1],[10,-36,1],[-12,0,1.2],[36,-8,1],[-36,24,1],[14,30,1.15]]))q(x,y,0,s)},
  // --- new: Deuteronomy ---
  nebo1(){nebo(1)},nebo2(){nebo(2)},nebo3(){nebo(3)},nebo4(){nebo(4)},nebo5(){nebo(5)},nebo6(){nebo(6)},nebo7(){nebo(7)},nebo8(){nebo(8)},nebo9(){nebo(9)},nebo10(){nebo(10)},
  jordanLow(){jordan(0)},jordanFull(){jordan(1)},lawStones1(){lawStones(1)},lawStones2(){lawStones(2)},
  // --- new: Joshua ---
  jericho1(){jericho(1)},jericho2(){jericho(2)},jericho3(){jericho(3)},jericho4(){jericho(4)},jericho5(){jericho(5)},jericho6(){jericho(6)},jericho7(){jericho(7)},jericho8(){jericho(8)},jericho9(){jericho(9)},
  tribeFields1(){tribeFields(0)},tribeFields2(){tribeFields(1)},tribeFields3(){tribeFields(2)},
  jordanPath(){jordan(1);for(const[x,y]of[[-28,29],[-18,21],[-8,12]]){rd(x,y,1.6,13.6,.6,flat(E.goldShine))}for(const[x,y]of[[-29,23],[-20,28],[-13,12],[-7,18]])box(x,y,2.4,2.8,2,1.4,rock);for(const[x,y]of[[-38,36],[2,4]])box(x,y,1.6,x<0?2:3,9,7,blue)},
  twelveStones(){twelveStones(1)},twelveStonesGreen(){twelveStones(2)},
  hornRow(){rd(0,0,0,52,3,sandy);box(0,0,3,40,20,9,rock);box(0,0,12,42,22,3,ripe);hornAt(-26,-8,15,1.9);hornAt(-14,14,15,1.9)},
  covenantOak(){rd(0,0,0,68,3,lawn);box(-12,-12,3,12,12,10,wood);box(-12,-12,13,9,9,58,wood);box(-28,-10,52,12,5,7,wood);box(-10,-28,54,5,12,7,wood);rd(-12,-12,68,54,15,leaf);rd(-14,-14,83,46,15,leaf);rd(-16,-16,98,32,13,leaf);rd(-17,-17,111,17,9,leaf);rd(30,30,3,16,5,rock);box(30,30,8,11,8,40,wall);box(30,30,48,8,6,5,wall);for(let i=0;i<3;i++)box(30,38.4,20+i*9,7-(i%2)*2,.5,2.6,flat(E.window))},
  // --- new: Judges ---
  judgesHill1(){judgesHill(1)},judgesHill2(){judgesHill(2)},judgesHill3(){judgesHill(3)},judgesHill4(){judgesHill(4)},judgesHill5(){judgesHill(5)},judgesHill6(){judgesHill(6)},judgesHill7(){judgesHill(7)},judgesHill8(){judgesHill(8)},
  winepress1(){winepress(0)},winepress2(){winepress(1)},fleeceFloor1(){fleeceFloor(0)},fleeceFloor2(){fleeceFloor(1)},torchJars(){torchJars()},honeyRock(){honeyRock()},twoPillars(){twoPillars()},
  // --- new: 1 Samuel ---
  shiloh1(){shiloh(1)},shiloh2(){shiloh(2)},shiloh3(){shiloh(3)},shiloh4(){shiloh(4)},shiloh5(){shiloh(5)},shiloh6(){shiloh(6)},shiloh7(){shiloh(7)},shiloh8(){shiloh(8)},shiloh9(){shiloh(9)},
  elahBrook1(){elahBrook(0)},elahBrook2(){elahBrook(1)},arkCart(){arkCart()},ebenezer(){ebenezer()},slingStand(){slingStand()},giantArmour(){giantArmour()},
});
// ---------- batch 15 helpers ----------
const purple=[E.dome,E.domeShade,E.domeShine],inkC=flat(E.window);
// Windows on the left and right faces. on: lit from inside.
function pane(x,y,z,a,h,on){win(x,y,z,a,h,hole);if(on)win(x,y+.9,z+1.2,a-1,h-2.4,shine)}
function paneR(x,y,z,b,h,on){winR(x,y,z,b,h,hole);if(on)winR(x+.9,y,z+1.2,b-1,h-2.4,shine)}
// Small town house. k: 0 plain rim, 1 clay rim, 2 purple rim.
function home(x,y,z,a,b,h,k,on){box(x,y,z,a,b,h,k?wall:linen);win(x-a*.35,y+b,z,a*.26,h*.5,hole);pane(x+a*.45,y+b,z+h*.5,a*.2,h*.26,on);paneR(x+a,y,z+h*.45,b*.24,h*.3,on);box(x,y,z+h,a+1.8,b+1.8,3.6,k>1?purple:k?clay:rock);box(x,y,z+h+3.6,a-1.4,b-1.4,.8,rock)}
function flowerAt(x,y,z,c){box(x,y,z,2.4,2.4,6,leaf);box(x,y,z+6,5,5,4.6,c);box(x,y,z+10.6,2.2,2.2,1.8,c==gold?linen:gold)}
function cren(x,y,z,s=4){box(x,y,z,s,s,6,wall)}
// Square stone tower with battlements.
function wallTower(x,y,z,a,h,on){bricks(x,y,z,a,a,h,Math.max(2,Math.round(h/9)),2);pane(x,y+a+.6,z+h*.55,2.4,9,on);paneR(x+a+.6,y,z+h*.55,2.4,9,on);box(x,y,z+h,a+2,a+2,4,rock);for(const[i,j]of[[-1,-1],[1,-1],[-1,1],[1,1]])cren(x+i*(a-1.6),y+j*(a-1.6),z+h+4,a*.36)}
// The ark with its two cherubim. s: size.
function arkAt(x,y,z,s){box(x,y,z,24*s,12*s,20*s,gold);for(const o of[-16,0,16])box(x+o*s,y+12*s,z+4*s,5*s,.5,12*s,shine);box(x,y,z+20*s,26*s,14*s,3*s,shine);for(const o of[-16,16]){const d=o<0?1:-1;box(x+o*s,y,z+23*s,3.4*s,6*s,17*s,gold);box(x+(o+d*6)*s,y,z+35*s,7*s,7*s,2.6*s,shine);box(x+o*s,y,z+40*s,2.6*s,3*s,5*s,gold)}box(x,y+14.6*s,z+7*s,38*s,1.4*s,2.6*s,dark)}
// ---- 2 Samuel: the City of David, a walled city on its hill, in ten steps ----
function davidCity(n){
  const K=55,H=n<3?0:n<4?12:22;
  if(n<2){rd(0,0,0,84,4,sandy);vox(-8,-8,4,7,9,8,(i,j)=>Math.max(0,Math.round((62-Math.hypot(i-2.3,j-2.3)*13+((i*3+j*5)%3)*4)/8)*8),(k,i,j,t)=>t&&(i+j)%3==0?lawn:(k*2+i+j)%4?rock:sandy);return}
  box(0,0,0,63,63,4,n>3?lawn:sandy);
  const T=(x,y,z,a,h,g)=>{bricks(x,y,z,a,a,h,Math.round(h/8),Math.round(a/7));box(x,y,z+h,a,a,2.4,g?lawn:rock)};
  if(H){bricks(0,-K,4,60,5,H,Math.round(H/9),6);bricks(-K,0,4,5,60,H,Math.round(H/9),6);if(n>3)for(let i=0;i<7;i++){cren(-42+i*15,-K,4+H);cren(-K,-42+i*15,4+H)}}
  T(-6,-6,4,43,18,n>3);T(-15,-15,24.4,30,18,0);
  // steps from the gate up to the king's house
  for(let i=0;i<5;i++)box(-10,38+i*2.6,4,8,1.4,17-i*3.4,rock);for(let i=0;i<5;i++)box(-10,16+i*2.6,24.4,7,1.4,17-i*3.4,rock);
  const A=[],put=(x,y,f)=>A.push([x,y,f]),z1=24.4,z2=44.8;
  if(n>3)put(-24,-24,()=>{ // David's house, built with cedar
    const h=n>5?28:26;box(-23,-24,z2,20,17,h,wall);for(const o of[-14,14])box(-23+o,-6,z2,2,2,h,wood);win(-23,-6.6,z2,6,19,dark);if(n>5)win(-23,-5.6,z2,4,16,n>9?shine:gold);for(const o of[-11,11])pane(-23+o,-6.6,z2+11,2.6,9,n>8);for(const o of[-9,7])paneR(-2.6,-24+o,z2+11,2.6,9,n>8);
    box(-23,-24,z2+h,23,20,3.4,wood);box(-23,-24,z2+h+3.4,21,18,1.6,rock);
    if(n<6){for(let i=0;i<4;i++)box(-36+i*8.6,-24,z2+h+5,1.8,17,2.6,woodL);return}
    const z=z2+h+5;box(-27,-28,z,15,12.6,24,wall);for(const o of[-8,0,8])pane(-27+o,-15,z+7,2.4,10,n>8);paneR(-11.6,-28,z+7,3,10,n>8);for(const o of[-13,-4.4,4.4,13])box(-27+o,-14,z,1.4,1.4,24,wood);
    if(n<9){box(-27,-28,z+24,17,14.6,3.4,wood);box(-27,-28,z+27.4,15,12.6,1,rock)}else{roofC(-27,-28,z+24,18,16,19,purple,flat(E.domeShade));for(const o of[-1,1])box(-27+o*18,-28,z+44,2.6,2.6,5,gold)}
    if(n>8){box(-6,-10,z,1.4,1.4,34,wood);box(1,-10,z+17,7,.9,15,purple);box(1,-9,z+22,2.6,.4,5,gold)}});
  if(n>4)put(9,-18,()=>{ // the tent for the ark
    const x=7,y=-20;box(x,y,z2,11,15,1,ripe);box(x,y-13,z2+1,10,1,17,linen);for(const[i,j]of[[-9,-13],[9,-13],[-9,13]])box(x+i,y+j,z2,1.3,1.3,18,gold);arkAt(x-1,y+2,z2+1,.3);box(x+9,y+13,z2,1.3,1.3,18,gold);box(x,y,z2+18,12,16,2,[E.sea,E.water,E.sea]);box(x,y,z2+20,12,16,1,[E.cloth,E.clothShade,E.foam],13);for(let i=0;i<5;i++)box(x-9.6+i*4.8,y+16.2,z2+13,2.2,.6,6,i%2?linen:purple);for(let i=0;i<6;i++)box(x+12.2,y-13+i*5.2,z2+13,.6,2.4,6,i%2?linen:purple)});
  const L=[[27,-36,z1,8,9,24,1],[27,-14,z1,8,8,18,0],[-38,25,z1,8,8,22,1],[-24,26,z1,6,7,15,0],[27,8,z1,8,9,28,1],[8,27,z1,8,7,20,0],[28,28,z1,8,8,17,1]];
  if(n>6)L.slice(0,n>7?7:4).forEach(([x,y,z,a,b,h,k])=>put(x+14,y+14,()=>home(x,y,z,a,b,h,k,n>8)));
  if(n>8)for(const[x,y,z,c]of[[-34,6,z2,red],[-26,9,z2,gold],[6,8,z2,ripe]])put(x,y,()=>flowerAt(x,y,z,c));
  if(n>9){put(27,-2,()=>plant(17,18,z1,red));for(const[x,y]of[[-18,6],[-2,6]])put(x,y,()=>{box(x,y,z2,2.4,2.4,9,rock);flame(x,y,z2+9,.6)})}
  if(n>9)for(const[x,y,s]of[[44,-40,1],[44,-8,.8],[-42,45,.9]])put(x+20,y+10,()=>{box(x,y,4,1.8,1.8,14*s,wood);rd(x,y,4+12*s,8*s,7*s,leaf);rd(x,y,4+19*s,5*s,5*s,leaf)});
  pile(A);
  if(!H)return;
  // the near walls, with towers and the city gate
  const seg=(x,y,a,b)=>{bricks(x,y,4,a,b,H,Math.max(1,Math.round(H/9)),Math.max(2,Math.round(Math.max(a,b)/9)))};
  if(n<4){seg(K,0,5,58);seg(-32,K,28,5);seg(32,K,28,5);return}
  wallTower(K,-K,4,7,46,n>8);seg(K,0,5,46);for(let i=0;i<6;i++)cren(K,-38+i*15,4+H);
  wallTower(-K,K,4,7,46,n>8);seg(-42,K,5,5);
  box(-10,K,4,13,6,30,rock);win(-10,K+6.2,4,10.4,27,hole);for(const o of[-5,5]){win(-10+o,K+6.9,4,4.6,25,n>8?gold:wood);for(const q of[5,17])win(-10+o,K+7.4,4+q,4.6,1.6,n>8?clay:bronze)}box(-10,K,34,14,7,12,wall);box(-10,K+7.2,37,7,.4,5,rock);for(const x of[-19,-10,-1])cren(x,K+3,46);
  for(const x of[-31,11])wallTower(x,K+1,4,7,46,n>8);seg(32,K,14,5);for(const x of[24,38])cren(x,K,4+H);wallTower(K,K,4,9,50,n>8);
  if(n>8){for(const x of[-31,11]){box(x,K+8.8,16,4,.6,22,purple);box(x,K+9.6,24,2,.4,5,gold)}}
  if(n>9){garland(-10,K+8.4,36,10,6);box(K,K,59+4,1.4,1.4,28,wood);box(K+7,K,59+16,7,1,14,red);box(K+7,K+1.2,59+21,2.4,.4,5,gold)}
}
// Paved road from the city gate.
function gateRoad(){for(let i=0;i<9;i++)rd((i%3-1)*1.4,-54+i*13.4,0,14,1,lawn);for(let i=0;i<9;i++)rd((i%3-1)*1.4,-54+i*13.4,1.2,11,.3,flat(E.goldShine));for(let i=0;i<10;i++){box(-4,-56+i*12.4,1.6,3.6,4.4,.5,rock);box(4.6,-50+i*12.4,1.6,3.4,4.4,.5,i%2?wall:rock)}}
// Araunah's threshing floor. k: 1 with David's altar on it.
function araunahFloor(k){rd(0,0,0,84,3,lawn);rd(0,0,3,76,4,rock);rd(0,0,7,66,1.4,flat(E.goldShine));for(let i=0;i<12;i++){const t=i/12*6.28;if(Math.cos(t)+Math.sin(t)<.2)box(Math.cos(t)*69,Math.sin(t)*69,7,7,7,6,i%2?rock:wall)}
  if(!k){rd(-18,-22,8.4,30,8,gold);rd(-18,-22,16.4,22,8,gold);rd(-18,-22,24.4,12,7,gold);for(const[x,y]of[[34,-26],[-30,30]])sheafAt(x,y,8.4,.8);box(26,26,8.4,18,10,3,wood);for(const o of[-10,0,10])box(26+o,26,11.4,2,10,1.4,woodL);box(48,26,9,6,1.4,2,wood);return}
  rd(-32,-34,8.4,20,7,gold);rd(-32,-34,15.4,12,6,gold);sheafAt(38,-32,8.4,.8);
  box(4,4,8.4,30,30,6,rock);bricks(4,4,14.4,23,23,22,3,3);box(4,4,36.4,26,26,4,rock);for(const[i,j]of[[-1,-1],[1,-1],[-1,1]])box(4+i*21,4+j*21,40.4,4,4,6,wall);for(const o of[-9,0,9])box(4,4+o,40.4,17,3,4,wood);for(const o of[-9,9])box(4+o,4,44.4,3,16,4,woodL);flame(4,4,48,2);box(25,25,40.4,4,4,6,wall);for(let i=0;i<3;i++)box(4,40-i*4,8.4,9,2.4,5+i*5,rock)}
// ---- 1 Kings: Solomon's temple, in nine steps. The door faces right. ----
function solTemple(n){
  if(n<2){rd(0,0,0,84,5,lawn);rd(-4,-4,5,66,7,rock);rd(-4,-4,12,64,3,lawn);rd(-8,-8,15,46,7,rock);rd(-8,-8,22,44,3,lawn);for(const[x,y,c]of[[30,34,gold],[-40,28,red],[44,-6,ripe]])flowerAt(x,y,15,c);return}
  box(0,0,0,63,63,4,lawn);const P=n<3?6:12;bricks(0,-4,4,61,50,P,n<3?1:2,7);box(0,-4,4+P,61,50,1.4,flat(E.wallTop));
  if(n<3){for(const[x,y]of[[-34,-24],[30,-30],[-30,30]])box(x,y,11,10,7,9,rock);box(34,20,11,12,9,11,wall);box(4,56,4,14,5,6,woodL);return}
  const z=17.4,X=-14,Y=-14,a=42,b=21,H=n<4?14:76;
  if(n>6){box(0,-52,4,62,2.4,28,wall);box(-60,0,4,2.4,54,28,wall);box(0,-52,32,62.6,3.4,3,rock);box(-60,0,32,3.4,54,3,rock)}
  if(n<4){box(X+4,Y+6,z,48,32,5,rock);bricks(X,Y,z+5,a,b,H,2,5);box(X,Y,z+5+H,a-5,b-5,0,flat(E.stoneShade));box(X+a+8,Y,z+5,7,b,8,rock);for(const[x,y]of[[-40,40],[10,38]])box(x,y,z,12,6,9,x<0?rock:wall);return}
  box(X+4,Y+7,z,49,34,3,rock);const Z=z+3,G=n>7,lt=n>5;
  // holy place, tall and plain, with latticed windows under the roof
  bricks(X,Y,Z,a,b,H,8,6);for(let i=0;i<5;i++){pane(X-32+i*16,Y+b+.8,Z+58,3.4,12,lt);box(X-32+i*16,Y+b+1.8,Z+58,.5,.4,12,rock)}
  box(X,Y,Z+H,a+3,b+3,4,G?gold:rock);box(X,Y,Z+H+4,a+1,b+1,5,wall);box(X,Y,Z+H+9,a+3,b+3,3,G?gold:rock);box(X,Y,Z+H+12,a-1,b-1,.4,flat(G?E.goldShine:E.wallTop));
  // three floors of side rooms, each set back from the one below
  for(let i=0;i<3;i++){const q=13-i*3,h=17;box(X-1,Y+b+q/2+.5,Z+i*h,a-1,q/2+.6,h-2.4,wall);box(X-1,Y+b+q/2+.5,Z+i*h+h-2.4,a,q/2+1.4,2.4,wood);for(let j=0;j<6;j++)pane(X-33+j*13,Y+b+q+1.2,Z+i*h+4,2.4,7.4,lt)}
  win(X+34,Y+b+14.6,Z,3.6,12,dark);
  // porch, higher than the rest
  const x=X+a+7,ph=H+18;bricks(x,Y,Z,8,b+2,ph,9,2);box(x,Y,Z+ph,10,b+4,4,G?gold:rock);for(const o of[-18,-6,6,18])box(x,Y+o,Z+ph+4,7,3.4,5,G?gold:wall);
  winR(x+8.8,Y,Z,12,50,rock);winR(x+9.8,Y,Z,9,46,n>4?gold:hole);if(n>4){for(const o of[-4.6,4.6])for(const q of[6,20,34])winR(x+10.8,Y+o,Z+q,3,9,shine);winR(x+11,Y,Z,.5,46,flat(E.woodLight))}
  if(G)for(const o of[-14,0,14]){winR(x+8.8,Y+o,Z+62,3.6,14,shine)}else for(const o of[-12,12])paneR(x+8.8,Y+o,Z+62,3,11,lt);
  for(let i=0;i<4;i++)box(x+12+i*2.4,Y,z-10,1.6,13,13.6-i*3.4,rock);
  // Jachin and Boaz, the two bronze pillars
  if(n>4)for(const o of[-19,19]){const u=x+15,v=Y+o;rd(u,v,z,7,4,bronze);for(let i=0;i<5;i++)rd(u,v,z+4+i*11,5.4,11,i%2?[E.roofLight,E.roofDark,E.clayT]:bronze);rd(u,v,z+59,7.4,4,gold);rd(u,v,z+63,6.4,8,bronze);for(let i=0;i<4;i++)box(u-4.5+i*3,v+7,z+62,1,.6,3.4,clay);rd(u,v,z+71,8.4,4,gold);rd(u,v,z+75,5,2,shine)}
  if(n==6){cloud(X+a-4,Y-4,Z+H+26,.92);cloud(X+4,Y+8,Z+H+20,.74);star(X+a-2,Y+8,Z+H+46,.8)}
  // the court in front
  if(n>4){box(-36,36,z,8,8,9,bronze);flame(-36,36,z+9,.9)}
  if(n>8){for(const[u,v]of[[-12,37],[14,37]])palmAt(u,v,z,.42);for(const[u,v,c]of[[-52,38,red],[0,40,gold],[28,38,ripe],[42,30,red]])plant(u,v,z,c)}
  if(n>6){const w=(p,l)=>{box(p,59,4,l,3,17,wall);box(p,59,21,l+.6,4,3,G?gold:rock)};box(60,17,4,3,39,17,wall);box(60,17,21,4,39.6,3,G?gold:rock);w(-41,21);w(35,25);for(const p of[-18,8]){bricks(p,59,4,5,5,30,3,1);box(p,59,34,6.4,6.4,4,gold);if(n>8)flame(p,59,38,.7)}}
}
// Cut cedar logs from Lebanon.
function cedarLogs(){const L=(x,y,z)=>{box(x,y,z,44,6,11,[E.roofDark,E.woodDark,E.clayR]);box(x+44.4,y,z+1.6,.5,4.4,8,flat(E.goldDome));box(x+45,y,z+4,.4,1.8,3,flat(E.woodLight))};for(const o of[-28,28])box(o,0,0,3,34,3,dark);for(const y of[-22,-8,6,20])L(y%4?2:-3,y,3);for(const y of[-15,-1,13])L(0,y,14);for(const y of[-8,6])L(-2,y,25)}
// Solomon's palace, the Hall of the Forest of Lebanon, in three steps.
function cedarPalace(n){
  box(0,0,0,63,52,4,n>1?lawn:sandy);box(-2,-6,4,58,40,5,rock);const z=9,cols=(y,h)=>{for(let i=0;i<7;i++){const x=-50+i*16;box(x,y,z,4,4,3,rock);box(x,y,z+3,2.8,2.8,h-7,[E.roofDark,E.woodDark,E.clayR]);box(x,y,z+h-4,4.4,4.4,4,woodL)}};
  if(n<2){for(let i=0;i<7;i++)for(const y of[-38,-20,0,20])box(-50+i*16,y,z,4,4,3,rock);cols(-38,42);cols(-20,30);return}
  box(-2,-36,z,54,3,42,wall);cols(-14,42);box(-40,-6,z,14,.6,.6,shine);for(const x of[-34,-2,30]){box(x,-32.6,z+8,8,.6,18,[E.roofLight,E.roofDark,E.clayT]);disc(x,-31.6,z+10,7,.5,gold)}
  cols(22,42);box(-2,-6,z+42,57,34,4,wood);
  if(n<3){tiled(-2,-6,z+46,57,34,20);return}
  box(-2,-6,z+46,55,32,2,rock);box(-14,-12,z+48,34,20,24,wall);for(let i=0;i<5;i++){pane(-40+i*13,8.6,z+53,3,11,1)}for(const y of[-22,-6])paneR(20.6,y,z+53,3,11,1);tiled(-14,-12,z+72,38,24,17);
  for(const[x,y,c]of[[34,-20,red],[42,4,gold],[30,18,ripe]])plant(x,y,z+48,c);
  for(const[x,y,c]of[[-54,44,red],[-30,46,gold],[30,46,ripe],[54,44,red]])flowerAt(x,y,4,c);for(let i=0;i<3;i++)box(0,37+i*4,4,14,2.2,4-i*1.2,rock)}
// Solomon's ivory throne: six steps with a lion at each end.
function ivoryThrone(){const lion=(x,y,z)=>{box(x,y,z,3.4,5,7,gold);box(x,y+3,z+6,3.8,3.6,7,[E.goldShade,E.woodLight,E.goldDome]);box(x,y+7,z+7,2,1,3,shine)};rd(0,0,0,62,3,sandy);const L=[];for(let i=0;i<6;i++){const b=34-i*5;L.push([i,b])}
  for(const[i,b]of L)box(0,-20+b/1.6,3+i*6,34-i*1.6,b/1.6+6,6,i%2?linen:[E.foam,E.cloth,E.foam]);
  box(0,-16,39,13,11,12,linen);box(0,-14,51,11,9,3,purple);box(0,-26,39,14,3,44,linen);box(0,-22.6,56,9,.6,20,gold);rd(0,-26,83,13,5,gold);for(const x of[-14,14]){box(x,-14,39,2.6,11,22,linen);box(x,-14,61,3.4,12,3,gold)}
  for(let i=0;i<6;i++){const y=-20+(34-i*5)*1.25+1;if(i%2==0)for(const x of[-27+i,27-i])lion(x,y-4,9+i*6)}}
// Mount Carmel. n: 1 hill, 2 with the broken altar, 3 with Elijah's altar and the fire.
function carmel(n){rd(0,0,0,84,4,lawn);vox(-6,-6,4,7,9,9,(i,j)=>Math.max(0,Math.min(45,Math.round((72-Math.hypot(i-2.6,j-2.6)*14+((i*5+j*3)%3)*3)/9)*9)),(k,i,j,t)=>t?((i*3+j)%5?lawn:young):(k*2+i+j)%4?rock:sandy);
  const X=-20,Y=-20,z=49;rd(X,Y,z,30,2,n>2?rock:lawn);if(n<2){box(X,Y,z+2,3,3,14,wood);rd(X,Y,z+14,17,9,leaf);rd(X,Y,z+23,11,8,leaf);return}
  if(n<3){for(const[x,y,a,h,q]of byDepth([[-34,-30,8,9,0],[-14,-32,6,7,1],[-28,-14,9,6,1],[-8,-14,7,10,0],[-20,-2,6,5,0]]))box(x,y,z+2,a,7,h,q?wall:rock);return}
  rd(X,Y,z+2,29,.4,flat(E.water));rd(X,Y,z+2.4,24,2,rock);for(let r=0;r<3;r++)for(let i=0;i<4;i++){const w=20-r*.6,o=(i-1.5)*10;box(X+o,Y+4,z+4+r*8,4.7,16,7.4,(i+r)%2?wall:rock)}
  for(let r=0;r<3;r++)for(const o of[-6,4,14])box(X+19.4,Y+o+2,z+4+r*8,1.2,4.6,7.4,(o+r)%4?wall:rock);box(X,Y+3,z+28,22,19,3,rock);for(const o of[-9,0,9])box(X,Y+3+o,z+31,16,2.8,4,wood);
  const f=(x,y,q,s,h)=>{box(x,y,z+q,s,s,h,clay);box(x,y,z+q+h,s*.72,s*.72,h*.9,gold);box(x,y,z+q+h*1.9,s*.4,s*.4,h*.8,flat(E.goldShine))};f(X-9,Y-4,35,7,12);f(X+8,Y-2,35,7,10);f(X,Y+4,35,10,22);
  for(const[x,y]of[[24,6],[8,26]])pot(x,y,n>2?z-22:z,.5,tile)}
// The brook where ravens brought Elijah bread.
function ravenBrook(){rd(0,0,0,72,3,lawn);const P=[[34,-50],[26,-38],[18,-26],[12,-13],[6,0],[-2,12],[-12,22],[-22,32],[-32,42]];for(const[x,y]of P)rd(x,y,3,15,1,rock);for(const[x,y]of P)rd(x,y,4.1,11,.3,flat(E.water));P.forEach(([x,y],i)=>{if(i%2)box(x-2,y,4.6,3.6,.8,.2,pearl)});
  rd(-34,-22,3,22,10,rock);rd(-36,-24,13,15,9,wall);rd(34,24,3,17,8,rock);box(34,24,11,8,6,5,gold);box(34,24,16,6,4,2,shine);
  const rv=(x,y,z,s,up)=>{box(x,y,z,1,1,3*s,gold);box(x+4*s,y,z,1,1,3*s,gold);box(x,y,z+3*s,9*s,5*s,8*s,dark);box(x-11*s,y,z+5*s,5*s,3*s,3*s,hole);if(up){box(x,y-8*s,z+10*s,5*s,7*s,2*s,hole);box(x,y+8*s,z+10*s,5*s,7*s,2*s,dark)}else box(x-1*s,y+5*s,z+5*s,6*s,.6,4*s,wood);box(x+8*s,y,z+9*s,4.6*s,4.6*s,8*s,dark);box(x+14*s,y,z+11*s,3*s,1.6*s,2.4*s,gold);box(x+9*s,y+4.8*s,z+13*s,1,.4,1.6,white)};rv(-34,-24,22,1.1);rv(14,40,3,1);rv(20,-8,46,1,1);box(36,-8,57,4,3,3,gold)}
// ---- 2 Kings: the house at Shunem with Elisha's rooftop room, in ten steps ----
function shunem(n){
  box(0,0,0,63,63,4,n>4?lawn:sandy);const X=-14,Y=-18,a=40,b=30,z=8,H=n<3?18:48;box(X+2,Y+4,4,46,38,4,rock);
  if(n<2){for(const[x,y,s]of[[-40,-44,10],[14,-44,12],[-46,-10,9]])box(x,y,8,s,6,9,rock);box(30,28,8,13,8,10,wall);for(let i=0;i<3;i++)box(-30,34+i*7,4,20,2.8,5,i%2?wood:woodL);return}
  if(n>4){box(0,-59,4,60,3,16,wall);box(-59,0,4,3,60,16,wall);box(0,-59,20,61,4,3,rock);box(-59,0,20,4,61,3,rock)}
  bricks(X,Y,z,a,b,H,Math.round(H/9),5);if(n<3){box(X,Y,z+H,a-5,b-5,0,hole);win(X+12,Y+b+.8,z,7,18,hole);return}
  const on=n>8;win(X+18,Y+b+.8,z,8,28,rock);win(X+18,Y+b+1.8,z,6,25,dark);pane(X+33,Y+b+.8,z+20,3.4,13,on);for(const y of[-34,-6]){paneR(X+a+.8,y,z+20,4,13,on);winR(X+a+1.2,y,z+17,5.4,2.4,rock)}
  box(X,Y,z+H,a+3,b+3,5,clay);box(X,Y,z+H+5,a+1,b+1,2,rock);const R=z+H+7;
  // outside stairs up to the roof
  for(let i=0;i<10;i++)box(X-42+i*5,Y+b+7,z-4,2.5,6,(i+1)*5.6,i%2?rock:wall);
  // parapet at the back
  box(X,Y-b+1,R,a+1,2,8,wall);box(X-a+1,Y,R,2,b+1,8,wall);
  if(n>3){ // Elisha's room: a bed, a table, a chair and a lamp
    const x=-22,y=-30,A=30,B=17,h=36;box(x,y,R,A,B,1.4,woodL);box(x,y-B+1.4,R,A,2,h,wall);box(x-A+1.4,y,R,2,B,h,wall);pane(x+16,y-B+4,R+14,4.4,12,on);
    box(x-15,y-2,R+1.4,10,10,6,wood);box(x-15,y-2,R+7.4,9.4,9.4,3,linen);box(x-15,y+2,R+10.4,9.8,5.4,1.6,purple);box(x-15,y-9,R+10.4,7,2.6,3,white);
    box(x+7,y-2,R+1.4,1.4,1.4,11,wood);box(x+7,y-2,R+12.4,7,6,2,woodL);box(x+5,y-3,R+14.4,2,2,4,gold);flame(x+5,y-3,R+18,.42);box(x+10,y,R+14.4,3,2.4,1.4,linen);
    box(x+20,y+1,R+1.4,4.4,4.4,7,wood);box(x+20,y-3,R+8.4,4.4,1,10,woodL);
    for(const o of[-A+2,A-2])box(x+o,y+B-1.6,R,1.8,1.8,h,wood);
    box(x,y-5,R+h,A+3,B-3,3.4,wood);if(n>5)thatch(x,y-5,R+h+3.4,A+3,B-2,12);else for(let i=0;i<7;i++)box(x-26+i*8.6,y-4,R+h+3.4,2,B-2,2.4,woodL)}
  box(X+a-1,Y,R,2,b+1,8,wall);box(X-19,Y+b-1,R,21,2,8,wall);box(X+26,Y+b-1,R,15,2,8,wall);
  if(n>5){for(const[x,y,c]of[[16,-34,red],[17,-18,gold],[14,-2,ripe]])plant(x,y,R,c)}
  if(n>6){ // striped shade over the door
    for(const o of[-8,14])box(X+21+o,Y+b+17,z-4,1.6,1.6,30,wood);for(let i=0;i<6;i++)box(X+13+i*5,Y+b+9,z+30,2.5,10,2,i%2?linen:clay)}
  if(n>4){ // store room
    box(42,-34,4,14,17,27,wall);win(42,-16.4,4,5,18,dark);paneR(56.6,-34,14,4,9,on);box(42,-34,31,16,19,4,clay);box(42,-34,35,13,16,1.2,rock)}
  if(n>7){for(const[x,y]of[[34,-42],[48,-42],[34,-24]])box(x,y,36,1.4,1.4,18,wood);box(48,-24,36,1.4,1.4,18,wood);box(41,-33,54,12,14,4,leaf);for(let i=0;i<4;i++)box(32+i*6,-18.6,46,2,1.4,8,i%2?purple:ripe)}
  if(n>5){for(const[x,y,s,c]of[[34,-6,.6,tile],[46,-4,.5,clay]])pot(x,y,4,s,c)}
  if(n>7){box(38,34,4,3,3,26,wood);rd(38,34,28,16,9,leaf);rd(37,33,37,11,7,leaf);for(const[x,y]of[[35,50.6],[42,50.6],[54.6,32],[54.6,38]])box(x,y,30,x>50?.6:2,x>50?2:.6,4,ripe)}
  if(n>9){for(const[x,y,c]of[[-36,44,red],[-22,47,gold],[18,44,ripe]])flowerAt(x,y,4,c)}
  if(n>4){const w=(p,l)=>{box(p,59,4,l,3,12,wall);box(p,59,16,l+.6,4,3,rock)};box(59,14,4,3,47,12,wall);box(59,14,16,4,47.6,3,rock);w(-38,22);w(38,22);for(const p of[-13,13]){box(p,59,4,4.4,4.4,22,rock);box(p,59,26,5.6,5.6,3,wall);if(on)flame(p,59,29,.6)}}
}
// The kings' road, from the left corner up to the city gate. k: 0 earth, 1 paved, 2 with kerbs and grass.
const KR=[[-62,46],[-53,43],[-44,41],[-35,38],[-26,34],[-17,29],[-8,23],[0,16],[8,8],[15,0],[21,-9],[26,-18],[29,-28],[30,-38]];
function kingsRoad(k){for(const[x,y]of KR)rd(x,y,0,k>1?11.6:9.6,1,k>1?lawn:flat(E.goldShade));for(const[x,y]of KR)rd(x,y,1.1,k>1?9.4:8.4,.3,flat(k?E.wallTop:E.goldDome));
  if(k)KR.forEach(([x,y],i)=>{box(x-2.6,y-2,1.5,2.4,2,.6,i%2?rock:wall);box(x+3,y+1,1.5,2.2,2.2,.6,i%2?wall:rock);box(x-1,y+4.4,1.5,2.2,1.4,.6,rock);if(i%2)box(x+3,y-4.4,1.5,2.2,1.4,.6,linen)});else for(const o of[-3,3])for(const[x,y]of KR)box(x+o*.6,y+o*.6,1.5,2,1,.2,flat(E.goldShade));
  if(k>1)for(const[x,y]of[[-46,53],[-20,42],[4,28],[22,8]]){box(x,y,1,2,2,8,rock);box(x,y,9,1.4,1.4,2,wall)}}
// The city wall and its gate, in three steps, with the city behind.
function kingsGate(n){
  box(0,0,0,63,56,4,n>1?lawn:sandy);const Y=26,h=n<2?18:44;
  if(n>1){const L=[[-46,-30,11,12,38,1],[-20,-34,12,11,52,0],[8,-32,12,12,44,1],[36,-34,13,12,58,1],[-34,-6,10,9,30,0],[34,-6,11,10,36,0]];for(const[x,y,a,b,q,k]of byDepth(L.slice(0,n>2?6:4)))home(x,y,4,a,b,q,n>2&&q>50?2:k,n>2)}
  else for(const[x,y]of[[-36,-20],[6,-26],[40,-14]])box(x,y,4,10,8,8,rock);
  const seg=(x,a)=>{bricks(x,Y,4,a,7,h,Math.round(h/9),4);if(n>1)for(let i=0;i<3;i++)cren(x-a+6+i*(a-6),Y,4+h)};
  if(n<2){seg(-36,24);seg(38,24);return}
  wallTower(-55,Y,4,8,56,n>2);seg(-40,10);wallTower(-22,Y+2,4,9,62,n>2);box(2,Y,4,17,9,38,rock);win(2,Y+9.2,4,13,35,hole);for(const o of[-6.4,6.4]){win(2+o,Y+10,4,5.8,32,n>2?gold:wood);for(const q of[6,20])win(2+o,Y+10.6,4+q,5.8,2,n>2?clay:bronze)}box(2,Y,42,17,10,15,wall);box(2,Y+10.2,46,9,.4,6,rock);for(const x of[-9,2,13])cren(x,Y+5,57);wallTower(26,Y+2,4,9,62,n>2);seg(42,8);wallTower(55,Y,4,8,56,n>2);
  if(n>2){for(const x of[-22,26]){box(x,Y+12,26,5,.6,28,purple);box(x,Y+12.8,36,2.6,.4,7,gold)}garland(2,Y+11.4,45,12,7);for(const[x,c]of[[-42,red],[-28,gold],[34,ripe],[46,red]])flowerAt(x,44,4,c)}}
// The chariot and horses of fire.
function fireChariot(){for(const[x,y,r]of[[0,0,70],[-46,14,34],[40,24,38],[34,-28,36]])rd(x,y,0,r,3.6,white);const hc=[E.roofLight,E.roofDark,E.clayR],fl=(x,y,z,s)=>{box(x,y,z,4.4*s,4.4*s,7*s,clay);box(x,y,z+7*s,3*s,3*s,6*s,gold);box(x,y,z+13*s,1.4*s,1.4*s,4*s,shine)},hs=(x,y)=>{for(const[i,j]of[[-13,-4],[13,-4],[-13,4],[13,4]]){box(x+i,y+j,4,2.4,2.4,16,hc);box(x+i,y+j,4,2.8,2.8,4,gold)}box(x,y,20,18,7,14,hc);box(x-20,y,22,3,3,14,gold);fl(x-21,y,32,.8);box(x+18,y,28,5,5,20,hc);box(x+24,y,42,9,4.6,8,hc);box(x+31.6,y,42,2.4,4,5,gold);box(x+18,y,50,2,1.6,4,hc);for(let i=0;i<4;i++)fl(x+15-i*5,y,46-i*4,.62);box(x+26,y+4.8,46,1.4,.4,2,hole)};
  disc(-42,-20,4,14,2,dark);hs(26,-20);
  box(-42,0,16,17,17,5,wood);box(-42,-16,21,17,2,18,gold);box(-26,0,21,2,17,24,gold);box(-58,0,21,2,17,8,gold);for(const o of[-9,0,9])fl(-42+o,-8,21,1.1);box(-42,16,21,17,2,18,gold);for(const o of[-10,0,10])box(-42+o,18.4,24,3.4,.5,11,o?clay:shine);box(0,0,22,22,1.8,3,wood);hs(28,18);disc(-42,22,4,15,2,dark);disc(-42,23,8.6,10.4,1.4,gold);box(-42,24.6,17,2.6,1,5,clay);for(const x of[-66,-58])fl(x,x<-60?6:26,4,1);fl(-20,40,4,.9);fl(52,36,4,.8)}
// The widow's jars, filled with oil.
function oilJars(){rd(0,0,0,56,3,sandy);for(const[x,y,s,c]of byDepth([[-30,-22,1,tile],[2,-32,1.15,clay],[30,-14,.85,tile],[-14,6,.9,clay],[-38,16,.7,clay],[16,14,1,tile],[-10,36,.75,tile]])){pot(x,y,3,s,c);rd(x,y,3+33.2*s,6*s,0,shine)}pot(38,22,3,.5,linen)}
// A bend in the Jordan where Naaman washed. k: 1 with the floating axe head.
function naamanRiver(k){rd(0,0,0,84,3,lawn);rd(0,0,3,72,1.4,rock);rd(0,0,4.5,66,.4,flat(E.water));for(const[r,c]of[[34,E.waterShine],[28,E.water],[21,E.waterShine],[15,E.water],[8,E.waterShine]])rd(8,8,5,r,.05,flat(c));for(const[x,y]of[[-40,10],[14,-44],[-14,44],[46,-12]])box(x,y,5,6,1,.3,pearl);
  rd(-44,-38,4,20,12,rock);box(-46,-40,16,11,9,4,purple);box(-46,-40,20,10,8,4,linen);box(-46,-40,24,8,7,3,red);box(-34,-32,16,3,3,6,gold);
  for(const[x,y,h]of byDepth([[-62,8,28],[-52,18,38],[-54,34,26],[46,-50,34],[60,-32,26],[52,-40,22],[14,62,28]])){box(x,y,3,1.6,1.6,h,leaf);box(x,y,3+h,2.4,2.4,8,wood)}
  if(k){box(32,30,5,17,2,3,woodL);box(20,40,5.2,7,8,3,silver);box(20,48,5.6,9,2,2,white);box(20,40,8.2,3,3,2,wood)}}
// King Ahaz's stairway, where the shadow moved back ten steps.
function shadowSteps(){rd(0,0,0,84,3,sandy);for(let i=0;i<10;i++)box(-46+i*10,-31,3,5,3,(10-i)*5.4+7,rock);for(let i=0;i<10;i++){const x=-46+i*10,q=(10-i)*5.4;box(x,0,3,5,28,q,i%2?wall:rock);box(x,-9,3+q,5,19,.2,flat(E.goldShade))}box(-46,-10,57,3.4,3.4,34,gold);box(-46,-10,91,5,5,5,shine)}
// The chest for the temple repairs, with coins.
function repairChest(){rd(0,0,0,50,3,sandy);box(-4,-4,3,28,18,4,dark);box(-4,-4,7,26,16,24,wood);for(const x of[-26,-4,18])box(x,12.4,7,2.4,.8,24,gold);for(const y of[-12,6])box(22.4,y,7,.8,2.4,24,gold);box(-4,-4,31,28,18,5,woodL);box(-4,-4,36,8,2.4,.4,hole);box(-4,12.8,20,4.4,.8,7,shine);box(-4,-4,38,2.4,.8,5,gold);const c=(x,y,h,k)=>{for(let i=0;i<h;i++)rd(x,y,3+i*3,6,2.4,(i+k)%2?silver:gold)};c(-22,30,3,0);c(-6,34,2,1);c(10,30,4,0);c(36,8,3,1);c(34,-10,2,0)}
// ---- 1 Chronicles: the Record House, roofed with a great open scroll, in ten steps ----
function scrollBays(x,y,z,m,r,w,h,f){for(let i=0;i<m;i++)for(let j=0;j<r;j++){const X=x+(i-(m-1)/2)*w,Z=z+j*h;box(X,y,Z,w/2-.7,.6,h-1.6,hole);if(f)for(let q=0;q<3;q++){if((i*3+j*5+q)%7==0)continue;const c=[linen,gold,ripe,red,white][(i*2+j+q)%5];box(X-w/3+q*w/3,y+.8,Z+.4,w/7,.8,h*.62,c);box(X-w/3+q*w/3,y+1.8,Z+h*.2,w/20,.3,h*.2,flat(E.window))}}}
function roller(x,y,z,r,b,c){const k=7;for(let i=0;i<k;i++){const m=(i+.5)/k*2-1,w=Math.sqrt(1-m*m)*r;box(x,y,z+i*2*r/k,w,b,2*r/k+.2,c)}for(const o of[1]){box(x,y+b+3,z+r*.55,r*.45,3,r*.9,wood);box(x,y+b+7,z+r*.4,r*.62,2,r*1.2,gold)}}
function recordHouse(n){
  box(0,0,0,63,63,4,n>8?lawn:sandy);const X=-8,Y=-10,a=50,b=34,z=12;box(X+2,Y+4,4,55,43,4,rock);if(n>1)box(X,Y,8,52,38,4,wall);
  for(let i=0;i<3;i++)if(n>1)box(X,34+i*4.4,4,16,2.4,8-i*2.6,rock);
  if(n<2){for(const[x,y]of[[-50,-40],[-20,-40],[10,-40],[36,-40],[-50,-10],[-50,18]])box(x,y,8,6,6,8,wall);box(26,20,8,12,8,10,wall);box(-10,20,8,10,7,4,woodL);box(-10,20,12,9,3,3,linen);return}
  const H=n<3?20:48;box(X,Y-b+2,z,a,2.4,H,wall);box(X-a+2,Y,z,2.4,b,H,wall);if(n<3){box(X+a-2,Y,z,2.4,b,H-8,wall);return}
  // ground floor: shelves behind the columns
  const y=Y+b-12;box(X,(Y-b+y)/2,z,a-2,(y-Y+b)/2,H,wood);scrollBays(X,y+.8,z+3,8,4,11.6,11,n>3);
  if(n>3){box(X,y+3,z,9,1.4,34,rock);win(X,y+4.6,z,7,31,n>7?shine:dark)}
  bricks(X+a-3,Y,z,3,b,H,5,4);for(const o of[-20,-2,16])paneR(X+a+.8,Y+o,z+16,4.4,16,n>7);
  const col=(x)=>{box(x,Y+b-3,z,4.6,4.6,4,rock);box(x,Y+b-3,z+4,3.2,3.2,H-9,linen);box(x,Y+b-3,z+H-5,4.6,4.6,5,gold)};
  if(n>4){for(let i=0;i<6;i++)col(X-46+i*18.2);box(X,Y,z+H,a+3,b+3,5,rock);box(X,Y,z+H+5,a+1,b+1,2,wall)}else{for(let i=0;i<6;i++)box(X-46+i*18.2,Y+b-3,z,4.6,4.6,4,rock);return}
  // upper floor
  const Z=z+H+7,A=38,B=23,h=30;box(X-3,Y-4,Z,A,B,h,wall);scrollBays(X-3,Y-4+B+.8,Z+4,5,2,14,12,1);for(const o of[-10,8])paneR(X-3+A+.8,Y-4+o,Z+8,4,13,n>7);box(X-3,Y-4,Z+h,A+2.4,B+2.4,3.4,wood);
  // family banners between the columns
  if(n>5)[purple,gold,red,leaf,clay].forEach((c,i)=>{const x=X-37+i*18.2;if(i==2&&n>7)return;box(x,Y+b,z+H-3,6.4,1,2,wood);box(x,Y+b,z+H-25,5,.8,22,c);box(x,Y+b+1,z+H-16,2.4,.4,6,c==gold?clay:gold)});
  // the roof: one long open scroll
  if(n>6){const T=Z+h+3.4;box(X-3,Y-4,T,A-2,B+4,4,linen);box(X-3,Y-4,T+4,A-4,B+4,.4,flat(E.foam));for(let i=0;i<6;i++)for(let j=0;j<2;j++)box(X-3-14+j*28,Y-4-20+i*8,T+4.4,(i*3+j)%4?11:7,1.1,.3,inkC);
    roller(X-3-A+1,Y-4,T-1,9,B+6,[E.cloth,E.clothShade,E.foam]);roller(X-3+A-1,Y-4,T-1,9,B+6,[E.cloth,E.clothShade,E.foam]);
    if(n>9){star(X-3,Y-4,T+5,1.1)}}
  if(n>8){for(const[x,q,c]of[[-54,48,red],[-36,50,gold],[24,50,ripe],[42,50,red]])plant(x,q,4,c);for(const x of[-28,12]){box(x,50,4,3.4,3.4,14,rock);flame(x,50,18,.8)}}
  if(n>9){garland(X,Y+b+3,z+H+1,46,13);palmAt(54,-44,4,.5);palmAt(54,16,4,.42)}
}
// David's tent for the ark. n: 2 with the ark inside.
function arkTent(n){box(0,0,0,60,50,3,n>1?lawn:sandy);box(0,0,3,48,38,2,ripe);box(0,0,5,44,34,.5,flat(E.goldShine));const h=60;
  box(0,-34,5,44,1.4,h,[E.water,E.sea,E.waterShine]);box(-44,0,5,1.4,34,h,linen);for(const x of[-44,-15,15,44])box(x,-34,5,2.2,2.2,h,gold);
  if(n>1){box(-2,8,5.5,30,17,4,rock);arkAt(-2,8,9.5,.95);for(const x of[-36,33]){box(x,14,5.5,2,2,20,gold);flame(x,14,25,.7)}}else{box(-8,6,5.5,12,8,8,wood);box(-8,6,13.5,10,7,3,linen)}
  for(const x of[-44,44])box(x,22,5,2.4,2.4,h,gold);const Z=5+h,p=22;box(0,-6,Z,50,31,4,linen);box(0,-6,Z+4,50,31,1,[E.cloth,E.clothShade,E.cloth],p);
  for(let i=0;i<4;i++)for(let q=0;q<14;q++){const t=(q+.5)/14;box(-37.5+i*25,-6+31*(1-t),Z+4+p*t-1,6,1.7,2.2,i%2?purple:blue)}
  for(let i=0;i<8;i++)box(-43.7+i*12.5,25.5,Z-7,5.6,.8,11,i%2?purple:linen);for(let i=0;i<5;i++)box(50.5,-31+i*12.5,Z-7,.8,6,11,i%2?purple:linen);for(const x of[-50,50])box(x,-6,Z+p+2,2,2,10,gold)}
// The temple musicians' stand: harps, cymbals, horns and drums.
function singers(n){box(0,0,0,56,46,3,sandy);box(-4,-8,3,48,34,8,wood);box(-4,-20,11,48,22,9,woodL);box(-4,-20,20,46,20,1,ripe);box(-4,16,11,46,9,1,ripe);
  lyre(-26,-22,21,.62,1);lyre(18,-22,21,.62,1);if(n<2)return;
  hornAt(-14,-10,21,1.1);for(const x of[-34,-2]){box(x,14,12,1.6,1.6,20,wood);disc(x,17,20,11,1.6,bronze);disc(x,18.8,27,4,1,shine)}rd(26,14,12,12,13,clay);rd(26,14,25,12.6,2.4,linen);for(const[x,z]of[[20,0],[30,0]])box(x,24.4,15,1,.4,8,gold);for(const[x,y]of[[-51,36],[50,-36]]){box(x,y,3,1.6,1.6,66,wood);box(x+7,y,48,7,1,20,x<0?purple:red);box(x+7,y+1,54,2.4,.4,7,gold)}}
// Supplies stored up for the temple, in three steps.
function templeStores(n){box(0,0,0,63,55,3,sandy);const lg=(x,y,z)=>{box(x,y,z,24,5,9,[E.roofDark,E.woodDark,E.clayR]);box(x+24.4,y,z+1.6,.5,3.4,6,flat(E.goldDome))};
  for(const y of[-44,-33,-22])lg(-32,y,3);for(const y of[-38,-27])lg(-32,y,12);lg(-32,-33,21);
  if(n>1){for(const[x,y,z]of[[14,-38,3],[36,-38,3],[36,-16,3],[14,-16,3],[14,-38,15],[36,-38,15],[24,-36,27]])box(x,y,z,10,9,11,(x+z)%4?rock:wall);for(const[x,y]of[[-46,2],[-26,2]]){box(x,y,3,9,9,10,bronze);box(x,y,13,9.6,9.6,2,clay)}box(-36,2,15,8,8,9,bronze)}
  if(n>2){const g=(x,y,z,c)=>box(x,y,z,6,3.4,4,c);for(const[c,X,Y]of[[gold,-42,32],[silver,-14,32]]){for(const j of[0,1,2])for(const i of[0,1])g(X+i*13-6,Y-8+j*8,3,c);for(const j of[0,1])g(X,Y-4+j*8,7,c);g(X,Y,11,c)}
    box(16,24,3,11,9,9,wood);box(16,24,12,9,7,0,flat(E.domeShade));for(const[x,y,c]of byDepth([[10,20,purple],[18,20,blue],[14,28,red],[21,27,shine]]))box(x,y,12,3,3,4,c);box(42,22,3,10,14,5,purple);box(42,22,8,9,13,5,linen);box(42,22,13,8,12,4,red)}}
// Banners for the family lines. n: 1 six, 2 all twelve.
function lineBanners(n){box(0,0,0,56,40,2,n>1?lawn:sandy);box(0,0,2,52,8,.4,flat(E.goldShine));const C=[purple,gold,red,leaf,clay,blue],f=(x,y,i)=>{rd(x,y,2,5,3,rock);standard(x,y,5,56+(i*7%3)*6,C[i%6],1)};for(let i=0;i<6;i++)f(-50+i*17,-28,i);if(n>1)for(let i=0;i<6;i++)f(-50+i*17,28,i+3)}
// ---- 2 Chronicles: the temple courtyard and the great bronze basin, in ten steps ----
function oxAt(x,y,z,d,s=1){const q=(i,j,k,a,b,h,c)=>d?box(x+j*s,y+i*s,z+k*s,b*s,a*s,h*s,c):box(x+i*s,y+j*s,z+k*s,a*s,b*s,h*s,c),c=[E.roofLight,E.roofDark,E.clayR];for(const[i,j]of byDepth([[-6,-3],[7,-3],[-6,3],[7,3]]))q(i,j,0,1.8,1.8,6,c);q(0,0,6,10,5.4,10,c);q(12,0,9,4.4,4.2,9,c);q(16.8,0,9,1.6,3.2,4,linen);for(const j of[-5,5])q(12,j,17,1.4,1.6,5,shine)}
function bronzeSea(x,y,z,s,w){
  rd(x,y,z,17*s,18*s,rock);const L=[];for(const o of[-16,0,16]){L.push([21,o,0]);L.push([o,21,1])}for(const[i,j,d]of byDepth(L))oxAt(x+i*s,y+j*s,z,d,s);
  const Z=z+18*s;rd(x,y,Z,19*s,4*s,bronze);rd(x,y,Z+4*s,25*s,7*s,bronze);rd(x,y,Z+11*s,29*s,8*s,bronze);rd(x,y,Z+15*s,29.6*s,2*s,clay);rd(x,y,Z+19*s,32*s,4*s,gold);rd(x,y,Z+23.2*s,28*s,0,flat(w?E.water:E.woodLight));if(w)for(const[i,j]of[[-12,4],[8,-10],[6,14]])box(x+i*s,y+j*s,Z+23.4*s,5*s,1*s,.2,pearl)}
function templeCourt(n){
  box(0,0,0,63,63,5,rock);box(0,0,5,61,61,.6,flat(E.wallTop));const z=5.6;for(let i=0;i<5;i++)for(let j=0;j<5;j++)if((i+j)%2==0&&(n>1||i+j<5))box(-48+i*24,-48+j*24,z,11,11,.3,flat(n>6&&(i+j)%4==0?E.goldShine:E.stone));
  if(n<2){for(const[x,y]of[[34,20],[14,42]])box(x,y,z,12,8,9,wall);box(34,20,z+9,9,6,7,rock);return}
  const colm=(x,y,h)=>{box(x,y,z,4,4,3,rock);box(x,y,z+3,2.8,2.8,h-6,linen);box(x,y,z+h-3,4,4,3,n>6?gold:rock)};
  // covered walk along the back right
  const ch=n>5?44:n>2?30:16;if(n>5){box(20,-58,z,42,2.4,ch,wall);for(let i=0;i<4;i++)box(-4+i*20,-55.4,z,5,.4,26,i%2?purple:rock)}for(let i=0;i<5;i++)colm(-14+i*18.6,-42,ch);if(n>5){box(20,-50,z+ch,44,12,4,wood);box(20,-50,z+ch+4,44,12,1,tile,0);for(let i=0;i<9;i++)box(-20+i*10,-50,z+ch+5,4.4,12.6,2,i%2?[E.roofLight,E.roofDark,E.roofLight]:clay)}
  if(n>7){ // repair scaffolding
    for(const x of[26,44,61])for(const y of[-33,-24])box(x,y,z,1.4,1.4,n>8?74:56,wood);for(const q of n>8?[24,46,66]:[24,46]){box(44,-28.5,z+q,19,6,2,woodL)}for(const x of[35,53])box(x,-22.4,z+36,1.2,.8,10,dark);box(35,-28,z+26,6,4,6,rock);box(54,-28,z+48,5,4,5,wall);for(let i=0;i<9;i++)box(31,-21,z+4+i*5,5,1,1.6,woodL);for(const x of[26.4,35.6])box(x,-21,z,1,1,48,wood)}
  // the temple front, looking right over the court
  const X=-42,Y=-12,H=n<3?18:88;bricks(X,Y,z,17,40,H,Math.round(H/10),4);
  if(n>2){const g=n>6;box(X,Y,z+H,19.6,42.6,5,g?gold:rock);for(let i=0;i<6;i++)box(X+12,Y-36+i*14.4,z+H+5,5,4,6,g?gold:wall);
    winR(X+17.8,Y,z,15,60,rock);winR(X+18.8,Y,z,12,56,n>8?shine:gold);if(n<9)for(const o of[-6,6])for(const q of[6,23,40])winR(X+19.8,Y+o,z+q,4,11,shine);else{for(const o of[-15,15])box(X+27,Y+o,z,8,1.2,54,gold);winR(X+19.8,Y,z,1.4,20,gold);winR(X+19.9,Y,z+20,3,5,clay)}
    for(const o of[-14,14])paneR(X+17.8,Y+o,z+56,4,14,n>4);
    for(let i=0;i<4;i++){pane(X-10,Y+40.8,z+14+i*18,3,10,n>4);pane(X+7,Y+40.8,z+14+i*18,3,10,n>4)}
    for(let i=0;i<3;i++)box(X+22+i*4,Y,z,2.4,20,6-i*2,rock);
    if(n>9)for(const o of[-34,34]){winR(X+18.6,Y+o,z+22,4.6,30,purple);winR(X+19.4,Y+o,z+33,2.4,8,gold)}
    for(const o of[-24,24]){const u=X+27,v=Y+o;rd(u,v,z,8,4,bronze);for(let i=0;i<5;i++)rd(u,v,z+4+i*12,6,12,i%2?[E.roofLight,E.roofDark,E.clayT]:bronze);rd(u,v,z+64,8,4,gold);rd(u,v,z+68,7,7,bronze);rd(u,v,z+75,9,4,gold)}}
  if(n==5){cloud(X+6,Y-6,z+H+12,.9);cloud(X+2,Y+20,z+H+8,.66)}
  if(n>3)bronzeSea(24,16,z,.98,1);
  if(n>4)for(const[x,y]of[[-38,46],[-22,54]]){box(x,y,z,6,6,6,bronze);rd(x,y,z+6,8,5,bronze);rd(x,y,z+11.2,6.4,0,flat(E.water))}
  if(n>8)for(const[x,y]of[[-54,54],[56,-19]]){box(x,y,z,3.4,3.4,20,rock);flame(x,y,z+20,.9)}
  if(n>9){for(const[x,y,c]of[[-55,42,red],[-54,32,gold]])plant(x,y,z,c);star(X+4,Y,z+H+11,1.2)}
}
// The bronze platform where Solomon knelt to pray.
function bronzePlatform(){rd(0,0,0,58,3,sandy);box(0,-4,3,30,30,18,bronze);for(const o of[-18,0,18]){box(o,26.4,6,6.4,.5,11,clay);box(30.4,-4+o,6,.5,6.4,11,[E.roofDark,E.roofDark,E.roofLight])}box(0,-4,21,32,32,3,gold);box(0,-4,24,20,20,1,purple);box(0,-4,25,12,7,4,linen);for(let i=0;i<3;i++)box(0,30+i*5,3,11,2.8,14-i*5,bronze);for(const x of[-28,28])box(x,-32,24,2,2,20,gold)}
// Paved square where the people gather.
function gatherSquare(){box(0,0,0,63,63,1.6,rock);box(0,0,1.6,60,60,.2,flat(E.wallTop));for(const[r,c]of[[52,E.stone],[44,E.wallTop],[34,E.goldShine],[26,E.wallTop],[14,E.stone]])rd(0,0,1.9,r,.05,flat(c));for(let i=0;i<8;i++){const t=i/8*6.283+.39;box(Math.cos(t)*39,Math.sin(t)*39,2,4,4,.3,flat(i%2?E.domeShine:E.clayT))}for(const[x,y]of[[-55,-55],[55,-55],[-55,55],[55,55]])box(x,y,1.8,4,4,.4,flat(E.goldDome))}
// King Uzziah's farm tower. n: 2 finished, with a well and vines.
function farmTower(n){rd(0,0,0,76,3,n>1?lawn:sandy);if(n<2){bricks(-10,-14,3,22,22,30,3,3);box(-10,-14,33,17,17,0,hole);for(const[x,y]of[[34,6],[20,28]])box(x,y,3,9,7,8,rock);box(-28,32,3,16,4,5,woodL);return}
  tower(-14,-18,3,1.28,1,1);rd(36,-4,3,15,9,rock);rd(36,-4,12.2,10,0,flat(E.water));for(const y of[-17,9])box(36,y,3,2,2,32,wood);box(36,-4,35,2.4,16,3,woodL);box(36,-4,22,.6,.6,13,linen);box(36,-4,18,3,3,5,wood);
  for(const[x,y]of byDepth([[-34,30],[-14,34],[6,38]])){box(x,y,3,1.6,1.6,20,wood);box(x,y,18,9,5,9,leaf);for(const o of[-5,1,6])box(x+o,y+5.4,13,2,1.4,7,ripe)}}
// Heaps of grain, fruit and oil brought to the temple.
function titheHeaps(){box(0,0,0,60,50,3,rock);const hp=(x,y,r,c,d)=>{for(let i=0;i<5;i++)rd(x,y,3+i*6,r*(1-i*.19),6,i%2?d:c)};hp(-26,-20,28,gold,[E.goldShade,E.woodLight,E.goldShine]);hp(28,-24,23,leaf,young);for(const[x,y,z]of[[20,-4,12],[34,-4,12],[27,-8,20],[46,-18,12],[40,-10,20]])box(x,y,z,3,3,4,(x%4)?clay:ripe);hp(-8,24,18,ripe,purple);for(const[x,y,s,c]of byDepth([[28,16,.8,tile],[44,10,.65,clay],[34,34,.7,clay]]))pot(x,y,3,s,c);sheafAt(-42,22,3,.9)}
// David's gold shields on a rack.
function goldShields(){box(0,0,0,48,16,4,wood);for(const x of[-44,44])box(x,0,4,3,3,56,wood);for(const z of[26,54])box(0,0,z,46,2,4,woodL);for(const[x,z]of[[-26,34],[0,34],[26,34],[-13,6],[13,6]]){disc(x,4,z,12,1.4,gold);disc(x,5.6,z+4,8,1,shine);box(x,7,z+10,2.6,1,4,clay)}}
// The king's table, with a place for Mephibosheth.
function kingsTable(){box(0,0,0,56,42,1.4,ripe);box(0,0,1.4,52,38,.3,flat(E.domeShine));for(const x of[-28,0,28]){box(x,-24,1.7,7,6,9,wood);box(x,-24,10.7,7.4,6.4,3,x?red:purple)}box(0,-31,1.7,9,2,30,gold);for(const x of[-34,34])box(x,0,1.7,3,11,15,wood);box(0,0,16,42,14,3,woodL);box(0,0,19,40,12.4,1,linen);box(0,0,20,12,12.6,.4,purple);for(const[x,c]of[[-28,gold],[24,gold]]){rd(x,0,20,8,3,wood);rd(x,0,23,6,4,c)}rd(0,0,20.4,8,4,clay);for(const[i,j]of[[-3,0],[3,2],[1,-4]])box(i,j,24,2.6,2.6,4,ripe);for(const x of[-14,14])box(x,4,20,2,2,7,gold);for(const x of[-22,22]){box(x,26,1.7,7,6,9,wood);box(x,26,10.7,7.4,6.4,3,gold)}}
const span=(k,n)=>Array.from({length:n},(_,i)=>i+1);
for(const[k,f,n]of[['davidCity',davidCity,10],['solTemple',solTemple,9],['cedarPalace',cedarPalace,3],['carmel',carmel,3],['shunemHouse',shunem,10],['kingsGate',kingsGate,3],['recordHouse',recordHouse,10],['arkTent',arkTent,2],['singersStand',singers,2],['templeStores',templeStores,3],['lineBanners',lineBanners,2],['templeCourt',templeCourt,10],['farmTower',farmTower,2]])for(let i=1;i<=n;i++)S[k+i]=()=>f(i);
Object.assign(S,{gateRoad,araunahFloor1(){araunahFloor(0)},araunahFloor2(){araunahFloor(1)},goldShields,kingsTable,cedarLogs,ivoryThrone,ravenBrook,kingsRoad1(){kingsRoad(0)},kingsRoad2(){kingsRoad(1)},kingsRoad3(){kingsRoad(2)},fireChariot,oilJars,naamanRiver1(){naamanRiver(0)},naamanRiver2(){naamanRiver(1)},shadowSteps,repairChest,bronzePlatform,gatherSquare,titheHeaps});
// ---------- batch 16 helpers ----------
const royalB=[E.water,E.sea,E.waterShine],hyrax=[E.woodLight,E.wood,E.goldShade],snowy=[E.foam,E.clothShade,E.foam];
// A short timber mast with a pennant. c: cloth.
function pennant(x,y,z,h,c){box(x,y,z,1.4,1.4,h,wood);box(x+8,y,z+h-14,7,1,12,c);box(x+8,y+1.2,z+h-10,2.4,.4,4,c==gold?clay:gold);box(x,y,z+h,2.4,2.4,2.8,gold)}
// Two poles and planks standing against a wall that faces left.
function scaffold(x,y,z,a,h){for(const o of[-a,0,a])for(const q of[-5,5])box(x+o,y+q,z,1.3,1.3,h,wood);for(let k=1;k*22<h;k++)box(x,y,z+k*22,a+2,6,2,woodL);for(let i=0;i<Math.floor(h/6);i++)box(x-a*.5,y+6.4,z+3+i*6,4,1,1.6,woodL)}
// ---- Ezra: the second temple with the rebuilt altar in front, in nine steps ----
// Three rows of great stones, then one row of timber. m: how many times, s: rows left over.
function stoneTimber(x,y,z,a,b,m){for(let i=0;i<m;i++){bricks(x,y,z+i*22,a,b,18.6,2,5);box(x,y,z+i*22+18.6,a+.7,b+.7,3.4,wood)}}
function stoneAltar(x,y,z,n){const s=1.22;box(x,y,z,20*s,18*s,7*s,rock);for(let i=0;i<4;i++)box(x+(-13.5+i*9)*s,y+18.2*s,z+.8,4*s,.5,5.4*s,i%2?wall:rock);bricks(x,y,z+7*s,16*s,14.5*s,17*s,2,3);box(x,y,z+24*s,18.4*s,16.8*s,3.4*s,rock);for(const[i,j]of[[-1,-1],[1,-1],[-1,1]])box(x+i*15.4*s,y+j*13.8*s,z+27.4*s,3*s,3*s,6*s,wall);for(const o of[-7,0,7])box(x,y+o*s,z+27.4*s,11*s,2.4*s,3.4*s,wood);flame(x,y,z+31*s,n>4?2.2:1.9);box(x+15.4*s,y+13.8*s,z+27.4*s,3*s,3*s,6*s,wall);for(let i=0;i<5;i++)box(x+22.6*s+i*5,y,z,2.5,10,(24-i*4.8)*s,i%2?wall:rock)}
function secondTemple(n){
  box(0,0,0,63,63,4,n>5?lawn:sandy);if(n>1)box(-3,2,4,56,57,2,rock);
  const z=6,X=0,Y=-28,a=38,b=26;
  if(n<2){for(const[x,y,w,d,h,c]of byDepth([[-44,-46,10,8,30,wall],[-20,-50,12,7,18,rock],[8,-48,9,9,26,wall],[34,-44,11,8,12,rock],[-48,-16,8,11,20,rock],[-26,-20,9,7,9,wall],[-2,-22,12,9,14,rock],[26,-14,9,9,8,wall],[48,-12,7,10,16,rock],[-42,18,11,8,8,wall],[-14,10,8,8,10,rock],[12,16,13,8,7,wall],[40,22,9,11,11,rock],[-24,42,9,8,7,rock],[8,44,8,7,9,wall],[34,50,11,6,6,rock]]))box(x,y,4,w,d,h,c);
    box(-2,-22,18,8,6,5,wall);box(-26,2,4,18,2.4,3,dark);box(24,34,4,3,16,3,dark);for(const[x,y]of[[-32,30],[20,0],[50,44],[-52,46]])box(x,y,4,2,2,7,leaf);return}
  // rooms along the back of the court
  if(n>7){box(2,-59,4,58,3,30,wall);box(2,-59,34,59,4,3,rock);box(-59,-4,4,3,56,30,wall);box(-59,-4,34,4,57,3,rock)}
  if(n<3){for(const[x,y,q]of[[-40,-40,2],[-14,-44,3],[14,-42,2],[40,-40,3],[42,-14,2]])for(let k=0;k<q;k++)box(x,y,z+k*8,10-k,8-k,7.4,k%2?wall:rock);box(-14,-12,z,16,3,3,woodL);box(-14,-6,z,16,3,3,wood);box(-32,36,z,22,20,1.6,wall);return}
  // the house: great stones and timber
  box(X+2,Y+3,z,a+4,b+5,5,rock);const Z=z+5,m=n<4?0:n<5?2:3;
  if(!m){bricks(X,Y,Z,a,b,11,1,5);box(X,Y,Z+11,a-6,b-6,0,flat(E.stoneShade));for(const[x,y]of[[36,30],[48,18]])box(x,y,z,8,6,8,wall)}
  else{stoneTimber(X,Y,Z,a,b,m);
    if(n<5){box(X,Y,Z+m*22,a-5,b-5,0,hole);win(X,Y+b+.8,Z,10,40,hole);scaffold(26,Y+b+9,z,14,62);box(X-20,Y+4,Z+44,6,5,7,rock);box(X+14,Y+18,Z+44,7,4,7,wall)}
    else{const H=Z+66,on=n>5;
      box(X,Y,H,a+3,b+3,5,rock);box(X,Y,H+5,a+.6,b+.6,4,wall);box(X,Y,H+9,a+2.4,b+2.4,2.4,n>7?gold:rock);box(X,Y,H+11.4,a-2,b-2,.3,flat(E.wallTop));box(X,Y-4,H+11.7,a-12,b-12,5,wall);box(X,Y-4,H+16.7,a-10.6,b-10.6,2.4,n>7?gold:rock);
      for(const o of[-28,28])for(const q of[27,49])pane(X+o,Y+b+.8,Z+q-1,3.4,12,on);for(const o of[-15,3])for(const q of[27,49])paneR(X+a+.8,Y+o,Z+q-1,3.2,12,on);
      // porch with its gold doors, facing the altar
      bricks(X,Y+b+4,Z-3,18,5,82,8,2);box(X,Y+b+4,Z+79,20,7,4,n>7?gold:rock);for(const o of[-14,0,14])box(X+o,Y+b+4,Z+83,4,4,6,wall);
      win(X,Y+b+9.8,Z-3,12,52,rock);win(X,Y+b+10.8,Z-3,9.6,48,n>6?gold:wood);for(const o of[-4.8,4.8])for(const q of[4,19,34])win(X+o,Y+b+11.4,Z-3+q,3,10,n>6?shine:woodL);
      for(const o of[-7,7])pane(X+o,Y+b+9.8,Z+54,2.8,13,on);
      if(n>6)win(X,Y+b+9.8,Z+70,12,4,gold)}}
  for(let i=0;i<3;i++)if(n>3)box(X,Y+b+13+i*3.4,z,16,1.8,7-i*2.2,rock);
  // rooms on the right side for the temple treasure
  if(n>5){box(49,-24,z,9,24,26,wall);box(49,-24,z+26,10.6,25.6,3.4,wood);box(49,-24,z+29.4,8.6,23.6,.8,rock);for(const y of[-38,-24,-10])paneR(58.8,y,z+8,3.6,11,true)}
  stoneAltar(-34,33,z,n);
  if(n>6){ // gold and silver vessels
    box(34,20,z,14,8,9,wood);box(34,20,z+9,15,9,1.4,purple);for(const[x,y,c]of[[24,17,gold],[33,17,silver],[42,17,gold],[28,24,silver],[38,24,gold]]){rd(x,y,z+10.4,3.2,3,c);rd(x,y,z+13.4,4,4,c)}}
  if(n>8){for(const[x,y,c]of[[14,40,red],[28,44,gold],[42,44,ripe]])plant(x,y,z,c);garland(X,Y+b+11.6,Z+77,16,6);
    for(const x of[-2,-52]){box(x,56,z,3.4,3.4,18,rock);flame(x,56,z+18,.7)}star(X,Y+b+4,Z+89,.9)}
}
// The road home from Babylon. k: 1 green at the edges.
const HR=[[-64,-10],[-55,-6],[-46,-4],[-37,-4],[-28,-6],[-19,-9],[-10,-11],[-1,-11],[8,-9],[17,-5],[26,0],[35,5],[44,8],[53,10],[62,10]];
function homeRoad(k){for(const[x,y]of HR)rd(x,y,0,12,1,k?lawn:flat(E.goldShade));for(const[x,y]of HR)rd(x,y,1.1,9.4,.3,flat(k?E.wallTop:E.goldShine));HR.forEach(([x,y],i)=>{if(i%2)box(x,y+(i%4-2)*2,1.5,2.6,1.6,.4,k?rock:flat(E.goldDome));if(k&&i%4==1)box(x+3,y-11,1,2,2,5,leaf)})}
// Homes for the families who came back. n: 1 to 3.
function returnHomes(n){box(0,0,0,63,56,3,n>1?lawn:sandy);const L=[[-30,-28,17,15,32,1],[14,-32,14,13,24,0],[42,-10,13,14,30,2],[-34,16,14,13,24,0],[6,14,14,13,28,1]];
  if(n<2){home(...L[0].slice(0,2),3,17,15,32,1,0);for(const[x,y]of[[14,-32],[34,-28]])box(x,y,3,9,7,8,rock);box(14,2,3,18,3,3,woodL);box(16,9,3,16,3,3,wood);sack(-26,18,3);return}
  for(const[x,y,a,b,h,k]of byDepth(L.slice(0,n>2?5:3)))home(x,y,3,a,b,h,k,n>2);
  if(n>2){box(-30,-28,38.6,11,9,2,wood);plant(-24,-22,38,red);box(34,32,3,3,3,26,wood);rd(34,32,27,15,9,leaf);rd(34,32,36,10,7,leaf);for(const x of[-34,-10])flowerAt(x,42,3,x<-20?gold:red);pot(8,42,3,.6,tile)}else{pot(-24,22,3,.7,tile);pot(-4,28,3,.55,clay)}}
// King Cyrus's clay record, on a stand.
function cyrusRecord(){rd(0,0,0,40,4,sandy);box(0,0,4,30,16,5,rock);for(const x of[-22,22])box(x,0,9,4,10,18,wood);for(let i=0;i<9;i++){const m=(i+.5)/9*2-1,w=Math.sqrt(1-m*m)*17;box(0,0,18+i*3.8,30-Math.abs(m)*4,w,4,peach);if(i>1&&i<8)for(let j=0;j<6;j++)if((i*3+j)%5)box(-20+j*8,w+.4,19.4+i*3.8,2.8,.3,1.3,flat(E.woodDark))}}
// The gold and silver bowls that Cyrus gave back.
function vesselChest(){rd(0,0,0,56,3,sandy);box(-14,-14,3,26,15,5,dark);box(-14,-14,8,24,13,16,wood);for(const x of[-32,-14,4])box(x,-.4,8,2.4,.8,16,gold);box(-14,-14,24,22,11,2,purple);const V=(x,y,z,s,c)=>{rd(x,y,z,3*s,3*s,c);rd(x,y,z+3*s,6*s,5*s,c);rd(x,y,z+8*s,7*s,1.6*s,c==gold?shine:pearl)};V(-28,-14,26,1,gold);V(-13,-15,26,1.2,silver);V(2,-13,26,1,gold);for(const[x,y,s,c]of byDepth([[24,-22,1.3,silver],[32,2,1.2,gold],[-30,22,1.4,gold],[-6,26,1.2,silver],[16,24,1.4,gold]]))V(x,y,3,s,c)}
// Cedar logs floated down the coast.
function cedarRaft(){rd(0,0,0,72,3,flat(E.goldShine));rd(0,0,3.1,66,1.4,flat(E.water));for(const[x,y,l]of[[-34,-34,9],[20,-44,8],[-48,10,7],[44,26,8],[8,48,10]])box(x,y,4.6,l,1.2,.3,pearl);for(let i=0;i<5;i++){const y=-22+i*11;box(0,y,4.6,40,5,9,[E.roofDark,E.woodDark,E.clayR]);box(40.4,y,6,.5,3.4,6.4,flat(E.goldDome))}for(const x of[-24,22])box(x,0,13.6,3,28,2.4,woodL);for(let i=0;i<4;i++)box(-1,-15+i*11,13.6,30,4.6,8,[E.roofDark,E.woodDark,E.clayR]);for(let i=0;i<4;i++)box(29.4,-15+i*11,15,.5,3,5.4,flat(E.goldDome));box(-14,0,21.6,2.4,1.4,34,wood);box(-6,0,42,7,1,12,linen)}
// Tools left lying while the work is stopped.
function idleTools(){rd(0,0,0,52,3,sandy);box(-10,-16,3,20,11,12,rock);box(-14,-18,15,12,8,10,wall);box(24,-4,3,9,9,8,wall);for(const[x,y,h]of[[-34,2,16],[-24,10,11],[12,-32,18],[36,8,10],[2,26,14],[-10,30,9]]){box(x,y,3,1.8,1.8,h,leaf);box(x+4,y-2,3,1.8,1.8,h*.6,leaf)}box(6,8,3,18,1.6,2,wood);box(-12,8,3,4,5,5,silver);box(24,8,3,1.6,12,2,woodL);rd(-22,26,3,9,8,wood);rd(-22,26,11.2,7,0,flat(E.stoneShade));flowerAt(18,28,3,red)}
// The people wait in the rain, under shelters in the square.
function rainShelter(){box(0,0,0,56,48,2,rock);box(0,0,2,53,45,.3,flat(E.wallTop));for(const[x,y]of[[-28,26],[20,30],[34,-20]])rd(x,y,2.4,9,.2,flat(E.water));const T=(x,y,c)=>{for(const[i,j]of[[-14,-11],[14,-11]])box(x+i,y+j,2,1.4,1.4,38,wood);box(x,y,2,13,9,6,woodL);box(x,y,8,13,9,2,c);for(const[i,j]of[[-14,11],[14,11]])box(x+i,y+j,2,1.4,1.4,32,wood);box(x,y,34,17,14,2.4,linen,9);box(x,y+14.2,31,17,.6,4,c)};T(-28,-22,red);T(14,-24,gold);T(-8,10,purple);for(const[x,y,z]of[[-44,-40,70],[-20,-44,84],[6,-40,76],[30,-36,88],[44,-10,72],[-46,-8,80],[0,-10,90],[26,10,74],[-22,18,68]])box(x,y,z,.8,.8,8,blue)}
// ---- Nehemiah: the wall, built by many families side by side, in ten steps ----
// One family's stretch of wall. dir u or v, l: half length, h: height, c: its stone.
function stretch(x,y,z,l,h,c,dir,t){const u=dir=='u',a=u?l:5,b=u?5:l,r=Math.max(1,Math.round(h/8));if(h<=0)return;box(x,y,z,a,b,h,c);const d=c==wall?rock:c==rock?wall:c==linen?rock:linen;for(let i=0;i<r;i++)for(let j=0;j<2;j++)if((i+j)%2==0){const o=(j-.5)*l;u?box(x+o,y+5,z+i*h/r+.6,l*.4,.5,h/r-1.2,d):box(x+5,y+o,z+i*h/r+.6,.5,l*.4,h/r-1.2,d)}
  if(t)for(const o of[-.6,.1,.75])u?cren(x+o*l,y,z+h,3):cren(x,y+o*l,z+h,3)}
function hananel(x,y,z,h,n){for(let i=0;i<Math.floor(h/9);i++)rd(x,y,z+i*9,13,9.1,i%2?rock:wall);if(n<5)return;const t=z+Math.floor(h/9)*9;pane(x-3,y+13.6,z+22,2.2,11,n>9);paneR(x+13.6,y-3,z+22,2.2,11,n>9);rd(x,y,t,16,4,rock);for(const[i,j]of byDepth([[-13,-4],[-4,-13],[8,-10],[-10,8],[13,3],[3,13]]))box(x+i,y+j,t+4,3.4,3.4,6,wall);if(n>5)pennant(x,y,t+4,34,red)}
function cityWall(n){
  box(0,0,0,63,63,4,n>6?lawn:sandy);const K=52,z=4,H=[0,0,0,9,18,36,36,36,36,36,36][n],top=n>4,C=[wall,peach,rock,linen,gold];
  const F=H>30?27:H,P=[-41,-15,11,37]; // stretches along each side
  const hs=(i,s)=>n<2?[14,3,20,6,9,24,4,12][(i+s*3)%8]:n<3?[8,3,9,5,7,8,3,6][(i+s*3)%8]:n<4?[18,9,0,14,9,20,9,16][(i+s*3)%8]:s>1?F:H;
  // far sides
  P.forEach((p,i)=>{stretch(p,-K,z,12.6,hs(i,0)*(top?1.1:1),C[(i*2)%5],'u',top);stretch(-K,p,z,12.6,hs(i,1)*(top?1.1:1),C[(i*2+1)%5],'v',top)});
  box(-K,-K,z,9,9,top?50:hs(1,2),wall);if(top){pane(-K-2,-K+9.6,z+34,2.6,10,n>9);paneR(-K+9.6,-K,z+34,2.6,10,n>9);box(-K,-K,z+50,11,11,4,rock);for(const[i,j]of[[-1,-1],[1,-1],[-1,1],[1,1]])cren(-K+i*8,-K+j*8,z+54,3)}
  if(n<3)for(const[x,y,a,c]of byDepth([[-30,-24,8,rock],[-4,-32,10,wall],[22,-26,7,rock],[-26,8,9,wall],[6,2,11,rock],[30,8,8,wall],[-8,30,7,rock],[24,32,9,rock],[-34,34,6,wall]]).slice(0,n<2?9:5))box(x,y,z,a,a*.8,a*.8,c);
  // the city inside
  if(n>6){
    box(-8,-8,z,38,38,18,rock);box(-8,-8,z+18,36.6,36.6,.4,n>8?lawn:sandy);box(-16,-16,z+18,26,26,16,rock);
    const A=[[-24,-24,z+34,13,12,30,2],[0,-28,z+34,8,9,20,0],[-28,0,z+34,9,8,22,1],[-4,-4,z+34,9,9,16,1],[20,-30,z+18.4,8,9,26,1],[-32,20,z+18.4,9,8,22,0],[20,-6,z+18.4,8,9,18,0],[-8,20,z+18.4,10,8,20,1],[14,16,z+18.4,9,9,14,2]];
    const q=n<8?4:n<9?7:9;pile(A.slice(0,q).map(([x,y,e,a,b,h,k])=>[x+e*.5,y+e*.5,()=>home(x,y,e,a,b,h,k,n>9)]));
    if(n>8){flowerAt(-24,32,z+18.4,red);flowerAt(28,-18,z+18.4,gold)}}
  // right corner tower and left corner tower
  const ovens=()=>{box(K,-K,z,10,10,top?44:hs(2,3),peach);if(top){box(K,-K,z+44,12,12,4,rock);for(const[i,j]of[[-5,-4],[5,4]]){roundTop(K+i,-K+j,z+48,6,clay);box(K+i,-K+j,z+56,2,2,3,hole)}win(K,-K+10.6,z+26,2.6,11,n>9?shine:hole);winR(K+10.6,-K,z+26,2.6,11,n>9?shine:hole)}};
  const left=()=>{box(-K,K,z,9,9,top?40:hs(3,1),rock);if(top){box(-K,K,z+40,11,11,4,wall);for(const[i,j]of[[-1,-1],[1,-1],[-1,1],[1,1]])cren(-K+i*8,K+j*8,z+44,3);pane(-K,K+9.6,z+20,2.6,11,n>9);if(n>5)pennant(-K,K,z+44,30,purple)}};
  ovens();
  // near right side with the Fish Gate
  const gateU=()=>{const x=-13;for(const o of[-15,15]){const h=n<2?16:n<4?12:n<5?24:42;bricks(x+o,K+1,z,6,7,h,Math.max(1,Math.round(h/9)),2);if(top){box(x+o,K+1,z+h,7.6,8.6,4,rock);for(const j of[-5,5])for(const i of[-4,4])cren(x+o+i,K+1+j,z+h+4,2.4)}}
    if(n<2){box(x-3,K,z,1.6,3,14,dark);box(x+5,K+4,z,6,1.6,3,dark);return}
    if(top){box(x,K,z,9,4,26,hole);box(x,K+1,z+26,9.4,5,10,wall);box(x,K+6.4,z+28,7,.5,5,rock);if(n>5){for(const o of[-4.5,4.5]){box(x+o,K+4.6,z,4.2,.8,25,n>9?gold:wood);for(const q of[6,18])box(x+o,K+5.6,z+q,4.2,.4,2.4,bronze)}}else box(x,K+4.4,z+12,8,.8,3,wood)}};
  const gateV=()=>{const y=-2;for(const o of[-15,15]){const h=n<2?10:n<4?14:n<5?24:42;bricks(K+1,y+o,z,7,6,h,Math.max(1,Math.round(h/9)),2);if(top){box(K+1,y+o,z+h,8.6,7.6,4,rock);for(const j of[-4,4])for(const i of[-5,5])cren(K+1+i,y+o+j,z+h+4,2.4)}
      if(o<0){if(n<2){box(K+2,y,z,3,1.6,12,dark);continue}if(top){box(K,y,z,4,9,26,hole);box(K+1,y,z+26,5,9.4,10,wall);box(K+6.4,y,z+28,.5,7,5,rock);if(n>5){for(const q of[-4.5,4.5]){box(K+4.6,y+q,z,.8,4.2,25,n>9?gold:wood);for(const e of[6,18])box(K+5.6,y+q,z+e,.4,4.2,2.4,bronze)}}else box(K+4.4,y,z+12,.8,8,3,wood)}}}};
  stretch(K,-31,z,12,hs(2,2),C[2],'v',top);gateV();stretch(K,30,z,11,hs(4,2),C[3],'v',top);
  left();stretch(-37,K,z,8,hs(1,3),C[4],'u',top);gateU();stretch(23,K,z,16,hs(6,3),C[1],'u',top);
  hananel(K,K,z,n<2?9:n<4?18:n<5?27:45,n);
  if(n==3||n==4){scaffold(24,K+10,z,13,n>3?46:40);box(-40,60,z,8,3,5,rock)}
  if(n==4)for(const[x,c]of[[-44,red],[-34,gold],[14,purple],[34,red]]){box(x,K,z+18,1,1,30,wood);box(x,K,z+48,1.8,1.2,6,silver);disc(x+4,K+4,z+19,5,1,c)}
  if(n>8){garland(24,K+5.8,z+34,14,7);for(const[x,c]of[[14,purple],[32,royalB]]){box(x,K+5.8,z+8,4.6,.5,22,c);box(x,K+6.4,z+16,2,.4,5,gold)}for(const[y,c]of[[-36,red],[-26,purple],[26,royalB]]){box(K+5.8,y,z+8,.5,4.2,22,c);box(K+6.4,y,z+16,.4,2,5,gold)}}
  if(n>9)for(const[x,y]of[[-28,63],[2,63]]){box(x,61,z,2,2,12,rock);flame(x,61,z+12,.5)}
}
// The king's golden cup on its table.
function kingsCup(){rd(0,0,0,40,3,sandy);rd(0,0,3,24,3,purple);for(const[i,j]of[[-14,-14],[14,-14],[-14,14],[14,14]])box(i,j,6,2.4,2.4,18,wood);box(0,0,24,20,20,4,woodL);box(0,0,28,18,18,1,linen);rd(-2,-2,29,8,3,gold);rd(-2,-2,32,3.4,12,gold);rd(-2,-2,44,8,4,gold);rd(-2,-2,48,11,14,gold);rd(-2,-2,62,12,3,shine);rd(-2,-2,65.2,9,0,ripe);for(const[i,c]of[[-6,red],[0,ripe],[6,red]])box(-2+i,9.4,53,1.8,.5,4,c);amphora(13,10,29,22,tile)}
// A builder's place: trowel, sword, spear and shield.
function buildersPost(){rd(0,0,0,58,3,sandy);box(-20,-22,3,20,10,12,rock);box(-26,-22,15,10,9,10,wall);box(-8,-20,15,7,8,10,peach);rd(24,-20,3,13,9,wood);rd(24,-20,12.2,11,0,flat(E.stone));box(24,-20,12,1.4,1.4,16,wood);for(const x of[-34,-14,6]){box(x,12,3,1.6,1.6,64,wood);box(x,12,67,2.6,1.6,9,silver)}box(-14,12,30,24,1.2,3,woodL);for(const[x,c]of[[-24,red],[-4,purple]]){disc(x,15,12,11,1.6,c);disc(x,17,19,4,1,gold)}box(30,16,3,14,9,9,wood);box(30,16,12,15,10,2,woodL);box(24,14,14,1.6,7,2,wood);box(24,22,14,4,3,1.6,silver);box(36,16,14,1.8,9,1.8,silver);box(36,6,14,4,1.4,2,gold);hornAt(-2,36,3,1.1)}
// The high wooden platform where Ezra read. n: 2 with the open scroll.
function readPlatform(n){box(0,0,0,58,46,2,rock);const z=2,h=30;for(const x of[-34,-11,12,34])for(const y of[-22,20])box(x,y,z,2.6,2.6,h,wood);for(const x of[-22,22])box(x,20.6,z+13,11,1.2,2.4,woodL);box(0,0,z+h,42,27,4,woodL);for(let i=0;i<7;i++)box(-36+i*12,0,z+h+4,5.4,26.4,.6,i%2?wood:woodL);const Z=z+h+4.6;
  box(0,-25.4,Z,41,1.2,3,wood);box(0,-25.4,Z+15,41,1.2,2.4,woodL);for(let i=0;i<6;i++)box(-40+i*16,-25.4,Z,1.4,1.4,16,wood);for(let i=0;i<4;i++)box(-40,-16+i*12,Z,1.4,1.4,16,wood);box(-40,0,Z+15,1.2,26,2.4,woodL);
  for(let i=0;i<6;i++)box(47+i*3.6-3,4,z,1.8,9,h-i*5,i%2?wood:woodL);
  if(n<2)return;box(0,2,Z,7,6,18,wood);box(0,2,Z+18,20,9,2.6,woodL);box(0,2,Z+20.6,17,7.4,1,linen);for(const x of[-19,19])box(x,2,Z+19,2.4,9.6,5,linen);for(let i=0;i<5;i++)for(const x of[-8,8])box(x,-3+i*2.6,Z+21.7,i%2?5:6,.6,.2,inkC);
  for(const x of[-34,34]){box(x,-18,Z,1.6,1.6,46,wood);box(x+(x<0?7:-7),-18,Z+24,6,1,20,x<0?purple:royalB);box(x+(x<0?7:-7),-16.8,Z+30,2.2,.4,7,gold)}for(const[x,c]of[[-30,red],[-22,gold],[24,ripe]])flowerAt(x,34,z,c)}
// Shelters made from branches for the feast.
function leafyBooths(){rd(0,0,0,76,3,lawn);const B=(x,y,s,c)=>{for(const[i,j]of[[-15,-12],[15,-12]])box(x+i*s,y+j*s,3,1.6,1.6,34*s,wood);box(x,y-12*s,3,14*s,1,28*s,young);box(x,y,3,12*s,8*s,5,c);box(x-6*s,y,8,5*s,6*s,4,linen);for(const[i,j]of[[-15,12],[15,12]])box(x+i*s,y+j*s,3,1.6,1.6,34*s,wood);box(x,y,3+34*s,19*s,16*s,4,leaf);rd(x-5*s,y-3*s,7+34*s,12*s,5,leaf);rd(x+8*s,y+2*s,7+34*s,9*s,4,young);for(const[o,f]of[[-10,ripe],[0,gold],[10,red]]){box(x+o*s,y+16.4*s,3+27*s,2.2,1,6,f)}for(const o of[-7,6])box(x+19.4*s,y+o*s,3+27*s,1,2.2,6,o<0?gold:ripe)};B(-24,-26,1.05,red);B(30,-14,.95,purple);B(-12,26,.95,gold);palmAt(34,32,3,.42);rd(12,46,3,7,5,wood);for(const[i,j,c]of[[-2,-2,ripe],[3,0,gold],[0,3,red]])box(12+i,46+j,8,2.4,2.4,4,c)}
// The storerooms, filled again. n: 2 full.
function storeRooms(n){box(0,0,0,63,50,4,rock);box(0,-40,4,58,5,54,wall);box(-53,-8,4,5,37,54,wall);for(const x of[-18,20])box(x,-10,4,2,25,50,wall);
  if(n>1){for(const[x,y,z]of[[-42,-24,4],[-28,-24,4],[-36,-24,30],[-40,-2,4]])box(x,y,z,7,7,z>20?10:26,linen);for(const y of[-24,-4])for(const x of[-6,8]){pot(x,y,4,.72,y<-10?tile:clay)}for(const[x,y,c]of[[32,-26,gold],[46,-26,ripe],[32,-6,ripe],[46,-6,gold]]){rd(x,y,4,7,9,wood);rd(x,y,13,6,5,c)}}
  for(const x of[-53,-18,20,55])box(x,17,4,3.4,3.4,52,wood);box(2,17,56,58,4,4,wood);if(n<2){for(let i=0;i<9;i++)box(-48+i*13,-11,60,1.8,31,3,woodL);box(34,34,4,14,5,5,woodL);sack(-30,32,4);return}
  thatch(1,-11,60,61,35,20);for(const[x,c]of[[-36,gold],[0,clay],[37,ripe]]){box(x,21.4,50,8,.6,7,c);box(x,22.2,52,3,.3,3,linen)}for(const[x,y]of[[-40,34],[44,36]])flowerAt(x,y,4,x<0?red:gold);box(8,36,4,12,8,8,wood);box(8,36,12,10,6,4,gold)}
// The Pool of Shelah, with steps down from the City of David.
function shelahPool(){box(0,0,0,60,54,4,lawn);box(-6,-4,4,46,40,8,rock);box(-6,-4,12,46,40,1,wall);box(-2,2,13.1,33,28,0,flat(E.water));for(const[x,y,l]of[[-16,-10,7],[8,4,8],[-10,18,6]])box(x,y,13.4,l,1,.2,pearl);for(let i=0;i<6;i++)box(-46+i*4,-4,12,2,16,24-i*4,i%2?wall:rock);box(-2,-40,13,38,3,16,wall);box(-2,-40,29,39,4,3,rock);for(const x of[-22,-2,18])box(x,-36.6,13,4,.5,11,rock);box(18,-34.6,18,1.8,2,3,gold);box(18,-32.4,13.4,1.4,.6,7,royalB);for(const[x,y,c]of byDepth([[50,-30,red],[50,-6,gold],[50,18,ripe],[-28,46,gold],[0,46,red],[28,46,ripe]]))flowerAt(x,y,4,c);palmAt(50,42,4,.4)}
// ---- Esther: the palace at Susa, in ten steps ----
// Tall Persian column with a double-bull top.
function bullCol(x,y,z,h,g,d){box(x,y,z,4.6,4.6,3,rock);rd(x,y,z+3,4,3,linen);box(x,y,z+6,2.6,2.6,h-18,linen);box(x,y,z+h-12,4,4,3.6,g?gold:rock);d?(box(x,y,z+h-8.4,2.6,8,5,g?gold:linen),box(x,y+8.6,z+h-6,2.2,2,5,g?shine:rock)):(box(x,y,z+h-8.4,8,2.6,5,g?gold:linen),box(x+8.6,y,z+h-6,2,2.2,5,g?shine:rock));box(x,y,z+h-3.4,4,4,3.4,rock)}
function merlon(x,y,z,c,d){d?(box(x,y,z,2,5,4,c),box(x,y,z+4,2,3,3.4,c),box(x,y,z+7.4,2,1.2,3,c)):(box(x,y,z,5,2,4,c),box(x,y,z+4,3,2,3.4,c),box(x,y,z+7.4,1.2,2,3,c))}
// Glazed tile band round the two near sides.
function glaze(x,y,z,a,b,h){box(x,y,z,a+.6,b+.6,h,royalB);const m=Math.round(a/6),q=Math.round(b/6);for(let i=0;i<m;i++)box(x-a+(i+.5)*2*a/m,y+b+.8,z+h*.24,2,.4,h*.52,i%2?gold:pearl);for(let i=0;i<q;i++)box(x+a+.8,y-b+(i+.5)*2*b/q,z+h*.24,.4,2,h*.52,i%2?gold:pearl)}
function susaPalace(n){
  box(0,0,0,63,63,4,n>3?lawn:sandy);const X=-6,Y=-8,T=26;
  box(X,Y,4,57,53,4,rock);bricks(X,Y,8,54,50,T-8,2,7);if(n>5)glaze(X,Y,14,54.6,50.6,8);box(X,Y,22,54,50,T-22,wall);box(X,Y,T,56,52,2.4,rock);box(X,Y,T+2.4,54,50,.3,flat(E.wallTop));const z=T+2.7;
  if(n<2){for(const[x,y]of[[-46,-44],[-20,-46],[-46,-18]])box(x,y,z,9,7,8,wall);box(20,10,z,14,7,6,rock);for(let i=0;i<3;i++)box(-10,46+i*5,4,14,2.6,14-i*4,rock);return}
  // the double stairway on the left-hand face
  const sy=Y+50;for(let i=0;i<8;i++){for(const s of[-1,1])box(X+s*(12+i*4.4),sy+7,4,2.2,5,T-2-i*2.7,i%2?wall:rock)}box(X,sy+7,4,10,6,T-1.6,wall);box(X,sy+13.2,8,7,.5,12,n>5?royalB:rock);box(X,sy+13.8,10,2,.4,8,n>5?gold:wall);for(const o of[-4.6,4.6])box(X+o,sy+13.8,11,1,.4,6,n>5?pearl:wall);
  // the back hall
  const hz=n<3?20:70;box(X-6,Y-32,z,46,15,hz,wall);box(X-37,Y+4,z,14,34,n<3?12:48,wall);
  if(n<3){for(let i=0;i<4;i++)box(X-14+i*18,Y+34,z,4.6,4.6,3,rock);for(let i=0;i<2;i++)box(X+40,Y-6+i*20,z,4.6,4.6,3,rock);return}
  const on=n>8,g=n>6,h=62;
  if(n>3){box(X-6,Y-32,z+hz,48,17,4,wood);box(X-6,Y-32,z+hz+4,46,15,1.4,rock)}
  // Behind the columns: tiled wall and the throne
  win(X+8,Y-16.4,z,16,42,n>4?purple:rock);if(n>4){for(const o of[-12,-4,4,12])win(X+8+o,Y-15.4,z,1,42,flat(E.domeShade));box(X+8,Y-9,z,14,7,4,rock);box(X+8,Y-10,z+4,9,5,7,gold);box(X+8,Y-13,z+11,9,1.6,22,gold);box(X+8,Y-9,z+11,7,4,2,purple);for(const o of[-8,8])box(X+8+o,Y-8,z+11,1.4,5,6,shine)}
  if(n>5){win(X-22,Y-16.4,z+44,20,8,royalB);win(X+30,Y-16.4,z+44,6,8,royalB)}
  bullCol(X-14,Y+4,z,h,g,0);
  bullCol(X+40,Y-14,z,h,g,1);bullCol(X+40,Y+8,z,h,g,1);
  for(let i=0;i<4;i++)bullCol(X-18+i*19.3,Y+30,z,h,g,0);
  // left wing
  if(n>3){box(X-37,Y+4,z+48,16,36,4,wood);box(X-37,Y+4,z+52,14,34,1.2,rock);pane(X-42,Y+38.8,z+14,3.4,16,on);pane(X-31,Y+38.8,z+14,3.4,16,on)}
  if(n>3){const R=z+h;box(X+10,Y+10,R,40,28,5,wood);box(X+10,Y+10,R+5,41,29,3,n>5?gold:rock);if(n>5)glaze(X+10,Y+10,R+8,39,27,8);else box(X+10,Y+10,R+8,39,27,8,wall);box(X+10,Y+10,R+16,40.4,28.4,2.4,n>5?gold:rock);const Q=R+18.4;
    if(n>6){ // upper hall
      box(X-2,Y-8,Q,27,20,34,wall);for(const o of[-16,-5,6,17])pane(X-2+o,Y+12.8,Q+9,3,15,on);for(const o of[-9,5])paneR(X+25.8,Y-8+o,Q+9,3,15,on);glaze(X-2,Y-8,Q+27,27,20,7);box(X-2,Y-8,Q+34,29,22,3.4,gold);for(let i=0;i<4;i++)merlon(X-22+i*14,Y+11,Q+37.4,i%2?wall:royalB,0);for(const o of[-22,-8])merlon(X+24,Y+o,Q+37.4,royalB,1);
      if(n>9){roofC(X-2,Y-10,Q+37.4,18,13,18,purple,flat(E.domeShade));star(X-2,Y-10,Q+60,1)}}
    for(let i=0;i<6;i++)merlon(X-23+i*13.4,Y+36,Q,n>5&&i%2?royalB:wall,0);for(let i=0;i<4;i++)merlon(X+48,Y-12+i*13,Q,n>5&&i%2?royalB:wall,1)}
  // banners of violet, white and blue
  if(n>7){[purple,linen,royalB].forEach((c,i)=>{const x=X-8+i*19.3;box(x,Y+33,z+26,6.6,.7,30,c);box(x,Y+34,z+38,2.4,.4,8,gold);box(x,Y+33,z+56,7.4,1,2,gold)});for(const[y,c]of[[-3,purple],[20,royalB]]){box(X+43.4,y+Y,z+26,.7,6.4,30,c);box(X+44.4,y+Y,z+38,.4,2.4,8,gold)}}
  if(on){for(const x of[-26,14]){box(x,sy+2-6,z,3,3,12,rock);flame(x,sy-4,z+12,.6)}for(const y of[-44,-14,16])flame(X+51,y,z,.6);garland(X,sy+13.6,T+1,9,5)}
  if(n>9)for(const[x,y,c]of[[58,-46,red],[58,-20,gold],[58,6,ripe],[58,32,red],[-54,57,gold],[48,57,ripe]])plant(x,y,4,c)}
// The garden of the palace: four beds, four channels and a pool. k: 1 to 3.
function royalGarden(k){box(0,0,0,63,63,1,k>1?lawn:sandy);for(const[u,v,a,b]of[[0,-36,4,24],[-36,0,24,4],[36,0,24,4],[0,36,4,24]]){box(u,v,1,a+2.4,b+(a<b?0:2.4),1,rock);box(u,v,2.1,a,b,.2,flat(k>1?E.water:E.stoneShade))}box(0,0,1,16,16,1.6,rock);box(0,0,2.7,12.6,12.6,.2,flat(k>1?E.water:E.stoneShade));if(k>1)box(-3,2,3,4,1,.2,pearl);
  const C=[red,ripe,gold,linen];[[-34,-34],[34,-34],[-34,34],[34,34]].forEach(([x,y],q)=>{box(x,y,1,21,21,1.4,k>1?young:soil);for(let i=0;i<4;i++)for(let j=0;j<4;j++){const u=x-15+i*10,v=y-15+j*10;if(k<2){if((i+j)%2)box(u,v,2.4,1.4,1.4,3,leaf)}else{const o=k>2&&(i*2+j)%3<2;box(u,v,2.4,2,2,4,leaf);if(o)box(u,v,6.4,3.4,3.4,3,C[q])}}})}
// The garden court ready for the king's feast. n: 2 with couches and cups.
function gardenCourt(n){box(0,0,0,60,50,3,rock);for(let i=0;i<6;i++)for(let j=0;j<5;j++)box(-50+i*20,-40+j*20,3,9.4,9.4,.4,flat([E.wallTop,E.domeShine,E.waterShine,E.clayT][(i+j*2)%4]));const h=62;
  for(const x of[-52,-17,18,52]){rd(x,-42,3,5,3,rock);box(x,-42,6,3,3,h-6,linen);box(x,-42,h,5,5,4,rock)}box(-52,0,3,3,3,h-3,linen);
  for(const[x,c]of[[-34,linen],[0,royalB],[35,linen]]){box(x,-41,26,13,1,34,c);box(x,-41,20,8,1,6,c);for(const o of[-10,0,10])box(x+o,-41,60,1.6,1.6,3,silver)}box(-51,-21,26,1,15,34,purple);
  if(n>1){const Q=(x,y,c)=>{for(const[i,j]of[[-11,-5],[11,-5],[-11,5],[11,5]])box(x+i,y+j,3.4,1.6,1.6,5,gold);box(x,y,8.4,14,7,3,gold);box(x,y,11.4,13,6.4,3,c);box(x-12,y,14.4,2.6,7,9,gold);box(x-7,y,14.4,3.6,5.4,3,linen)};Q(-24,-22,purple);Q(20,-22,royalB);rd(34,10,3.4,11,8,wood);rd(34,10,11.4,13,2,linen);for(const[i,j]of[[-4,-4],[4,-3],[0,5]]){box(34+i,10+j,13.4,1.4,1.4,3,gold);box(34+i,10+j,16.4,2.6,2.6,4,gold)}Q(-14,18,red)}
  box(-52,44,3,3,3,h-3,linen);box(-52,1,h,5,48,4,rock);box(0,-42,h+4,56,5,3,rock);if(n>1){box(-51,22,26,1,17,34,linen);for(const[x,c]of[[14,red],[34,gold],[50,ripe]])plant(x,40,3,c)}}
// The king's gate. n: 2 with its doors, blue tiles and a seat for Mordecai.
function susaGate(n){box(0,0,0,63,34,4,rock);const h=n<2?30:78,Z=4;for(const x of[-34,34]){bricks(x,-4,Z,19,16,h,n<2?3:8,3);if(n>1){glaze(x,-4,Z+44,19,16,12);box(x,-4,Z+h,21,18,4,gold);for(const o of[-13,0,13])merlon(x+o,11,Z+h+4,o?wall:royalB,0);merlon(x+18,-10,Z+h+4,royalB,1);
      // rosettes
      for(const o of[-9,9])disc(x+o,13,Z+22,5,1,gold)}}
  if(n<2){box(0,-4,Z,13,10,6,rock);box(6,24,Z,14,5,5,woodL);return}
  box(0,-8,Z,15,8,60,hole);box(0,-4,Z+52,15,13,18,wall);glaze(0,-4,Z+56,15,13,9);box(0,-4,Z+70,16,14,3,gold);for(const o of[-8,8])merlon(o,8,Z+73,wall,0);for(const s of[-1,1]){box(s*13,8,Z,1.2,8,48,wood);box(s*7.4,2,Z,6.4,1,48,n>1?wood:hole);for(const q of[8,24,40])box(s*7.4,3.2,Z+q,6.4,.5,3,gold)}
  box(-36,22,Z,14,4,7,wall);box(-36,22,Z+7,15,5,2,rock);box(-36,22,Z+9,8,4,1.6,purple);for(const x of[-14,14]){box(x,24,Z,3,3,16,rock);flame(x,24,Z+16,.66)}}
// The cup of lots, thrown to choose a day.
function lotsCup(){rd(0,0,0,42,3,sandy);rd(0,0,3,26,16,wood);rd(0,0,19,32,4,woodL);rd(0,0,23,27,.6,flat(E.domeShine));rd(-10,-10,23.6,9,4,clay);rd(-10,-10,27.6,11,12,tile);rd(-10,-10,39.6,9,0,hole);for(const[x,y,c]of[[12,-8,linen],[4,10,gold],[17,6,linen],[-8,18,ripe]]){box(x,y,23.6,4,4,7.4,c);for(const o of[-1.6,1.6])box(x+o,y+4.2,26+o,.8,.3,1.4,hole);box(x+4.2,y,26.4,.3,.9,1.4,hole)}}
// The gold sceptre, held out on its stand.
function goldSceptre(){rd(0,0,0,40,4,rock);rd(0,0,4,31,3,purple);box(0,0,7,19,13,20,wall);for(const o of[-12,0,12])box(o,13.4,11,3.6,.5,12,royalB);box(0,0,27,22,16,4,gold);box(0,0,31,18,12,6,purple);for(const[i,j]of[[-18,-12],[18,-12],[-18,12],[18,12]])box(i,j,31,2.6,2.6,4,gold);for(const x of[-15,15])box(x,0,37,2,4,13,gold);box(-2,0,48,30,2.4,4.4,gold);for(const x of[-18,-4,10])box(x,0,47.4,1.8,3.2,5.6,shine);box(30,0,46,5,5,9,ripe);box(30,0,55,3.4,3.4,4,gold);box(36,0,48,2,2,5,shine)}
// Queen Esther's banquet, under a violet canopy.
function queensBanquet(){box(0,0,0,60,50,3,ripe);box(0,0,3,56,46,.5,flat(E.domeShine));for(const x of[-48,48])box(x,-38,3,2.2,2.2,74,gold);box(0,-39,30,46,1,35,linen);for(const o of[-36,-12,12,36])box(o,-37.6,30,3,.5,35,purple);for(const x of[-28,0,28]){box(x,-24,3.5,8,7,9,gold);box(x,-24,12.5,8.4,7.4,3,x?royalB:purple);box(x,-31,12.5,8,1.6,17,gold)}for(const x of[-34,34])for(const y of[-7,9])box(x,y,3.5,2,2,14,wood);box(0,1,17.5,42,15,3,woodL);box(0,1,20.5,40,13.4,1,linen);box(0,1,21.5,9,14,.4,purple);
  for(const[x,c]of[[-28,clay],[26,gold]]){rd(x,0,21.5,8,3,gold);rd(x,0,24.5,6,5,c)}rd(0,0,22,8,4,gold);for(const[i,j,c]of[[-3,0,ripe],[3,2,ripe],[1,-4,red]])box(i,j,26,2.8,2.8,5,c);for(const x of[-15,14])amphora(x,-2,21.5,17,x<0?gold:silver);for(const x of[-34,-20,18,36]){box(x,9,21.5,1,1,3,gold);box(x,9,24.5,2.2,2.2,3.4,gold)}
  for(const x of[-48,48])box(x,-4,3,2.2,2.2,74,gold);box(0,-22,77,53,22,3,purple);box(0,-22,80,53,22,1,[E.dome,E.domeShade,E.domeShine],12);for(let i=0;i<9;i++)box(-47+i*11.7,.6,71,4.6,.7,8,i%2?linen:purple);for(let i=0;i<4;i++)box(53.6,-38+i*11,71,.7,4.6,8,i%2?linen:purple);for(const[x,c]of[[-46,red],[46,gold]])plant(x,36,3.5,c)}
// The king's own horse, dressed for Mordecai.
function kingsSteed(){rd(0,0,0,58,3,sandy);const c=linen,m=[E.woodLight,E.wood,E.goldShade];for(const i of[-24,22])for(const j of[-9,9]){box(i,j,3,4,4,6,dark);box(i,j,9,3.6,3.6,26,c)}box(-36,0,24,3.4,4,30,m);box(0,0,33,32,14,24,c);box(-2,0,40,20,15,19,purple);box(-2,15.4,41,20,.5,3,gold);box(18.4,0,41,.6,15,3,gold);for(const o of[-12,0,12])box(-2+o,15.6,48,2.4,.4,6,gold);box(-4,0,59,11,10,4,gold);box(-4,0,63,8,7,2,red);box(28,0,48,10,8,13,c);box(33,0,58,8,7,18,c);box(24,0,56,3,3.4,24,m);box(44,0,64,15,6.6,12,c);box(59,0,62,4,6,10,m);for(const j of[-4,4])box(33,j,76,2,2,7,c);box(33,0,76,5.4,5.4,2.6,gold);for(const[i,j]of byDepth([[-3.6,-3.6],[3.6,-3.6],[-3.6,3.6],[3.6,3.6]]))box(33+i,j,78.6,1.4,1.4,5,gold);box(43,6.9,69,1.8,.4,3.2,hole);box(50,6.9,64,1.6,.5,9,red);box(40,8.4,55,1.4,.5,12,red)}
// Letters sealed with the king's ring, ready for the riders.
function royalPost(){rd(0,0,0,58,3,sandy);for(const x of[-34,18])for(const y of[-18,8])box(x,y,3,2.2,2.2,21,wood);box(-8,-5,24,34,19,4,woodL);box(-8,-5,28,32,17,.8,purple);const L=(x,y,z,c)=>{box(x,y,z,9,6,2.6,linen);box(x,y,z+2.6,1.4,6,.3,c);box(x,y,z+2.9,2.2,2.2,1.4,red)};for(const[x,y]of[[-28,-12],[-28,4]])for(let i=0;i<3;i++)L(x,y,28.8+i*3,i%2?purple:royalB);L(-6,-12,28.8,purple);rd(14,-8,28.8,6,3,gold);box(14,-8,31.8,2.6,2.6,4,ripe);rd(-4,6,28.8,4,4,clay);flame(-4,6,32.8,.45);
  const bag=(x,y)=>{box(x,y,3,12,7,14,wood);box(x,y,17,13,8,3,dark);box(x,y+8.2,10,3,.6,6,gold);for(const o of[-6,0,6])box(x+o,y,20,2,4,7,linen)};bag(34,24);bag(2,34);hornAt(-34,30,3,.9)}
// Food and presents carried from house to house at Purim. n: 2 with more baskets and streamers.
function purimGifts(n){rd(0,0,0,70,3,lawn);const bk=(x,y,s,L)=>{rd(x,y,3,11*s,5*s,wood);rd(x,y,3+5*s,13*s,6*s,gold);rd(x,y,3+11*s,14*s,2*s,wood);for(const[i,j,c]of byDepth(L.map(q=>q.slice())))box(x+i*s,y+j*s,3+13*s,4*s,4*s,6*s,c)};
  bk(-26,-24,1.1,[[-5,-5,red],[5,-4,gold],[-4,5,ripe],[5,5,red]]);bk(24,-22,1,[[-5,-4,linen],[4,-5,gold],[0,5,linen]]);bk(-30,20,.95,[[-4,-4,ripe],[5,0,ripe],[-2,6,gold]]);box(8,14,3,14,10,3,rock);for(const[i,j]of[[-6,-4],[6,-4],[0,4]])box(8+i,14+j,6,5,4,4,[E.goldShade,E.woodLight,E.goldDome]);
  if(n>1){for(const x of[-54,54])box(x,-x*.4,3,1.8,1.8,60,wood);for(let i=0;i<9;i++){const t=i/8;box(-54+108*t,21.6-43.2*t,58-Math.sin(t*Math.PI)*14,3.4,1.6,8,[purple,linen,royalB,gold,red][i%5])}bk(32,30,.9,[[-4,-4,red],[4,2,gold]]);box(-2,42,3,8,7,9,purple);box(-2,42,12,8.4,1.6,.6,gold);box(-2,42,12,1.6,7.4,.6,gold);box(-16,46,3,5,5,6,royalB);box(-16,46,9,5.2,1.4,.5,gold)}}
// ---- Proverbs: the House of Wisdom and its seven pillars, in ten steps ----
function wisePillar(x,y,z,h,c){rd(x,y,z,6.4,4,rock);rd(x,y,z+4,4.2,h-14,linen);rd(x,y,z+h*.42,4.8,5,c);rd(x,y,z+h-10,5.4,4,gold);box(x,y,z+h-6,6.4,6.4,6,rock)}
function wisdomHouse(n){
  box(0,0,0,63,63,4,n>2?lawn:sandy);const X=-4,Y=-10;
  if(n<2){rd(-6,-6,4,54,5,lawn);for(const[x,y]of[[-44,-44],[32,-44],[-44,24],[32,24]]){box(x,y,8,1.8,1.8,16,wood);box(x,y,22,3,3,3,red)}box(-6,-44,20,38,.5,.8,linen);box(-44,-10,20,.5,34,.8,linen);box(6,34,9,12,7,8,rock);box(26,40,4,8,6,7,wall);return}
  box(X,Y+8,4,58,54,5,rock);box(X,Y+4,9,55,48,5,wall);const z=14;
  for(let i=2;i>=0;i--)box(X,58-i*3.4+1,4,18,2,3+i*2.6,i%2?wall:rock);
  if(n<3){for(let i=0;i<5;i++)box(X-40+i*20,Y,z,8,30,.5,i%2?rock:linen);box(30,20,z,10,7,8,wall);return}
  const H=n<4?20:62,on=n>7,a=48,b=26;
  // the house wall behind the pillars
  bricks(X,Y-10,z,a,b,H,Math.round(H/9),6);if(n<4){box(X,Y-10,z+H,a-5,b-5,0,hole);return}
  const f=Y-10+b;win(X,f+.8,z,10,38,rock);win(X,f+1.8,z,8,35,n>8?gold:dark);if(n>8)for(const o of[-4,4])win(X+o,f+2.6,z+4,2.8,26,shine);for(const o of[-32,-19,19,32]){pane(X+o,f+.8,z+20,4,17,on)}for(const y of[-14,6])paneR(X+a+.8,Y-10+y,z+20,4.4,17,on);
  if(n>5){box(X,Y-10,z+H,a+3,b+3,5,clay);box(X,Y-10,z+H+5,a+1,b+1,1.6,rock)}else box(X,Y-10,z+H,a-4,b-4,0,hole);
  // Wisdom has set her table
  if(n>4){const y=f+11;for(const x of[-18,18])box(X+x,y,z,2,4,9,wood);box(X,y,z+9,24,6,2.4,woodL);box(X,y,z+11.4,22,5.2,1,linen);for(const[x,c]of[[-14,gold],[12,ripe]]){rd(X+x,y,z+12.4,4,3,wood);rd(X+x,y,z+15.4,3,2.6,c)}for(const x of[-4,4])box(X+x,y,z+12.4,1.4,1.4,5,gold)}
  // seven pillars, each with its own band
  const py=Y+40,h=62,C=[red,gold,leaf,royalB,purple,clay,ripe];
  if(n<5)for(let i=0;i<7;i++)rd(X-48+i*16,py,z,6.4,4,rock);else for(let i=0;i<7;i++)wisePillar(X-48+i*16,py,z,h,C[i]);
  if(n>5){const R=z+62;box(X,Y+26,R,56,20,5,wood);box(X,Y+26,R+5,57,21,2,n>8?gold:rock);tiled(X,Y+26,R+7,56,21,15);
    if(n>6){ // upper room with its balcony
      const Q=z+H+6.6;box(X-2,Y-16,Q,30,17,40,wall);for(const o of[-18,-6,6,18])pane(X-2+o,Y+1.8,Q+17,3.2,15,on);for(const o of[-7,7])paneR(X+28.8,Y-16+o,Q+17,3.2,15,on);
      if(n>8){box(X-2,Y+2,Q+34,29,.6,3,gold)}
      box(X-2,Y-16,Q+40,33,20,4,rock);roofC(X-2,Y-16,Q+44,32,19,18,purple,flat(E.domeShade));
      if(n>9){box(X-2,Y-16,Q+66,5,5,6,gold);flame(X-2,Y-16,Q+72,.8)}}}
  if(n>8){for(const[x,y,c]of[[-54,54,red],[-38,56,gold],[32,56,ripe],[50,54,red]])flowerAt(x,y,4,c);box(56,-24,4,5,12,14,wood);box(56,-24,18,5.6,12.6,3,gold)}
  if(n>9){for(const x of[-22,14]){box(X+x+4,59,4,2.6,2.6,16,rock);flame(X+x+4,59,20,.66)}garland(X,py+7.4,z+60,48,13);palmAt(57,10,4,.42)}
}
// The gate where Wisdom calls out, with its seats. n: 2 with the town elders' seats and awning.
function wisdomGate(n){box(0,0,0,62,40,3,n>1?lawn:sandy);const h=n<2?26:56;for(const x of[-40,40]){bricks(x,-8,3,18,15,h,n<2?3:6,3);if(n>1){box(x,-8,3+h,20,17,4,rock);for(const o of[-13,0,13])cren(x+o,6,7+h);cren(x+17,-17,7+h);pane(x,7.8,33,3,12,true);if(x>0)paneR(58.8,-8,33,3,12,true)}}
  if(n<2){box(0,14,3,12,7,8,rock);return}box(0,-14,3,22,7,44,hole);for(const s of[-1,1]){box(s*20,-2,3,1.4,9,38,wood);for(const q of[8,26])box(s*18.4,-2,3+q,.4,9,3,bronze)}box(0,-8,41,22,13,16,wall);box(0,-8,57,23,15,4,rock);for(const o of[-14,0,14])cren(o,5,61);box(0,5.4,45,13,.5,8,linen);for(let i=0;i<2;i++)box(0,6,47+i*3,10-i*3,.3,1,inkC);
  for(const x of[-40,40]){box(x,20,3,17,6,8,rock);box(x,20,11,18,7,2.4,wall);for(const o of[-9,0,9])box(x+o,20,13.4,3.6,5,1.8,[purple,red,gold][(o+9)/9])}for(const x of[-58,-22]){box(x,30,3,1.4,1.4,34,wood)}for(let i=0;i<6;i++)box(-56+i*6.4,20,36,3.2,11,2,i%2?linen:purple)}
// The ant hill. n: 1 small, 2 bigger with a trail of ants carrying grain, 3 with its storerooms showing.
function antHill(n){rd(0,0,0,70,3,lawn);const N=n<2?3:5,r=n<2?30:44;for(let i=0;i<N;i++)rd(-14,-14,3+i*9,r-i*(r-10)/N,9,i%2?[E.goldShade,E.woodLight,E.goldDome]:soil);rd(-14,-14,3+N*9,6,0,hole);
  const ant=(x,y,z,g,d)=>{const q=(i,a,b,h,c,k=0)=>d?box(x,y+i,z+k,b,a,h,c):box(x+i,y,z+k,a,b,h,c);for(const i of[-3,0,3])q(i,.7,4,1.4,hole);q(-5,3,2.6,4,dark,1.2);q(0,2,1.8,3,dark,1.4);q(4.4,2.4,2.2,3.4,dark,1.4);if(g)q(4.4,3,2.6,3.6,g,5)};
  if(n>2){for(const[y,z,w,h]of[[-14,10,9,9],[4,24,6,7],[-26,26,6,7]])box(-14+44-(z>20?13:0)+.6,y,z,.5,w,h,hole);for(const[y,z]of[[-18,10],[-12,10],[-9,10],[-15,13]])box(31,y,z,.6,2.4,3,gold);for(const[x,z,w,h]of[[-16,10,10,9],[-24,24,7,8]]){box(x,z>20?17.6:30.6,z,w,.5,h,hole);for(const o of[-5,0,5])if(Math.abs(o)<w-2)box(x+o,(z>20?17.6:30.6)+.6,z,2.2,.5,3.4,gold)}}
  ant(20,30,3,n>1?gold:0,0);ant(38,14,3,n>1?leaf:0,1);if(n>1){ant(0,40,3,gold,0);ant(-20,46,3,0,0);ant(44,-8,3,gold,1);ant(6,6,21,gold,1);sheafAt(48,34,3,.6)}if(n>2){ant(30,46,3,gold,0);for(const[x,y]of[[12,50],[52,14],[40,40]])box(x,y,3,2.4,1.6,1.6,gold)}}
// Fair scales. on: balanced with gold and stone weights.
function fairScales(){rd(0,0,0,36,4,rock);rd(0,0,4,22,4,wall);box(0,0,8,3,3,66,gold);box(0,0,74,5,5,5,shine);box(0,0,66,38,2,3.4,wood);for(const x of[-36,36]){for(const o of[-7,7])box(x+o*.6,0,38,.5,.5,28,flat(E.goldShade));rd(x,0,34,13,3.6,gold);rd(x,0,37.6,10,0,flat(E.goldShade))}for(const[i,j,z]of[[-4,-3,0],[4,-2,0],[0,4,0]])box(-36+i,j,37.6,3.4,3.4,5,shine);box(36,0,37.6,5,5,8,wall);box(36,0,45.6,2.4,2.4,2.4,rock)}
// Gold apples on a silver tray.
function goldApples(){rd(0,0,0,30,3,wood);rd(0,0,3,8,16,woodL);rd(0,0,19,36,3,silver);rd(0,0,22,39,3,[E.waterShine,E.water,E.foam]);rd(0,0,25,33,0,flat(E.waterShine));const A=(x,y,z)=>{rd(x,y,z,7,3,gold);rd(x,y,z+3,8.4,7,gold);rd(x,y,z+10,6,2.4,shine);box(x,y,z+12.4,1,1,4,wood);box(x+2.6,y,z+14,2.4,1.4,1.2,leaf)};for(const[x,y]of byDepth([[-16,-12],[4,-20],[20,-4],[-20,8],[-2,18],[14,14]]))A(x,y,25);A(-6,-4,37);A(7,2,37)}
// The strong tower, a safe place to run to. n: 2 finished.
function strongTower(n){rd(0,0,0,62,4,rock);if(n<2){for(let i=0;i<3;i++)rd(0,0,4+i*10,38,10,i%2?wall:rock);rd(0,0,34,31,0,hole);box(46,20,4,8,7,8,wall);return}
  for(let i=0;i<9;i++)rd(0,0,4+i*11,38-i*.8,11,i%2?wall:rock);win(-4,38.6,4,9,30,rock);win(-4,39.6,4,7,27,gold);for(const z of[52,82]){pane(-3,36,z,3,12,true);paneR(36,-3,z,3,12,true)}rd(0,0,103,40,5,rock);rd(0,0,108,34,.4,flat(E.wallTop));for(const[x,y]of byDepth([[-37,-10],[-10,-37],[18,-33],[-33,18],[37,-8],[-8,37],[37,8],[24,28],[10,37]]))box(x,y,108,5,5,9,wall);
  rd(-4,-4,108,16,16,wall);rd(-4,-4,124,20,6,tile);rd(-4,-4,130,14,6,tile);rd(-4,-4,136,8,6,tile);box(-4,-4,142,2,2,14,gold);pennant(24,-14,108,38,purple);for(let i=0;i<3;i++)box(-4,42+i*4,2,11,2.2,8-i*2.4,wall);for(const[x,y,c]of[[-34,44,red],[44,30,gold],[24,48,ripe]])flowerAt(x,y,2,c)}
// Four small and wise creatures: ants, rock badgers, locusts and a lizard.
function smallWise(){rd(0,0,0,68,3,lawn);vox(-10,-10,3,5,10,9,(i,j)=>{const d=Math.hypot(i-1.4,j-1.4);return d>3.4?0:Math.max(9,54-d*16)},(k,i,j)=>(k*2+i+j)%4?rock:wall);
  const hy=(x,y,z,s)=>{box(x,y,z,9*s,6*s,9*s,hyrax);box(x+8*s,y,z+5*s,4.6*s,4.6*s,8*s,hyrax);box(x+12.8*s,y,z+6*s,1*s,2*s,2*s,hole);for(const j of[-3.6,3.6])box(x+6.4*s,y+j*s,z+13*s,1.4*s,1.4*s,2*s,hyrax);box(x+9*s,y+4.8*s,z+9*s,1,.3,1.8,hole)};hy(-26,-22,57,1);hy(12,-30,30,1.1);hy(-34,20,30,1);hy(8,8,30,.8);
  const lz=(x,y,z)=>{box(x-11,y,z,6,1.2,1.6,leaf);box(x,y,z,7,2.6,3,leaf);box(x+9,y,z+.6,3.6,2.4,3,young);for(const i of[-4,4])box(x+i,y,z,1,5,1,leaf);box(x+10,y+2.5,z+2,.8,.3,1,hole)};lz(20,36,3);
  const lo=(x,y,z)=>{box(x,y,z+2,7,2,3,young);box(x-2,y,z+5,6,1.4,1.4,gold);box(x+7,y,z+3,2.2,2,3.4,leaf);for(const j of[-2.6,2.6])box(x-3,y+j,z,1,.7,7,leaf)};lo(44,14,3);lo(48,-6,3);lo(-4,50,3);for(let i=0;i<5;i++)box(-34+i*7,42,3,2.2,1.2,2.4,dark)}
// The path of the righteous, brighter from end to end. k: 0 first light, 1 half way, 2 full day.
const BP=[[-62,30],[-54,24],[-45,20],[-36,18],[-27,18],[-18,19],[-9,20],[0,19],[9,15],[17,9],[24,1],[30,-8],[37,-16],[45,-22],[54,-26],[62,-30]];
function brightPath(k){for(const[x,y]of BP)rd(x,y,0,12,1,lawn);BP.forEach(([x,y],i)=>rd(x,y,1.1,9.6,.3,flat([E.goldShade,E.goldDome,E.goldShine,E.foam][Math.min(3,Math.floor(i/16*2.2)+k)])));BP.forEach(([x,y],i)=>{if(i%2)box(x+(i%4-2),y-1,1.5,2.4,2,.3,flat(k>1?E.foam:E.wallTop))});if(k)BP.forEach(([x,y],i)=>{if(i%3==1){box(x+2,y-11,1,1.4,1.4,5,leaf);box(x+2,y-11,6,3,3,3,i%2?gold:red)}})}
// The wise woman's table: spinning, bread and a lamp that does not go out.
function nobleTable(){box(0,0,0,56,44,1.4,ripe);box(0,0,1.4,52,40,.3,flat(E.domeShine));for(const x of[-34,34])for(const y of[-14,8])box(x,y,1.7,2.2,2.2,20,wood);box(0,-3,21.7,40,16,4,woodL);box(-26,-6,25.7,7,6,3,wood);box(-26,-6,28.7,1.4,1.4,30,wood);rd(-26,-6,40,6,14,linen);rd(-26,-6,54,4,5,linen);box(-12,2,25.7,6,4,4,red);box(-12,2,29.7,5.4,3.6,4,purple);box(-12,2,33.7,5,3.2,3,royalB);for(const[x,y]of[[4,-9],[14,-8]])rd(x,y,25.7,5,5,[E.goldShade,E.woodLight,E.goldDome]);rd(8,4,25.7,8,3,clay);for(const[i,j,c]of[[-3,0,ripe],[3,1,red]])box(8+i,4+j,28.7,2.6,2.6,4,c);rd(30,-4,25.7,5,4,gold);rd(30,-4,29.7,3,7,gold);rd(30,-4,36.7,6,3,gold);flame(30,-4,39.7,.8);rd(-20,28,1.7,11,8,wood);for(const[i,j,c]of[[-4,-3,linen],[4,-2,purple],[0,4,red]])rd(-20+i,28+j,9.7,5,5,c);box(20,26,1.7,10,8,9,wood);box(20,26,10.7,10.6,8.6,3,gold)}
// ---- Ecclesiastes: the great sundial in its four-season garden, one hour stone for each chapter ----
function seasonTree(x,y,z,k){ // 0 spring, 1 summer, 2 autumn, 3 winter
  box(x,y,z,3.6,3.6,22,k>2?dark:wood);
  if(k>2){for(const[i,j,h,l]of[[-7,0,20,14],[7,0,24,16],[0,-7,26,14],[0,7,18,12]]){box(x+i,y+j,z+h,i?5:1.6,j?5:1.6,2.4,dark);box(x+i*1.7,y+j*1.7,z+h,1.4,1.4,l,dark)}box(x,y,z+22,2,2,24,dark);for(const[i,j,h]of[[-12,0,34],[0,-12,40],[0,0,46],[12,0,40],[0,12,30]])box(x+i,y+j,z+h,2.4,2.4,2.6,snowy);for(const[i,j,h]of[[-7,0,22.4],[7,0,26.4],[0,7,20.4]])box(x+i,y+j,z+h,i?5:1.8,j?5:1.8,1.2,snowy);return}
  const c=[[E.foam,E.clayT,E.foam],leaf,[E.goldDome,E.goldShade,E.goldShine]][k],d=[white,gold,clay][k];rd(x,y,z+20,18,10,c);rd(x,y,z+30,15,9,c);rd(x,y,z+39,9,6,c);
  for(const[i,q]of[[-6,23],[5,27]]){box(x+i,y+18,z+q,2.4,.7,4.4,k?d:red);box(x+18,y+i,z+q+1,.7,2.4,4.4,k?d:red)}box(x-2,y+15,z+33,2.2,.7,4,k?d:red)}
function sundialGarden(n){
  rd(0,0,0,84,4,n>1?lawn:sandy);
  // four beds, one for each season, going round with the sun
  const bed=(x,y,c)=>{box(x,y,4,15,15,4,rock);box(x,y,8,13,13,.4,flat(c))};
  const A=[[-26,-66,3,5],[46,-46,1,3],[-46,46,0,2]];
  for(const[x,y,k,m]of byDepth(A)){bed(x,y,n<m?E.goldShade:k>2?E.foam:k<1?E.bush:E.leafShade);
    if(n>=m){if(n<m+3&&k<3){box(x,y,8.4,2,2,12,wood);rd(x,y,18,9,9,k?leaf:[E.foam,E.clayT,E.foam])}else seasonTree(x,y,8.4,k)}
    if(n>=m+3)for(const[i,j]of[[-10,10],[10,10],[10,-10]])k>2?box(x+i,y+j,8.4,3,3,2.6,snowy):flowerAt(x+i,y+j,8.4,k?ripe:red)}
  // paths in from the four sides
  if(n>2)for(const[u,v]of[[0,1],[1,0]])for(let i=0;i<3;i++)box(u*(64-i*2)+(v?-9+i*9:0),v*(64-i*2)+(u?-9+i*9:0),4,3.6,3.6,.8,rock);
  // the round terrace
  rd(0,0,4,54,6,rock);rd(0,0,10,50,5,wall);rd(0,0,15,46,1,flat(n>5?E.goldShine:E.wallTop));if(n>5)rd(0,0,16.1,40,.2,flat(E.wallTop));rd(0,0,16.4,19,.2,flat(n>5?E.domeShine:E.stone));
  const z=16.6;if(n>5)for(let i=0;i<24;i++){const u=(i/24*360-135)*Math.PI/180;box(Math.cos(u)*32,Math.sin(u)*32,16.3,3,3,.2,flat([E.clayT,E.bush,E.goldDome,E.waterShine][[3,1,2,0][Math.floor(((i+3)%24)/6)]]))}
  // the shadow, moving on one hour with each chapter
  const t0=(-20+n*15.5)*Math.PI/180;if(n>1)for(let i=0;i<9;i++)box(Math.cos(t0)*(4+i*3.6),Math.sin(t0)*(4+i*3.6),z,2.6,2.6,.2,flat(E.stoneShade));
  // twelve hour stones
  const T=[];for(let i=0;i<12;i++){const u=(i/12*360-135)*Math.PI/180;T.push([Math.cos(u)*45,Math.sin(u)*45,i])}
  const fin=()=>{ // the pointer
    if(n<2){box(0,0,z,6,6,8,rock);return}box(0,0,z,20,5,3.4,rock);const m=n>6?10:n>3?7:4;for(let i=0;i<m;i++){const x=16-i*3.4;box(x,0,z+3.4,1.7,2.6,(i+1)*8.2,n>4?gold:woodL)}
    if(n>6){box(-14.6,0,z+3.4,1.8,3.6,86,gold);rd(-14.6,0,z+89,8,4,rock);if(n>10){box(-14.6,0,z+93,2,2,5,gold);ringXZ(-14.6,0,z+111,17,12,2,[gold]);disc(-14.6,0,z+98,13,2,gold);disc(-14.6,2.2,z+102.4,8.6,.6,shine)}else rd(-14.6,0,z+93,8,10,gold)}};
  const S0=([x,y,i])=>{if(i>=n)box(x,y,z,4,4,2,rock);else{const big=i%3==0;box(x,y,z,big?5:4,big?5:4,big?17:11,big?linen:wall);box(x,y,z+(big?17:11),big?5.8:4.8,big?5.8:4.8,3,gold);if(n>11&&big)flame(x,y,z+20,.6)}};
  pile([...T.map(q=>[q[0],q[1],()=>S0(q)]),[0,0,fin]]);
  // summer into autumn: the front of the garden
  if(n>3){box(44,44,4,15,15,4,rock);box(44,44,8,13,13,.4,flat(E.goldShade));if(n<7)for(let i=0;i<3;i++)for(let j=0;j<3;j++)box(36+i*8,36+j*8,8.4,1.4,1.4,5,n>5?leaf:young);else{for(const[x,y]of[[37,37],[50,37],[37,50]])sheafAt(x,y,8.4,.5);rd(50,50,8.4,6,5,clay);rd(50,50,13.4,4,2,leaf)}}
  if(n>9)for(const[x,y,c]of[[8,72,red],[-12,74,gold],[72,8,ripe],[74,-12,red]])flowerAt(x,y,4,c)}
// The wind vane, turning round and round.
function windVane(){rd(0,0,0,40,4,rock);rd(0,0,4,28,5,wall);box(0,0,9,4,4,70,wood);rd(0,0,40,7,3,gold);for(const[a,b]of[[17,1.4],[1.4,17]])box(0,0,60,a,b,2.4,gold);for(const[i,j,c]of[[-17,0,red],[0,-17,royalB],[17,0,purple],[0,17,clay]])box(i,j,57,3,3,8,c);box(0,0,79,2.4,2.4,16,gold);box(0,0,95,26,1.6,3,gold);box(24,0,92,2.4,1.8,9,gold);box(28,0,94.4,2.4,1.8,4.4,shine);for(let i=0;i<3;i++)box(-18-i*5,0,92-i*1,3,1.6,10+i*2,i%2?linen:red);
  // a dove on top
  box(0,0,98,7,4,6,white);box(6,0,102,3.4,3,6,white);box(9.8,0,104,1.4,1,1.4,gold);box(-8,0,100,4,2.6,3,linen)}
// A quiet bench under a small tree.
function quietBench(){rd(0,0,0,60,3,lawn);box(0,16,3,34,10,.5,wall);box(-24,-24,3,5,5,44,wood);rd(-24,-24,40,30,14,leaf);rd(-24,-24,54,24,12,leaf);rd(-24,-24,66,14,8,leaf);for(const x of[-20,24]){box(x,6,3,4,8,12,rock)}box(2,6,15,32,9,4,wall);box(2,-2.4,19,32,1.8,16,wood);box(2,-.4,22,30,.4,3,woodL);box(2,-.4,29,30,.4,3,woodL);box(-16,6,19,7,6.4,4,purple);rd(18,7,19,5,3,clay);box(18,7,22,2,2,3,ripe);for(const[x,y,c]of[[44,-6,red],[40,26,gold],[-36,30,ripe]])flowerAt(x,y,3,c)}
// Gardens and pools: the long pool that waters the trees.
function longPool(){box(0,0,0,63,40,3,lawn);box(0,0,3,52,27,7,rock);box(0,0,10,53,28,2,wall);box(0,0,12.1,46,21,0,flat(E.water));for(const[x,y,l]of[[-26,-8,8],[8,6,10],[28,-10,7],[-10,12,6]])box(x,y,12.3,l,1,.2,pearl);for(const[x,y]of[[-14,-2],[22,10]]){rd(x,y,12.3,6,1,leaf);box(x,y,13.3,2.6,2.6,3,x<0?linen:red)}box(-53,0,3,5,12,24,wall);box(-47.6,0,18,1,3,4,gold);box(-45.6,0,12.2,1.4,2,7,royalB);for(const[x,y,c]of[[-34,34,red],[-12,35,gold],[12,35,ripe],[34,34,red]])flowerAt(x,y,3,c);for(const x of[-20,8,36]){box(x,-34,3,2,2,14,wood);rd(x,-34,15,10,9,leaf);rd(x,-34,24,7,6,leaf)}}
// A time to scatter stones and a time to gather them. n: 2 gathered.
function gatherStones(n){rd(0,0,0,56,3,n>1?lawn:sandy);if(n<2){for(const[x,y,a,c]of byDepth([[-34,-20,7,rock],[-10,-36,6,wall],[14,-22,8,rock],[36,-10,6,wall],[-20,4,6,wall],[8,8,7,rock],[-32,28,7,rock],[2,36,6,wall],[28,24,7,rock]]))box(x,y,3,a,a*.8,a*.9,c);return}
  let k=0;for(let r=0;r<4;r++){const m=4-r;for(let i=0;i<m;i++)for(let j=0;j<m;j++)box(-(m-1)*9+i*18-4,-(m-1)*8+j*16-4,3+r*11,8.6,7.6,10.6,[wall,rock,peach,linen][(k++*3+r)%4])}box(-4,-4,47,5,4,6,rock);flowerAt(38,24,3,gold);flowerAt(20,40,3,red)}
// A cord of three strands, holding fast between two posts.
function threeCord(){rd(0,0,0,52,3,sandy);for(const x of[-40,40]){box(x,0,3,5,5,50,wood);box(x,0,53,6.4,6.4,4,gold);box(x,0,34,6,6,9,woodL)}const C=[purple,gold,red];for(let i=0;i<24;i++){const t=i/23,x=-34+68*t,s=Math.sin(t*Math.PI)*7;const L=[0,1,2].map(k=>{const p=t*Math.PI*6+k*2.094;return[Math.cos(p)*2.6,Math.sin(p)*3.4,k]}).sort((a,b)=>a[0]-b[0]);for(const[y,z,k]of L)box(x,y,37-s+z,1.8,1.9,4,C[k])}rd(0,24,3,13,4,purple);rd(0,24,7,10,4,gold);rd(0,24,11,8,4,red);rd(0,24,15,3,.3,hole)}
// Bread sent out across the water.
function breadWaters(){rd(0,0,0,70,3,lawn);rd(0,0,3,60,1.4,rock);rd(0,0,4.5,55,.4,flat(E.water));for(const r of[[34,E.waterShine],[29,E.water],[17,E.waterShine],[12,E.water]])rd(4,4,5,r[0],.05,flat(r[1]));const lf=(x,y,z)=>{box(x,y,z,8,5.4,4.4,[E.goldShade,E.woodLight,E.goldDome]);for(const o of[-4,0,4])box(x+o,y,z+4.4,.9,4,.5,shine)};lf(4,4,5);lf(-22,-14,5);lf(26,-20,5);lf(-14,30,5);box(-50,8,3,6,14,6,woodL);lf(-50,2,9);lf(-49,14,9);for(const[x,y,h]of byDepth([[-34,-42,26],[-42,-34,34],[50,-24,28],[42,30,20]])){box(x,y,3,1.5,1.5,h,leaf);box(x,y,3+h,2.2,2.2,7,wood)}}
// The well with its wheel, the silver cord and the golden bowl.
function wheelWell(){rd(0,0,0,58,3,lawn);rd(-4,-4,3,28,15,rock);rd(-4,-4,18,30,3,wall);rd(-4,-4,21.1,22,0,flat(E.water));for(const y of[-34,26])box(-4,y,3,3.4,3.4,68,wood);box(-4,-4,68,3.4,34,5,woodL);
  // wheel, face to the right
  const w=(r,c,t)=>{for(let i=0;i<16;i++){const a=i/16*6.283;box(-4,-4+Math.cos(a)*r,52+Math.sin(a)*r,2.2,t,t*1.6,c)}};for(let i=0;i<6;i++){const a=i/6*3.1416;for(let q=-3;q<4;q++)box(-4,-4+Math.cos(a)*q*4,52+Math.sin(a)*q*4,1.6,1.6,2.6,woodL)}w(15,wood,3.2);box(-1.6,-4,50,1.4,3.4,6,gold);for(let i=0;i<7;i++)box(-1,11,49-i*3.6,.9,.9,3,silver);rd(-1,11,16+4,7,3,gold);rd(-1,11,23,9,3,shine);
  box(38,14,3,9,9,9,rock);rd(38,14,12,8,4,gold);rd(38,14,16,10,3,shine);pot(12,42,3,.7,tile)}
// All the streams run to the sea. k: 1 with green banks.
function seaStreams(k){const L=[[[-58,-50],[-48,-42],[-40,-32],[-31,-24],[-22,-15],[-12,-8]],[[56,-56],[47,-46],[40,-36],[31,-28],[22,-18],[12,-9]],[[-62,4],[-51,5],[-40,3],[-29,4],[-18,4]]];const all=L.flat();for(const[x,y]of all)rd(x,y,0,10,1,k?lawn:flat(E.goldShade));rd(16,20,0,44,1,k?lawn:flat(E.goldShade));rd(16,20,1.1,40,.3,flat(E.goldShine));for(const[x,y]of all)rd(x,y,1.1,6.6,.4,flat(E.water));rd(4,4,1.2,14,.35,flat(E.water));rd(16,20,1.5,35,.2,flat(E.water));for(const[r,c]of[[26,E.waterShine],[22,E.water]])rd(18,22,1.75,r,.02,flat(c));all.forEach(([x,y],i)=>{if(i%2)box(x,y,1.8,2.6,.7,.1,pearl)});for(const[x,y,l]of[[4,14,6],[26,10,5],[20,34,7],[34,28,5]])box(x,y,1.9,l,.8,.2,pearl)}
for(const[k,f,n]of[['secondTemple',secondTemple,9],['returnHomes',returnHomes,3],['cityWall',cityWall,10],['readPlatform',readPlatform,2],['storeRooms',storeRooms,2],['susaPalace',susaPalace,10],['gardenCourt',gardenCourt,2],['susaGate',susaGate,2],['royalGarden',royalGarden,3],['purimGifts',purimGifts,2],['wisdomHouse',wisdomHouse,10],['wisdomGate',wisdomGate,2],['antHill',antHill,3],['strongTower',strongTower,2],['sundialGarden',sundialGarden,12],['gatherStones',gatherStones,2]])for(let i=1;i<=n;i++)S[k+i]=()=>f(i);
Object.assign(S,{homeRoad1(){homeRoad(0)},homeRoad2(){homeRoad(1)},cyrusRecord,vesselChest,cedarRaft,idleTools,rainShelter,kingsCup,buildersPost,leafyBooths,shelahPool,lotsCup,goldSceptre,queensBanquet,kingsSteed,royalPost,fairScales,goldApples,smallWise,brightPath1(){brightPath(0)},brightPath2(){brightPath(1)},brightPath3(){brightPath(2)},nobleTable,windVane,quietBench,longPool,threeCord,breadWaters,wheelWell,seaStreams1(){seaStreams(0)},seaStreams2(){seaStreams(1)}});
// ---------- batch 17 helpers ----------
const cedarC=[E.roofDark,E.woodDark,E.clayR],mud=[E.wood,E.woodDark,E.woodLight],coal=[E.woodDeep,E.window,E.woodDark];
// White lily. s: size.
function lilyAt(x,y,z,s=1,c=white){box(x,y,z,1.5*s,1.5*s,9*s,leaf);box(x,y,z+9*s,3*s,3*s,3*s,c);for(const[i,j]of[[-1,0],[0,-1],[1,0],[0,1]])box(x+i*4*s,y+j*4*s,z+11*s,2.2*s,2.2*s,4*s,c);box(x,y,z+12*s,1.6*s,1.6*s,3.4*s,gold)}
// Vines on a low trellis. dir u or v, l: half length, k: 0 bare, 1 leaves, 2 grapes.
function vineRow(x,y,z,l,dir,k,s=1){const u=dir=='u',b=(o,p,e,a,c,h,f)=>u?box(x+o,y+p,z+e,a,c,h,f):box(x+p,y+o,z+e,c,a,h,f),m=Math.max(2,Math.round(l/9));
  for(let i=0;i<m;i++){const o=-l+l/m+i*2*l/m;b(o,0,0,1.5,1.5,20*s,wood);if(k)b(o,0,9*s,l/m*.86,3.6,(9+(i%2)*3)*s,leaf);if(k>1)for(const q of[-.4,.35])b(o+q*l/m,4,8*s,1.9,1,6*s,ripe)}b(0,0,18*s,l,1,1.6,wood);if(k)b(0,0,19.6*s,l*.9,2.8,3,young)}
// Broken wall in courses; hs: rows for each block.
function ragged(x,y,z,dir,t,s,hs,rh=9){const u=dir=='u',n=hs.length;hs.forEach((r,i)=>{const o=(i-(n-1)/2)*2*s;for(let k=0;k<r;k++){const c=[wall,rock,wall,peach,rock][(k*2+i*3)%5];u?box(x+o,y,z+k*rh,s-.4,t,rh-.8,c):box(x,y+o,z+k*rh,t,s-.4,rh-.8,c)}})}
// Small clay memorial lamp.
function lampAt(x,y,z,s=1){rd(x,y,z,4.4*s,2.4*s,clay);box(x+3.6*s,y+1*s,z+2.4*s,2*s,1.6*s,1.6*s,clay);flame(x+3*s,y+1*s,z+3.4*s,.34*s)}
// ---- Song of Songs: the walled garden with its cedar pavilion and fountain, in eight steps ----
function lockedGarden(n){
  box(0,0,0,63,63,4,lawn);box(0,0,4,54,54,.4,flat(E.bush));const z=4.4,K=57,H=n<2?10:n<3?20:34;
  // far walls
  bricks(0,-K,4,60,4,H,Math.round(H/8),8);bricks(-K,0,4,4,60,H,Math.round(H/8),8);if(n>2){box(0,-K,4+H,61,5.4,3.4,rock);box(-K,0,4+H,5.4,61,3.4,rock)}
  if(n>4){for(const o of[-18,8,36]){box(o,-K+4.8,20,9,1,20,leaf);box(o+3,-K+5.8,24,2,.8,5,red);box(-K+4.8,o,18,1,9,22,leaf);box(-K+5.8,o+3,28,.8,2,5,red)}}
  // crossing paths
  if(n>1)for(let i=0;i<9;i++){box(0,-44+i*12,z,7,5.6,.5,i%2?rock:wall);if(i!=4)box(-44+i*12,0,z,5.6,7,.5,i%2?rock:wall)}
  // the cedar pavilion in the far corner
  const X=-30,Y=-30;box(X,Y,z,22,22,5,rock);const Z=z+5;
  box(X-17,Y-17,Z,2.6,2.6,56,cedarC);box(X+17,Y-17,Z,2.6,2.6,56,cedarC);box(X-17,Y+17,Z,2.6,2.6,56,cedarC);
  if(n>2){box(X-3,Y-3,Z,12,10,6,wood);box(X-3,Y-3,Z+6,12,10,3,purple);box(X-9,Y-3,Z+9,3,8,5,linen)}
  box(X+17,Y+17,Z,2.6,2.6,56,cedarC);
  if(n<2){for(const o of[-17,17])box(X,Y+o,Z+56,21,2,4,cedarC);for(let i=0;i<4;i++)box(X-15+i*10,Y,Z+60,1.8,21,2.6,woodL)}
  else{box(X,Y,Z+56,22,22,4,cedarC);roofC(X,Y,Z+60,23,23,14,purple,E.domeShade);
    if(n>5){box(X,Y+22.6,Z+46,20,1.4,9,leaf);box(X+22.6,Y,Z+46,1.4,20,9,leaf);if(n>6)for(const o of[-14,-5,4,13]){box(X+o,Y+24,Z+39,2.4,1.4,10,grape);box(X+24,Y+o,Z+39,1.4,2.4,10,grape)}}
    if(n>7){box(X,Y,Z+75,9,9,12,wall);pane(X,Y+9.4,Z+77,3,7,1);paneR(X+9.4,Y,Z+77,3,7,1);rd(X,Y,Z+87,11,3,rock);roundTop(X,Y,Z+90,10,grape);box(X,Y,Z+104,1.6,1.6,7,gold)}}
  // two orchard trees, blossom then fruit
  const T=(x,y,s)=>n<2?box(x,y,z,2,2,7,leaf):n<4?(box(x,y,z,2.6,2.6,14,wood),rd(x,y,z+13,10,9,leaf)):n<6?(box(x,y,z,3.4,3.4,20,wood),rd(x,y,z+18,17*s,11,leaf),rd(x,y,z+29,12*s,9,leaf),n>4&&[[-6,17],[5,17]].forEach(([i,j])=>{box(x+i,y+j*s,z+22,2.4,.8,4,linen);box(x+j*s,y+i,z+23,.8,2.4,4,linen)})):fruitTree(x,y,z,s,n>6?clay:linen);
  const bed=(x,y,q)=>{box(x,y,z,12,12,3,rock);box(x,y,z+3,10,10,.4,flat(E.goldShade));for(const[i,j]of[[-6,-6],[6,-6],[-6,6],[6,6]])n>4?lilyAt(x+i,y+j,z+3.4,1,(i+j+q)%5?white:red):box(x+i,y+j,z+3.4,1.4,1.4,5,leaf)};
  // fountain in the middle
  const F=()=>{if(n<3)return;rd(0,0,z,22,7,rock);rd(0,0,z+7,23,2.4,wall);rd(0,0,z+9.6,18.6,0,flat(n>3?E.water:E.stoneShade));box(0,0,z+9,4,4,16,wall);rd(0,0,z+25,12,4,rock);if(n>3){rd(0,0,z+29.2,9.6,0,flat(E.water));box(0,0,z+28,2.6,2.6,12,wall);rd(0,0,z+40,6,3,gold);box(0,0,z+43,1.6,1.6,7,blue);for(const[i,j]of[[12.6,0],[0,12.6]])box(i,j,z+10,i?1:2.4,j?1:2.4,17,blue)}};
  pile([[32,-34,()=>T(32,-36,.86)],[-34,32,()=>T(-36,32,.86)],[0,0,F],...(n>2?[[34,30,()=>bed(34,20,1)],[20,34,()=>bed(18,36,0)]]:[])]);
  // near walls, low enough to look over, and the gate
  if(n>2){const h=n>3?16:9;bricks(K,0,4,4,60,h,2,8);if(n>3)box(K,0,4+h,5,61,3,rock);
    for(const x of[-37,37]){bricks(x,K,4,23,4,h,2,4);if(n>3)box(x,K,4+h,23,5,3,rock)}
    for(const x of[-14,14]){bricks(x,K,4,5,6,n>3?42:20,n>3?5:2,1);if(n>3)box(x,K,46,6.4,7.4,4,rock)}
    if(n>3){box(0,K,4,9,2,32,dark);for(const o of[-4.6,4.6])box(o,K+2.4,5,4,.6,30,woodL);for(const q of[10,28])box(0,K+3.2,q,9,.5,2.6,bronze);box(0,K+4,17,3.4,1.2,6,gold);box(0,K+5.4,18.6,.9,.3,2.6,hole);box(0,K,36,9.4,4.6,8,wall);box(0,K,44,9.4,5,3,rock)}
    if(n>5){box(0,K,50,20,6,5,leaf);for(const o of[-14,-5,5,14])box(o,K+6.4,49,2.6,.8,5,o%2?red:linen)}
    if(n>7){for(const x of[-14,14])flame(x,K,55,.5);for(const x of[-46,-28,28,46]){box(x,K+4.8,7,6,1,11,leaf);box(x,K+6,11,2,.6,4,red)}dove(36,K,23,.7)}}
}
// ---- Jeremiah: the potter's house, in twelve steps ----
function shelfPot(x,y,z,c,k){k%3?(rd(x,y,z,3,2,c),rd(x,y,z+2,4,5,c),rd(x,y,z+7,2.4,2.4,c)):(rd(x,y,z,2.4,3,c),rd(x,y,z+3,3.8,3,c),rd(x,y,z+6,4.4,1.4,c))}
function pottersHouse(n){
  box(0,0,0,63,63,4,n>7?lawn:sandy);box(2,2,4,58,58,1.4,n>3?rock:sandy);const z=5.4,X=-8,Y=-32,a=46,b=24;
  const H=n<2?6:n<3?22:56;
  if(n<2){bricks(X,Y-20,z,a,4,10,1,6);bricks(X-42,Y,z,4,b,8,1,3);box(X+30,Y+b,z,12,4,5,rock);rd(28,22,z,20,7,mud);rd(27,21,z+7,14,6,mud);rd(27,20,z+13,7,4,mud);box(-24,26,z,16,3,3,woodL);box(-24,33,z,14,3,3,wood);rd(-6,46,z,8,6,wood);rd(-6,46,z+6.2,6,0,flat(E.water));return}
  box(X,Y,z,a+3,b+3,4,rock);bricks(X,Y,z+4,a,b,H,Math.round(H/9),6);const on=n>10,f=Y+b;
  if(n<4){box(X,Y,z+4+H,a-5,b-5,0,hole);if(n>2){win(X+22,f+.8,z+4,8,34,hole);win(X-22,f+.8,z+24,6,16,hole);winR(X+a+.8,Y,z+24,6,16,hole)}rd(32,24,z,18,7,mud);rd(31,23,z+7,11,6,mud);box(-24,30,z,16,3,3,woodL);return}
  // the open shop front: shelves of finished pots
  const R=z+4+H;win(X-16,f+.8,z+4,26,46,hole);box(X-16,f+3,z+4,27,2.4,2,wood);
  for(const q of[4,20,36]){box(X-16,f+2.4,z+q,26,3.4,2,woodL);if(n>5)for(let i=0;i<6;i++)shelfPot(X-37+i*8.4,f+3,z+q+2,[clay,tile,gold,red,ripe,clay][(i*2+q/4)%6],i+q/4)}
  for(const o of[-28,28])box(X-16+o*.96,f+3,z+4,1.6,3,48,wood);
  win(X+27,f+.8,z+4,9,36,rock);win(X+27,f+1.8,z+4,7,33,n>7?woodL:dark);for(const o of[-14,8])paneR(X+a+.8,Y+o,z+26,4.4,16,on);
  box(X,Y,R,a+4,b+4,5,clay);box(X,Y,R+5,a+1,b+1,1.6,rock);
  // awning over the shelves
  if(n>5){for(let i=0;i<9;i++)box(X-42+i*6.6,f+8,R-6,3.3,8,2.4,i%2?linen:clay);for(let i=0;i<9;i++)box(X-42+i*6.6,f+16.4,R-11,3.3,.7,7,i%2?linen:clay)}
  const T=R+6.6;
  if(n>8){const h=n>9?40:18,ux=X-14,uy=Y-3;bricks(ux,uy,T,26,17,h,n>9?4:2,4);if(n>9){pane(ux-12,uy+17.6,T+14,4,15,on);pane(ux+10,uy+17.6,T+14,4,15,on);paneR(ux+26.6,uy,T+14,5,15,on);tiled(ux,uy,T+h,30,21,18)}else box(ux,uy,T+h,22,13,0,hole)}
  // pots drying on the roof
  if(n>6)for(const[x,y,s,c]of byDepth([[30,-10,.5,clay],[18,10,.42,gold],[34,12,.55,red]]))pot(X+x,Y+y,T,s,c);
  // the kiln
  const kx=43,ky=16;if(n>6){rd(kx,ky,z,17,6,rock);roundTop(kx,ky,z+6,16,terra);rd(kx,ky,z+22,9,6,terra);box(kx,ky,z+28,5,5,16,terra);box(kx,ky,z+44,6.4,6.4,3,clay);win(kx,ky+17.4,z+2,7,14,rock);win(kx,ky+18.4,z+2,5,11,n>7?clay:hole);if(n>7){win(kx,ky+19,z+2,3.4,7,gold);win(kx,ky+19.4,z+2,1.8,4,shine);cloud(kx,ky,z+54,.24)}}
  else{rd(kx-4,ky+2,z,16,6,mud);rd(kx-5,ky,z+6,10,5,mud)}
  // the wheel, with clay turning on it
  const wx=-16,wy=32;if(n>4){rd(wx,wy,z,21,2.4,wood);rd(wx,wy,z+2.4,17,6,woodL);box(wx,wy,z+8,4,4,12,dark);rd(wx,wy,z+20,13,4,rock);
    const s=n>5?1:.6;rd(wx,wy,z+24,6*s,4*s,terra);rd(wx,wy,z+24+4*s,8.4*s,8*s,terra);rd(wx,wy,z+24+12*s,6*s,4*s,terra);if(n>5){rd(wx,wy,z+40,4,5,terra);rd(wx,wy,z+45,6,2.4,clay);rd(wx,wy,z+47.6,4,0,hole)}
    box(wx-29,wy+2,z,7,7,11,wood);box(wx-29,wy+2,z+11,8,8,2.4,purple);rd(wx+27,wy+6,z,6.6,7,wood);rd(wx+27,wy+6,z+7.2,5,0,flat(E.water))}
  if(n>7){box(18,50,z,20,6,3,wood);for(const[x,c,k]of[[4,red,1],[14,clay,0],[24,gold,1],[33,terra,2]])shelfPot(x,50,z+3,c,k)}
  if(n>10){flowerAt(-48,52,4,red);flowerAt(-32,56,4,gold);flowerAt(56,46,4,ripe);palmAt(56,-26,4,.5)}
  if(n>11){ // the great jar, the sign of the house
    const jx=X+28,jy=Y-2;rd(jx,jy,T,17,4,wood);for(const[r,h,d,c]of[[10,4,0,terra],[13.4,5,4,terra],[16,5,9,terra],[16.6,3,14,gold],[16.6,6,17,linen],[16.6,3,23,gold],[15,5,26,terra],[11.6,4,31,terra],[8,7,35,terra],[10.6,4,42,clay]])rd(jx,jy,T+4+d,r,h,c);rd(jx,jy,T+50.1,7.6,0,hole);garland(X+4,f+4,R-2,40,3)}
}
// Coloured band on the two near faces only.
function band17(x,y,z,a,b,h){box(x,y+b+.5,z,a,.5,h,royalB);box(x+a+.5,y,z,.5,b,h,royalB);const m=Math.round(a/6),q=Math.round(b/6);for(let i=0;i<m;i++)box(x-a+(i+.5)*2*a/m,y+b+1.2,z+h*.24,2,.3,h*.52,i%2?gold:pearl);for(let i=0;i<q;i++)box(x+a+1.2,y-b+(i+.5)*2*b/q,z+h*.24,.3,2,h*.52,i%2?gold:pearl)}
// ---- Lamentations: the broken wall where hope grows back, in five steps ----
function mourningWall(n){
  box(0,0,0,63,63,4,n>3?lawn:sandy);if(n>1&&n<4)for(const[x,y,r]of[[-10,34,15],[36,6,13],[20,44,11]])rd(x,y,4,r,.3,lawn);const z=4;
  // light through the gap at sunrise
  if(n>2){for(let i=0;i<7;i++)box(-24+i*9,-24+i*9,z+.4+i*.02,13-i*.9,13-i*.9,.1,flat(i%2?E.goldShine:E.wallTop));}
  // the corner tower, open on one side
  const twr=()=>{ragged(-46,-54,z,'u',7,7,[9,10,8],9);ragged(-55,-34,z,'v',7,7,[9,8],9)};
  // back walls with a wide break in the middle of each
  ragged(-38,-53,z,'u',8,7,[12,11,9],9);ragged(-53,-26,z,'v',8,7,[11,8],9);
  ragged(11,-53,z,'u',7,7,[7,5,3,1],9);ragged(50,-53,z,'u',7,7,[8,10],9);
  ragged(-53,2,z,'v',7,7,[8,5,3,1],9);ragged(-53,46,z,'v',7,7,[6,9,7],9);
  // the sun coming up behind the gap
  if(n>2){box(30,-46,z,9,5,6,rock);const s=n>4?1.12:1;disc(30,-46,z+8,17*s,2.4,gold);disc(30,-43.4,z+12.4,12.6*s,.6,shine);ringXZ(30,-46,z+8+17*s,25*s,12,2.4,[gold,shine])}
  // window arch still standing on the left
  for(const y of[-14,12])box(-40,y,z,5,4.4,40,wall);box(-40,-1,z+40,5.4,18,7,rock);box(-40,-14,z+47,5,5,8,wall);box(-40,-3,z+47,4.6,4,4,rock);
  // fallen stones
  for(const[x,y,a,h,c]of byDepth([[-20,-32,9,12,rock],[-6,-36,7,8,wall],[8,-30,8,7,peach],[-30,30,8,9,rock],[-22,40,7,7,wall],[-36,44,9,12,wall],[46,-26,8,9,rock],[52,-12,7,6,wall]]))box(x,y,z,a,a*.8,h,c);
  // a pillar and its fallen top
  col(44,30,z,46,5);ragged(44,30,z+46,'u',4,3,[1],5);for(let i=0;i<4;i++)box(-6+i*9,50,z,4,5,9,i%2?wall:rock);rd(38,50,z,8,6,wall);
  // small lights set among the stones
  const L=[[-20,-32,12],[-30,30,9],[52,-12,6],[8,-30,7],[-36,44,12],[46,-26,9],[38,50,6],[-6,-36,8]];
  for(const[x,y,h]of byDepth(L.slice(0,[0,1,3,5,6,8][n])))lampAt(x,y,z+h,1.15);
  if(n>1)for(const[x,y]of[[-10,26],[34,10],[20,40],[-2,38],[40,2]]){box(x,y,z,1.4,1.4,8,leaf);box(x+3,y+2,z,1.4,1.4,5,leaf)}
  if(n>2)for(const[x,y,c]of byDepth([[-4,30,white],[12,14,gold],[26,24,white],[-24,14,red],[14,46,ripe]]))flowerAt(x,y,z,c);
  // ivy climbing over the broken stones
  if(n>3){for(const[x,q,h]of[[-44,48,40],[-30,34,26],[-10,30,30],[50,30,34]]){box(x,-44.4,z+q,5,1,h,leaf);box(x+3,-43,z+q+h*.3,2.4,.8,5,x%4?red:white)}for(const[y,q,h]of[[-32,44,34],[-8,14,22],[44,16,34]]){box(-44.4,y,z+q,1,5,h,leaf);box(-43,y+2,z+q+h*.3,.8,2.4,5,white)}
    box(-34,-1,z+44,1,14,8,leaf);for(const y of[-8,6])box(-33,y,z+46,.8,2.4,4,red)}
  if(n>4){fruitTree(-12,-6,z,.95,white);for(const[x,y,c]of byDepth([[24,2,red],[50,14,gold],[2,54,white],[-40,56,gold],[-14,54,ripe],[56,44,red],[10,30,red]]))flowerAt(x,y,z,c);dove(44,30,z+51,.85)}
}
// ---- Daniel: the palace of Babylon with its hanging gardens and open window, in ten steps ----
function hang(x,y,z,l,dir,k){const u=dir=='u',m=Math.round(l/7);for(let i=0;i<m;i++){const o=-l+l/m+i*2*l/m,d=[14,8,17,10,12][i%5]*(k>1?1:.6);u?box(x+o,y,z-d,l/m*.8,1.4,d,i%2?leaf:young):box(x,y+o,z-d,1.4,l/m*.8,d,i%2?leaf:young);u?box(x+o,y-3,z,l/m*.94,3.6,k>1?6:4,i%2?young:leaf):box(x-3,y+o,z,3.6,l/m*.94,k>1?6:4,i%2?young:leaf);if(k>1&&i%2)u?box(x+o,y+1.8,z-d*.5,2,.6,4,red):box(x+1.8,y+o,z-d*.5,.6,2,4,gold)}}
function exileCourt(n){
  box(0,0,0,63,63,4,n>4?lawn:sandy);const X=-6,Y=-6,blueW=[E.water,E.sea,E.waterShine];
  if(n<2){bricks(X,Y,4,54,54,8,1,7);box(X,Y,12,48,48,0,flat(E.goldShade));for(const[x,y]of[[-40,-40],[-10,-34],[26,-38],[-36,0]])box(x,y,12,8,7,7,wall);box(6,20,12,16,4,3,woodL);return}
  // first terrace
  bricks(X,Y,4,54,54,30,3,7);box(X,Y,34,56,56,3,rock);box(X,Y,37,53,53,.4,flat(E.wallTop));const A=37.4,f=Y+54;
  if(n>6)band17(X,Y,20,54,54,8);
  const on=n>8;
  if(n>3){ // second terrace
    const h=30;bricks(X-10,Y-10,A,38,38,h,3,5);box(X-10,Y-10,A+h,40,40,3,rock);const B=A+h+3;
    for(const o of[-26,-10,6])pane(X+o,Y+28.6,A+9,3.6,15,on);if(n>6)band17(X-10,Y-10,A+h-7,38,38,6);
    if(n<6){box(X-18,Y-18,B,8,7,7,wall);box(X+4,Y-20,B,12,3,3,woodL)}
    if(n>5){ // the upper room, with its window open toward Jerusalem
      bricks(X-16,Y-16,B,24,24,42,4,4);const wy=Y-16,wx=X+8.8;winR(wx,wy,B+9,11,26,wood);winR(wx+.9,wy,B+11,9,22,shine);box(wx+4,wy-13,B+10,5,1.4,24,woodL);box(wx+4,wy+13,B+10,5,1.4,24,woodL);box(wx+3,wy,B+7,4,13,2.4,rock);box(wx+3,wy+5,B+9.4,2,2.6,3,gold);flame(wx+3,wy+5,B+12.4,.36);
      for(const o of[-12,6])pane(X-16+o,Y+8.6,B+14,4,17,on);
      box(X-16,Y-16,B+42,27,27,4,wood);if(n>6)glaze(X-16,Y-16,B+46,25,25,7);else box(X-16,Y-16,B+46,25,25,7,wall);const C=B+53;box(X-16,Y-16,C,26,26,2,rock);
      for(const[i,j,d]of byDepth([[-20,-23,0],[0,-23,0],[20,-23,0],[-23,0,1],[-23,20,1]]))merlon(X-16+i,Y-16+j,C+2,n>6?blueW:wall,d);
      if(n>7){fruitTree(X-18,Y-18,C+2,.72,clay);hang(X-16,Y+11,C+2,22,'u',2);hang(X+11,Y-16,C+2,22,'v',1)}
      else for(const[i,j,d]of byDepth([[-18,23,0],[0,23,0],[18,23,0],[23,-18,1],[23,0,1],[23,18,1]]))merlon(X-16+i,Y-16+j,C+2,n>6?blueW:wall,d)}
    if(n>4){for(const[x,y]of byDepth([[X+20,Y-40],[X-40,Y+20],[X+19,Y+19]])){if(n>6&&x+y<X+Y)palmAt(x,y,B,.4);else{rd(x,y,B,6,6,leaf);if(n>6){rd(x,y,B+6,4,3,young);box(x,y,B+9,2,2,3,red)}}}hang(X-10,Y+30.6,B,36,'u',n>6?2:1);hang(X+30.6,Y-10,B,36,'v',n>6?2:1)}
    if(n>7){ // water running down through the gardens
      box(X+31,Y+20,A,1.4,5,h,blue);box(X+31.8,Y+18,A+6,.8,1,18,pearl);box(X+42,Y+20,A,12,5,.5,flat(E.water));box(X+55.4,Y+20,4,1.4,5,33,blue);box(X+56.4,Y+22,10,.8,1,18,pearl);rd(X+61,Y+20,4,7,2,flat(E.water))}
  }else for(const[x,y]of[[-34,-36],[0,-38],[-36,6]])box(x,y,A,9,8,8,wall);
  if(n>4){for(const[x,y]of byDepth([[X+44,Y-40],[X+44,Y-6],[X-42,Y+43]]))palmAt(x,y,A,.46);hang(X+55.4,Y-24,A,26,'v',n>6?2:1);if(n>5){flowerAt(X+42,Y-24,A,red);flowerAt(X+44,Y+36,A,gold)}}
  // the blue gate on the near side
  if(n>2){const h=n>6?72:58,c=n>3?blueW:wall,G=(x)=>{box(x,f+2,4,10,9,h,c);if(n>3){for(const q of[16,34,52])if(q<h-6){box(x,f+11.4,4+q,6,.5,8,gold);box(x+10.4,f+2,4+q,.5,5,8,gold);box(x+1,f+12,6+q,3,.3,4,shine)}}box(x,f+2,4+h,11.4,10.4,3,gold);for(const[i,j]of byDepth([[-8,-7],[8,-7],[-8,7],[8,7]]))box(x+i,f+2+j,7+h,2.8,2.8,6,c)};
    G(X-24);box(X,f+1,4,15,6,46,hole);for(const o of[-7,7])box(X+o,f+7.4,4,6.6,.8,38,n>8?gold:wood);for(const q of[10,28])box(X,f+8.4,q,13,.4,2.6,bronze);box(X,f+2,46,15,8,14,c);if(n>3)for(const o of[-10,0,10])box(X+o,f+10.4,50,2.4,.4,6,gold);box(X,f+2,60,15.6,9,3,gold);for(const o of[-10,0,10])box(X+o,f+9,63,2.8,2.6,5,c);G(X+24);
    if(n>8)for(const x of[-24,24]){flame(X+x,f+2,h+8,.95)}}
  if(n>9){for(const[x,c]of[[X-44,purple],[X+44,red]]){box(x,f+1,9,5,.6,24,c);box(x,f+1.8,17,2.4,.4,7,gold)}for(const[x,y,c]of[[-54,57,red],[54,57,gold],[57,-40,ripe]])flowerAt(x,y,4,c)}
}
// ---- Hosea: the terraced farm that comes back to life, in ten steps ----
function strip(x,y,z,a,b,dir,k){const u=dir=='u',W=u?a:b,D=u?b:a;box(x,y,z,a,b,2,k<0?[E.goldShade,E.stoneShade,E.goldDome]:soil);const Q=(o,p,e,l,w,h,c)=>u?box(x+o,y+p,z+e,l,w,h,c):box(x+p,y+o,z+e,w,l,h,c);
  if(k<0){for(let i=0;i<5;i++)Q(-W+W/5+i*2*W/5,(i%2?1:-1)*D*.3,2,W/7,.5,.2,flat(E.woodLight));return}
  for(const p of[-D*.5,D*.5]){const m=Math.round(W/5);for(let i=0;i<m;i++){const o=-W+W/m+i*2*W/m;if(k==0)i%2&&Q(o,p,2,3,1.2,1.4,mud);else if(k==1)Q(o,p,2,1.6,1.6,5+i%2*2,young);else if(k==2)Q(o,p,2,W/m*.9,D*.24,9+i%3*2,i%2?leaf:young);else{Q(o,p,2,W/m*.9,D*.28,14,gold);Q(o,p,16,W/m*.5,D*.2,4+i%2*4,[E.goldShine,E.goldDome,E.foam])}}}}
function restoredFarm(n){
  const g=n>5?lawn:sandy;box(0,0,0,63,63,4,g);
  const k=n<4?-1:n<5?0:n<6?1:n<9?2:3,v=n<7?-1:n<8?0:n<10?1:2;
  bricks(-16,-16,4,46,46,18,2,6);box(-16,-16,22,46.6,46.6,1.4,n>4?lawn:sandy);
  bricks(-30,-30,23.4,31,31,16,2,4);box(-30,-30,39.4,31.6,31.6,1.4,g);const z=40.8;
  // the farmhouse on the top terrace
  const hx=-34,hy=-36,hh=n<2?10:38;
  if(n<2){ragged(hx,hy-18,z,'u',4,6,[2,1,3,2],6);ragged(hx-20,hy,z,'v',4,6,[3,1,2],6);box(hx+8,hy+10,z,10,2,2.4,dark);box(hx-4,hy+4,z,6,5,5,rock)}
  else{bricks(hx,hy,z,23,19,hh,4,4);if(n<3)box(hx,hy,z+hh,19,15,0,hole);win(hx-6,hy+19.8,z,5.4,24,n>8?woodL:hole);pane(hx+11,hy+19.8,z+16,4,11,n>5);paneR(hx+23.8,hy,z+15,5,12,n>5);
    if(n>2)n>5?tiled(hx,hy,z+hh,27,23,20):thatch(hx,hy,z+hh,27,23,18);
    if(n>8){const T=z+hh+4;box(hx-10,hy-4,T,6,6,24,wall);box(hx-10,hy-4,T+24,7.4,7.4,3,clay);cloud(hx-10,hy-4,T+30,.2)}}
  if(n>7){box(-10,-46,z,8,8,15,wood);rd(-10,-46,z+15,8,3,gold);rd(-9,-26,z,7,4,gold);rd(-9,-26,z+4,4.4,3,gold)}
  if(n>3){pot(-50,-8,z,.5,tile);for(const x of[-30,-12])if(n>8)flowerAt(x,-6,z,x<-20?red:gold)}
  // vines on the middle terrace
  const M=23.4;for(const[d,x,y,a,b]of[['u',-24,16,34,9],['v',16,-24,9,34]]){box(x,y,M,a,b,1.6,v<0?[E.goldShade,E.stoneShade,E.goldDome]:soil);if(v>=0)vineRow(x,y,M+1.6,31,d,v,1.1)}
  // a tall green tree, always in fruit
  if(n>7){box(20,20,M,3.6,3.6,18,wood);const s=n>9?1.12:.8;rd(20,20,M+15,14*s,12*s,leaf);rd(20,20,M+15+12*s,11.4*s,12*s,leaf);rd(20,20,M+15+24*s,8.4*s,11*s,leaf);rd(20,20,M+15+35*s,5*s,9*s,leaf);if(n>9)for(const[i,q]of[[-6,20],[4,26],[-1,38]]){box(20+i,20+(q>30?13:16),M+q,2.2,.8,4,clay);box(20+(q>30?13:16),20+i,M+q+3,.8,2.2,4,clay)}}else if(n>4){box(20,20,M,1.6,1.6,10,wood);rd(20,20,M+8,5,6,leaf)}
  // grain on the lowest terrace
  strip(-20,46,4,40,13,'u',k);strip(46,-20,4,13,40,'v',k);
  // spring water running down the steps
  if(n>4){box(2,-9,M+16.4,5,8,.4,flat(E.water));box(1.6,-9,M,1.2,5,16.6,blue);box(31.2,10,4,1.4,5,19.6,blue);box(32.4,8,8,.6,1,11,pearl);for(let i=0;i<5;i++)box(3+i*6.4,-8+i*4,M+1.7,4.2,4.2,.2,flat(E.water));for(let i=0;i<4;i++)rd(38+i*6,18+i*7,4,6,.6,flat(E.water))}
  if(n>5){flowerAt(28,40,4,red);if(n>8)for(const[x,y,c]of byDepth([[40,30,white],[32,54,gold],[54,32,ripe],[28,40,red]]))flowerAt(x,y,4,c)}
  if(n>8)for(const[x,y]of byDepth([[42,52],[52,48]]))sheafAt(x,y,4,.7);
  if(n>9){garland(hx,hy+24,z+hh+1,22,7);dove(hx+12,hy,z+hh+24,.7);lilyAt(24,54,4,1);lilyAt(56,22,4,1)}
}
// ---- Song of Songs: pieces round the garden ----
// Open meadow of lilies. k: 0 first shoots, 1 some lilies, 2 full, with a winding path.
function lilyMeadow(k){const P=[[-50,8],[-34,12],[-18,10],[-3,3],[12,-5],[28,-8],[44,-4]];rd(0,0,0,82,1.4,lawn);for(const[x,y]of P)rd(x,y,1.5,9,.3,flat(E.goldShine));for(const[x,y,i]of byDepth([[-40,-28,0],[-20,-40,1],[6,-34,2],[30,-38,3],[-30,-8,4],[-6,-16,5],[52,-24,6],[-46,32,7],[-26,36,8],[-6,24,9],[14,18,10],[34,14,11],[54,20,12],[-8,50,13],[14,42,14],[36,40,15],[-24,54,16],[20,62,17]]))k<1||(k<2&&i%2)?box(x,y,1.4,1.6,1.6,5,leaf):lilyAt(x,y,1.4,1.1,i%4==2?peach:i%7==3?purple:white)}
// The family vineyard with its lookout hut. n: 1 bare, 2 in leaf, 3 with grapes.
function songVineyard(n){box(0,0,0,63,50,3,n>1?lawn:sandy);const k=n-1;box(-38,-26,3,17,15,14,rock);for(const[i,j]of[[-13,-11],[13,-11],[-13,11],[13,11]])box(-38+i,-26+j,17,1.8,1.8,26,wood);box(-38,-26,17,12,10,3,purple);thatch(-38,-26,43,19,17,12);for(let i=0;i<4;i++)box(-38,-8+i*3,3,5,1.6,12-i*3,woodL);
  for(const[x,y,l]of[[22,-32,34],[22,-14,34],[2,6,54],[2,24,54],[2,42,54]]){box(x,y,3,l+3,5,1.4,soil);vineRow(x,y,4.4,l,'u',k)}}
// The mountain of spices. n: 1 bare rock with herbs, 2 in flower with the gazelle on top.
function spiceHill(n){rd(0,0,0,76,3,lawn);const C=[rock,wall,peach];for(const[r,z,x,y]of[[58,3,-4,-4],[44,17,-8,-8],[30,31,-12,-12],[17,45,-14,-14]]){rd(x,y,z,r,14,C[Math.round(z/14)%3]);rd(x,y,z+14,r-1,1,n>1?lawn:flat(E.wallTop))}
  for(const[x,y,z,c]of byDepth([[30,-30,18,red],[36,2,18,gold],[4,36,18,purple],[-30,30,18,red],[20,-22,32,ripe],[20,8,32,gold],[-6,20,32,red],[-34,14,32,ripe]])){rd(x,y,z,6,6,leaf);if(n>1){rd(x,y,z+6,4,3,c);box(x,y,z+9,1.4,1.4,3,c==gold?linen:gold)}}
  if(n>1){const X=-14,Y=-14,Z=61,b=(i,j,k,a,c,h,f)=>box(X+i,Y+j,Z+k,a,c,h,f);for(const i of[-7,6])for(const j of[-3,3])b(i,j,0,1.2,1.2,14,dark);b(0,0,13,10,4.4,9,wood);b(0,4.5,13,8,.3,3,linen);b(9,0,19,2.6,2.6,12,wood);b(12,0,29,5,3,6,wood);b(17,0,29,1.2,2.2,3,dark);for(const j of[-2,2]){b(9,j,35,1,1,10,dark);b(7.6,j,44,1,1,5,dark)}}}
// Perfume: myrrh, nard and spices on a small table.
function spiceTable(){rd(0,0,0,48,2,purple);for(const x of[-24,24])for(const y of[-12,12])box(x,y,2,2.4,2.4,18,wood);box(0,0,20,30,17,4,woodL);pot(-16,-4,24,.62,white);amphora(2,-6,24,28,gold);box(18,-4,24,6,6,9,ripe);box(18,-4,33,7,7,2,gold);box(18,-4,35,2,2,4,gold);for(const[x,c]of[[-20,red],[-8,gold],[4,leaf],[16,soil]]){rd(x,10,24,4,2,wood);rd(x,10,26,3,2.4,c)}rd(34,28,2,8,7,wood);for(const[i,j,c]of[[-3,-2,red],[3,0,white],[0,3,gold]])box(34+i,28+j,9,2.6,2.6,4,c)}
// The little foxes among the vines.
function littleFoxes(){rd(0,0,0,58,3,lawn);const fox=(x,y,d,s)=>{const q=(i,j,k,a,b,h,c)=>d?box(x+j*s,y+i*s,3+k*s,b*s,a*s,h*s,c):box(x+i*s,y+j*s,3+k*s,a*s,b*s,h*s,c);q(-20,0,8,8,3,5,tile);q(-29,0,9,2.4,2.4,4,linen);for(const i of[-8,8])for(const j of[-3,3])q(i,j,0,1.7,1.7,8,dark);q(0,0,7,12,5,9,tile);q(14,0,12,5.4,5.4,10,tile);q(21,0,12,3,2.4,4,linen);q(24.4,0,14,.8,1,1.6,hole);for(const j of[-3.4,3.4])q(13,j,22,1.5,1.7,4.4,dark);q(16,5.5,17,.8,.3,1.8,hole)};box(-30,-34,3,2.4,2.4,34,wood);box(16,-34,3,2.4,2.4,34,wood);box(-7,-34,30,28,2,2.6,wood);box(-7,-32,18,24,4,15,leaf);for(const x of[-24,-7,10])box(x,-27,12,2.6,1.6,9,grape);fox(4,-10,0,1.05);fox(-22,24,0,1.05)}
// Solomon's wedding carriage: cedar frame, silver posts, purple seat.
function weddingCarriage(){rd(0,0,0,62,2,sandy);for(const y of[-22,22])box(0,y,20,58,2,3,woodL);for(const x of[-26,26])for(const y of[-15,15])box(x,y,2,2.6,2.6,16,cedarC);box(0,0,18,32,18,6,cedarC);box(0,0,24,30,16,1.4,gold);for(const x of[-28,28])box(x,-14,25,2,2,38,silver);box(-6,0,25.4,18,13,6,purple);box(-24,0,25.4,3,14,18,purple);for(const y of[-6,6])box(-15,y,31.4,4,5,5,red);for(const x of[-28,28])box(x,14,25,2,2,38,silver);box(0,0,63,33,19,3,gold);roofC(0,0,66,32,18,11,purple,E.domeShade);for(let i=0;i<8;i++)box(-28+i*8,19.4,57,3.4,.6,6,i%2?linen:red);for(let i=0;i<4;i++)box(33.4,-13+i*8.6,57,.6,3.4,6,i%2?linen:red)}
// David's tower hung with shields.
function shieldTower(){rd(0,0,0,50,4,lawn);box(0,0,4,32,32,7,rock);bricks(0,0,11,26,26,88,10,3);for(const[q,o]of[[30,0],[52,1],[74,0]]){box(0,26.8,q-3,25,.6,2,wood);box(26.8,0,q-3,.6,25,2,wood);for(const p of o?[-10,10]:[-18,0,18]){const c=[gold,red,purple,royalB][(p+18+q)%4];disc(p,27.4,q-1,6,1,c);disc(p,28.6,q+2.6,2.4,.5,shine);const k=9;for(let i=0;i<k;i++){const m=(i+.5)/k*2-1,w=Math.sqrt(1-m*m)*6;box(27.4,p,q-1+i*12/k,1,w,12/k+.3,c)}box(28.6,p,q+3,.5,2,4,shine)}}
  win(0,26.8,11,6,15,dark);box(0,0,99,30,30,5,rock);for(const[i,j]of byDepth([[-26,-26],[0,-26],[26,-26],[-26,0],[-26,26],[26,0],[0,26],[26,26]]))box(i,j,104,5,5,8,wall);pennant(-6,-6,104,38,purple)}
// Doves nesting in the gaps of the rock.
function doveRock(){rd(0,0,0,56,3,lawn);box(-8,-10,3,34,28,18,rock);box(-14,-14,21,26,22,18,wall);box(-18,-18,39,17,15,14,rock);for(const[x,y,z]of[[-20,18.6,8],[8,18.6,7],[-22,8.6,26]])win(x,y,z,6,10,hole);winR(26.6,-14,7,7,11,hole);winR(12.6,-18,25,5,10,hole);dove(-20,-18,53,.95);dove(8,22,7,.8);dove(-2,-10,39,.85);dove(32,28,3,1);dove(38,-2,3,.85);for(const[x,y,c]of[[-34,32,red],[12,42,gold]])flowerAt(x,y,3,c)}
// The nut orchard down in the valley.
function nutOrchard(){rd(0,0,0,72,3,lawn);const N=(x,y,s)=>{box(x,y,3,4*s,4*s,26*s,wood);rd(x,y,3+22*s,20*s,10*s,leaf);rd(x,y,3+32*s,16*s,9*s,young);rd(x,y,3+41*s,9*s,6*s,leaf);for(const[i,k]of[[-8,24],[4,28]])box(x+i*s,y+20.4*s,3+k*s,2.6*s,.8,5*s,wood);for(const[i,k]of[[-6,28],[6,24]])box(x+20.4*s,y+i*s,3+k*s,.8,2.6*s,5*s,wood)};N(-28,-28,1.05);N(26,-26,.95);N(-24,26,1);rd(28,26,3,13,8,wood);rd(28,26,11,11,3,soil);for(const[i,j]of[[-5,-4],[4,-5],[0,4],[7,3]])box(28+i,26+j,14,2.6,2.6,3.4,woodL);for(const[x,y]of[[2,40],[12,48],[48,8]])box(x,y,3,2.4,2.4,3,woodL)}
// The seal that stands for a love as strong as death. A gold heart held in a stone ring.
function loveSeal(){rd(0,0,0,38,4,rock);rd(0,0,4,26,5,wall);box(0,0,9,11,8,20,rock);box(0,0,29,14,10,4,gold);const H=[2,5,9,12,15,17,18];H.forEach((w,i)=>box(0,0,33+i*5,w,4.4,5.2,red));for(const s of[-1,1]){box(s*9.4,0,68,8,4.4,5,red);box(s*9.4,0,73,5,4.4,3.4,red)}box(-8,4.8,56,3,.4,12,peach);box(7,4.8,48,1.6,.4,8,gold);for(const[x,y]of[[-24,20],[22,24],[28,-14]])flame(x,y,x<0?4:4,.7)}
// ---- Jeremiah: pieces round the potter's house ----
// The field at Anathoth. k: 0 bare, 1 green, 2 ripe.
function anathothField(k){box(0,0,0,63,60,1.4,k?lawn:sandy);for(const[x,y]of[[-31,-29],[31,-29],[-31,29],[31,29]])rows(x,y,1.4,28,25,4,[0,2,3][k],.45);for(const[x,y]of[[-61,-58],[61,-58],[-61,58],[61,58],[0,0]])box(x,y,1.4,2.4,2.4,5,rock)}
// Homes and gardens in Babylon, like the letter told them to build. n: 1 to 3.
function gardenHomes(n){box(0,0,0,63,56,3,n>1?lawn:sandy);const L=[[-34,-30,16,14,30,1],[4,-34,14,12,24,2],[-38,12,13,14,26,0]];for(const[x,y,a,b,h,k]of byDepth(L.slice(0,n)))home(x,y,3,a,b,h,k,n>2);
  const bed=(x,y,k)=>{box(x,y,3,11,14,2.4,wood);box(x,y,5.4,9.6,12.6,.6,soil);for(let i=0;i<2;i++)for(let j=0;j<3;j++){const X=x-4.6+i*9,Y=y-8+j*8;k?(rd(X,Y,6,3.4,4,leaf),box(X,Y,10,1.8,1.8,2.4,[red,gold,ripe][(i+j)%3])):box(X,Y,6,1.2,1.2,3,young)}};
  if(n>1){bed(38,-28,n>2);bed(2,14,n>2)}if(n>2){bed(32,14,1);fruitTree(44,42,3,.62,clay);pot(-14,40,3,.6,tile);box(-30,42,3,9,4,5,wood)}else{box(28,34,3,14,3,3,woodL);pot(-8,38,3,.55,tile)}}
// The muddy cistern. n: 2 with the ropes and rags that lifted Jeremiah out.
function muddyCistern(n){rd(0,0,0,66,3,sandy);rd(0,0,3,46,7,rock);rd(0,0,10,48,4,wall);rd(0,0,14.1,36,0,flat(E.woodDeep));rd(4,4,14.2,29,0,flat(E.woodDark));rd(8,8,14.3,20,0,flat(E.wood));for(const[x,y]of[[2,12],[18,4]])box(x,y,14.4,4,1.4,.2,flat(E.woodLight));for(const[x,y]of[[-46,-18],[48,-22]])box(x,y,3,8,7,8,rock);
  if(n<2)return;for(const x of[-42,42])box(x,0,3,3.4,3.4,72,wood);box(0,0,72,46,3.4,5,woodL);rd(0,0,64,6,8,wood);for(const o of[-7,7]){box(o,0,18,1.2,1.2,47,linen)}box(0,0,15,10,4,4,red);box(0,0,19,8,3.6,3,purple);rd(44,40,3,9,3,linen);rd(44,40,6,7,3,linen);box(34,48,3,7,5,3,red)}
// Two baskets of figs: very good ones, and ones nobody could eat.
function twoFigs(){rd(0,0,0,48,3,sandy);for(const[x,y,c]of[[-20,-6,ripe],[20,10,mud]]){rd(x,y,3,14,7,wood);rd(x,y,10,18,7,gold);rd(x,y,17,19.4,3,wood);for(const[i,j,h]of[[-8,-6,0],[4,-9,0],[10,2,0],[-9,6,0],[2,8,0],[0,0,5]]){box(x+i,y+j,20+h,4,4,5,c);box(x+i,y+j,25+h,1.4,1.4,2,x<0?leaf:hole)}}box(-34,16,3,3,3,3,ripe)}
// Broken cisterns that cannot hold water, beside a living spring.
function livingSpring(){rd(0,0,0,68,3,lawn);box(-30,-26,3,18,16,16,rock);box(-34,-30,19,12,10,12,wall);box(-26,-9.4,10,3,1.4,3,hole);box(-26,-7.4,4,3,1.4,9,blue);rd(-12,6,3,24,3,rock);rd(-12,6,6.1,20,0,flat(E.water));for(const[x,y]of[[-20,2],[-6,14]])box(x,y,6.3,5,1,.2,pearl);for(const[x,y]of[[34,-20],[40,20]]){rd(x,y,3,17,8,terra);rd(x,y,11,18,3,clay);rd(x,y,14.1,13,0,flat(E.woodDark));box(x+9,y+14,3,4,5,12,hole);box(x+4,y+20,3,4,3,3,terra)}for(const[x,y,c]of[[-44,22,red],[-24,38,gold],[4,38,ripe]])flowerAt(x,y,3,c)}
// The smashed clay jar.
function brokenJar(){rd(0,0,0,46,3,sandy);rd(-4,-4,3,14,4,terra);rd(-4,-4,7,18,8,terra);rd(-4,-4,15,18,.2,flat(E.woodDark));box(-16,-10,15,4,9,14,terra);box(-8,-18,15,9,4,9,terra);for(const[x,y,a,b,h,c]of byDepth([[24,-14,8,3,9,terra],[28,8,5,7,3,clay],[12,24,9,5,3,terra],[-14,26,4,6,8,clay],[-30,12,6,3,4,terra],[36,-2,3,3,3,terra],[2,36,3,4,2,clay]]))box(x,y,3,a,b,h,c)}
// God's word written on the heart.
function heartLaw(){rd(0,0,0,42,4,rock);rd(0,0,4,30,4,wall);const W=[2,6,11,16,20,23,25,26];W.forEach((w,i)=>box(0,0,8+i*6,w,6,6.2,peach));for(const s of[-1,1]){box(s*13.4,0,56,12,6,6,peach);box(s*13.4,0,62,7.4,6,4,peach)}for(let i=0;i<5;i++)for(const s of[-1,1])box(s*8,6.4,28+i*6,i<1?4:i<2?5.4:7,.4,2.2,i%2?gold:inkC);for(const x of[-30,30])flowerAt(x,14,4,x<0?red:gold);flowerAt(0,34,2,ripe)}
// The scroll read in winter, saved by writing it again.
function winterScroll(){rd(0,0,0,56,3,sandy);rd(-20,-14,3,13,5,rock);rd(-20,-14,8,8,8,bronze);rd(-20,-14,16,15,6,bronze);flame(-20,-14,22,1.6);for(const[x,y]of[[-4,-4],[-32,4]])box(x,y,3,4,3,1,linen);for(const x of[4,42])for(const y of[2,26])box(x,y,3,2,2,17,wood);box(23,14,20,23,15,3.4,woodL);box(23,14,23.4,16,9,1,linen);for(const x of[7,39])box(x,14,23.4,2.4,10,5,linen);for(let i=0;i<5;i++)box(22,7+i*3.4,24.5,i%2?11:13,.7,.2,inkC);box(40,26,23.4,2.6,2.6,4,hole);box(40,26,27.4,.7,.7,10,linen)}
// A clay jar keeps the deed of the field safe.
function deedJar(){rd(0,0,0,44,3,sandy);pot(-10,-6,3,1.5,terra);rd(-10,-6,52.5,8,3,wood);box(24,2,3,15,11,9,wood);box(24,2,12,16,12,2,woodL);roll(24,-2,14,11,red);roll(24,7,14,11,purple);disc(24,11.6,15,3.4,.6,red);for(const[x,y]of[[-2,30],[8,34],[14,28]])rd(x,y,3,3,1.4,silver)}
// Big stones hidden under the clay pavement in Egypt.
function hiddenStones(){box(0,0,0,48,40,3,sandy);for(let i=0;i<4;i++)for(let j=0;j<3;j++){const x=-35+i*23.4,y=-26+j*26;if(i==1&&j>0||i==2&&j==1){if(!(i==2))box(x,y,3,9,9,2,flat(E.woodDark));continue}box(x,y,3,10.6,12,4,(i+j)%2?tile:terra)}for(const[x,y,a,h]of byDepth([[-14,0,8,9],[10,0,8,8],[-12,26,7,7]]))box(x,y,3,a,a,h,rock);box(24,30,7,1.6,16,2,wood);box(24,12,7,5,4,2,silver)}
// The scroll tied to a stone and sunk in the great river.
function sunkScroll(){rd(0,0,0,66,3,lawn);rd(0,0,3,57,1.4,rock);rd(0,0,4.5,52,.4,flat(E.water));for(const[r,c]of[[31,E.waterShine],[27,E.water],[19,E.waterShine],[15,E.water]])rd(0,0,5,r,.05,flat(c));box(0,0,5,12,9,7,rock);box(0,0,12,10,4,7,linen);for(const x of[-5,5])box(x,0,11,1,9.4,8.6,wood);for(const[x,y,l]of[[-34,-8,6],[26,-22,7],[-12,34,6],[30,20,5]])box(x,y,5,l,1,.3,pearl);for(const[x,y,h]of byDepth([[-36,-38,30],[-44,-28,22],[46,-26,28],[38,38,22]])){box(x,y,3,1.6,1.6,h,leaf);box(x,y,3+h,2.4,2.4,7,wood)}}
// The stork and the swallow know their seasons.
function storkNest(){rd(0,0,0,36,3,lawn);for(let i=0;i<7;i++)box(0,0,3+i*10,6-i*.4,6-i*.4,10,i%2?wood:woodL);box(10,4,40,8,2,3,wood);rd(18,4,42,6,4,leaf);rd(0,0,73,17,4,dark);rd(0,0,77,20,5,wood);rd(0,0,82.1,14,0,flat(E.goldShade));for(const y of[-3,3])box(-2,y,82,1,1,16,red);box(-3,0,98,9,5,8,white);box(-11,0,99,4,4.4,5,coal);box(6,0,104,2,2,12,white);box(8,0,114,3.6,3,5,white);box(15,0,115,4,1,2,red);box(8,3.2,116.4,.7,.3,1.4,hole);box(12,10,82,3.4,3,5,white);box(16,10,85,2,.8,1.2,red)}
// Balm from Gilead for wounds.
function balmJars(){rd(0,0,0,42,3,lawn);box(-6,-6,3,24,14,10,rock);box(-6,-6,13,25,15,2,wall);pot(-18,-6,15,.6,white);amphora(0,-8,15,26,gold);rd(12,-4,15,6,5,clay);rd(12,-4,20,5,2,leaf);box(18,20,3,12,7,3,linen);box(18,20,6,3,7.4,3,red);for(const[x,y]of byDepth([[-28,20],[-16,28],[30,0]])){rd(x,y,3,6,6,leaf);box(x,y,9,2.6,2.6,4,gold)}}
// Linen belt hidden by the river rocks.
function linenBelt(){rd(0,0,0,44,3,lawn);box(-12,-14,3,18,12,14,rock);box(10,-8,3,10,12,9,wall);box(-14,-1.4,10,5,1,7,hole);box(-14,2,9,3.6,4,1.4,linen);for(let i=0;i<7;i++)box(-14+i*5,8+i*2.4,3.4+(i<1?4:0),4,3.6,1.6,linen);box(18,24,3.4,5,5,3,purple);for(const[x,y,h]of[[-32,10,20],[-26,18,14]]){box(x,y,3,1.4,1.4,h,leaf);box(x,y,3+h,2,2,5,wood)}}
// ---- Lamentations: pieces round the wall ----
// The road to Zion. k: 0 empty, 1 with flowers at the edges.
const ZR=[[-64,-14],[-54,-10],[-44,-7],[-33,-6],[-22,-7],[-11,-8],[0,-7],[11,-3],[21,3],[31,8],[42,11],[53,12],[64,11]];
function zionRoad(k){for(const[x,y]of ZR)rd(x,y,0,13,1,k?lawn:flat(E.goldShade));for(const[x,y]of ZR)rd(x,y,1.1,10,.3,flat(E.wallTop));ZR.forEach(([x,y],i)=>{box(x+(i%3-1)*2,y+(i%2?-4:3),1.5,3.4,2.4,.4,rock);if(i%4==2)box(x,y+10,1,4,3,4,rock);if(k&&i%2){box(x-3,y-12,1,1.4,1.4,5,leaf);box(x-3,y-12,6,2.8,2.8,3,[white,gold,red][i%3])}})}
// A house with its door open and nobody home. n: 2 with a lamp in the window and flowers.
function quietHouse(n){box(0,0,0,58,50,3,n>1?lawn:sandy);bricks(-10,-14,3,32,24,46,5,4);win(-20,10.6,3,7,30,n>1?woodL:hole);pane(6,10.6,24,5,13,n>1);paneR(22.6,-14,22,5,13,n>1);box(-10,-14,49,28,20,0,hole);for(const[x,y,h]of[[-38,-14,14],[-24,-36,9],[8,-36,16]])box(x,y,49,4,3,h,wall);box(-10,8,49,12,3,8,wall);for(let i=0;i<3;i++)box(-26+i*14,-14,50,2,24,3,dark);
  box(34,-24,3,8,10,12,rock);box(38,6,3,9,7,7,wall);box(28,28,3,12,6,7,rock);box(28,28,10,13,7,2,wall);pot(-38,30,3,.66,clay);if(n>1){lampAt(28,28,12,1.5);for(const[x,y,c]of byDepth([[-4,30,white],[10,38,gold],[46,28,red],[-24,38,white]]))flowerAt(x,y,3,c);box(-38,11,22,4,1,26,leaf)}}
// The gates that sank into the ground. n: 2 with vines and lamps.
function sunkGate(n){box(0,0,0,62,36,3,n>1?lawn:sandy);for(const x of[-40,40]){bricks(x,-6,3,15,14,x<0?52:38,x<0?6:4,2);box(x-4,-10,x<0?55:41,8,7,8,wall)}box(-24,-6,3,3,8,34,rock);const P=(x,h,t)=>{box(x,-4,3,11,2,h,wood);for(const q of[6,18])if(q<h)box(x,-1.6,3+q,11,.5,2.6,bronze);box(x,-4,3+h,11,2.4,2,dark)};P(-10,26);P(14,16);box(12,18,3,19,3.4,3,dark);for(const[x,y,a,c]of byDepth([[-22,18,8,rock],[34,20,7,wall],[-4,26,5,rock],[48,14,6,rock]]))box(x,y,3,a,a*.8,a,c);
  if(n>1){lampAt(-22,18,11,1.4);lampAt(34,20,10,1.4);box(-46,8.8,16,5,1,38,leaf);box(-34,8.8,28,3.6,1,20,leaf);box(-45,10,30,2.4,.7,5,red);box(-34,10,36,2.4,.7,5,white);box(42,8.8,14,5,1,24,leaf);box(43,10,24,2.4,.7,5,gold);for(const[x,c]of[[-48,red],[2,white],[18,gold]])flowerAt(x,29,3,c)}}
// Harps laid down, because the music has stopped.
function quietHarps(){rd(0,0,0,50,3,sandy);box(-14,-18,3,22,10,12,rock);box(-24,-20,15,10,8,8,wall);lyre(-8,-2,3,.62);lyre(24,8,3,.5);rd(-22,24,3,10,5,clay);rd(-22,24,8,10.4,.6,linen);box(4,32,3,14,1.6,1.8,woodL)}
// Tears like a stream, caught in a stone bowl.
function tearBowl(){rd(0,0,0,42,3,lawn);rd(0,0,3,18,5,rock);rd(0,0,8,11,16,wall);rd(0,0,24,20,4,rock);rd(0,0,28,25,8,wall);rd(0,0,36,26.4,2.4,rock);rd(0,0,38.6,21,0,flat(E.water));for(const[x,y]of[[-8,-2],[7,6]])box(x,y,38.8,5,.9,.2,pearl);box(-6,26.6,16,2.4,1,22,blue);box(-6,30,3.4,6,6,.4,flat(E.water));for(const[x,y]of[[28,14],[14,32]])flowerAt(x,y,3,white)}
// Gold that lost its shine, and holy stones scattered in the street.
function dimGold(){rd(0,0,0,46,3,sandy);const d=[E.goldShade,E.woodLight,E.stoneShade];for(const[x,y,a,h,c]of byDepth([[-22,-14,9,10,rock],[8,-24,8,7,wall],[30,-2,7,9,rock]]))box(x,y,3,a,a,h,c);rd(-6,4,3,7,3,d);rd(-6,4,6,3,6,d);rd(-6,4,12,9,6,d);box(20,20,3,10,4,5,d);rd(-24,24,3,6,5,terra);rd(-24,24,8,7,2,terra);for(const[x,y]of[[6,26],[12,8],[-12,30],[34,18]])rd(x,y,3,2.6,1.2,d)}
// The fallen crown on a cushion.
function fallenCrown(){rd(0,0,0,36,3,sandy);box(0,0,3,22,20,10,rock);box(0,0,13,20,18,3,purple);box(0,0,16,16,14,3,purple);rd(3,2,19,12,5,gold);for(const[i,j]of byDepth([[-11,-3],[-3,-11],[9,-7],[-7,9],[12,2],[2,12]]))box(3+i,2+j,24,2.2,2.2,7,shine);rd(3,2,24.1,8,0,flat(E.goldShade));box(3,14.4,20.4,2,.5,3,red);box(15.4,2,20.4,.5,2,3,blue)}
// Rows of small lamps for hope. n: 1 to 3.
function hopeLamps(n){rd(0,0,0,56,3,n>2?lawn:sandy);const R=[[-6,-20,34,7,24,rock],[-2,-4,38,7,16,wall],[2,12,42,7,8,rock]];R.forEach(([x,y,a,b,h,c],r)=>{box(x,y,3,a,b,h,c);const m=4+r;for(let i=0;i<m;i++){const X=x-a+a/m+i*2*a/m;if((i*2+r)%3<n)lampAt(X-1,y,3+h,1.05)}});if(n>2)for(const[x,c]of[[-28,red],[-8,white],[14,gold],[34,white]])flowerAt(x,28,3,c)}
// ---- Daniel: pieces round the palace ----
// The great river Tigris. k: 1 with palms' shade and boats' ripples.
const TR=[[-64,24],[-53,20],[-42,18],[-31,18],[-20,19],[-9,17],[2,12],[13,6],[24,1],[35,-2],[46,-3],[57,-3],[66,-5]];
function tigrisRiver(k){for(const[x,y]of TR)rd(x,y,0,17,1,k?lawn:sandy);for(const[x,y]of TR)rd(x,y,1.1,13,.3,flat(E.water));TR.forEach(([x,y],i)=>{if(i%2)box(x,y+(i%4-2)*3,1.5,6,1,.2,pearl);if(k&&i%3==1)for(const o of[0,4]){box(x+o,y-16,1,1.3,1.3,12-o,leaf);box(x+o,y-16,13-o,2,2,4,wood)}})}
// The statue in the king's dream. n: 1 the statue, 2 the stone that grew into a mountain.
function dreamStatue(n){rd(0,0,0,58,3,sandy);if(n>1){vox(-2,-2,3,6,8.6,11,(i,j)=>{const d=Math.hypot(i-2.2,j-2.2);return d>4?0:Math.max(11,86-d*21)},(k,i,j,t)=>t&&k>1?lawn:(k*2+i+j)%4?rock:wall);for(const[x,y,c]of[[46,8,gold],[36,34,silver],[6,48,terra],[-26,46,bronze]])box(x,y,3,5,4,4,c);flowerAt(24,44,3,red);flowerAt(48,-10,3,gold);return}
  box(0,0,3,26,18,8,rock);for(const s of[-9,9]){box(s,2,11,7,8,7,s<0?terra:iron);box(s,0,18,5,5,26,iron)}box(0,0,44,15,8,20,bronze);for(const o of[-9,0,9])box(o,8.4,46,2.6,.5,12,gold);box(0,0,64,17,8.6,22,silver);for(const s of[-20,20])box(s,0,56,3.6,5,28,silver);box(0,0,86,5,5,4,gold);box(0,0,90,9,8.4,16,gold);for(const o of[-3.6,3.6])box(o,8.7,98,1.4,.4,2,hole);box(0,0,106,10.4,9.6,3.4,shine);for(const[i,j]of[[-8,-7],[8,-7],[-8,7],[8,7],[0,8]])box(i,j,109.4,2,2,5,shine)}
// The blazing furnace. n: 2 lit, with four lights shining inside.
function fieryFurnace(n){rd(0,0,0,70,3,sandy);box(-4,-8,3,46,36,8,rock);const L=[[42,32,26],[37,28,22],[31,23,16],[24,18,12]];let z=11;L.forEach(([a,b,h],i)=>{n<2&&i>1||bricks(-4,-8,z,a,b,h,Math.max(1,Math.round(h/9)),4-(i>1));z+=h});if(n<2){box(-4,-8,59,32,23,0,hole);box(-10,24.8,11,13,.8,30,hole);box(32,40,3,12,5,4,woodL);return}
  box(-4,-8,z,17,12,10,terra);flame(-4,-8,z+10,1.7);const f=24.4;win(-8,f+.4,11,19,38,rock);win(-8,f+1.4,11,16,34,clay);win(-8,f+2.2,11,16,22,gold);win(-8,f+3,11,16,9,shine);for(const o of[-11.4,-3.8,3.8,11.4]){box(-8+o,f+4,20,1.8,.5,9,pearl);box(-8+o,f+4,29,1,.5,3,shine)}paneR(38.4,-12,24,8,14,0);winR(39.6,-12,25,6.4,10,gold);for(const x of[-50,38]){box(x,36,3,9,7,6,dark);box(x,36,9,7,5,5,wood)}}
// The great tree in the king's dream. n: 1 tall, 2 cut to a banded stump, 3 grown again.
function greatTree(n){rd(0,0,0,60,3,lawn);box(0,0,3,17,15,6,wood);for(const[x,y,a,b]of[[-20,6,8,4],[20,4,8,4],[4,20,4,8]])box(x,y,3,a,b,4,wood);if(n==2){rd(0,0,9,12,15,wood);rd(0,0,14,13,3,iron);rd(0,0,19,13,3,bronze);rd(0,0,24.2,9,0,flat(E.goldDome));rd(0,0,24.3,4,0,flat(E.woodLight));for(const[x,y]of[[-34,14],[26,-24],[30,26],[-8,38]]){box(x,y,3,1.5,1.5,10,leaf);box(x+4,y,3,1.5,1.5,6,leaf)}return}
  const s=n>2?1:.86;for(let i=0;i<4;i++)box(0,0,9+i*14*s,9-i,9-i,14*s,i%2?woodL:wood);const Z=9+44*s;rd(0,0,Z,48*s,15*s,leaf);rd(-2,-2,Z+15*s,42*s,14*s,young);rd(-2,-2,Z+29*s,33*s,13*s,leaf);rd(-3,-3,Z+42*s,22*s,11*s,young);rd(-3,-3,Z+53*s,11*s,8*s,leaf);for(const[i,k]of[[-22,4],[-6,7],[10,3]]){box(i*s,48*s,Z+k*s,3,1,6,red);box(48*s,i*s,Z+k*s,1,3,6,gold)}if(n>2){dove(6,32,Z+15,.7);dove(-3,-3,Z+61,.8);lambAt(-26,30,3,.62);flowerAt(28,32,3,red)}}
// The writing on the palace wall.
function wallWriting(){box(0,0,0,48,34,3,rock);box(0,-18,3,44,6,72,wall);box(0,-18,75,46,8,4,gold);box(0,-11.6,24,37,.6,42,linen);for(let r=0;r<3;r++)for(let i=0;i<6;i++){const x=-27+i*11,z=55-r*13;box(x,-10.6,z,3.4,.4,2,gold);(i+r)%2?box(x+2.4,-10.6,z-5,1,.4,5,gold):box(x-2.4,-10.6,z-6,1,.4,6,gold);if((i*2+r)%3)box(x,-10.6,z-6,2.6,.4,1.6,gold)}for(const x of[-36,36]){rd(x,2,3,6,4,gold);box(x,2,7,1.8,1.8,34,gold);rd(x,2,41,6,3,gold);flame(x,2,44,.8)}box(0,14,3,22,8,14,wood);box(0,14,17,24,10,2,purple);for(const[x,c]of[[-12,gold],[0,silver],[12,gold]]){rd(x,14,19,3,4,c);rd(x,14,23,4.4,4,c)}}
// The lions' den. n: 1 the dug den, 2 with the lions at rest.
function lionsDen(n){rd(0,0,0,84,3,n>1?lawn:sandy);box(-8,-40,3,50,14,30,rock);box(-44,2,3,14,44,30,rock);box(-30,-42,33,24,12,20,wall);box(-46,-22,33,12,20,20,wall);box(20,-40,33,16,11,9,rock);box(-46,22,33,11,14,10,rock);win(2,-25.4,3,17,24,[E.woodDeep,E.woodDeep,E.woodDeep]);winR(-29.4,8,3,13,22,[E.woodDeep,E.woodDark,E.woodDeep]);box(8,14,3.2,34,32,.4,flat(E.goldShade));
  if(n<2){box(30,30,3,10,8,8,rock);box(48,-18,3,8,9,12,wall);box(-4,30,3,12,2.4,2.4,woodL);return}
  const rest=(x,y,s,d)=>{const q=(i,j,k,a,b,h,c)=>d?box(x+j*s,y+i*s,3.6+k*s,b*s,a*s,h*s,c):box(x+i*s,y+j*s,3.6+k*s,a*s,b*s,h*s,c),m=[E.woodLight,E.wood,E.goldShade];q(-18,5,0,5,1.6,2.4,gold);q(0,0,0,15,7,10,gold);q(15,4,0,7,2.2,3.4,shine);q(13,0,4,6.4,8.6,15,m);q(19,0,6,4,5.4,10,gold);q(23.4,0,6,1,3,4,linen);for(const j of[-5.4,5.4])q(13,j,19,1.8,2,2.6,m);q(20,5.5,11,1.6,.3,.8,hole)};
  for(const f of byDepth([[-4,-8,.95,0],[-2,38,.95,0],[40,4,.9,1]]))rest(...f);dove(-30,-42,53,.9);box(48,-28,3,8,7,9,rock);for(const[x,y,c]of byDepth([[52,38,red],[-24,56,gold],[62,-10,ripe]]))flowerAt(x,y,3,c);rd(44,48,3,9,4,rock);rd(44,48,7.1,7,0,flat(E.water))}
// Vegetables and water in place of the king's food.
function gardenPlate(){rd(0,0,0,44,2,royalB);for(const x of[-22,22])for(const y of[-12,12])box(x,y,2,2.4,2.4,18,wood);box(0,0,20,30,18,4,woodL);rd(-8,0,24,13,3,terra);for(const[i,j,c]of byDepth([[-6,-4,leaf],[3,-6,red],[7,2,gold],[-3,5,young],[2,0,ripe]]))rd(-8+i,j,27,3.6,5,c);amphora(18,-6,24,24,blue);for(const y of[6,13])rd(14,y,24,3,6,silver);rd(24,8,24,4,3,wood);box(24,8,27,2.4,2.4,2,gold)}
// The ram and the goat beside the canal.
function ramGoat(){rd(0,0,0,58,3,lawn);const A=(x,y,s,c,d,h)=>{const q=(i,j,k,a,b,e,f)=>box(x+i*d*s,y+j*s,3+k*s,a*s,b*s,e*s,f);for(const i of[-10,10])for(const j of[-5,5])q(i,j,0,2.4,2.4,14,dark);q(0,0,13,15,8,14,c);q(14,0,22,5,6,14,c);q(20,0,25,4,4.4,7,c);if(h){for(const j of[-6,6]){q(12,j,34,3,2,5,gold);q(8,j,32,2.4,2,6,gold);q(8,j,28,2.4,2,4,gold)}q(12,-6,39,3,2,5,gold)}else{q(16,0,36,1.8,1.8,18,gold);q(17,0,54,1.2,1.2,5,shine)}q(17,6.2,29,1,.3,2,hole)};A(-26,-24,1,white,1,1);A(26,20,1,[E.woodLight,E.wood,E.goldShade],-1,0);box(-4,44,3,30,3,1,flat(E.water))}
// Daniel's place of prayer, facing home.
function threePrayers(){box(0,0,0,40,34,1.6,purple);box(0,0,1.6,36,30,.3,flat(E.domeShine));box(0,4,1.9,13,16,3,red);box(0,4,4.9,11,14,1,gold);box(-24,-14,1.9,7,6,14,wood);box(-24,-14,15.9,9,8,2,woodL);roll(-24,-14,17.9,7,red);for(const x of[14,22,30]){rd(x,-18,1.9,4,3,gold);box(x,-18,4.9,1.2,1.2,x==22?22:16,gold);flame(x,-18,x==22?26.9:20.9,.5)}}
// The throne in the clouds, with four winds stirring the sea below.
function cloudThrone(){rd(0,0,0,58,2,flat(E.water));for(const[x,y,l]of[[-36,6,9],[30,-22,8],[34,18,9],[-8,42,8]]){box(x,y,2,l,2.4,3,blue);box(x,y,5,l*.7,1.6,1.4,pearl)}cloud(0,0,14,1.35);cloud(-20,12,10,.7);cloud(24,6,12,.7);const z=42;box(0,0,z,17,14,5,gold);box(0,2,z+5,12,9,8,linen);box(0,-9,z+5,12,2.4,34,gold);box(0,-6.4,z+13,9,.4,22,shine);for(const x of[-13,13])box(x,1,z+5,2,10,15,gold);star(0,-9,z+39,1)}
// Two crowns: the kings of the north and the south.
function twoKings(){rd(0,0,0,50,3,sandy);for(const[x,y,c,d]of[[-20,-10,royalB,blue],[20,10,red,red]]){box(x,y,3,11,11,18,rock);box(x,y,21,12.4,12.4,4,c);box(x,y+12.6,6,6,.4,12,c);rd(x,y,25,9,4,gold);for(const[i,j]of byDepth([[-8,-2],[-2,-8],[6,-5],[-5,6],[8,2],[2,8]]))box(x+i,y+j,29,1.8,1.8,6,shine)}box(-4,24,3,1.6,1.6,20,wood);box(3,24,16,6,1,7,linen)}
// The wise shine like stars.
function shiningStars(){rd(0,0,0,56,3,night);rd(0,0,3,48,2,purple);for(const[x,y,h]of byDepth([[-28,-22,44],[2,-34,60],[28,-20,38],[-34,12,30],[0,0,74],[32,14,46],[-10,32,28],[18,36,20]])){box(x,y,5,1.5,1.5,h,gold);star(x,y,5+h,h>60?1.5:.95)}}
// ---- Hosea: pieces round the farm ----
// The Valley of Trouble turning into a valley of lilies. k: 0 dry, 1 green, 2 lilies.
const HV=[[-46,-34],[-34,-28],[-22,-20],[-10,-14],[2,-6],[12,3],[22,13],[32,22],[42,32]];
function hopeValley(k){rd(0,0,0,84,1.4,k?lawn:sandy);for(const[x,y]of HV)rd(x,y,1.5,13,.4,k?rock:flat(E.goldShade));for(const[x,y]of HV)rd(x,y,2,9.4,.2,flat(k?E.water:E.goldDome));for(const[x,y]of HV.filter((q,i)=>i%2))k?box(x,y,2.3,5,1,.2,pearl):box(x,y,2.3,3,2.4,2,rock);
  for(const[x,y,i]of byDepth([[-10,-46,0],[12,-40,1],[34,-34,2],[24,-14,3],[46,-10,4],[56,8,5],[-54,-2,6],[-34,8,7],[-50,24,8],[-14,16,9],[-28,34,10],[0,34,11],[14,46,12],[-6,58,13],[62,-20,14]]))k<1?(i%2?box(x,y,1.4,4,3,3,rock):box(x,y,1.4,1.2,1.2,4,dark)):k<2?box(x,y,1.4,1.6,1.6,6,leaf):lilyAt(x,y,1.4,1.15,i%5==2?peach:white)}
// The door of hope. n: 1 two stone posts, 2 the arch and door, 3 open and in flower.
function hopeDoor(n){box(0,0,0,58,34,3,n>1?lawn:sandy);for(let i=0;i<3;i++)box(0,30-i*5,3,20,2.6,2+i*2,rock);for(const x of[-27,27])bricks(x,-6,3,10,12,n<2?(x<0?34:22):66,n<2?3:7,2);if(n<2){box(4,2,3,12,7,7,rock);box(40,18,3,8,6,6,wall);return}
  if(n>2){box(0,-15,3,17,.6,60,flat(E.goldShine));box(0,-14,3,11,.4,46,pearl)}else box(0,-8,3,17,2,60,wood);if(n<3){for(const o of[-8,8])box(o,-5.4,5,6.6,.6,52,woodL);for(const q of[14,40])box(0,-4.6,q,16,.4,3,bronze);box(3,-4,30,1.6,1,4,gold)}
  box(0,-6,63,18,11,8,wall);box(0,-6,69,38,13,9,rock);box(0,-6,78,28,11,7,wall);box(0,-6,85,16,9,6,rock);box(0,7.4,71,5,.6,6,gold);
  if(n>2){for(const s of[-1,1]){box(s*17,4,5,1.4,10,52,woodL);for(const q of[14,40])box(s*17+1.6,4,q,.4,10,3,bronze)}box(-27,6.8,20,8,1,46,leaf);box(27,6.8,34,8,1,32,leaf);box(0,7.8,78,26,1.4,7,leaf);box(0,-6,91,17,10,5,leaf);for(const[x,z,c]of[[-31,28,red],[-24,40,white],[-29,54,gold],[24,42,red],[30,54,white],[-16,80,gold],[0,82,red],[16,79,white]])box(x,9.4,z,2.8,.8,5.4,c);for(const[x,y,c]of byDepth([[-44,18,red],[-32,26,gold],[34,26,ripe],[46,16,red]]))flowerAt(x,y,3,c);dove(8,-6,96,.8)}}
// Breaking up the hard ground.
function ploughOx(){rd(0,0,0,62,3,soil);for(let i=0;i<4;i++)box(-8,-34+i*20,3,44-Math.abs(i-1.5)*8,3,2,mud);oxAt(16,-8,3,0,1.5);box(22,2,20,2,14,3,wood);oxAt(16,12,3,0,1.5);box(-22,2,14,26,1.6,2.4,wood);box(-44,2,6,1.8,1.8,24,wood);box(-46,2,30,6,1.8,2.4,woodL);box(-38,2,3,7,2.4,4,silver)}
// Fifteen silver coins and a measure of barley: Hosea buys Gomer back.
function silverBarley(){rd(0,0,0,42,2,red);rd(-14,-6,2,12,8,wood);rd(-14,-6,10,14,3,gold);rd(-14,-6,13,10,4,gold);rd(-14,-6,17,5,3,shine);sheafAt(12,-14,2,.7);for(const[x,y,m]of[[14,8,5],[4,16,3],[22,18,4],[12,24,3]])for(let i=0;i<m;i++)rd(x,y,2+i*2.2,4.4,1.8,i%2?silver:[E.waterShine,E.water,E.foam])}
// Cords of kindness: teaching a child to walk.
function kindCords(){rd(0,0,0,48,3,lawn);box(0,0,3,38,24,1,linen);for(const y of[-16,16]){for(const x of[-28,0,28])box(x,y,4,1.8,1.8,20,wood);box(0,y,22,30,1.6,2,woodL);for(let i=0;i<7;i++)box(-27+i*9,y+2,17-Math.abs(i%2)*2,3.6,.8,2,[red,gold,purple][i%3])}for(const[x,o]of[[-18,-3],[-8,3],[2,-3],[12,3]])box(x,o,4,2.8,1.6,.5,clay);box(26,0,4,5,5,5,red);box(26,0,9,4,4,4,gold);box(26,0,13,3,3,3,purple)}
// A flat loaf, only baked on one side.
function halfLoaf(){rd(0,0,0,36,3,rock);for(const[x,y]of[[-14,-14],[14,-14],[-14,14],[14,14]])box(x,y,3,5,5,8,rock);rd(0,0,3,12,4,coal);flame(-3,-2,6,.6);rd(0,0,13,22,2,iron);rd(0,0,15,18,4,[E.goldShade,E.woodLight,E.goldShine]);box(-6,2,19.2,8,10,.3,flat(E.wood));box(6,-4,19.2,3,3,.3,flat(E.goldDome))}
// Whoever plants the wind harvests a storm.
function whirlWind(){rd(0,0,0,48,2,sandy);const L=[[8,0,0],[11,2,-1],[14,3,2],[18,-1,3],[22,-4,0],[27,-2,-4],[32,3,-3],[30,5,1]];L.forEach(([r,x,y],i)=>rd(x,y,2+i*10,r,7,i%3==1?blue:i%3?ash:white));for(const[x,y,z]of[[26,14,20],[-24,10,34],[30,-12,52],[-10,30,62],[38,12,76]])box(x,y,z,4,1.4,2,gold);for(const[x,y]of[[-34,14],[24,30],[34,-12]])box(x,y,2,1.4,1.4,5,dark)}
// The first ripe figs.
function firstFigs(){rd(0,0,0,40,3,lawn);rd(0,0,3,16,8,wood);rd(0,0,11,21,7,gold);rd(0,0,18,22,3,wood);for(const[x,y,h]of byDepth([[-10,-8,0],[4,-11,0],[12,2,0],[-11,7,0],[2,10,0],[0,0,6]])){rd(x,y,21+h,5,6,ripe);box(x,y,27+h,1.6,1.6,3,leaf)}box(26,16,3,7,5,1,leaf);rd(26,16,4,4.4,5,ripe)}
// Morning dew on the leaves.
function morningDew(){rd(0,0,0,54,3,lawn);for(const[x,y,s]of byDepth([[-24,-20,1.1],[8,-26,.9],[26,-4,1.1],[-28,12,.9],[0,6,1.3],[14,30,1],[-14,34,.8]])){rd(x,y,3,9*s,3*s,leaf);rd(x,y,3+3*s,6*s,5*s,young);box(x,y,3+8*s,3*s,3*s,4*s,leaf);for(const[i,j]of[[6,0],[0,6],[-3,-3]])box(x+i*s,y+j*s,3+(i<0?12:8)*s,1.7,1.7,2.6,pearl)}cloud(-20,-30,28,.4);cloud(24,16,22,.32)}
for(const[k,f,n]of[['lockedGarden',lockedGarden,8],['songVineyard',songVineyard,3],['spiceHill',spiceHill,2],['pottersHouse',pottersHouse,12],['gardenHomes',gardenHomes,3],['muddyCistern',muddyCistern,2],['mourningWall',mourningWall,5],['quietHouse',quietHouse,2],['sunkGate',sunkGate,2],['hopeLamps',hopeLamps,3],['exileCourt',exileCourt,10],['dreamStatue',dreamStatue,2],['fieryFurnace',fieryFurnace,2],['greatTree',greatTree,3],['lionsDen',lionsDen,2],['restoredFarm',restoredFarm,10],['hopeDoor',hopeDoor,3]])for(let i=1;i<=n;i++)S[k+i]=()=>f(i);
for(const[k,f,n]of[['lilyMeadow',lilyMeadow,3],['anathothField',anathothField,3],['zionRoad',zionRoad,2],['tigrisRiver',tigrisRiver,2],['hopeValley',hopeValley,3]])for(let i=1;i<=n;i++)S[k+i]=()=>f(i-1);
Object.assign(S,{spiceTable,littleFoxes,weddingCarriage,shieldTower,doveRock,nutOrchard,loveSeal,twoFigs,livingSpring,brokenJar,heartLaw,winterScroll,deedJar,hiddenStones,sunkScroll,storkNest,balmJars,linenBelt,quietHarps,tearBowl,dimGold,fallenCrown,wallWriting,gardenPlate,ramGoat,threePrayers,cloudThrone,twoKings,shiningStars,ploughOx,silverBarley,kindCords,halfLoaf,whirlWind,firstFigs,morningDew});
// Flat ground pieces always draw before everything standing on them.
const GROUND=new Set(['lake','lakeSide','meadow','road','roadSide','harbourWater','townSquare','gardenBeds','riverBend','lampStreet','tileFloor','creteBay','welcomePath','mosaicCourt','gardenChannels','stoneYard','nightPath','glowGround','flowerLawn','guestRoad','edenLawn','edenStream','goldStreet','fourRivers','wildWaves','patmosSea','riverOfLife','desertTrail','mannaGround','courtFloor','farmLane','dryStream','smallStream','fullStream','songBed','songStream','highway1','highway2','highway3','templeRiver1','templeRiver2','templeRiver3','boneValley1','boneValley2','psalmSpring','jordanLow','jordanFull','jordanPath','tribeFields1','tribeFields2','tribeFields3','elahBrook1','elahBrook2','gateRoad','kingsRoad1','kingsRoad2','kingsRoad3','gatherSquare','homeRoad1','homeRoad2','royalGarden1','royalGarden2','royalGarden3','brightPath1','brightPath2','brightPath3','seaStreams1','seaStreams2','lilyMeadow1','lilyMeadow2','lilyMeadow3','anathothField1','anathothField2','anathothField3','zionRoad1','zionRoad2','tigrisRiver1','tigrisRiver2','hopeValley1','hopeValley2','hopeValley3']);
// c: [chapter caption, slot it belongs to]; e: [chapter, slot, sprite, u, v, width]
const stepsOf=(k,n,t,b)=>span(k,n).map(i=>[k+i,t+', step '+i,i==n?b+', finishes the tile':b]);
{
// Pieces first drawn in batch 4.
const ALL=S;
(()=>{
// Same routine and palette as CodeSpriteArt.swift. All numbers are canvas pixels on a 256 x 384 canvas, ground point (128, 300).
const E={wallLeft:'#F4D6AA',wallRight:'#E8C192',wallTop:'#F9E4C0',window:'#9C6E4E',roofLight:'#E39A7E',roofDark:'#C97A60',dome:'#BFA9DA',domeShine:'#D7C9EC',domeShade:'#A690C4',goldDome:'#F0C88C',goldShine:'#F8DFB2',goldShade:'#DDAA6E',leaf:'#A9B47C',leafShade:'#97A26B',bush:'#B3BE88',woodLight:'#C99466',wood:'#C08A5C',woodDark:'#A06A44',woodDeep:'#8A5A38',stone:'#E9D3AA',stoneShade:'#D9BD8E',water:'#B9D3DA',waterShine:'#D5E6EA',sea:'#BFD9DE',foam:'#F5F1E6',cloth:'#F1E6D7',clothShade:'#E2D3BF',clayL:'#EDC3A4',clayR:'#DDA987',clayT:'#F5D5BC'};
const leaf=[E.leaf,E.leafShade,E.bush],wood=[E.wood,E.woodDark,E.woodLight],rock=[E.stone,E.stoneShade,E.wallTop],gold=[E.goldDome,E.goldShade,E.goldShine],clay=[E.roofLight,E.roofDark,E.goldDome],linen=[E.cloth,E.clothShade,E.foam],wall=[E.wallLeft,E.wallRight,E.wallTop],dark=[E.woodDark,E.woodDeep,E.wood],hole=[E.woodDeep,E.woodDark,E.wood],water=[E.water,E.sea,E.waterShine],red=[E.clayL,E.clayR,E.clayT],grape=[E.dome,E.domeShade,E.domeShine];
let G,BB;
// A low coursed stone wall. along: 'u' or 'v'.
function course(x,y,len,t,h,along,n){
  const rows=2,s=len/n;
  for(let r=0;r<rows;r++)for(let i=0;i<n;i++){const o=-len+s+i*2*s,c=(r+i)%3?wall:rock;
    along=='u'?box(x+o,y,r*h/rows,s-.5,t,h/rows-.5,c):box(x,y+o,r*h/rows,t,s-.5,h/rows-.5,c)}
  along=='u'?box(x,y,h,len+1,t+2,6,rock):box(x,y,h,t+2,len+1,6,rock);
}
function miniSheep(x,y){for(const i of[-10,10])for(const j of[-6,6])box(x+i,y+j,3,3,3,12,wood);box(x,y,13,17,12,20,linen);box(x+20,y,22,8,8,14,wood)}
function flatHouse(x,y,z,a,b,h,door=1){
  box(x,y,z,a,b,h,wall);
  if(door)box(x-a*.25,y+b,z,6,1,Math.min(30,h*.6),hole);
  box(x+a*.45,y+b,z+h*.55,4,1,10,hole);box(x+a,y,z+h*.5,1,5,12,hole);
  box(x,y,z+h,a+3,b+3,7,clay);box(x,y,z+h+5,a-2,b-2,2,rock);
}
function town(n){
  flatHouse(-28,-28,0,26,24,82);
  if(n>2)flatHouse(-34,-32,89,15,14,34,0);
  if(n>1)flatHouse(34,-28,0,22,24,60);
  if(n>1)flatHouse(-36,30,0,20,22,54);
  if(n>2){for(let i=0;i<5;i++)box(-8,46-i*8,0,6,4,8+i*8,rock);flatHouse(28,32,0,24,22,42)}
}
const S={
  // --- already in the app ---
  grass(){for(const[u,v,h]of[[-45,5,54],[8,-32,82],[35,22,42]])box(u,v,0,10,10,h,leaf)},
  flowers(){for(const[u,v,h]of[[-45,5,54],[8,-32,82],[35,22,42]]){box(u,v,0,10,10,h,leaf);box(u,v,h,21,21,28,u==8?gold:clay)}},
  reeds(){for(const[u,v,h]of[[-45,5,112],[8,-32,140],[35,22,100]]){box(u,v,0,10,10,h,leaf);box(u,v,h,12,12,46,wood)}},
  pebbles(){box(-20,-18,0,42,40,36,rock);box(-16,46,0,28,28,20,rock);box(46,-6,0,28,32,25,rock)},
  bush(){box(-20,-18,0,42,40,90,leaf);box(-16,46,0,28,28,50,leaf);box(46,-6,0,28,32,63,leaf)},
  tree(){box(0,0,0,16,16,115,wood);box(0,0,98,55,55,70,leaf);box(0,0,168,35,35,47,leaf)},
  animal(){for(const x of[-32,32])for(const y of[-20,20])box(x,y,0,8,8,40,wood);box(0,0,36,51,34,62,linen);box(58,0,64,22,22,42,wood);box(56,23,89,9,7,14,linen)},
  jars(){for(const x of[-37,37]){const h=x<0?98:65;box(x,0,0,31,31,h,clay);box(x,0,h,17,17,16,clay);box(x,0,h+16,22,22,9,[E.roofLight,E.roofDark,E.woodDeep])}},
  lamp(){box(0,0,0,32,32,20,gold);box(0,0,20,12,12,86,wood);box(0,0,106,37,37,28,gold);box(0,0,134,22,22,39,clay);box(0,0,173,12,12,38,gold)},
  banner(){box(-44,0,0,7,7,196,wood);box(7,0,110,46,4,76,clay);box(42,0,110,8,5,76,gold)},
  field(){for(const y of[-42,0,42])box(0,y,0,56,14,38,gold)},
  // --- new: Amos ---
  sheepfold(){
    course(0,-52,62,7,42,'u',5);course(-55,0,44,7,42,'v',4);
    box(4,0,0,48,44,3,gold);
    for(const[x,y]of[[-40,-38],[0,-38],[-40,-2],[0,-2]])box(x,y,0,3,3,62,wood);
    box(-20,-20,62,27,25,6,wood);box(-20,-20,68,25,23,5,gold);
    miniSheep(22,-14);miniSheep(-8,24);
    course(55,0,44,7,42,'v',4);
    course(-40,52,22,7,42,'u',2);course(42,52,20,7,42,'u',2);
    for(const z of[10,24,38])box(2,52,z,20,2,5,wood);for(const x of[-15,19])box(x,52,0,3,3,50,wood);
  },
  sycamoreFig(){
    box(0,0,0,19,18,12,wood);box(0,0,12,14,13,82,wood);box(-26,6,66,9,8,26,wood);box(28,4,62,9,8,30,wood);
    box(0,0,90,64,60,32,leaf);box(-6,-8,122,48,44,28,leaf);box(4,0,150,26,26,18,leaf);
    for(const[x,z]of[[-46,98],[-20,106],[8,95],[36,104]])box(x,61,z,7,3,12,clay);
    for(const[y,z]of[[-34,100],[-4,94],[28,104]])box(65,y,z,3,7,12,clay);
    for(const[x,z]of[[-30,130],[16,128]])box(x,37,z,6,3,11,clay);
  },
  plumbLine(){
    box(0,0,0,74,34,10,rock);
    for(let r=0;r<4;r++)for(let i=0;i<3;i++)box(i*32-32,-18,10+r*24,15.5,10,23.5,(r+i)%3?wall:rock);
    for(const x of[-62,62])box(x,14,10,6,7,150,wood);
    box(0,14,160,74,9,12,wood);
    box(0,14,66,2,2,94,hole);box(0,14,58,7,7,8,wood);box(0,14,34,13,13,24,gold);box(0,14,24,7,7,10,gold);
  },
  fruitBasket(){
    box(0,0,0,42,42,14,wood);box(0,0,14,48,48,14,gold);box(0,0,28,52,52,14,wood);box(0,0,42,56,56,10,gold);
    const f=[clay,gold,grape,leaf];let k=0;
    for(const x of[-34,0,34])for(const y of[-34,0,34])box(x,y,52,15,15,22,f[(k++*3+(x>0?1:0))%4]);
    for(const[x,y,c]of[[-16,-14,1],[20,-12,0],[0,22,2]])box(x,y,74,15,15,20,f[c]);
    box(2,0,94,12,12,16,clay);box(2,0,110,3,3,10,leaf);
  },
  // --- new: Obadiah ---
  cliffFortress(){
    box(-2,-2,0,62,60,44,red);box(-10,-10,44,50,46,58,red);
    box(-44,-14,102,16,40,14,red);box(-10,-14,102,40,38,46,red);box(26,-32,102,16,22,22,red);
    for(const[x,h]of[[-34,30],[-2,34],[24,24]])box(x,37,h==34?52:58,6,1,h,hole);
    for(const[x,h]of[[-44,28],[-20,24]])box(x,58.5,4,7,1,h,hole);
    box(60.5,-26,8,1,7,26,hole);box(41,0,58,1,6,26,hole);box(-22,25,110,5,1,24,hole);
    // fortress on the summit
    const t=(x,y)=>{box(x,y,148,12,12,64,wall);box(x,y,212,15,15,9,clay);for(const i of[-9,9])for(const j of[-9,9])box(x+i,y+j,221,5,5,9,wall)};
    t(-40,-42);t(20,-42);
    box(-10,-14,148,32,28,40,wall);box(-10,-14,188,35,31,7,clay);box(-10,-14,195,16,15,30,wall);box(-10,-14,225,19,18,7,clay);
    t(-40,14);box(-10,14.5,148,7,1,26,hole);t(20,14);
    // ledge, stair and fallen rock at the foot
    box(38,34,44,18,20,26,red);box(38,34,70,12,13,16,red);
    for(let i=0;i<6;i++)box(4+i*9,62,0,5,5,7+i*7.4,rock);
    box(-52,58,0,9,7,14,red);
  },
  redRocks(){box(-20,-18,0,42,40,64,red);box(-26,-22,64,26,24,26,red);box(-16,46,0,28,28,30,red);box(46,-6,0,28,32,44,red)},
  // --- new: Jonah ---
  harbourWater(){
    box(0,2,0,89,34,5,water);box(0,-34,0,89,4,11,rock);
    for(const[x,y,l]of[[-66,-14,12],[-30,14,16],[4,-16,10],[40,20,16],[66,-8,12],[-70,24,9],[8,28,9]])box(x,y,5,l,1.6,.8,[E.foam,E.foam,E.foam]);
  },
  dock(){
    for(const y of[-70,-24,22,68])for(const x of[-17,17])box(x,y,0,4,4,18,dark);
    for(let i=0;i<9;i++)box(0,-76+i*19,18,24,8.6,7,i%2?wood:[E.wood,E.woodDark,E.goldDome]);
    for(const y of[-24,68])box(19,y,25,4,4,22,wood);
    box(-8,-52,25,11,11,17,gold);box(8,-62,25,8,8,24,clay);
  },
  ship(){
    box(0,0,0,56,18,12,dark);box(0,0,12,68,23,14,wood);box(0,0,26,78,26,10,gold);
    box(0,0,36,70,20,1,dark);
    box(-66,0,36,14,24,24,wood);box(-66,0,60,17,26,6,gold);
    box(0,-6,37,4,4,168,wood);
    box(70,0,36,10,14,18,wood);box(80,0,48,5,6,26,gold);
    box(0,0,72,44,3,98,linen);box(0,3.5,108,44,.5,24,clay);
    box(0,0,170,50,5,7,wood);box(0,-6,205,3,3,12,wood);box(12,-6,206,12,2,10,clay);
    for(const x of[-38,-14,10,34])box(x,26.5,26,5,1,6,hole);
  },
  greatFish(){
    box(8,0,0,66,36,3,[E.foam,E.foam,E.foam]);
    box(-54,0,3,12,12,30,grape);box(-60,0,33,9,9,26,grape);box(-62,-18,55,11,14,10,grape);box(-62,18,55,11,14,10,grape);
    box(-20,0,3,26,20,34,grape);box(20,0,3,40,28,48,grape);box(16,0,51,30,20,12,grape);
    box(24,28.5,3,34,.8,14,linen);box(60.5,0,3,.8,27,16,linen);
    box(44,28.6,28,4,.8,9,hole);
    box(2,34,10,14,7,6,grape);
    box(12,0,63,3,3,30,water);box(12,0,93,14,14,7,linen);
  },
  shadePlant(){
    box(0,0,0,40,36,5,leaf);box(0,0,5,9,9,112,wood);
    for(const[x,y]of[[-24,20],[26,-18]]){box(x,y,5,5,5,26,leaf);box(x,y,31,20,18,8,leaf)}
    box(0,0,104,62,20,10,leaf);box(0,0,110,20,62,10,leaf);
    for(const[x,y]of[[-40,14],[38,16],[14,46]])box(x,y,82,8,8,22,gold);
    box(0,0,120,44,44,12,leaf);box(0,0,132,30,12,9,leaf);box(0,0,134,12,30,9,leaf);box(0,0,143,12,12,14,leaf);
  },
  // --- new: Micah ---
  bethlehemTown1(){town(1)},bethlehemTown2(){town(2)},bethlehemTown3(){town(3)},
  vine(){
    for(const x of[-48,0,48])box(x,-24,0,5,5,88,wood);
    box(-26,0,0,8,8,88,wood);
    for(const x of[-48,0,48])box(x,24,0,5,5,88,wood);
    for(const y of[-24,24])box(0,y,88,62,5,7,wood);
    for(const x of[-44,-22,0,22,44])box(x,29,66,7,6,22,grape);
    for(const y of[-14,10])box(58,y,66,6,7,22,grape);
    box(0,0,95,62,36,14,leaf);box(-26,-6,109,26,22,12,leaf);box(28,6,109,24,22,10,leaf);
  },
  figTree(){
    box(-10,0,0,10,10,66,wood);box(14,4,0,8,8,58,wood);
    box(-22,-22,60,34,32,42,leaf);box(28,-16,54,30,32,38,leaf);box(-2,0,96,34,32,34,leaf);box(-8,28,50,38,26,42,leaf);
    for(const[x,z]of[[-34,60],[-10,72],[16,58]])box(x,55,z,6,3,12,grape);
    for(const[y,z]of[[-30,62],[0,70]])box(59,y,z,3,6,12,grape);box(10,33,104,6,3,12,grape);
  },
  // --- new: Nahum ---
  riverChannel(){
    box(-29,0,0,3,95,9,rock);box(0,0,0,26,95,5,water);box(29,0,0,3,95,9,rock);
    for(const[x,y,l]of[[-14,-78,10],[10,-52,14],[-10,-14,9],[13,14,12],[-13,44,14],[8,70,12],[-6,88,7]])box(x,y,5,1.6,l,.8,[E.foam,E.foam,E.foam]);
  },
  riverGate(){
    const cren=(x,z,n,s)=>{for(let i=0;i<n;i++)for(const y of[-16,16])box(x+(i-(n-1)/2)*s,y,z,5,5,11,wall)};
    const tower=x=>{box(x,0,0,21,25,16,rock);box(x,0,16,19,23,132,wall);box(x,23.5,96,4,.8,26,hole);box(x,23.5,44,4,.8,20,hole);box(x,0,148,23,27,11,clay);for(const i of[-15,0,15])for(const y of[-19,19])box(x+i,y,159,5,6,13,wall)};
    const side=x=>{box(x,0,0,9,18,90,wall);box(x,0,90,10,21,8,clay);cren(x,98,1,0)};
    side(-84);tower(-54);
    box(0,0,0,4,20,92,rock);
    for(const c of[-18.5,18.5]){ // raised water gates
      for(const i of[-10,-3.3,3.3,10])box(c+i,8,54,1.6,2,38,wood);
      for(const z of[58,74])box(c,10,z,13,1.5,4,wood);
    }
    box(0,0,92,33,20,30,wall);box(0,20.5,102,26,.8,9,gold);box(0,0,122,34,23,8,clay);cren(0,130,4,17);
    tower(54);side(84);
  }
};
// Flat ground pieces always draw before everything standing on them.
const GROUND=new Set(['harbourWater','riverChannel']);
const HARD=new Set(['sheepfold','cliffFortress','ship','bethlehemTown1','bethlehemTown2','bethlehemTown3','riverGate']);
function drawSprite(g,k){G=g;S[k]()}
for(const k of ["plumbLine","sheepfold","greatFish","shadePlant","ship","bethlehemTown1","bethlehemTown2","bethlehemTown3","riverChannel","riverGate","redRocks","cliffFortress"])ALL[k]=()=>S[k]();
})();
}
{
// Pieces first drawn in batch 5.
const ALL=S;
(()=>{
// Same routine and palette as CodeSpriteArt.swift. All numbers are canvas pixels on a 256 x 384 canvas, ground point (128, 300).
const E={wallLeft:'#F4D6AA',wallRight:'#E8C192',wallTop:'#F9E4C0',window:'#9C6E4E',roofLight:'#E39A7E',roofDark:'#C97A60',dome:'#BFA9DA',domeShine:'#D7C9EC',domeShade:'#A690C4',goldDome:'#F0C88C',goldShine:'#F8DFB2',goldShade:'#DDAA6E',leaf:'#A9B47C',leafShade:'#97A26B',bush:'#B3BE88',woodLight:'#C99466',wood:'#C08A5C',woodDark:'#A06A44',woodDeep:'#8A5A38',stone:'#E9D3AA',stoneShade:'#D9BD8E',water:'#B9D3DA',waterShine:'#D5E6EA',sea:'#BFD9DE',foam:'#F5F1E6',cloth:'#F1E6D7',clothShade:'#E2D3BF',clayL:'#EDC3A4',clayR:'#DDA987',clayT:'#F5D5BC'};
const leaf=[E.leaf,E.leafShade,E.bush],wood=[E.wood,E.woodDark,E.woodLight],rock=[E.stone,E.stoneShade,E.wallTop],gold=[E.goldDome,E.goldShade,E.goldShine],clay=[E.roofLight,E.roofDark,E.goldDome],linen=[E.cloth,E.clothShade,E.foam],wall=[E.wallLeft,E.wallRight,E.wallTop],dark=[E.woodDark,E.woodDeep,E.wood],hole=[E.woodDeep,E.woodDark,E.wood],water=[E.water,E.sea,E.waterShine],red=[E.clayL,E.clayR,E.clayT],grape=[E.dome,E.domeShade,E.domeShine];
let G,BB;
function flatHouse(x,y,z,a,b,h,door=1){
  box(x,y,z,a,b,h,wall);
  if(door)box(x-a*.25,y+b,z,6,1,Math.min(30,h*.6),hole);
  box(x+a*.45,y+b,z+h*.55,4,1,10,hole);box(x+a,y,z+h*.5,1,5,12,hole);
  box(x,y,z+h,a+3,b+3,7,clay);box(x,y,z+h+5,a-2,b-2,2,rock);
}
// Stone faces with a few darker blocks picked out on the two visible sides.
function bricks(x,y,z,a,b,h,rows,n){
  box(x,y,z,a,b,h,wall);const rh=h/rows,su=a/n,sv=b/n;
  for(let r=0;r<rows;r++)for(let i=0;i<n;i++)if((r*2+i)%3==0){
    box(x-a+su+i*2*su,y+b,z+r*rh,su-1,.6,rh-1.5,rock);box(x+a,y-b+sv+i*2*sv,z+r*rh,.6,sv-1,rh-1.5,rock)}
}
// A coursed wall whose top steps down along its length. hs: height in rows for each block.
function rising(x,y,z,t,s,rh,along,hs){
  const n=hs.length;hs.forEach((rows,i)=>{const o=(i-(n-1)/2)*2*s;for(let r=0;r<rows;r++){const c=(r*2+i)%3?wall:rock;
    along=='u'?box(x+o,y,z+r*rh,s-.4,t,rh-.8,c):box(x,y+o,z+r*rh,t,s-.4,rh-.8,c)}});
}
function deer(x,y,z){
  for(const i of[-20,18])for(const j of[-8,8])box(x+i,y+j,z,3,3,36,dark);
  box(x-29,y,z+50,4,5,14,linen);box(x,y,z+34,27,13,26,wood);box(x-2,y+13,z+34,20,.6,8,linen);
  box(x+23,y,z+54,7,7,32,wood);box(x+31,y,z+80,14,8,15,wood);box(x+43,y,z+80,3,6,8,dark);
  for(const j of[-9,9]){box(x+22,y+j*1.2,z+90,3,5,5,wood);box(x+22,y+j*.7,z+95,2,2,36,dark);box(x+30,y+j*.7,z+108,7,2,4,dark);box(x+36,y+j*.7,z+112,2,2,12,dark);box(x+16,y+j*.7,z+119,6,2,4,dark);box(x+11,y+j*.7,z+123,2,2,9,dark)}
}
function horse(c,m){
  for(const i of[-36,34])for(const j of[-14,14]){box(i,j,0,7,7,10,dark);box(i,j,10,6,6,44,c)}
  box(-55,0,34,6,7,52,m);box(0,0,52,50,23,44,c);
  box(40,0,84,15,13,52,c);box(26,0,92,5,7,56,m);box(62,0,118,25,13,26,c);box(83,0,116,7,12,18,m);
  for(const j of[-8,8])box(42,j,142,4,4,13,c);box(64,13.5,130,3,.6,6,hole);
}
// A villager. up: arms raised in song.
function person(x,y,s,robe,sash,hair,up){
  const b=(i,j,z,a,c,h,f)=>box(x+i*s,y+j*s,z*s,a*s,c*s,h*s,f);
  up?(b(-15,0,46,3.5,3.5,26,robe),b(-15,0,72,3.5,3.5,6,red)):b(-13,0,20,3.5,5,28,robe);
  b(0,0,0,12,10,30,robe);b(0,0,30,10,8.5,5,sash);b(0,0,35,10,8.5,17,robe);
  b(0,0,52,7.5,7.5,15,red);b(-1,-1,67,8.5,8.5,6,hair);b(-7,-2,54,2,7,14,hair);
  if(up)b(3,7.6,55,2.4,.4,5,hole);
  up?(b(15,0,46,3.5,3.5,26,robe),b(15,0,72,3.5,3.5,6,red)):b(13,0,20,3.5,5,28,robe);
}
function sack(x,y,z){box(x,y,z,12,11,22,linen);box(x,y,z+22,6,6,4,wood);box(x,y,z+26,8,8,5,linen)}
function store(n){
  box(0,0,0,63,47,8,rock);box(0,-40,8,60,5,86,[E.woodDark,E.woodDark,E.wood]);bricks(-56,-4,8,5,40,86,4,3);
  if(n>1){for(const x of[-36,-10])sack(x,-14,8);box(26,-14,8,18,14,40,gold)}
  if(n>2){for(const x of[-36,-10,16])sack(x,-14,39);sack(16,-14,8)}
  if(n>1){for(const x of[-38,-12])sack(x,16,8)}
  if(n>2){sack(14,16,8);sack(-25,14,39);box(38,16,8,11,11,34,clay);box(38,16,42,7,7,6,clay)}
  bricks(57,0,8,5,45,86,4,4);
  for(const x of[-56,0])box(x,40,8,6,5,86,wall);
  box(0,40,82,62,6,12,wood);
  for(let i=0;i<6;i++)box(i*22-55,47,86,4,4,6,dark);
  box(0,0,94,68,53,9,clay);box(0,0,103,63,48,3,rock);
  for(const[x,y,a,b]of[[0,-48,68,4],[-64,0,4,45]])box(x,y,103,a,b,10,wall);
  if(n>2){box(-14,-6,106,30,22,7,gold);box(-14,-6,113,18,13,7,gold)}
  for(const[x,y,a,b]of[[64,0,4,45],[0,49,68,4]])box(x,y,103,a,b,10,wall);
}
function smallHouse(x,y,h,a=15){box(x,y,0,a,a,h,wall);box(x-4,y+a,0,4,.8,17,hole);box(x+a,y,h*.5,.8,4,9,hole);if(h>40)box(x+5,y+a,h*.6,3,.8,8,hole);box(x,y,h,a+2,a+2,5,clay);box(x,y,h+4,a-1,a-1,2,rock)}
function openCity(n){
  const L=[[-42,-42,58,2],[0,-42,44,3],[42,-42,34,2],[-42,0,40,1],[0,0,76,1],[42,0,30,2],[-42,42,30,3],[0,42,26,2],[42,42,22,3]].filter(q=>q[3]<=n).sort((a,b)=>a[0]+a[1]-b[0]-b[1]);
  for(const[x,y,h]of L){smallHouse(x,y,h,x||y?14:17);
    if(!x&&!y&&n>2){box(0,0,h+6,13,13,9,gold);box(0,0,h+15,10,10,8,gold);box(0,0,h+23,5,5,6,gold);box(0,0,h+29,1.5,1.5,12,wood)}}
}
const S={
  // --- already in the app ---
  grass(){for(const[u,v,h]of[[-45,5,54],[8,-32,82],[35,22,42]])box(u,v,0,10,10,h,leaf)},
  flowers(){for(const[u,v,h]of[[-45,5,54],[8,-32,82],[35,22,42]]){box(u,v,0,10,10,h,leaf);box(u,v,h,21,21,28,u==8?gold:clay)}},
  reeds(){for(const[u,v,h]of[[-45,5,112],[8,-32,140],[35,22,100]]){box(u,v,0,10,10,h,leaf);box(u,v,h,12,12,46,wood)}},
  pebbles(){box(-20,-18,0,42,40,36,rock);box(-16,46,0,28,28,20,rock);box(46,-6,0,28,32,25,rock)},
  bush(){box(-20,-18,0,42,40,90,leaf);box(-16,46,0,28,28,50,leaf);box(46,-6,0,28,32,63,leaf)},
  tree(){box(0,0,0,16,16,115,wood);box(0,0,98,55,55,70,leaf);box(0,0,168,35,35,47,leaf)},
  animal(){for(const x of[-32,32])for(const y of[-20,20])box(x,y,0,8,8,40,wood);box(0,0,36,51,34,62,linen);box(58,0,64,22,22,42,wood);box(56,23,89,9,7,14,linen)},
  jars(){for(const x of[-37,37]){const h=x<0?98:65;box(x,0,0,31,31,h,clay);box(x,0,h,17,17,16,clay);box(x,0,h+16,22,22,9,[E.roofLight,E.roofDark,E.woodDeep])}},
  lamp(){box(0,0,0,32,32,20,gold);box(0,0,20,12,12,86,wood);box(0,0,106,37,37,28,gold);box(0,0,134,22,22,39,clay);box(0,0,173,12,12,38,gold)},
  banner(){box(-44,0,0,7,7,196,wood);box(7,0,110,46,4,76,clay);box(42,0,110,8,5,76,gold)},
  field(){for(const y of[-42,0,42])box(0,y,0,56,14,38,gold)},
  harp(){box(0,0,0,81,21,27,wood);box(-70,0,27,9,10,171,gold);for(let i=0;i<8;i++){const x=i*18-52,h=156-i*15;box(x,0,27,2,2,h,linen);box(x,0,27+h,12,9,18,gold)}box(74,0,27,9,10,52,wood)},
  water(){box(0,0,0,63,49,14,water);box(-14,8,14,29,5,4,[E.water,E.sea,E.foam])},
  figTree(){
    box(-10,0,0,10,10,66,wood);box(14,4,0,8,8,58,wood);
    box(-22,-22,60,34,32,42,leaf);box(28,-16,54,30,32,38,leaf);box(-2,0,96,34,32,34,leaf);box(-8,28,50,38,26,42,leaf);
    for(const[x,z]of[[-34,60],[-10,72],[16,58]])box(x,55,z,6,3,12,grape);
    for(const[y,z]of[[-30,62],[0,70]])box(59,y,z,3,6,12,grape);box(10,33,104,6,3,12,grape);
  },
  // --- new: Habakkuk ---
  watchtower1(){
    box(0,0,0,50,50,18,rock);bricks(0,0,18,38,38,64,3,3);
    for(const[x,y]of[[-28,-28],[0,-28],[28,-28],[-28,0]])box(x,y,82,9.5,9.5,20,(x+y)%3?wall:rock);
    box(-12,38,18,9,1,34,hole);
    for(const x of[-46,46])box(x,46,0,3,3,128,wood);box(46,-46,0,3,3,128,wood);
    box(0,46,86,50,6,4,wood);box(46,0,86,6,50,4,wood);
    box(22,60,0,11,8,14,rock);box(24,46,90,9,6,12,rock);
  },
  watchtower(){
    box(0,0,0,50,50,18,rock);bricks(0,0,18,38,38,64,3,3);bricks(0,0,82,33,33,88,4,3);
    box(-12,38,18,9,1,34,hole);box(33,0,118,1,5,22,hole);
    for(const x of[8,28])box(x,43,18,2,2,152,wood);for(let i=0;i<9;i++)box(18,43,28+i*16,10,2,3,wood);
    for(const i of[-24,0,24]){box(i,36,158,4,6,12,dark);box(36,i,158,6,4,12,dark)}
    box(0,0,170,47,47,9,wood);
    for(const[x,y,a,b]of[[0,-43,47,4],[-43,0,4,39]])box(x,y,179,a,b,18,wall);
    for(const[x,y]of[[-38,-38],[38,-38],[-38,38]])box(x,y,179,4,4,62,wood);
    box(0,0,179,9,9,14,gold);box(0,0,193,7,7,12,clay);box(0,0,205,4,4,10,gold);
    for(const[x,y,a,b]of[[43,0,4,39],[0,43,47,4]])box(x,y,179,a,b,18,wall);box(38,38,179,4,4,62,wood);
    box(0,0,241,50,50,7,clay);box(0,0,248,36,36,8,clay);box(0,0,256,20,20,8,clay);
  },
  tabletStand(){
    box(0,0,0,66,26,10,wood);
    for(const x of[-58,0,58])box(x,-8,10,5,5,92,wood);box(0,-8,84,66,4,8,wood);
    for(const x of[-30,30]){box(x,6,20,25,6,82,rock);box(x,6,102,18,6,9,rock);box(x,6,111,10,6,5,rock);
      for(let r=0;r<5;r++)box(x-(r%2?4:0),12.2,34+r*14,r%2?13:17,.6,4,wood)}
    box(0,10,10,66,8,10,wood);
  },
  deerHeights(){
    box(0,0,0,62,58,34,rock);box(-10,-8,34,48,46,32,rock);box(-12,-12,66,42,32,26,rock);
    box(36,34,34,20,18,18,rock);box(-42,48,34,14,8,12,rock);box(48,-34,34,11,16,22,rock);
    for(const[x,y,z,h]of[[-44,56,46,14],[-34,52,34,18],[50,40,52,18],[44,28,52,24]])box(x,y,z,4,4,h,leaf);
    deer(-14,-12,92);
  },
  // --- new: Zephaniah ---
  townSquare(){
    box(0,0,0,63,63,4,[E.stoneShade,E.stoneShade,E.stone]);
    for(let i=0;i<6;i++)for(let j=0;j<6;j++)box(i*20-50,j*20-50,4,9.3,9.3,.6,(i+j)%2?rock:wall);
    for(const[a,c]of[[24,gold],[20,rock],[11,clay],[8,rock]])box(0,0,4.6,a,a,.5,c);
  },
  squareHouses(){
    flatHouse(-40,-40,0,24,24,96);flatHouse(-44,-44,103,14,14,30,0);
    flatHouse(8,-44,0,20,19,66);flatHouse(-44,8,0,19,20,58);
    flatHouse(45,-43,0,16,17,80);flatHouse(-43,45,0,17,16,74);
    for(const x of[-2,18])box(x,-15,0,2,2,34,wood);box(8,-17,34,18,10,4,clay);
    for(const y of[-2,18])box(-15,y,0,2,2,30,wood);box(-17,8,30,10,18,4,gold);
    for(let i=0;i<7;i++){const t=i/6,d=Math.sin(t*Math.PI)*16;box(-29+i*10,-24,74-d,3.5,1,10,[clay,gold,linen][i%3])}
  },
  singers1(){person(-34,-14,1.5,linen,clay,dark,0);person(30,-24,1.6,clay,gold,wood,0);person(4,34,1.5,grape,linen,dark,0)},
  singers2(){person(-46,-30,1.45,grape,gold,dark,1);person(24,-48,1.5,linen,clay,wood,1);person(-14,22,1.5,clay,linen,dark,1);person(50,10,1.4,gold,wood,wood,1)},
  // --- new: Haggai ---
  templeWall1(){
    box(0,0,0,68,56,14,rock);
    rising(0,-44,14,8,11,17,'u',[3,3,2,2,1]);rising(-54,8,14,8,11,17,'v',[2,2,1,1]);
    box(18,8,14,12,10,12,rock);box(-14,14,14,12,10,12,wall);
  },
  templeWall2(){
    box(0,0,0,68,56,14,rock);
    rising(0,-44,14,8,11,17,'u',[9,9,8,7,6]);rising(-54,8,14,8,11,17,'v',[8,8,7,6]);
    box(-24,-34,14,7,7,132,gold);box(-24,-34,146,10,10,8,gold);box(16,-34,14,7,7,100,gold);box(16,-34,114,10,10,8,gold);
    for(const x of[-14,24,60])box(x,-22,14,2.5,2.5,112,wood);
    for(const z of[58,102])box(24,-26,z,42,8,4,wood);
    box(44,-26,106,9,6,12,rock);box(8,-26,62,8,6,11,rock);
    for(const x of[34,48])box(x,-14,14,2,2,92,wood);for(let i=0;i<6;i++)box(41,-14,24+i*14,7,2,3,wood);
    rising(50,16,14,8,11,17,'v',[2,2,3]);rising(-40,48,14,8,11,17,'u',[4,3]);rising(38,48,14,8,11,17,'u',[3,2]);
  },
  cutStones(){
    for(const y of[-26,26])for(const x of[-42,0,42])box(x,y,0,20,24,30,(x+y)%4?wall:rock);
    for(const y of[-22,22])for(const x of[-22,20])box(x,y,30,20,21,30,(x+y)%4?rock:wall);
    box(-4,-4,60,21,22,30,wall);
  },
  timber(){
    for(const x of[-56,56])box(x,0,0,5,40,8,dark);
    const log=(y,z)=>{box(0,y,z,80,10,19,wood);box(80.5,y,z+4,.6,6,11,gold)};
    for(const y of[-24,0,24])log(y,8);for(const y of[-12,12])log(y,28);log(0,48);
  },
  hoist(){
    box(0,0,0,64,46,8,wood);
    for(const[x,y]of[[-50,-34],[-50,34]])box(x,y,8,6,6,150,wood);
    box(-50,0,8,6,34,8,wood);box(-50,0,150,8,44,12,wood);
    box(-50,0,60,9,42,10,dark);box(-50,46,54,4,4,22,wood);box(-50,46,54,14,3,5,wood);
    box(6,0,162,72,7,12,wood);
    box(-36,0,70,1.5,1.5,92,linen);box(60,0,88,1.8,1.8,74,linen);
    box(60,0,46,22,19,30,rock);box(60,0,76,23.5,3,3,linen);box(60,0,46,3,19.6,33,linen);box(60,0,79,4,4,9,gold);
  },
  // --- new: Zechariah ---
  lampstand(){
    box(0,0,0,48,40,12,gold);box(0,0,12,34,28,10,gold);box(0,0,22,20,17,10,gold);
    box(0,0,32,7,7,150,gold);
    for(const k of[1,2,3]){const r=k*28,z=134-k*26;box(0,0,z,r+5,5,9,gold);for(const s of[-1,1])box(s*r,0,z,5,5,176-z,gold)}
    for(const z of[60,86,112])box(0,0,z-2,11,10,13,gold);
    for(let i=-3;i<=3;i++){const x=i*28,z=i?176:182;box(x,0,z,12,11,9,gold);box(x,0,z+9,6,6,14,clay);box(x,0,z+23,3.5,3.5,10,gold)}
  },
  oliveTree(){
    box(0,0,0,22,20,12,wood);box(-7,3,12,13,12,40,wood);box(9,-3,12,10,10,56,wood);
    box(-24,8,46,14,10,26,wood);box(24,-6,56,13,10,20,wood);
    box(26,-26,78,36,32,40,leaf);box(-28,-20,86,36,34,48,leaf);box(0,-10,124,38,34,34,leaf);
    box(26,24,68,34,32,38,leaf);box(-26,30,66,34,30,44,leaf);box(0,14,108,30,28,24,leaf);
    for(const[x,z]of[[-48,82],[-30,74],[-12,90]])box(x,61,z,4.5,2,9,hole);
    for(const[x,z]of[[8,78],[26,90],[46,76]])box(x,57,z,4.5,2,9,hole);
    for(const[y,z]of[[4,82],[26,92],[42,76]])box(61,y,z,2,4.5,9,hole);
    for(const[x,z]of[[-16,114],[10,118]])box(x,43,z,4.5,2,9,hole);
  },
  redHorse(){horse(clay,hole)},whiteHorse(){horse(linen,gold)},
  openCity1(){openCity(1)},openCity2(){openCity(2)},openCity3(){openCity(3)},
  // --- new: Malachi ---
  storehouse1(){store(1)},storehouse2(){store(2)},storehouse3(){store(3)},
  grainSacks(){sack(-26,-16,0);sack(4,-20,0);sack(32,-14,0);sack(-12,-18,31);sack(18,-16,31);sack(-14,16,0);sack(18,18,0);
    box(-44,30,0,17,17,16,wood);box(-44,30,16,14,14,7,gold);box(-44,30,23,7,7,5,gold)},
  refinersFire(){
    box(0,0,0,56,50,14,rock);box(0,0,14,46,42,54,clay);box(0,0,68,50,46,9,rock);
    box(-4,42,18,21,1,34,hole);box(-4,43,18,17,1,20,[E.roofLight,E.roofLight,E.roofLight]);box(-6,44,18,10,1,15,[E.goldDome,E.goldDome,E.goldDome]);box(-7,45,18,4.5,1,9,[E.goldShine,E.goldShine,E.goldShine]);
    for(const[x,y,h]of[[-28,-24,34],[4,-30,44],[30,-22,32],[-32,6,26]]){box(x,y,77,10,10,h*.6,clay);box(x,y,77+h*.6,6,6,h*.5,gold)}
    box(0,2,77,26,24,10,dark);box(0,2,87,31,29,22,dark);box(0,2,109,26,24,2,[E.foam,E.foam,E.foam]);box(-6,0,111,12,7,.5,[E.waterShine,E.waterShine,E.waterShine]);
    for(const[x,y,h]of[[34,30,26],[-24,34,20]]){box(x,y,77,8,8,h*.6,clay);box(x,y,77+h*.6,5,5,h*.5,gold)}
  },
  sunrise(){
    const s=6,put=(i,z,c)=>box(i*s,-i*s,z,s/2+.3,s/2+.3,s*2,c),glow=[E.goldDome,E.goldDome,E.goldDome],core=[E.goldShine,E.goldShine,E.goldShine],ray=[E.roofLight,E.roofLight,E.roofLight];
    for(let n=0;n<9;n++){const t=Math.PI*(n/8);for(let j=0;j<9;j++){const r=6+j*.4;put(Math.cos(t)*r,34+Math.sin(t)*r*12,n%2?glow:ray)}}
    for(let k=0;k<8;k++)for(let i=-7;i<=7;i++){const d=Math.hypot(i,k);if(d<7.4)put(i,34+k*12,d<5?core:glow)}
    box(-22,22,0,30,34,30,leaf);box(26,-26,0,34,28,38,leaf);box(4,4,0,36,36,20,leaf);
  }
};
// Flat ground pieces always draw before everything standing on them.
const GROUND=new Set(['townSquare']);
for(const k of ["watchtower1","deerHeights","watchtower","templeWall1","templeWall2","cutStones","timber","hoist","storehouse1","storehouse2","storehouse3","refinersFire","sunrise","openCity1","openCity2","openCity3","whiteHorse","singers1","singers2","squareHouses"])ALL[k]=()=>S[k]();
})();
}
// Psalm 1 starter tile
S.bonsaiPool=()=>{rd(0,0,0,66,7,rock);rd(0,0,7.1,56,.3,flat(E.water));for(const[x,y,l]of[[-34,14,6],[34,18,7],[14,38,5],[22,-34,5]])box(x,y,7.6,l,1,.2,pearl)};
S.bonsai=()=>{const pad=(x,y,z,r)=>{rd(x,y,z,r,12,leaf);rd(x,y,z+12,r*.62,7,leaf)};rd(0,0,7,25,6,rock);rd(0,0,13,20,2,lawn);box(0,0,15,8,8,85,wood);box(0,26,58,3.4,18,6,wood);pad(0,48,62,21);pad(0,0,98,38)};
GROUND.add('riverChannel').add('bonsaiPool');
