// Standalone validator for the keywords used by attack-v1.json. No network or eval.
import {readFileSync} from 'node:fs'
const schema = JSON.parse(readFileSync(new URL('../schema/attack-v1.json',import.meta.url)))
export function validate(raw) {
  if (Buffer.byteLength(raw)>32768) throw Error('JSON exceeds 32 KiB')
  const doc=JSON.parse(raw)
  function check(s,v,path) {
    const fail = msg => {throw Error(path+' '+msg)}
    if (s.const!==undefined && s.const!==v) fail('must equal '+s.const)
    if (s.enum && !s.enum.includes(v)) fail('expected '+s.enum.join(', '))
    if (s.type==='array') {
      if (!Array.isArray(v)||v.length<s.minItems||v.length>s.maxItems) fail('expected 1–32 entries')
      v.forEach((x,i)=>check(s.items,x,path+'['+(i+1)+']'))
    } else if (s.type==='object') {
      if (!v || Array.isArray(v) || typeof v!=='object') fail('expected object')
      for (const key of s.required) if(!Object.hasOwn(v,key)) fail('missing '+key)
      for (const [key,x] of Object.entries(v)) {
        if (!Object.hasOwn(s.properties,key)) fail('unknown key '+key)
        check(s.properties[key],x,path+'.'+key)
      }
      if (s.if?.properties.kind.enum.includes(v.kind) && v.anchor!==undefined)
        check(s.then.properties.anchor,v.anchor,path+'.anchor')
    } else if (s.type==='string') {
      if (typeof v!=='string' || (s.pattern && !new RegExp(s.pattern).test(v))) fail('bad string format')
      if (v.length<s.minLength || Buffer.byteLength(v)>s.maxLength) fail('invalid length')
    } else if (s.type==='number'||s.type==='integer') {
      if (!Number.isFinite(v)||v<s.minimum||v>s.maximum||(s.type==='integer'&&!Number.isInteger(v)))
        fail('expected '+s.type+' in '+s.minimum+'..'+s.maximum)
    }
  }
  check(schema,doc,'attack')
  return doc
}
if (process.argv.length<3) {console.error('Usage: node tools/validate.mjs file.json ...');process.exitCode=1}
for (const file of process.argv.slice(2)) {
  try {const d=validate(readFileSync(file,'utf8'));console.log('PASS',file,d.layers.length,'layers')}
  catch(e) {console.error(file,e.message);process.exitCode=1}
}
