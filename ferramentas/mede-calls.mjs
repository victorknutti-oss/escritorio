// Mede draw calls de verdade em cada sala 3D. Usado pelo pronto.sh.
// Sai com código 1 se alguma sala não expõe window.__fps ou passa do limite.
import { createRequire } from 'module'
const require = createRequire(import.meta.url)
const { chromium } = require(process.env.PW || 'playwright')

const base = `http://127.0.0.1:${process.env.ESCRITORIO_PORTA || 8770}`
const LIMITE = Number(process.env.LIMITE_CALLS || 150)
const salas = process.env.CENAS ? process.env.CENAS.split(',') : ['/?predio']  // só o Prédio desde 11/12  // CENAS=/?predio mede só o Prédio
let falhou = false

const browser = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] })
try {
  for (const s of salas) {
    const page = await browser.newPage({ viewport: { width: 1440, height: 900 } })
    await page.goto(base + s).catch(() => {})
    await page.waitForTimeout(10000)
    const r = await page.evaluate(() => new Promise(res => {
      let n = 0
      const t = () => {
        const f = window.__fps
        if (f && f.calls > 0) res({ calls: f.calls, tri: f.triangles })
        else if (n++ > 50) res(null)
        else setTimeout(t, 100)
      }
      t()
    }))
    if (!r) { console.log(`XX ${s}: não mediu (a cena não preenche window.__fps)`); falhou = true }
    else if (r.calls > LIMITE) { console.log(`XX ${s}: ${r.calls} draw calls (limite ${LIMITE})`); falhou = true }
    else console.log(`ok ${s}: ${r.calls} draw calls, ${r.tri} triângulos`)
    await page.close()
  }
} finally { await browser.close() }
process.exit(falhou ? 1 : 0)
