"""Turn output from the Lua panel into a compact offline walkthrough."""

import base64
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "dist" / "dont-starve-guide-replay.html"


def capture(lines):
    data = {"tabs": [], "runs": {}, "nodes": [], "frames": []}
    node_ids, frame_ids = {}, {}
    frame = None

    def flush():
        if frame is None:
            return
        signature = tuple(frame)
        if signature not in frame_ids:
            frame_ids[signature] = len(data["frames"])
            data["frames"].append(frame)
        batch.append(frame_ids[signature])

    for line in lines:
        event, *args = line.rstrip("\r\n").split("\t")
        if event in ("box", "text"):
            x, y, width, height, color, action, label = args
            geom = [round(float(v), 2) for v in (x, y, width, height)]
            node = (*geom, color, action[6:] if action else "", label)
            if node not in node_ids:
                node_ids[node] = len(data["nodes"])
                data["nodes"].append(node)
            frame.append(node_ids[node])
            continue
        flush()
        frame = None
        if event == "pages":
            data["size"] = int(args[0])
        elif event == "tab":
            data["tabs"].append(args[0])
        elif event == "locale":
            runs = data["runs"][args[0]] = {"folded": []}
        elif event == "edition":
            steps = runs[args[0]] = []
        elif event == "step":
            title, caption, tab = args
            pages = {}
            steps.append({"title": title, "caption": caption, "tab": tab, "pages": pages})
        elif event == "page":
            page = pages[args[0]] = {"cards": [], "index": []}
        elif event == "frame":
            batch = runs["folded"] if args[0] == "folded" else page[args[0]]
            frame = []
        else:
            raise ValueError("Unknown recording event " + event)
    flush()
    return data


def verify(data):
    total = 0
    for lang in ("zh", "en"):
        runs = data["runs"][lang]
        assert len(runs["folded"]) == 1
        for edition in ("ds", "dst"):
            assert len(runs[edition]) == 17
            for step in runs[edition]:
                assert step["tab"] in data["tabs"] and list(step["pages"]) == data["tabs"]
                for page in step["pages"].values():
                    count, size = len(page["cards"]), data["size"]
                    assert count > 0
                    assert len(page["index"]) == ((count + size - 1) // size if count > 1 else 0)
                    for mode in ("cards", "index"):
                        for i, f in enumerate(page[mode]):
                            actions = [data["nodes"][n][5] for n in data["frames"][f]]
                            assert all(actions.count(t) == 1 for t in data["tabs"] + ["fold", "drag"])
                            assert ("index" in actions) == (count > 1)
                            choices = [key for key in actions if key.startswith("choice_")]
                            want = min(size, count - i * size) if mode == "index" else 0
                            assert choices == ["choice_" + str(k + 1) for k in range(want)]
                            total += 1
    return total


def render(data):
    template = (ROOT / "tools/replay.html").read_text(encoding="utf-8")
    meta = (ROOT / "src/shared/modinfo.lua").read_text(encoding="utf-8")
    version = re.search(r'^version = "([\d.]+)"', meta, re.MULTILINE).group(1)
    icon = base64.b64encode((ROOT / "art/guide.png").read_bytes()).decode("ascii")
    script = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    return template.replace("@@VERSION@@", version).replace("@@ICON@@", icon).replace("@@FRAMES@@", script)


if __name__ == "__main__":
    with subprocess.Popen(
        ["lua5.1", "tools/replay.lua"], cwd=ROOT, stdout=subprocess.PIPE, encoding="utf-8"
    ) as recorder:
        try:
            capture_data = capture(recorder.stdout)
        except BaseException:
            recorder.terminate()
            raise
        if recorder.wait() != 0:
            raise SystemExit("Lua recording failed")
    checked = verify(capture_data)
    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(render(capture_data), encoding="utf-8")
    print(f"Replay: {checked} offline cards and indexes passed")
    print(OUT.relative_to(ROOT))
