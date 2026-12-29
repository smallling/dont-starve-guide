// Exercise the exact offline runtime shipped in the HTML, without npm installs.
// Native Lua tests cover every page. This check covers the browser binding too.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const html = fs.readFileSync('dist/dont-starve-guide-replay.html', 'utf8');
assert(!html.includes('@@') && !/<script[^>]+src=/i.test(html));
const source = JSON.parse(html.match(/<script id="controller"[^>]*>([\s\S]*?)<\/script>/)[1]);
const runtime = html.match(/<script id="runtime">([\s\S]*?)<\/script>/)[1];
const context = {window: {}, TextEncoder, TextDecoder};
vm.runInNewContext(runtime, context, {
    filename: 'offline-runtime.js', contextCodeGeneration: {strings: false, wasm: false},
});
const run = context.window.createGuide(source);
const steps = run('scenes').split('\n');
const click = (key, value = '') => run('click', key, value);
let checked = 0;
function verify(frame, ...expected) {
    for (const label of expected) {
        assert(frame.includes(label), 'Missing ' + label);
    }
    checked++;
}

assert.equal(steps.length, 21);
for (const edition of ['ds', 'dst']) {
    for (const lang of ['zh', 'en']) {
        for (let scene = 1; scene <= steps.length; scene++) {
            verify(run('new', lang, edition, scene), '\troute\t', '\tsearch\t', '\tgoal\t', '\ttrack\t');
        }
    }
    verify(run('new', 'zh', edition, 1), '斧头', '缺 1');
    verify(run('change', 'twigs', 1), '已齐', '燧石');
    verify(run('change', 'axe', 1), '镐子');
    verify(click('route'), '生存路线', '开局工具', '下洞补给');
    verify(click('search'), edition === 'ds' ? '搜索 · 124' : '搜索 · 213');
    verify(click('submit', '二本'), '搜索 · 1', '炼金引擎');
    verify(click('choice_1'), '追踪', '木板', '石砖');
    verify(click('next'), '查材料来源');
    verify(click('choice_1'), '木板', '木头');
    verify(click('search'), '查材料来源');
    verify(click('track'), '原料 · 炼金引擎', '缺 16', edition === 'ds' ? '缺 6' : '缺 12');
    verify(run('change', 'boards', 2), '缺 8');
    verify(click('ingredient_1'), '随身持有', '木头');
    verify(click('search'), '原料 · 炼金引擎');
    verify(run('language', 'en'), 'Supplies · Alchemy engine', 'Need 8');
    verify(click('fold'), 'Guide F7');
    verify(click('open'), 'Alchemy engine');
    verify(click('track'), 'Search');
    verify(click('submit', '[.*%<script>'), 'No matches');
    verify(click('filter_food', '回血'), 'Pierogi');
    verify(click('filter_all', '过冬'), 'Thermal stone');
    verify(click('submit', '猪皮帽'), 'Football helmet');
    verify(click('choice_1'), 'Pig skin');
    verify(click('track'), 'Football helmet × 1');
    verify(click('plus'), 'Football helmet × 2');
    verify(run('change', 'footballhat', 2), 'Ready · Football helmet');
    verify(click('cancel'), 'Pickaxe');
    verify(run('new', 'zh', edition, 19), '长矛 × 2', '缺 2');
    verify(run('new', 'zh', edition, 21), '探索遗迹');
}
console.log('Browser VM: ' + checked + ' offline navigation and inventory checks passed');
