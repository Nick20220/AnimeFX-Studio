// Build portable Roblox XML with only Node's standard library.
import {readFileSync, writeFileSync, mkdirSync} from 'node:fs'
const read = path => readFileSync(path,'utf8').replaceAll('\r\n','\n')
function item(type, name, source, child = '') {
  const body = read(source).replaceAll(']]>', ']]]]><![CDATA[>')
  return `<Item class="${type}" referent="RBX${name}"><Properties><string name="Name">${name}</string><ProtectedString name="Source"><![CDATA[${body}]]></ProtectedString></Properties>${child}</Item>`
}
mkdirSync('dist',{recursive:true})
function build(name, body) {
  writeFileSync('dist/'+name+'.rbxmx', `<roblox version="4"><External>null</External><External>nil</External>${body}</roblox>\n`)
}
const mod = item('ModuleScript','AnimeFX','src/AnimeFX.luau')
build('AnimeFX',mod)
build('AnimeFXStudio',item('Script','AnimeFXStudio','src/Plugin.server.luau',mod))
