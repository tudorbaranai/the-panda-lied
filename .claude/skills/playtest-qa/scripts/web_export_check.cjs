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
  if (req.url === '/embed') {
    const src = 'http://127.0.0.1:' + server.address().port + '/';
    res.setHeader('Content-Type', 'text/html');
    return res.end('<input aria-label="Host search"><iframe width="960" height="540" allow="fullscreen; autoplay" src="' + src + '"></iframe>');
  }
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

// Borders alone cannot detect an empty TextureRect or a cropped landscape.
// Check the painting and only those scenery landmarks that fit the current frame.
function checkPainting(img) {
  const scale = Math.min(img.width / 720, img.height / 406);
  const side = (img.width / scale - 720) / 2;
  const bottom = (img.height / scale - 406) / 2;
  const gold = (r,g,b) => r > 216 && g > 155 && b < 102;
  const landmarks = [
    ['first coin', 459, 141, gold],
    ['landing coin', 513, 182, gold],
    ['player', 407, 149, (r,g,b) => r < 142 && g > 150 && b > 90 && g > b+22 && g > r+55],
    ['panda', 331, 265, (r,g,b) => r > 142 && r > g+42 && g > b+28],
    ['Grandpa', 548, 214, (r,g,b) => b > 115 && b > r+23 && r > g+12],
    ['lighthouse lantern', 619, 130, (r,g,b) => r > 216 && g > 170 && g > b+37],
  ];
  if (side >= 75) landmarks.push(
    ['west snow cap', -58, 138, (r,g,b) => b > 195 && g > 185 && r > 170],
    ['east lantern', 778, 310, (r,g,b) => r > 196 && g > 123 && g > b+50],
  );
  if (side >= 300) landmarks.push(
    ['west lodge', -214, 166, (r,g,b) => r > 167 && g > 170 && b > 145],
    ['east lodge', 994, 187, (r,g,b) => r > 167 && g > 170 && b > 145],
  );
  if (bottom >= 60) landmarks.push(
    ['lower snowy ledge', 100, 430, (r,g,b) => b > 145 && b > r+30 && g > 104],
  );
  for (const [name, x, y, matches] of landmarks) {
    const cx = img.width/2 + (x-360)*scale, cy = img.height/2 + (y-203)*scale;
    let count = 0;
    for (let i = -22; i <= 22; i++) {
      for (let j = -22; j <= 22; j++) {
        if (matches(...rgb(img, cx+i*scale, cy+j*scale))) count++;
      }
    }
    assert(count > 18, 'Missing ' + name + ' on ' + img.width + '×' + img.height + ' title');
  }
}

