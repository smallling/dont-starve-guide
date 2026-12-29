-- Appended to the edition-specific metadata at build time.
author = "smallling"
version = "0.4.0"
icon_atlas = "modicon.xml"
icon = "modicon.tex"
forumthread = ""

configuration_options = {
    {
        name = "mode",
        label = "提示模式 / Mode",
        options = {
            { description = "自动指引 / Auto", data = "guide" },
            { description = "展开面板 / Panel", data = "pinned" },
            { description = "仅预警 / Alerts", data = "alerts" },
        },
        default = "guide",
    },
    {
        name = "pin_key",
        label = "展开收起 / Panel key",
        options = {
            { description = "F7", data = "F7" },
            { description = "F8", data = "F8" },
            { description = "关闭 / Off", data = "off" },
        },
        default = "F7",
    },
    {
        name = "nearby",
        label = "附近提示 / Nearby",
        options = {
            { description = "面板内开启 / On", data = "on" },
            { description = "关闭 / Off", data = "off" },
        },
        default = "on",
    },
    {
        name = "language",
        label = "语言 / Language",
        options = {
            { description = "简体中文", data = "zh" },
            { description = "English", data = "en" },
        },
        default = "zh",
    },
}
