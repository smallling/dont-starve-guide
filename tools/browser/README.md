# 离线演练运行库

`guide-lua.min.js` 只嵌入演练 HTML，不会进入游戏安装包。它用 [Fengari](https://github.com/fengari-lua/fengari) 0.1.5 在浏览器运行本项目的 Lua 源码。该解释器实现 Lua 5.3，浏览器入口为共享代码提供了 Lua 5.1 的 `unpack` 接口。游戏端仍以 Lua 5.1 为准。

- [bridge.js](bridge.js) 只初始化基础、字符串、表和数学库。模块从构建时打包的清单加载，按钮、数量和搜索词按参数传入。
- [build.cjs](build.cjs) 用 esbuild 打包所需的解释器模块和 sprintf-js，保留上游 MIT 与 BSD 许可全文。HTML 禁止外部请求，正常使用时无需联网。
- [tests/replay.lua](../../tests/replay.lua) 在 Lua 5.1 中验证打包的控制器和模拟面板。[tests/browser.cjs](../../tests/browser.cjs) 从最终 HTML 中读取脚本，在无 DOM、无网络接口的 Node 环境里检查浏览器用的运行库。字体、鼠标和输入法另需界面测试。

常规 `make replay` 读取已提交的运行库，不必安装 npm 包。维护者升级依赖或改动入口时，在本目录运行以下命令，并检查生成的差异。

```sh
npm ci --ignore-scripts
npm run build
cd ../..
make replay
```

依赖版本和完整性校验值由 [package-lock.json](package-lock.json) 固定。