function checkIcons() {
  const html = fs.readFileSync(path.join(folder, 'index.html'), 'utf8');
  for (const name of ['index.icon.png', 'index.apple-touch-icon.png']) {
    assert(files.has(name) && html.includes('href="' + name + '"'), 'Missing icon ' + name);
  }
  const read = file => PNG.sync.read(fs.readFileSync(file));
  const desktop = read(path.resolve(__dirname, '../../../../games/test_game/assets/panda.png'));
  const web = read(path.join(folder, 'index.icon.png'));
  assert.equal(web.width, desktop.width);
  assert.equal(web.height, desktop.height);
  // Godot bleeds RGB into transparent pixels to prevent filtering seams.
  for (let i = 0; i < desktop.data.length; i++) {
    if (i%4 === 3 || desktop.data[i-i%4+3]) assert.equal(web.data[i], desktop.data[i]);
  }
  console.log('PASS Web icon matches the visible pixels of the desktop icon');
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
  // Gameplay has a different policy from the painting. Inspect real output
  // after resizing the same tab, not just the requested Godot viewport.
  for (const [width, height, side, expected] of [[1600,450,true,200], [900,1200,false,220]]) {
    await reopened.setViewportSize({width, height});
    await reopened.waitForTimeout(650);
    const img = PNG.sync.read(await reopened.screenshot({ scale: 'css' }));
    let margin = 0;
    while (margin < (side ? width : height) / 2) {
      const px = side ? rgb(img, margin, height/2) : rgb(img, width/2, margin);
      if (Math.max(...px) > 15) break;
      margin++;
    }
    assert(Math.abs(margin - expected) < 3, width + '×' + height + ' unexpected camera margin ' + margin);
  }
  console.log('PASS actual camera bounds at 32:9 and in a portrait desktop window');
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
    if (profile === '--panda' && touch) {
      // Keep references out of the probe. A single stereo song can be 91 MiB.
      await page.addInitScript(() => {
        const probe = window.songProbe = { prepared: [], starts: [] };
        const create = BaseAudioContext.prototype.createBuffer;
        BaseAudioContext.prototype.createBuffer = function (...args) {
          const buffer = create.apply(this, args);
          if (document.getElementById('status')?.clientHeight) probe.prepared.push(buffer.length);
          return buffer;
        };
        const start = AudioBufferSourceNode.prototype.start;
        AudioBufferSourceNode.prototype.start = function (...args) {
          // Godot restarts a source on ended, so the browser loop flag stays false.
          // Both songs are long. Ignore short menu and gameplay sounds.
          if (this.buffer?.duration > 10) probe.starts.push(this.buffer.length);
          return start.apply(this, args);
        };
      });
    }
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
          if (profile === '--panda' && validate === checkTitle) checkPainting(img);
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
        const menu = await page.evaluate(() => window.songProbe.starts.at(-1));
        assert(menu, 'Expected the title song to start');
        await page.touchscreen.tap(205, 174);
        await frame(initial, checkPad);
        const {prepared, starts} = await page.evaluate(() => window.songProbe);
        const level = starts.at(-1);
        assert(level && level !== menu, 'The map song should start before the controls appear');
        assert(prepared.includes(level), 'The map song should be prepared under the loading screen');
        await frame([843, 321], checkPad);
        await frame(initial, checkPad);
        await checkHeldPad(page);
        await page.waitForTimeout(1000);
        assert.deepEqual(await page.evaluate(() => window.songProbe.starts), starts,
          'Music restarted after the level became playable');
        console.log('PASS music prepared under loading screen, playing by the first controls, no restart');
      }
    } else if (profile === '--panda') {
      await frame([1600, 450], checkTitle);
      await frame([1024, 768], checkTitle);
      await frame(initial, checkTitle);
      await checkHearts(page, url);
    }
    assert.deepEqual(errors, [], 'Browser errors: ' + errors.join(', '));
  } finally {
    await ctx.close();
  }
}

// Use a separate origin so the game must claim keyboard focus itself.
// Never use locator.press() here, it would silently focus the target.
async function checkEmbed(browser, url) {
  const tab = await browser.newPage({ viewport: {width: 1280, height: 720} });
  try {
    const host = url.replace('127.0.0.1', 'localhost') + 'embed';
    await tab.goto(host);
    const game = tab.mainFrame().childFrames()[0];
    assert.equal(game.url(), url, 'Expected a separate game origin');
    await waitForTitle(game);
    await tab.getByRole('textbox').focus();
    await tab.setViewportSize({width: 1300, height: 730});
    await tab.waitForTimeout(300);
    assert(await tab.evaluate(() => document.activeElement.tagName === 'INPUT'), 'Resize stole host focus');
    assert(!(await game.evaluate(() => document.hasFocus())), 'Game must begin without focus');
    await game.getByRole('button', {name:'Enter fullscreen'}).click({timeout:5000});
    async function expectCanvas(full) {
      await game.waitForFunction(on => {
        const canvas = document.querySelector('#canvas');
        return document.hasFocus() && document.activeElement === canvas &&
          document.fullscreenElement === (on ? canvas : null);
      }, full, {timeout: 5000});
      await tab.waitForTimeout(400);
    }
    await expectCanvas(true);
    await tab.keyboard.press('ArrowDown');
    await tab.waitForTimeout(200);
    await tab.keyboard.press('Enter'); // Open Options
    await tab.waitForTimeout(600);
    await tab.keyboard.press('Enter'); // Uncheck fullscreen
    await expectCanvas(false);
    await tab.keyboard.press('Enter'); // Check fullscreen again
    await expectCanvas(true);
    console.log('PASS embedded fullscreen → keyboard Options → exit → re-enter, one click');
  } finally {
    await tab.close();
  }
}

async function run() {
  let browser;
  try {
    await new Promise((ok, fail) => server.on('error', fail).listen(0, '127.0.0.1', ok));
    const url = 'http://127.0.0.1:' + server.address().port + '/';
    browser = await chromium.launch({ channel: 'chrome', args: ['--disable-background-networking'] });
    if (profile === '--panda') {
      checkIcons();
      await checkEmbed(browser, url);
    }
    for (const touch of [false, true]) await check(browser, url, touch);
  } finally {
    if (browser) await browser.close();
    server.close();
  }
}
run().catch(error => { console.error(error.message); process.exitCode = 1; });
