# 饥荒生存指南 · Don't Starve Guide

一个给新玩家的游戏内提示 Mod。白天提醒你准备工具，黄昏提醒你留出火把材料，生命、饥饿或理智偏低时优先提示如何应对。默认简体中文，可切换英文。

**开发预览 0.1.0** · 支持单机版和联机版两个构建目标。已用 Lua 5.1 模拟游戏接口测试，实际游戏中的显示和兼容性仍待[进游戏验证](docs/playtest.md)。

> 第一天，捡 1 根树枝和 1 块燧石，做把斧头砍树。
>
> 天快黑了。留 2 根树枝和 2 份草，随时能做火把。

## 下载与安装

在 GitHub 的 **Actions → Check and package** 中打开一次成功运行，从 **Artifacts** 下载对应的 ZIP。也可以在开发环境运行 `make check`，在 `dist/` 取包。

| 游戏 | 安装包 | 解压后应看到的入口 |
| --- | --- | --- |
| 《饥荒》单机版 DS | `dont-starve-guide-ds.zip` | `mods/dont_starve_guide_ds/modinfo.lua` |
| 《饥荒联机版》DST | `dont-starve-guide-dst.zip` | `mods/dont_starve_guide_dst/modinfo.lua` |

1. 在 Steam 库中右键对应游戏，选择 **管理 → 浏览本地文件**。
2. 退出游戏，将对应 ZIP 解压到该游戏的 `mods/` 目录。检查路径与上表一致，避免多套一层文件夹。
3. 启动游戏，在模组菜单启用「饥荒生存指南」。联机版在**客户端模组**里启用，房主和其他玩家无需安装。
4. 配置中可选择「新手指引」或「仅预警」。如果单机版字体无法显示汉字，可将 Language 切换为 English。

## 提示何时出现

| 条件 | 建议 |
| --- | --- |
| 地面世界第 1、2、3 天白天 | 依次介绍斧头、科学机器和背包 |
| 地面世界的黄昏和夜晚 | 准备火把、检查光源 |
| 生命 ≤ 30%、饥饿 ≤ 25%、理智 ≤ 20% | 按生命、饥饿、理智的顺序显示预警 |

每次最多显示一条，持续最多 8 秒。普通指引每天每条最多一次，同一项预警间隔至少 45 秒。离开危险后预警会消失。洞穴里不显示地面时段提示，联机版幽灵状态不显示提示，启蒙状态跳过低理智预警。冷却时间随界面重建而重置。

所有提示只读取本地状态，不修改存档、不执行自动操作，也不向聊天频道发消息。建议按常规生存模式编写，特殊角色、DLC 和其他 Mod 可能改变配方或生存机制。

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

## 添加一条提示

1. 在 [guide.lua](src/shared/scripts/smallling_guide/guide.lua) 的 `tips` 表里按优先级插入规则，预警放在普通提示前。使用独立的 `id`，写好 `when` 条件、`zh` 和 `en` 两种文案。
2. 在 [tests/guide.lua](tests/guide.lua) 增加命中和不命中的场景，运行 `make check`。
3. 若需要读取新数据，分别修改[单机入口](src/ds/modmain.lua)和[联机入口](src/dst/modmain.lua)。共用的数值转换在 [player.lua](src/shared/scripts/smallling_guide/player.lua)，显示逻辑在 [hud.lua](src/shared/scripts/smallling_guide/hud.lua)。

单机版使用组件和世界时钟，联机版使用本地玩家的同步数据和世界状态。安装包只包含当前版本的入口、合并后的模组信息及共享 Lua 脚本。

本项目为非官方玩家作品，不包含游戏程序、美术或音频资源。
