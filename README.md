# 饥荒生存指南 · Don't Starve Guide

**开发预览 0.4.0** · [云端构建与下载](https://github.com/smallling/dont-starve-guide/actions/workflows/check.yml) · [游戏内验证清单](docs/playtest.md) · [发布准备](docs/release.md)

《饥荒》单机版和《饥荒联机版》的中文游戏内指南。按 **F7** 展开任务面板，查看背包里有什么、还缺多少，以及下一步去哪找。每秒刷新一次，也可切换为英文。

## 不开游戏也能试

从 [Check and package](https://github.com/smallling/dont-starve-guide/actions/workflows/check.yml) 最近一次成功运行的 **Artifacts** 下载 `dont-starve-guide-replay.html` 并在浏览器打开。下载 GitHub 构建产物需要登录 GitHub。文件可以断网使用，无需 Steam、游戏本体或本地服务。

![离线演练第 5 步，科学机器还缺 1 个金块和 2 块石头](docs/offline-replay.png)

- **第 5 步「寻找金矿」**  已经备好斧头和镐子，背包有 4 根木头和 2 块石头。指南列出科学机器还缺 1 个金块和 2 块石头，在右上方标出附近金矿石。
- **第 10 步「准备烹饪锅」**  有 1 块石砖和 5 块石头时，还缺 2 块石砖。算上已有原料，再捡 1 块石头就够精炼。
- **第 11 步「用背包配菜」**  先看肉丸的四格用量，再点右上角「目录」，翻到第二组，点选南瓜饼干。

17 个预设场景由同一套 Lua 规则和面板代码生成。可切换单机原版和联机版、中文和英文面板，点击分类和目录，拖动或收起面板。切换场景会重新选择示例任务。浏览器只回放预设数据，不读取游戏。真实客户端的字体、操作和其他模组兼容性仍待验证。

## 下载与安装

在 GitHub 的 **Actions → Check and package** 中打开一次成功运行，登录后从 **Artifacts** 下载对应的 ZIP。也可以在开发环境运行 `make check`，在 `dist/` 取包。

| 游戏 | 安装包 | 解压后应看到的入口 |
| --- | --- | --- |
| 《饥荒》单机版 DS | `dont-starve-guide-ds.zip` | `mods/dont_starve_guide_ds/modinfo.lua` |
| 《饥荒联机版》DST | `dont-starve-guide-dst.zip` | `mods/dont_starve_guide_dst/modinfo.lua` |

1. 在 Steam 库中右键对应游戏，选择 **管理 → 浏览本地文件**。
2. 退出游戏，将对应 ZIP 解压到该游戏的 `mods/` 目录。检查路径与上表一致，避免多套一层文件夹。
3. 启动游戏，在模组菜单启用「饥荒生存指南」。联机版在**客户端模组**里启用，房主和其他玩家无需安装。
4. 在模组配置中选择提示模式、快捷键和语言。如果单机版字体无法显示汉字，可将 Language 切换为 English。

从旧版升级时，退出游戏后替换对应的模组文件夹，避免同时启用多个副本。如果模组没有出现在菜单中，先检查是否装错版本或多解压了一层。可用 [只读检查工具](tools/check_install.py) 对照原始安装包核验文件。在仓库根目录运行以下命令，按实际情况替换版本与路径。

```sh
python3 tools/check_install.py dst "/path/to/game/mods" --archive "/path/to/dont-starve-guide-dst.zip"
```

单机版使用 `ds` 和对应 ZIP。省略 `--archive` 时对照本地 `dist/` 下的安装包。工具不会写入游戏目录，也不会验证游戏能否正常加载。

## 面板怎么用

- **F7** 或点击「指南」展开面板。点击「收起」或再按一次 F7 返回短提示。快捷键可改成 F8 或关闭。
- **拖动标题栏**调整位置。点击分类后，用标题两边的箭头翻页。多页分类可点「目录」快速选择，每屏最多 10 项。点「返回」保留原目标。点「自动」回到随进度变化的任务。拖动位置和选中的页面只在当前游戏界面中保留。
- **自动指引**默认收起面板。地表前 3 天的白天显示开局短提示，目标或材料缺口变化时显示 8 秒。之后仍有黄昏、夜晚和状态提醒，随时可以打开面板。
- **展开面板**进入世界时默认展开。**仅预警**关闭面板、背包统计、附近查找和快捷键。
- **附近提示**可以单独关闭。只有展开时才读取附近目标。系统在角色周围 20 个世界单位内查找屏幕内、游戏判定可见的常见物体。方向随镜头变化，距离按每格地皮约 4 个世界单位估算。路线可能被水面、墙或其他障碍挡住。

### 八个页面

| 页面 | 可以查看的内容 |
| --- | --- |
| 自动 | 斧头 → 镐子 → 科学机器 → 背包。已有工具或产物充足时跳过对应步骤。预制后提示放置。背包就绪后，展开的面板按安全状况、换季需求和附近设施继续指引。黄昏和夜晚检查照明 |
| 制作 | 手动跟踪工具、照明、精炼材料、陷阱、捕虫网和缝补用品等。当前世界可用的配方优先 |
| 建家 | 检查可见的危险巢穴和基础设施，建议下一座建筑。查看营火、科技、烹饪、冷藏、防雷、灭火、晾肉架、蜂箱、鸟笼等设施的配方 |
| 季节 | 支持两季原版、巨人国与联机版四季、海难和哈姆雷特。能读取倒计时时，最后 4 天按常规顺序提示下一季备品。毁灭季单独提醒 |
| 烹饪 | 单机版 21 道，联机版 42 道。先找缺口最少的常见组合，多道可做时结合生命、饥饿、理智和体温选择。每一行斜杠右侧是**这锅要放的份数**，四份合计一锅 |
| 战斗 | 按世界筛选共 28 条首领与阶段提示。检查常见武器、护甲、治疗用品和光源。旁边出现多个已知目标时优先提示最近的一个 |
| 角色 | 25 份角色或变身状态建议。末行检查一类可选随身用品。未知角色显示通用清单 |
| 洞穴 | 进入洞穴后切换到地下准备。检查照明、备用材料及装备，查看遗迹探索与返程建议。联机版读取到梦魇周期时显示警戒 |

### 计算范围

- 材料统计包括物品栏、已装备背包中的堆叠物品和鼠标拿起的物品。装备检查还会看头、手、身体和可用的独立背部栏。打开附近的箱子不会增加随身数量。联机版在背包同步后显示进度。
- 开局和制作优先读取游戏配方与常见消耗倍率。没有配方查询接口时使用内置常规用量。若接口明确返回不可用、额外消耗或超过四行，指南会隐藏该项或提示查制作栏。
- 原料换算会扣除现有木板、石砖、绳子、莎草纸和电子元件，再合并相同的原料。目标配方的直接材料仍按行显示，提示中的原料缺口已扣除随身库存。
- 烹饪页只匹配常见四格组合，保留生熟食材的区别，限制每锅至多一份怪物肉，并考虑沃特和薇格弗德的饮食限制。自定义世界、特殊角色和其他模组修改的配方可能有差异。
- 战斗页检查常见装备是否持有，耐久、实际燃料、食物新鲜度和治疗量需自行确认。首领页只说明战术，具体遭遇和季节顺序取决于世界设置。关闭附近提示或游戏无法判断可见性时，不会显示物体方位。
- 状态预警优先于常规提示。生命 ≤ 30%、饥饿 ≤ 25%、理智 ≤ 20% 时发出提醒。收起面板后同类预警至少间隔 45 秒。面板展开时保留危险提醒。幽灵或死亡状态隐藏界面，启蒙状态跳过低理智预警。

指南只读取本机状态，不修改存档、不自动操作、不向聊天频道或其他玩家发送消息。

## 云端开发

**GitHub Codespaces** · 在仓库中选择 **Code → Codespaces → Create codespace on main**。[开发容器](.devcontainer/devcontainer.json)提供 Lua 5.1、Python 3、Make 和 Git，首次创建会运行 `make check`。

**Codex Cloud** · 当前工作区可直接运行 `make check`。要在新的云端环境复用，添加本仓库的 `main` 分支，以 `dont-starve-guide` 为检出目录。在 **Scripts → Install script** 中使用 `make -C /workspace/dont-starve-guide check`。这个项目无需后台服务或开放端口。

**Linux 工具链** · 在项目根目录运行下面的命令。需要 Python 3.8+ 和 GNU Make。有 Lua 5.1 和对应的 `luac5.1` 时直接使用。缺少时，[初始化脚本](tools/setup.sh)会校验 Lua 5.1.5 官方源码的 SHA-256，再用 `cc`、`ar` 和 Make 编译到 `.tools/bin/`，无需 sudo。首次下载需要 `curl`、`tar`、`sha256sum` 和访问 `www.lua.org` 的权限。

```sh
make check
make demo
make replay
```

| 命令 | 用途 |
| --- | --- |
| `make setup` | 准备 Lua 工具链 |
| `make demo` | 在终端模拟开局进度和面板内容，无需游戏 |
| `make build` | 检查 Lua 语法，分别生成两个 ZIP |
| `make check` | 验证规则与布局，解压两个 ZIP，检查文件与源码一致，模拟加载各自的入口并验证安装目录 |
| `make stress` | 加长回放，覆盖 320 组背包、天气、画面尺寸与缩放组合 |
| `make replay` | 生成并核验可离线打开的 `dist/dont-starve-guide-replay.html` |
| `make icon` | 维护者可用 ImageMagick 7 从 [图标原稿](art/guide.png) 重新生成 KTEX，常规构建使用已提交的纹理 |

[GitHub Actions](.github/workflows/check.yml) 在推送到 `main`、提交 PR 或手动运行时执行 `make check` 和 `make replay`，成功后将两个 ZIP 和一个 HTML 分开保留 14 天。无需配置项目密钥。

编辑器会读取 [LuaLS 配置](.luarc.json)，按 Lua 5.1 解析游戏提供的全局变量和共享模块。

## 修改或扩展

- [单机入口](src/ds/modmain.lua)读取角色组件，[联机入口](src/dst/modmain.lua)读取本地玩家的同步数据。[inventory.lua](src/shared/scripts/smallling_guide/inventory.lua)整理物品、装备与科技状态。
- [guide.lua](src/shared/scripts/smallling_guide/guide.lua)负责预警和短提示，[opening.lua](src/shared/scripts/smallling_guide/opening.lua)负责开局顺序，[checklist.lua](src/shared/scripts/smallling_guide/checklist.lua)计算材料行。
- [planner.lua](src/shared/scripts/smallling_guide/planner.lua)组织页面和提醒。[craft.lua](src/shared/scripts/smallling_guide/craft.lua)、[survival.lua](src/shared/scripts/smallling_guide/survival.lua)、[kitchen.lua](src/shared/scripts/smallling_guide/kitchen.lua)、[field.lua](src/shared/scripts/smallling_guide/field.lua)提供各类任务。[cookbook.lua](src/shared/scripts/smallling_guide/cookbook.lua) 存放料理组合，[encounters.lua](src/shared/scripts/smallling_guide/encounters.lua) 存放首领提示。[nearby.lua](src/shared/scripts/smallling_guide/nearby.lua)只返回附近物体的距离和相对方向。
- [hud.lua](src/shared/scripts/smallling_guide/hud.lua)连接按键与刷新，[panel.lua](src/shared/scripts/smallling_guide/panel.lua)绘制面板。新增运行时脚本时，同步更新 [ZIP 文件清单](tests/packages.py)。测试会解压两个安装包并分别模拟加载入口、点击按钮、拖动面板和切换分辨率。

本项目为非官方玩家作品，不包含游戏程序、美术或音频资源。
