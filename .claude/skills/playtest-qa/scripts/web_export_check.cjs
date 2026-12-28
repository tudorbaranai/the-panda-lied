/** Check an unpacked, trusted Godot Web export. See ../references/web_export.md. */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const http = require('node:http');
const path = require('node:path');
const { chromium } = require('playwright');
const { PNG } = require('pngjs');

const [folder, profile] = process.argv.slice(2);
assert(folder && (!profile || profile === '--panda'), 'Usage: node web_export_check.cjs EXPORT_DIR [--panda]');
const types = { wasm: 'application/wasm', js: 'application/javascript', html: 'text/html', png: 'image/png' };
const files = new Set(fs.readdirSync(folder, { withFileTypes: true })
  .filter(entry => entry.isFile() && /^index[.][a-z0-9.-]+$/.test(entry.name)).map(entry => entry.name));
for (const name of ['index.html', 'index.wasm', 'index.pck', 'index.js']) assert(files.has(name), 'Missing ' + name);
const server = http.createServer((req, res) => {
  const name = req.url === '/' ? 'index.html' : req.url.slice(1).split('?')[0];
  if (!files.has(name)) return res.writeHead(404).end();
  res.setHeader('Content-Type', types[name.split('.').pop()] || 'application/octet-stream');
  fs.createReadStream(path.join(folder, name)).on('error', () => res.destroy()).pipe(res);
});

function rgb(img, x, y) {
  const index = 4 * (Math.round(y) * img.width + Math.round(x));
  return img.data.subarray(index, index + 3);
}

// Bright title artwork reaches all four sides. Gameplay can have intentional margins.
function checkTitle(img) {
  const { width: w, height: h } = img;
  for (const [side, x, y, dx, dy] of [
    ['left', 0, h/2, 1, 0], ['right', w-1, h/2, -1, 0],
    ['top', w/2, 0, 0, 1], ['bottom', w/2, h-1, 0, -1],
  ]) {
    let bar = 0;
    while (bar < Math.min(w, h) && Math.max(...rgb(img, x+dx*bar, y+dy*bar)) < 12) bar++;
    assert(bar <= 1, w + 'x' + h + ' title has a ' + bar + 'px dark strip at ' + side);
  }
}

// Locate the white arrow and its ink outline, independent of the scrolling level art.
function checkPad(img) {
  const { width: w, height: h } = img;
  const scale = h / 270;
  for (const [label, x, y] of [['left', 39*scale, h-39*scale],
    ['right', 123*scale, h-39*scale], ['jump', w-43*scale, h-37.5*scale]]) {
    let white = 0, ink = 0;
    const radius = Math.ceil(14*scale);
    for (let a = -radius; a <= radius; a++) {
      for (let b = -radius; b <= radius; b++) {
        const [r, g, blue] = rgb(img, x+a, y+b);
        if (Math.min(r, g, blue) > 246) white++;
        if (Math.abs(r-62) + Math.abs(g-65) + Math.abs(blue-85) < 14) ink++;
      }
    }
    assert(white > 35*scale*scale && ink > 18*scale*scale,
      w + 'x' + h + ' missing ' + label + ' control near its expected corner');
  }
}

// The mobile profile is back at 843 × 390 here. The arrowhead moves
// from the outer corner to the inside while its wooden background stays put.
async function checkFullscreen(page) {
  for (const entering of [true, false]) {
    await page.touchscreen.tap(805, 38);
    await page.waitForFunction(on => Boolean(document.fullscreenElement) === on, entering, { timeout: 5000 });
    await page.waitForTimeout(450);
    const img = PNG.sync.read(await page.screenshot({ scale: 'css' }));
    const [red, green, blue] = rgb(img, 805, 38);
    assert(red > green && green > blue && green < 165, 'Fullscreen wood changed color');
    let whites = 0;
    for (let x = 792; x <= 795; x++) {
      for (let y = 20; y <= 22; y++) if (Math.min(...rgb(img, x, y)) > 222) whites++;
    }
    assert(entering ? whites < 4 : whites > 8, 'Wrong fullscreen arrow direction');
  }
  console.log('PASS fullscreen on and off, brown background and arrow reversal');
}

// Read rendered pixels. Godot can report hidden keyboard focus while the
// Web build still paints the button gold. Test touch and keys in one tab.
async function checkTouchMenus(page) {
  async function plank(y, expected) {
    await page.waitForTimeout(250);
    const img = PNG.sync.read(await page.screenshot({ scale: 'css' }));
    const color = rgb(img, 146, y);
    assert(expected.every((v, i) => Math.abs(v - color[i]) < 4),
      'Unexpected menu plank at y=' + y + ': ' + [...color]);
  }
  const wood = [203,129,94];
  await plank(174, wood);
  await page.keyboard.press('ArrowDown');
  await plank(209, [244,180,27]);
  const cdp = await page.context().newCDPSession(page);
  try {
    await cdp.send('Input.dispatchTouchEvent', {type:'touchStart', touchPoints:[{x:201,y:210,id:1}]});
    await plank(209, wood.map(v => v * 0.9));
    await cdp.send('Input.dispatchTouchEvent', {type:'touchCancel', touchPoints:[]});
    await plank(209, wood);
  } finally {
    await cdp.detach();
  }
  await page.touchscreen.tap(216,291); // Exit game
  await page.waitForTimeout(950);
  await plank(174, wood);
  await checkFullscreen(page);
  await page.touchscreen.tap(201,172); // Play Again
  await plank(209, wood);
  console.log('PASS touch and keyboard focus, pressed wood, cancel and fullscreen on replay');
}

