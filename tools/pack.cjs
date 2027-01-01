// Standalone uncompressed Arma mission PBO writer and round-trip verifier. Node 18+.
const fs = require("node:fs"), path = require("node:path"), crypto = require("node:crypto");
const root = path.join(__dirname, "..");
const version = "07";
const showcase = process.argv[2] === "showcase";
if(process.argv.length > 3 || (!showcase && process.argv[2] && process.argv[2] !== version))
  throw Error("Usage: node tools/pack.cjs [07|showcase]");
const name = showcase ? "LIFELINE_Showcase.Altis" : "LIFELINE_" + version + ".Stratis";
const src = showcase ? require("./showcase.cjs")(root,name) : path.join(root,name);
function collect(dir) {
  return fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>{
    const f=path.join(dir,e.name);
    if(e.isDirectory()) return collect(f);
    if(!e.isFile() || !/\.(sqf|sqm|ext|hpp|ogg|jpg)$/i.test(f)) return [];
    return [{key:path.relative(src,f).replaceAll("/","\\").toLowerCase(),data:fs.readFileSync(f)}];
  });
}
const files=collect(src).sort((a,b)=>a.key.localeCompare(b.key));
const cues=["alert","charge","confirm","pulse","ready","beat","nopulse","bp_monitor_1","velcro","heart","breath","rough"];
if(showcase) cues.push("step_new","step_done");
for(const m of ["pulse","oxygen","resp","bp"]) cues.push(m+"_warn",m+"_critical");
if(!files.some(f=>f.key==="body.jpg" && f.data.readUInt16BE()===0xffd8)) throw Error("Missing body diagram");
for(const cue of cues) {
  const sound=files.find(f=>f.key==="sfx\\"+cue+".ogg");
  if(!sound || sound.data.toString("ascii",0,4)!=="OggS") throw Error("Missing audio: "+cue);
}
if (!files.some(f=>f.key==="mission.sqm")||new Set(files.map(f=>f.key)).size!==files.length) throw Error("Mission paths");
const headers=files.map(({key,data})=>{
  const h=Buffer.alloc(21+Buffer.byteLength(key));
  h.write(key);h.writeUInt32LE(data.length,h.length-4);return h;
});
const body=Buffer.concat([...headers,Buffer.alloc(21),...files.map(f=>f.data)]);
const digest=b=>crypto.createHash("sha1").update(b).digest();
const out=path.join(root,name+".pbo");
fs.writeFileSync(out,Buffer.concat([body,Buffer.alloc(1),digest(body)]));
const b=fs.readFileSync(out), read=[];
let pos=0;
while(b[pos]){
  const end=b.indexOf(0,pos);
  read.push({key:b.toString("utf8",pos,end),size:b.readUInt32LE(end+17)});
  pos=end+21;
}
pos+=21;
for (const {key,size} of read) {
  const f=files.find(t=>t.key===key);
  if(!f || !f.data.equals(b.subarray(pos,pos+size))) throw Error(key);
  pos+=size;
}
if(read.length!==files.length||pos+21!==b.length||b[pos]||!digest(b.subarray(0,pos)).equals(b.subarray(pos+1))) throw Error("Invalid archive");
console.log(name+".pbo",read.length,"files verified,",b.length,"bytes");
