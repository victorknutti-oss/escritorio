// Mede draw calls e triângulos em visão geral e foco (após clique na Central)
import { createRequire } from 'module'
const require = createRequire(import.meta.url)
const { chromium } = require(process.env.PW || 'playwright')
const base = `http://127.0.0.1:${process.env.ESCRITORIO_PORTA || 8770}`

const browser = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] })
try {
  const page = await browser.newPage({ viewport: { width: 1440, height: 900 } })
  const erros = []
  page.on('console', m => { if (m.type() === 'error') erros.push(m.text()) })
  page.on('pageerror', e => erros.push('pageerror: ' + e.message))
  await page.goto(base + '/?salas')
  await page.waitForTimeout(25000)

  let info = null
  for (let i = 0; i < 50 && !info; i++) {
    info = await page.evaluate(() => {
      const f = window.__fps
      return f ? { calls: f.calls, triangles: f.triangles, fps: f.fps } : null
    })
    if (!info) await new Promise(r => setTimeout(r, 200))
  }
  console.log('GERAL 1440x900: drawCalls=' + (info ? info.calls : -1) + ' triangulos=' + (info ? info.triangles : -1) + ' fps=' + (info ? info.fps : -1))
  console.log('ERROS CONSOLE GERAL: ' + JSON.stringify(erros.slice(-5)))

  // Foco na Central (clica no centro)
  await page.evaluate(() => {
    const canvas = document.querySelector('canvas')
    const rect = canvas.getBoundingClientRect()
    canvas.dispatchEvent(new PointerEvent('pointerdown', {
      clientX: rect.left + rect.width / 2, clientY: rect.top + rect.height / 2, button: 0,
    }))
  })
  await page.waitForTimeout(12000)

  let f2 = null
  for (let i = 0; i < 50 && !f2; i++) {
    f2 = await page.evaluate(() => {
      const ff = window.__fps
      return ff ? { calls: ff.calls, triangles: ff.triangles, fps: ff.fps } : null
    })
    if (!f2) await new Promise(r => setTimeout(r, 200))
  }
  console.log('FOCO 1440x900: drawCalls=' + (f2 ? f2.calls : -1) + ' triangulos=' + (f2 ? f2.triangles : -1) + ' fps=' + (f2 ? f2.fps : -1))
  await page.close()
} finally {
  await browser.close()
}
