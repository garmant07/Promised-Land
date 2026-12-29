const fs=require('fs'),vm=require('vm');const d=process.argv[2];
const src=['art.js','moves.js','engine.js'].map(f=>fs.readFileSync(d+'/'+f,'utf8')).join('\n');
const html=fs.readFileSync(d+'/index.html','utf8');
vm.runInThisContext(src+';globalThis.X={S,E,GROUND:typeof GROUND!="undefined"?GROUND:null,MOVES,moveOf,plan,blocks,moving,still,clamp,out,baseOf,ONE};');
module.exports={X:globalThis.X,scenes:JSON.parse(fs.readFileSync(d+'/scenes.json','utf8'))};
