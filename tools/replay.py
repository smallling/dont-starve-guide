"""Bundle the actual Lua panel and an offline-only browser runtime."""

import base64
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "dist" / "dont-starve-guide-replay.html"
TOOLS = ROOT / "tools"


def lua_controller():
    modules = {
        "widgets": ROOT / "tests" / "widgets.lua",
        "replay": TOOLS / "replay.lua",
        "scenarios": TOOLS / "scenarios.lua",
    }
    shared = ROOT / "src" / "shared" / "scripts"
    for path in sorted((shared / "smallling_guide").glob("*.lua")):
        if path.stem not in ("inventory", "hud", "player"):
            modules[path.relative_to(shared).with_suffix("").as_posix()] = path
    # A closed registry resolves only modules in this checkout. No file loader,
    # network, JavaScript interop, or dynamically evaluated search strings.
    code = ["""
local unpack = table.unpack or unpack
local loaded, package = {}, { preload = {} }
local function require(id)
    if not loaded[id] then loaded[id] = assert(package.preload[id], id)() end
    return loaded[id]
end
"""]
    for name, path in modules.items():
        code.append(f'package.preload["{name}"] = function()')
        code.append(path.read_text(encoding="utf-8"))
        code.append("end")
    code.append('return require("replay").browser()')
    return "\n".join(code)


def render(controller):
    template = (TOOLS / "replay.html").read_text(encoding="utf-8")
    meta = (ROOT / "src/shared/modinfo.lua").read_text(encoding="utf-8")
    version = re.search(r'^version = "([\d.]+)"', meta, re.MULTILINE).group(1)
    icon = base64.b64encode((ROOT / "art/guide.png").read_bytes()).decode("ascii")
    runtime = (TOOLS / "browser/guide-lua.min.js").read_text(encoding="utf-8")
    assert "</script" not in runtime.lower()
    source = json.dumps(controller, ensure_ascii=False).replace("<", "\\u003c")
    return (template.replace("@@VERSION@@", version).replace("@@ICON@@", icon)
            .replace("@@RUNTIME@@", runtime).replace("@@CONTROLLER@@", source))


if __name__ == "__main__":
    bundle = lua_controller()
    subprocess.run(["lua5.1", "tests/replay.lua"], cwd=ROOT, input=bundle, encoding="utf-8", check=True)
    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(render(bundle), encoding="utf-8")
    print(OUT.relative_to(ROOT))