// A two-finger contact on the actual canvas with a simulated camera cutout.
// In this profile tap below both visible planks to test near misses.
async function checkHeldPad(page) {
  const inset = await page.addStyleTag({ content:
    'div[style*="safe-area-inset"] {inset: 0 36px 18px 44px !important;}' });
  await page.waitForTimeout(550);
  const cdp = await page.context().newCDPSession(page);
  try {
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart',
      touchPoints: [{x: 279, y: 365, id: 1}, {x: 797, y: 365, id: 2}] });
    await page.waitForTimeout(130);
    const img = PNG.sync.read(await page.screenshot({ scale: 'css' }));
    for (const [x, y] of [[98,316], [222,316], [745,318]]) {
      assert(Math.min(...rgb(img,x,y)) > 225, 'Missing white control at ' + [x,y]);
    }
    for (const [x, y] of [[246,337], [709,308]]) {
      const [r,g,b] = rgb(img,x,y);
      assert(r > g && g > b && g < 125, 'Expected dark brown held wood at ' + [x,y]);
    }
    console.log('PASS cutout, two simultaneous contacts and dark brown feedback');
  } finally {
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchCancel', touchPoints: [] });
    await cdp.detach();
    await inset.evaluate(el => el.remove());
  }
}

// A disposable desktop profile exercises a real checkpoint write. Reopen the
// same origin in a new tab so an in-memory balance cannot satisfy this test.
async function checkHearts(page, url) {
  async function expectHearts(tab, count) {
    const img = PNG.sync.read(await tab.screenshot({ scale: 'css' }));
    const filled = [784, 826, 867].map(x => {
      const [r, g, b] = rgb(img, x, 26);
      return r > 165 && g < 150 && b < 100;
    });
    assert.deepEqual(filled, [true, true, count === 3], 'Expected ' + count + ' hearts, saw ' + filled);
  }
  const ctx = page.context();
  await page.keyboard.press('Enter');
  await page.waitForTimeout(1200);
  await expectHearts(page, 3);
  // Run into the first step, jump up, then walk into the water once.
  await page.keyboard.down('ArrowRight');
  await page.waitForTimeout(2050);
  await page.keyboard.down('Space');
  await page.waitForTimeout(465);
  await page.keyboard.up('Space');
  await page.waitForTimeout(1280);
  await page.keyboard.up('ArrowRight');
  await page.waitForTimeout(3500);
  await expectHearts(page, 2);
  await page.close();
  const reopened = await ctx.newPage();
  await reopened.goto(url);
  await waitForTitle(reopened);
  await reopened.keyboard.press('Enter');
  await reopened.waitForTimeout(1200);
  await expectHearts(reopened, 2);
  console.log('PASS checkpoint 3 → 2 → reopen → 2');
}

async function waitForTitle(page) {
  await page.waitForFunction(() => {
    const status = document.querySelector('#status');
    return document.querySelector('#canvas') && (!status || !status.clientHeight || getComputedStyle(status).visibility === 'hidden');
  });
  await page.waitForTimeout(950);
}

async function check(browser, url, touch) {
  const dpr = touch ? 2.625 : 1;
  const initial = touch ? [843, 390] : [900, 506];
  const ctx = await browser.newContext({
    viewport: { width: initial[0], height: initial[1] }, deviceScaleFactor: dpr,
    hasTouch: touch, isMobile: touch, serviceWorkers: 'block',
    ...(touch && { userAgent: 'Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 Chrome/130.0.0.0 Mobile Safari/537.36' }),
  });
  await ctx.route('**/*', route => route.request().url().startsWith(url) ? route.continue() : route.abort());
  const errors = [];
  ctx.on('page', tab => tab.on('pageerror', error => errors.push(error.message)));
  const page = await ctx.newPage();
  try {
    await page.goto(url);
    await waitForTitle(page);
    async function frame([width, height], validate) {
      await page.setViewportSize({ width, height });
      const until = Date.now() + 6000;
      // Wait for a rendered game frame, including after a resize or scene transition.
      for (;;) {
        await page.waitForTimeout(200);
        const size = await page.locator('#canvas').evaluate(c => [c.width, c.height]);
        const img = PNG.sync.read(await page.screenshot({ scale: 'css' }));
        try {
          assert(Math.abs(size[0] - width*dpr) <= 1 && Math.abs(size[1] - height*dpr) <= 1,
            'Canvas ' + size.join('x') + ' does not match ' + width + 'x' + height + ' @' + dpr);
          validate(img);
          break;
        } catch (error) {
          if (Date.now() >= until) throw error;
        }
      }
      console.log('PASS', validate.name, width, height, '@', dpr);
    }
    await frame(initial, checkTitle);
    if (touch) {
      await frame([843, 321], checkTitle);
      await frame(initial, checkTitle);
      if (profile === '--panda') {
        await checkTouchMenus(page);
        await checkFullscreen(page);
        await page.touchscreen.tap(205, 174);
        await frame(initial, checkPad);
        await frame([843, 321], checkPad);
        await frame(initial, checkPad);
        await checkHeldPad(page);
      }
    } else if (profile === '--panda') {
      await checkHearts(page, url);
    }
    assert.deepEqual(errors, [], 'Browser errors: ' + errors.join(', '));
  } finally {
    await ctx.close();
  }
}

async function run() {
  let browser;
  try {
    await new Promise((ok, fail) => server.on('error', fail).listen(0, '127.0.0.1', ok));
    const url = 'http://127.0.0.1:' + server.address().port + '/';
    browser = await chromium.launch({ channel: 'chrome', args: ['--disable-background-networking'] });
    for (const touch of [false, true]) await check(browser, url, touch);
  } finally {
    if (browser) await browser.close();
    server.close();
  }
}
run().catch(error => { console.error(error.message); process.exitCode = 1; });
