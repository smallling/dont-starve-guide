# 饥荒生存指南 · Don't Starve Guide

**开发预览 0.3.0** · [云端构建与下载](https://github.com/smallling/dont-starve-guide/actions/workflows/check.yml) · [游戏内验证清单](docs/playtest.md)

《饥荒》单机版和《饥荒联机版》的中文游戏内指南。按 **F7** 展开任务面板，查看背包里有什么、还缺多少，以及下一步去哪找。每秒刷新一次，也可切换为英文。

比如你已经带上斧头和镐子，身上有 4 根木头、2 块石头，暂时没有金块。自动页会显示以下进度。

| 科学机器 | 持有 / 需要 | 进度 |
| --- | --- | --- |
| 木头 | 4 / 4 | 已齐 |
| 金块 | 0 / 1 | 缺 1 |
| 石头 | 2 / 4 | 缺 2 |

接下来会提示用镐子开采带金色纹路的矿石。如果附近能看到金矿石，还会标注它在屏幕上的方向和大致距离。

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

从旧版升级时，退出游戏后替换对应的模组文件夹，避免同时启用多个副本。本版通过了 Lua 模拟检查，真实客户端上的字体、按键和界面兼容性仍待验证。

## 面板怎么用

- **F7** 或点击「指南」展开面板。点击「收起」或再按一次 F7 返回短提示。快捷键可改成 F8 或关闭。
- **拖动标题栏**调整位置。点击分类后，用标题两边的箭头翻页。点「自动」回到随进度变化的任务。拖动位置和选中的页面只在当前游戏界面中保留。
- **自动指引**默认收起面板。地表前 3 天的白天显示开局短提示，目标或材料缺口变化时显示 8 秒。之后仍有黄昏、夜晚和状态提醒，随时可以打开面板。
- **展开面板**进入世界时默认展开。**仅预警**关闭面板、背包统计、附近查找和快捷键。
- **附近提示**可以单独关闭。只有展开时才读取附近目标。系统在角色周围 20 个世界单位内查找屏幕内、游戏判定可见的常见物体。方向随镜头变化，距离按每格地皮约 4 个世界单位估算。路线可能被水面、墙或其他障碍挡住。

### 八个页面

| 页面 | 可以查看的内容 |
| --- | --- |
| 自动 | 斧头 → 镐子 → 科学机器 → 背包。已有工具或产物充足时跳过对应步骤。预制完成后提示放置。黄昏和夜晚检查照明 |
| 制作 | 手动跟踪开局物品、火把、营火、绳子、木板、石砖及当前版本支持的电子元件 |
| 建家 | 检查可见的危险巢穴和基础设施，建议下一座建筑。翻页查看营火、科技、烹饪、冷藏、防雷和灭火设备 |
| 季节 | 当季准备和装备配方。能读取标准季节倒计时时，最后 4 天提前显示下一季的物资清单 |
| 烹饪 | 从肉丸、饺子、炖肉汤、蜜汁火腿、果酱和蔬菜杂烩里选择缺口最小的组合。每一行斜杠右侧是**这锅要放的份数**，四份合计一锅 |
| 战斗 | 常见武器、护甲、治疗和光源检查。翻页查看装备配方及首领打法。附近发现支持的首领时提示方向 |
| 角色 | 根据当前角色给出专属建议。未知角色显示通用准备清单 |
| 洞穴 | 检查光源、备用火把材料和镐子，查看提灯配方和返程建议。进入洞穴后，自动页切换到洞穴准备 |

### 计算范围

- 材料统计包括物品栏、已装备背包中的堆叠物品和鼠标拿起的物品。装备检查还会看头、手和身体栏。打开附近的箱子不会增加随身数量。联机版在背包同步后显示进度。
- 开局采用基础生存配方。建筑和进阶装备优先读取当前游戏的配方，支持常见制作消耗倍率。烹饪页只匹配常见四格组合，保留生熟食材的区别，限制每锅至多一份怪物肉，并考虑沃特和薇格弗德的饮食限制。自定义世界、特殊角色和其他模组修改的配方可能有差异。
- 战斗页检查常见装备是否持有，耐久、实际燃料、食物新鲜度和治疗量需自行确认。攻略涵盖独眼巨鹿、熊獾、龙蝇、麋鹿鹅、蜘蛛女王和远古守护者，联机版另有蜂王和克劳斯。具体可遭遇的首领取决于版本和世界设置。
- 状态预警优先于常规提示。生命 ≤ 30%、饥饿 ≤ 25%、理智 ≤ 20% 时发出提醒。收起面板后同类预警至少间隔 45 秒。面板展开时保留危险提醒。幽灵或死亡状态隐藏界面，启蒙状态跳过低理智预警。

指南只读取本机状态，不修改存档、不自动操作、不向聊天频道或其他玩家发送消息。

## 云端开发

**GitHub Codespaces** · 在仓库中选择 **Code → Codespaces → Create codespace on main**。[开发容器](.devcontainer/devcontainer.json)提供 Lua 5.1、Python 3、Make 和 Git，首次创建会运行 `make check`。

**Codex Cloud** · 当前工作区可直接运行 `make check`。要在新的云端环境复用，添加本仓库的 `main` 分支，以 `dont-starve-guide` 为检出目录。在 **Scripts → Install script** 中使用 `make -C /workspace/dont-starve-guide check`。这个项目无需后台服务或开放端口。

**Linux 工具链** · 在项目根目录运行下面的命令。需要 Python 3.8+ 和 GNU Make。有 Lua 5.1 和对应的 `luac5.1` 时直接使用。缺少时，[初始化脚本](tools/setup.sh)会校验 Lua 5.1.5 官方源码的 SHA-256，再用 `cc`、`ar` 和 Make 编译到 `.tools/bin/`，无需 sudo。首次下载需要 `curl`、`tar`、`sha256sum` 和访问 `www.lua.org` 的权限。

```sh
make check
make demo
```

| 命令 | 用途 |
| --- | --- |
| `make setup` | 准备 Lua 工具链 |
| `make demo` | 在终端模拟开局进度和面板内容，无需游戏 |
| `make build` | 检查 Lua 语法，分别生成两个 ZIP |
| `make check` | 构建、测试规则、解压两个 ZIP 并模拟加载各自的入口 |

[GitHub Actions](.github/workflows/check.yml) 在推送到 `main`、提交 PR 或手动运行时执行相同检查，成功后将两个 ZIP 分开保留 14 天。无需配置项目密钥。

编辑器会读取 [LuaLS 配置](.luarc.json)，按 Lua 5.1 解析游戏提供的全局变量和共享模块。

## 修改或扩展

- [单机入口](src/ds/modmain.lua)读取角色组件，[联机入口](src/dst/modmain.lua)读取本地玩家的同步数据。[inventory.lua](src/shared/scripts/smallling_guide/inventory.lua)整理物品、装备与科技状态。
- [guide.lua](src/shared/scripts/smallling_guide/guide.lua)负责预警和短提示，[opening.lua](src/shared/scripts/smallling_guide/opening.lua)负责开局顺序，[checklist.lua](src/shared/scripts/smallling_guide/checklist.lua)计算材料行。
- [planner.lua](src/shared/scripts/smallling_guide/planner.lua)组织页面和提醒。[craft.lua](src/shared/scripts/smallling_guide/craft.lua)、[survival.lua](src/shared/scripts/smallling_guide/survival.lua)、[kitchen.lua](src/shared/scripts/smallling_guide/kitchen.lua)、[field.lua](src/shared/scripts/smallling_guide/field.lua)提供各类任务。[nearby.lua](src/shared/scripts/smallling_guide/nearby.lua)只返回附近物体的距离和相对方向。
- [hud.lua](src/shared/scripts/smallling_guide/hud.lua)连接按键与刷新，[panel.lua](src/shared/scripts/smallling_guide/panel.lua)绘制面板。新增运行时脚本时，同步更新 [ZIP 文件清单](tests/packages.py)。测试会解压两个安装包并分别模拟加载入口、点击按钮、拖动面板和切换分辨率。

本项目为非官方玩家作品，不包含游戏程序、美术或音频资源。
