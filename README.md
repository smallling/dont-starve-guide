# 饥荒生存指南 · Don't Starve Guide

**开发预览 0.5.0** · [云端构建与下载](https://github.com/smallling/dont-starve-guide/actions/workflows/check.yml) · [游戏内验证清单](docs/playtest.md) · [发布准备](docs/release.md)

《饥荒》单机版和《饥荒联机版》的中文游戏内指南。按 **F7** 展开任务面板，跟随生存路线，或搜索攻略、追踪自己的目标。指南每秒根据随身物品更新缺口和下一步，支持中英文。

**快速试用**　点「搜索」输入「二本」，按回车或点「查找」。选中「炼金引擎」后点「追踪」看原料总数，向右翻页看制作顺序。点材料名可查来源，点「返回」继续原来的步骤。

## 不开游戏也能试

从 [Check and package](https://github.com/smallling/dont-starve-guide/actions/workflows/check.yml) 最近一次成功运行的 **Artifacts** 下载 `dont-starve-guide-replay.html` 并在浏览器打开。下载 GitHub 构建产物需要登录 GitHub。文件可以断网使用，无需 Steam、游戏本体或本地服务。

![联机版离线演练第 18 步，追踪炼金引擎还缺 5 根木头、5 块石头和 2 个金块](docs/offline-replay.png)

演练页在浏览器里运行模组的 Lua 任务和面板代码。可选择 21 个场景，切换单机原版和联机版、中文和英文面板，也可以直接搜索和设置目标。

| 试一试 | 可以观察到什么 |
| --- | --- |
| 第 1 步「空手出发」 | 先点模拟背包里的「树枝 +1」，只剩燧石缺口。点「获得斧头」后，自动任务转向镐子 |
| 第 18 步「追踪炼金引擎」 | 联机版已有 2 块木板、1 块石砖和 1 个电子元件，扣除现有原料后还缺 5 根木头、5 块石头和 2 个金块。切换单机原版，观察金块和石头的用量变化 |
| 第 19 步「准备两把长矛」 | 已有 1 把，只需要再做 1 把。点加减号改变目标，或点「调整数量」把绳子改为 1，原料清单会重新计算 |
| 第 20、21 步 | 查看营地建成后的下洞清单，以及到达遗迹入口后的防护建议。可以搜索「猪皮帽」或「护甲」 |

「模拟背包」按按钮增加相应数量，也可以直接填写随身总数。获得成品不会自动消耗其他物品。支持撤销，切换场景、游戏版本或点「还原面板」会重置本次模拟。演练不读取游戏和存档，实际字体、输入和模组兼容性仍需在真实客户端验证。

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

### 生存路线

点「路线」查看五个阶段，当前建议会高亮。点阶段可以提前检查准备情况，点「自动」继续随进度更新。预警和夜间照明会暂时优先。

1. **开局工具**　从斧头、镐子、科学机器到背包，已有工具或材料充足时跳过对应步骤。
2. **安家做饭**　结合可见建筑，建议营火、科技、烹饪锅和冰箱。当石头营火、烹饪锅、炼金引擎和冰箱同时可见，面板会记住营地已建好。也可点「已建好营地」手动确认，点「重查营地」后按当前所见重新判断。
3. **换季准备**　检查防雨、保暖或降温用品。能读到剩余天数时，最后 4 天优先考虑下一季。
4. **下洞补给**　检查光源、备用照明或火把用料和镐子。满足条件后提醒规划返程。
5. **探索遗迹**　入洞且照明补给齐全后，检查武器、防护和治疗用品。联机版能读到梦魇周期时会提示撤离。

海难的最后两段改为出航与远洋补给，哈姆雷特改为丛林与神庙探险。提醒会根据能读取的世界和配方信息变化。

### 自定义目标

- 点「目标」选择物品，或在自动建议、具体配方、料理和搜索详情里点「追踪」。一次跟踪一个目标。切换栏目或收起面板后，可用「目标 *」返回。点「换目标」重新选择，点「取消追踪」返回自动指引。
- **数量表示希望持有的总数**。一般物品和材料可设为 1 至 99，随身现货和已装备的同名物品会抵扣。料理按一锅，建筑按一座。已预制的建筑提示放置，实际建成后只在附近可见时判定该建筑目标达成。营地的阶段标记不会代替具体建筑的视野检查。
- 多步制作先列合并后的原料，再按顺序列出每个步骤。能先做的独立步骤会排在前面。点目标页的材料名查看来源和用途，再点「返回」回到原步骤。已达成后若用掉物品，指南会重新显示缺口。
- 目标、营地确认和搜索记录只在当前游戏界面内保留。重新进世界或重建界面后需要重新选择。

### 攻略搜索

- 支持中英文名称、常用别名、部分拼音和物品代码。可以搜「一本」「二本」「猪皮帽」「保暖石」、`erben` 或 `researchlab2`。名称和代码优先，也可以按「过冬」「照明」「防雨」「回血」「理智」等用途查找。
- 搜索词最多 24 个字符。按回车、点「查找」或点分类应用当前文字。用「制作」「材料」「料理」「首领」筛选，清空文字可浏览该类，点「重置」恢复全部。若客户端没有可用的输入控件，仍可分类翻页。
- 从成品详情翻页可以查看材料来源，从材料详情翻页可以查看相关成品。料理详情列出适合当前背包的四格组合，材料用途也包含可选替代食材。首领提供战术和出战检查，不作为物品目标。
- 索引覆盖本指南收录的内容。使用内置常规配方、威尔逊和标准场景时，单机两季原版有 124 项，联机版有 213 项。真实数量取决于角色、世界和游戏返回的配方。

### 八个基础页面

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
- 原料换算会扣除已有半成品，合并不同步骤共用的材料，按每次制作的消耗和每批产量取整。每份现货只分配一次。配方页显示再做一份的用量，目标页会扣除已有成品。遇到循环依赖或无法核实的配方会提示核对游戏制作栏。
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
| `make replay` | 生成并核验可离线打开的 `dist/dont-starve-guide-replay.html`。有 Node.js 时还会运行浏览器解释器测试 |
| `make icon` | 维护者可用 ImageMagick 7 从 [图标原稿](art/guide.png) 重新生成 KTEX，常规构建使用已提交的纹理 |

[GitHub Actions](.github/workflows/check.yml) 在推送到 `main`、提交 PR 或手动运行时执行 `make check` 和 `make replay`，成功后将两个 ZIP 和一个 HTML 分开保留 14 天。无需配置项目密钥。

离线演练打包了 [Fengari 浏览器运行库](tools/browser/README.md)，仅用于 HTML。常规构建不需要 npm 安装依赖。游戏端与原生测试使用 Lua 5.1。

编辑器会读取 [LuaLS 配置](.luarc.json)，按 Lua 5.1 解析游戏提供的全局变量和共享模块。

## 修改或扩展

- [单机入口](src/ds/modmain.lua)读取角色组件，[联机入口](src/dst/modmain.lua)读取本地玩家的同步数据。[inventory.lua](src/shared/scripts/smallling_guide/inventory.lua)整理物品、装备与科技状态。
- [guide.lua](src/shared/scripts/smallling_guide/guide.lua)负责预警和短提示，[opening.lua](src/shared/scripts/smallling_guide/opening.lua)负责开局顺序，[checklist.lua](src/shared/scripts/smallling_guide/checklist.lua)计算材料行。
- [planner.lua](src/shared/scripts/smallling_guide/planner.lua)组织页面和提醒。[craft.lua](src/shared/scripts/smallling_guide/craft.lua)、[survival.lua](src/shared/scripts/smallling_guide/survival.lua)、[kitchen.lua](src/shared/scripts/smallling_guide/kitchen.lua)、[field.lua](src/shared/scripts/smallling_guide/field.lua)提供各类任务。[cookbook.lua](src/shared/scripts/smallling_guide/cookbook.lua) 存放料理组合，[encounters.lua](src/shared/scripts/smallling_guide/encounters.lua) 存放首领提示。[nearby.lua](src/shared/scripts/smallling_guide/nearby.lua)只返回附近物体的距离和相对方向。
- [journey.lua](src/shared/scripts/smallling_guide/journey.lua)判断路线阶段，[navigator.lua](src/shared/scripts/smallling_guide/navigator.lua)管理页面、目标与返回记录。[catalog.lua](src/shared/scripts/smallling_guide/catalog.lua)和 [reference.lua](src/shared/scripts/smallling_guide/reference.lua)负责检索、用途和别名。
- [blueprints.lua](src/shared/scripts/smallling_guide/blueprints.lua)选择游戏配方或内置用量，[production.lua](src/shared/scripts/smallling_guide/production.lua)合并需求与排序步骤，[goal.lua](src/shared/scripts/smallling_guide/goal.lua)生成目标卡片。
- [hud.lua](src/shared/scripts/smallling_guide/hud.lua)连接按键与刷新，[panel.lua](src/shared/scripts/smallling_guide/panel.lua)绘制面板。新增运行时脚本时，同步更新 [ZIP 文件清单](tests/packages.py)。测试会解压两个安装包并分别模拟加载入口、点击按钮、拖动面板和切换分辨率。

本项目为非官方玩家作品，不包含游戏程序、美术或音频资源。
