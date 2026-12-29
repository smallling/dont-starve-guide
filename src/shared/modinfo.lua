-- Appended to the edition-specific metadata at build time.
author = "smallling"
version = "0.2.0"
forumthread = ""

configuration_options = {
    {
        name = "mode",
        label = "提示模式 / Mode",
        options = {
            { description = "自动指引 / Auto", data = "guide" },
            { description = "常驻指引 / Pinned", data = "pinned" },
            { description = "仅预警 / Alerts", data = "alerts" },
        },
        default = "guide",
    },
    {
        name = "pin_key",
        label = "切换常驻 / Pin key",
        options = {
            { description = "F7", data = "F7" },
            { description = "F8", data = "F8" },
            { description = "关闭 / Off", data = "off" },
        },
        default = "F7",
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
