/** Offline contract for docs/itch.css. Recheck the real host markup before release. */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { chromium, webkit } = require('playwright');

const css = fs.readFileSync(path.resolve(__dirname, '../../../../docs/itch.css'), 'utf8');
// Keep just the structure and host defaults the theme depends on. No network or login.
const fixture = `<!doctype html><style>
  body { margin: 0 }
  .game_frame { position: relative; margin: auto }
  .game_frame.maximized { position: fixed; inset: 0; width: 100% !important; height: 100% !important }
  .iframe_placeholder, .columns { display: flex }
  .iframe_placeholder { flex-direction: column }
  .columns { max-width: 960px; margin: auto }
  .screenshot_list img { width: 347px; aspect-ratio: 16/9 }
  iframe { border: 0; width: 100%; height: 100% }
</style><style>${css}</style>
<div id="wrapper"><main class="view_game_page">
  <div class="game_frame game_pending" style="width:960px;height:540px">
    <div class="iframe_placeholder"><button>Run game</button></div>
  </div>
  <div class="columns">
    <div class="left_col">
      <div class="formatted_description">
        <p>Download · Trailer · Help</p><p>Turn sideways</p>
        <h3>Quote</h3><p>Story</p><p id="intro">Ten levels</p>
        <h2>Game controls</h2><p>Jump</p>
      </div>
      <div class="uploads">Downloads</div>
    </div>
    <div class="right_col">
      <div class="screenshot_list">${'<a><img width="347" height="195"></a>'.repeat(4)}</div>
    </div>
  </div>
</main></div>`;

async function check(engine) {
  const browser = await engine.launch(engine === chromium ? {channel: 'chrome'} : {});
  try {
    const page = await browser.newPage({offline: true});
    for (const width of [320, 393, 600, 601, 768, 1000, 1001, 1440]) {
      await page.setViewportSize({width, height: 850});
      await page.setContent(fixture);
      const rect = selector => page.locator(selector).boundingBox();
      const launch = await rect('.game_frame');
      if (width > 1000) {
        assert.equal(launch.width, 960);
        assert.equal(launch.height, 540);
        assert.notEqual(await page.locator('.screenshot_list').evaluate(el => getComputedStyle(el).display), 'grid');
        continue;
      }
      assert.equal(launch.width, width);
      assert(Math.abs(launch.height - width*9/16) < 1);
      const story = await rect('#intro'), controls = await rect('h2');
      const [a,b,c,d] = await Promise.all((await page.locator('img').all()).map(img => img.boundingBox()));
      assert(story.y + story.height <= a.y && d.y + d.height <= controls.y, 'Gallery order');
      assert(a.width > 0 && a.width === b.width && a.y === b.y && a.x + a.width < b.x, 'First row');
      assert(a.x === c.x && b.x === d.x && c.y === d.y && c.y > a.y + a.height, 'Second row');
      assert(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
      await page.locator('.game_frame').evaluate(frame => {
        frame.className = 'game_frame game_loaded';
        frame.innerHTML = '<iframe title="Test"></iframe>';
      });
      assert.deepEqual(await rect('iframe'), launch);
      await page.locator('.game_frame').evaluate(frame => frame.classList.add('maximized'));
      assert.deepEqual(await rect('iframe'), {x: 0, y: 0, width, height: 850});
    }
    console.log('PASS', engine.name(), 'intro → grid → controls, embed and fullscreen, desktop unchanged');
  } finally {
    await browser.close();
  }
}

(async () => {
  for (const engine of [chromium, webkit]) await check(engine);
})().catch(error => { console.error(error); process.exitCode = 1; });
