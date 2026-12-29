# 饥荒生存指南 · Don't Starve Guide

一个面向新玩家的中文游戏内指导 Mod，同时提供《饥荒》单机版和《饥荒联机版》客户端安装包。指南每秒检查随身物资，只显示还差的材料，并告诉你下一步怎么做。

**开发预览 0.2.0** · [云端构建与下载](https://github.com/smallling/dont-starve-guide/actions/workflows/check.yml) · [游戏内验证清单](docs/playtest.md)

> 斧头 · 还缺 1 块燧石
>
> 在草地和岩石地上捡尖角状的燧石。　[F7 常驻]

捡到燧石后，如果树枝也够，就会改为「斧头 · 材料已齐」。做好并装备斧头后，目标会自动切到镐子。已通过 Lua 5.1 模拟接口测试，仍需在真实客户端确认界面和兼容性。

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

## 查看下一步

默认使用**自动指引**。地表前 3 天的白天显示开局路线，之后仍有黄昏、夜晚和状态提醒。目标或实际缺口变化时，提示会重新出现并停留 8 秒。捡到无关物品或多余材料不会重复弹出。

- **F7** 切换常驻与自动。常驻模式下，即使加入第 4 天以后的世界，白天也能随时查看开局路线。与其他 Mod 冲突时可改用 F8 或关闭快捷键。
- **常驻指引** 在每次进入世界时默认固定显示，适合使用手柄的玩家。
- **仅预警** 跳过背包统计，不显示任务或快捷键。三种模式都会优先提示生命 ≤ 30%、饥饿 ≤ 25%、理智 ≤ 20% 的危险。同类预警间隔至少 45 秒。

| 目标 | 常规材料 | 何时跳过或切换 |
| --- | --- | --- |
| 斧头 | 1 根树枝、1 块燧石 | 已有斧头或木头够做科学机器 |
| 镐子 | 2 根树枝、2 块燧石 | 已有镐子，或石头和金块都够了 |
| 科学机器 | 4 根木头、1 个金块、4 块石头 | 已预制时提示放置。能使用科学设备或已学会背包时直接进入下一步 |
| 背包 | 4 份草、4 根树枝 | 已有常见背包时提示完成。走远后仍记得本次接触过的科学设备 |
| 火把 | 2 份草、2 根树枝 | 黄昏或夜晚优先检查照明。已有随身光源时提醒检查燃料和耐久 |
| 营火 | 2 根木头、3 份草 | 火把材料不足但营火材料充足时建议生火，已有预制营火时提示放置 |

材料按角色物品栏、装备背包中的堆叠物品和鼠标拿起的物品统计。工具、背包和光源还会检查装备栏。打开附近的箱子不会增加随身数量。夜间能确认角色站在光源旁时，会提醒离开前准备照明。洞穴只保留状态预警，幽灵状态不显示提示，启蒙状态跳过低理智预警。

模组只读本地状态，不修改存档、不自动操作，也不向聊天频道发消息。背包尚未同步时可显示通用提示。指引进度与常驻切换仅在当前界面中保留。支持游戏提供的材料消耗倍率，采用基础生存配方及常见装备名称，特殊角色、DLC 和改配方的其他 Mod 可能有差异。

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
| `make demo` | 在终端模拟一天的提示，不需要游戏 |
| `make build` | 检查 Lua 语法，分别生成两个 ZIP |
| `make check` | 构建、测试规则、解压两个 ZIP 并模拟加载各自的入口 |

[GitHub Actions](.github/workflows/check.yml) 在推送到 `main`、提交 PR 或手动运行时执行相同检查，成功后将两个 ZIP 分开保留 14 天。无需配置项目密钥。

编辑器会读取 [LuaLS 配置](.luarc.json)，按 Lua 5.1 解析游戏提供的全局变量和共享模块。

## 修改或扩展

- [inventory.lua](src/shared/scripts/smallling_guide/inventory.lua) 读取随身材料、装备、预制状态和科技等级。[单机入口](src/ds/modmain.lua) 使用角色组件，[联机入口](src/dst/modmain.lua) 使用本地玩家的同步数据。
- [opening.lua](src/shared/scripts/smallling_guide/opening.lua) 定义配方、材料来源和下一步。修改时同步更新 [tests/opening.lua](tests/opening.lua) 的中英文、库存与时序用例。
- [guide.lua](src/shared/scripts/smallling_guide/guide.lua) 处理状态预警、冷却和通用提示。[hud.lua](src/shared/scripts/smallling_guide/hud.lua) 处理快捷键和两行文字。安装包的模拟加载检查在 [tests/smoke.lua](tests/smoke.lua)。
- 若新增运行时脚本，请将预期路径加入 [tests/packages.py](tests/packages.py)，再运行 `make check`。安装包只包含对应入口、合并后的模组信息和共享 Lua 脚本。

本项目为非官方玩家作品，不包含游戏程序、美术或音频资源。
