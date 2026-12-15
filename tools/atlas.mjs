// Original 4x4 shock-ring flipbook. No dependencies or input media.
import {deflateSync} from 'node:zlib'
import {writeFileSync,mkdirSync} from 'node:fs'
const uint = n => {const b=Buffer.alloc(4);b.writeUInt32BE(n>>>0);return b}
function chunk(tag,data) {
  const buf=Buffer.concat([Buffer.from(tag),data])
  let crc=-1
  for(const b of buf){
    crc^=b
    for(let i=0;i<8;i++) crc=crc&1 ? (crc>>>1)^0xedb88320 : crc>>>1
  }
  return Buffer.concat([uint(data.length),buf,uint(~crc)])
}
const width=512, bytes=Buffer.alloc((width*4+1)*width)
for(let y=0;y<width;y++)for(let x=0;x<width;x++){
  const t=(Math.floor(y/128)*4+Math.floor(x/128))/15
  const u=(x%128-63.5)/64,v=(y%128-63.5)/64
  const r=Math.hypot(u,v),angle=Math.atan2(v,u)
  const d=r-.08-.77*t-.035*Math.cos(6*angle+t*6)
  const hot=Math.exp(-d*d/(.001+.012*(1-t)**2))
  const alpha=(hot+.32*Math.exp(-d*d/.018))*(1-t*t)
  const i=y*(width*4+1)+1+4*x
  bytes.fill(255,i,i+3)
  bytes[i+3]=Math.round(255*Math.min(1,alpha))
}
mkdirSync('assets',{recursive:true})
const header=Buffer.concat([uint(width),uint(width),Buffer.from([8,6,0,0,0])])
writeFileSync('assets/Ripple.png',Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',header),chunk('IDAT',deflateSync(bytes)),chunk('IEND',Buffer.alloc(0))]))
