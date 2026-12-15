import {readFileSync, writeFileSync, mkdtempSync, rmSync} from 'node:fs'
import {tmpdir} from 'node:os'
import {join} from 'node:path'
import {execFileSync} from 'node:child_process'
const dir = mkdtempSync(join(tmpdir(),'animefx-'))
try {
  const read = p => readFileSync(p,'utf8')
  const path = join(dir,'run.luau')
  writeFileSync(path,read('tests/mock.luau')+'\nlocal FX = (function()\n'+read('src/AnimeFX.luau')+'\nend)()\n'+read('tests/checks.luau'))
  execFileSync(process.env.LUAU || 'luau',[path],{stdio:'inherit'})
} finally {
  rmSync(dir,{recursive:true,force:true})
}
