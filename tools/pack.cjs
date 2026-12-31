// Standalone uncompressed Arma mission PBO writer and round-trip verifier. Node 18+.
const fs = require("node:fs"), path = require("node:path"), crypto = require("node:crypto");
const root = path.join(__dirname, "..");
const version = process.argv[2] || "01";
if (!["01","02","021","022","023","03","04","05","06","061","062","063","064","065","066","067","068","069","0610","0611","0612","0613","0614","0615","0616","07"].includes(version)) throw Error("Use 01, 02, 021, 022, 023, 03, 04, 05, 06, 061, 062, 063, 064, 065, 066, 067, 068, 069, 0610, 0611, 0612, 0613, 0614, 0615, 0616 or 07");
const name = "LIFELINE_" + version + ".Stratis";
const src = path.join(root,name);
function collect(dir) {
  return fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>{
    const f=path.join(dir,e.name);
    if(e.isDirectory()) return collect(f);
    if(!e.isFile() || !/\.(sqf|sqm|ext|hpp|ogg|jpg)$/i.test(f)) return [];
    return [{key:path.relative(src,f).replaceAll("/","\\").toLowerCase(),data:fs.readFileSync(f)}];
  });
}
const files=collect(src).sort((a,b)=>a.key.localeCompare(b.key));
if(["021","022","023","03","04","05","06","061","062","063","064","065","066","067","068","069","0610","0611","0612","0613","0614","0615","0616","07"].includes(version)) {
  const cues=["alert","charge","confirm","pulse"];
  if(["023","03","04","05","06","061","062","063","064","065","066","067","068","069","0610","0611","0612","0613","0614","0615","0616","07"].includes(version)) cues.push("ready");
  if(["05","06","061","062","063","064","065","066","067","068","069","0610","0611","0612","0613","0614","0615","0616","07"].includes(version)) {
    cues.push("beat");
    if(!files.some(f=>f.key==="body.jpg" && f.data.readUInt16BE()===0xffd8)) throw Error("Missing body diagram");
  }
  if(["06","061","062","063","064","065","066","067","068","069","0610","0611","0612","0613","0614","0615","0616","07"].includes(version)) cues.push("nopulse","bp_monitor");
  if(["062","063","064","065","066","067","068","069","0610","0611","0612","0613","0614","0615","0616","07"].includes(version)) cues.push("velcro");
  if(["066","067","068","069","0610","0611","0612","0613","0614","0615","0616","07"].includes(version)) for(const m of ["pulse","oxygen","resp","bp"]) cues.push(m+"_warn",m+"_critical");
  if(version==="07") cues.push("heart","breath","rough");
  for(const cue of cues) {
    const sound=files.find(f=>f.key==="sfx\\"+cue+".ogg");
    if(!sound || sound.data.toString("ascii",0,4)!=="OggS") throw Error("Missing audio: "+cue);
  }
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
