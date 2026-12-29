// Optional maintainer command. Normal builds use the checked-in browser bundle.
const fs = require('node:fs');
const esbuild = require('esbuild');
process.chdir(__dirname);
const packages = ['fengari', 'sprintf-js'];
const notice = packages.map(name => {
    const version = require(name + '/package.json').version;
    const copyright = fs.readFileSync('node_modules/' + name + '/LICENSE', 'utf8');
    return name + ' ' + version + '\n\n' + copyright.trim();
}).join('\n\n');
esbuild.build({
    entryPoints: ['bridge.js'],
    bundle: true,
    minify: true,
    platform: 'browser',
    target: 'es2020',
    define: { 'process.env.FENGARICONF': 'false', process: 'undefined' },
    outfile: 'guide-lua.min.js',
    banner: { js: '/*!\n' + notice + '\n*/' },
    plugins: [{
        // The two selected libraries use only lua_assert from lualib. Avoid
        // pulling package loaders, JS interop and OS libraries into the page.
        name: 'minimal-libraries',
        setup(build) {
            build.onLoad({filter: /[/\\]fengari[/\\]src[/\\]lualib\.js$/}, () => ({
                contents: 'exports.lua_assert = function() {}',
            }));
        },
    }],
}).catch(error => { console.error(error); process.exitCode = 1; });
