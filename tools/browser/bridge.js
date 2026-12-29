// Browser-only entry point. The script and every Lua module come from this
// checkout. The search field and simulated inventory are always data arguments.
const lua = require('fengari/src/lua');
const aux = require('fengari/src/lauxlib');
const { to_luastring: encode } = require('fengari/src/fengaricore');
const libraries = {
    _G: require('fengari/src/lbaselib').luaopen_base,
    string: require('fengari/src/lstrlib').luaopen_string,
    table: require('fengari/src/ltablib').luaopen_table,
    math: require('fengari/src/lmathlib').luaopen_math,
};

window.createGuide = function (source) {
    const L = aux.luaL_newstate();
    for (const [name, open] of Object.entries(libraries)) {
        aux.luaL_requiref(L, encode(name), open, 1);
        lua.lua_pop(L, 1);
    }
    for (const name of ['dofile', 'loadfile', 'load']) {
        lua.lua_pushnil(L);
        lua.lua_setglobal(L, encode(name));
    }
    function check(result) {
        if (result !== lua.LUA_OK) {
            const error = lua.lua_tojsstring(L, -1);
            lua.lua_pop(L, 1);
            throw new Error(error || 'Guide failed to load');
        }
    }
    check(aux.luaL_loadstring(L, encode(source)));
    check(lua.lua_pcall(L, 0, 1, 0));
    return function (...args) {
        // Stack slot 1 always holds the Lua controller.
        lua.lua_pushvalue(L, 1);
        for (const value of args) {
            if (Number.isSafeInteger(value)) lua.lua_pushinteger(L, value);
            else lua.lua_pushstring(L, encode(String(value)));
        }
        check(lua.lua_pcall(L, args.length, 1, 0));
        const result = lua.lua_tojsstring(L, -1);
        lua.lua_pop(L, 1);
        return result;
    };
};
