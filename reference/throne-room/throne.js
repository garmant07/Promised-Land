// The throne room, after Revelation 4: a throne with a rainbow round it, seven lamps, a sea like glass and 24 seats.
// Drawn on a square 102 units wide. n: how many crowns have been laid down (up to 24).
(()=>{
const green=[E.leaf,E.leafShade,E.bush],glass=[E.water,E.sea,E.waterShine];
function seat(x,y,side){ // side u: its back is against the wall behind it
  box(x,y,7,2.7,2.7,5,linen);
  side=='u'?box(x-2.2,y,12,.7,2.7,7,gold):box(x,y-2.2,12,2.7,.7,7,gold)}
function crown(x,y,z){box(x,y,z,2.7,2.7,1.8,gold);for(const[i,j]of[[-2,-2],[2,-2],[-2,2],[2,2]])box(x+i,y+j,z+1.8,.7,.7,2,shine);box(x,y,z+1.8,.9,.9,1.2,[E.roofLight,E.roofDark,E.roofLight])}
function lamp(x,y){box(x,y,7,2.4,2.4,1.6,gold);box(x,y,8.6,.8,.8,9,gold);box(x,y,17.6,2.2,2.2,1.6,gold);flame(x,y,19,.3)}
function throneRoom(n){
  // Steps and floor
  box(0,0,0,51,51,2.4,rock);box(0,0,2.4,48.5,48.5,2.3,wall);box(0,0,4.7,46,46,2.3,linen);
  // Sea of glass
  box(3,3,7,40,40,.3,flat(E.goldShine));
  for(let i=0;i<7;i++)for(let j=0;j<7;j++)box(3-33.4+i*11.13,3-33.4+j*11.13,7.3,5.2,5.2,.3,flat([E.water,E.waterShine,E.sea][(i*2+j)%3]));
  // Back tower with the golden dome
  box(-39,-39,7,10,10,84,wall);for(let r=0;r<9;r++){box(-39+(r%2?4:-4),-28.9,12+r*8.6,4.6,.4,6.6,rock);box(-28.9,-39+(r%2?-4:4),12+r*8.6,.4,4.6,6.6,rock)}
  box(-39,-39,91,12.4,12.4,3,gold);rd(-39,-39,94,10.5,6,wall);
  [[11.4,3],[11.8,4],[11,4],[9.4,3.6],[7,3],[4,2.4]].reduce((z,[r,h])=>(rd(-39,-39,z,r,h,gold),z+h),100);
  box(-39,-39,120,1.1,1.1,6,gold);star(-39,-39,125,.75,shine);
  // Two back walls: tall windows between columns, stepping down to the open sides
  const steps=[58,58,50,50,42];
  steps.forEach((h,i)=>{const o=-21+i*14.4;
    box(o,-46,7,7.2,3,h,wall);box(o,-42.9,20,3.4,.4,h-27,gold);box(o,-42.4,21.4,2.4,.3,h-29.8,flat(E.waterShine));box(o,-42.1,20+(h-27)/2,2.4,.2,1.2,gold);
    box(o,-46,7+h,7.4,3.8,2.4,gold)});
  steps.forEach((h,i)=>{const o=-21+i*14.4;
    box(-46,o,7,3,7.2,h,wall);box(-42.9,o,20,.4,3.4,h-27,gold);box(-42.4,o,21.4,.3,2.4,h-29.8,flat(E.waterShine));box(-42.1,o,20+(h-27)/2,.2,2.4,1.2,gold);
    box(-46,o,7+h,3.8,7.4,2.4,gold)});
  const post=(x,y,h)=>{box(x,y,7,3.6,3.6,3,rock);rd(x,y,10,2.9,h,linen);box(x,y,10+h,3.6,3.6,2.6,gold);rd(x,y,12.6+h,2.4,3.4,gold)};
  post(46,-45,44);post(-45,46,44);
  // 24 seats, twelve along each wall
  for(let i=0;i<12;i++)seat(-29+i*6.3,-38,'v');for(let i=0;i<12;i++)seat(-38,-29+i*6.3,'u');
  // Throne steps
  const cx=-3,cy=-3;[[23,23],[19,19],[15.4,15.4]].forEach(([a,b],i)=>{box(cx,cy,7.6+i*4,a,b,3.2,i%2?linen:[E.foam,E.cloth,E.foam]);box(cx,cy,10.8+i*4,a+.3,b+.3,.8,gold)});
  const z=19.6;
  // Rainbow, like an emerald
  [[34,E.roofLight],[31.6,E.goldDome],[29.2,E.bush],[26.8,E.leaf],[24.4,E.leafShade],[22,E.water],[19.6,E.dome]].forEach(([r,c],k)=>{const N=64,a=[];for(let i=0;i<=N;i++){const t=Math.PI*i/N;a.push([Math.cos(t)*r,Math.sin(t)*r*1.16])}
    a.sort((p,q)=>p[1]-q[1]||p[0]-q[0]).forEach(([x,h])=>box(cx+x*.6,cy-12.5+k*.1,z+h,.95,.9,2.9,flat(c)))});
  // The throne
  box(cx,cy-1,z,9.4,9,3,gold);box(cx,cy-1,z+3,8.4,8,7,linen);box(cx,cy-9,z+3,9,1.8,31,gold);box(cx,cy-7,z+13,6.6,.4,18,[E.dome,E.domeShade,E.domeShine]);
  box(cx,cy-9,z+34,6,1.8,4,gold);box(cx,cy-9,z+38,3,1.8,3,gold);star(cx,cy-8.6,z+40,.8,shine);
  box(cx,cy,z+10,7.6,7,2,[E.dome,E.domeShade,E.domeShine]);
  for(const x of[-8.6,8.6]){box(cx+x,cy-1,z+3,1.7,8,13,gold);box(cx+x,cy-1,z+16,2.2,8.8,1.8,shine);box(cx+x,cy+7.4,z+17.8,1.4,1.4,2.4,gold)}
  // Purple runner down the front steps and across the floor
  for(let i=0;i<3;i++){const e=[23,19,15.4][i],q=[19,15.4,13][i];box(cx,cy+(e+q)/2+.2,11.6+i*4,5,(e-q)/2,.3,flat(E.dome));box(cx,cy+e+.5,7.6+i*4,5,.3,4.2,[E.domeShade,E.domeShade,E.dome])}
  box(cx,33,7.6,5,12.6,.4,[E.dome,E.domeShade,E.dome]);
  // Crowns laid down, then the lamps in front
  const spots=[[-12,25],[7,25],[25,-10],[25,4],[-21,29],[16,29],[30,-18],[30,12],[-14,34],[9,34],[34,-4],[25,20],[-29,24],[-30,34],[20,37],[36,6],[34,-26],[-22,38],[33,22],[29,31],[3.5,39],[-9.5,39],[38,15],[38,-14]];
  const front=spots.slice(0,n).map(([x,y])=>[x,y,()=>crown(x,y,7.6)]);
  for(const[x,y]of[[-37,44],[-19,44],[13,44],[31,44],[44,18],[44,-2],[44,-22]])front.push([x,y,()=>lamp(x,y)]);
  front.sort((a,b)=>a[0]+a[1]-b[0]-b[1]).forEach(f=>f[2]());
}
for(const n of[0,1,2,3])S['throneRoom'+n]=()=>throneRoom([0,5,12,24][n]);
MOVE_OF.throneRoom='build';
})();
