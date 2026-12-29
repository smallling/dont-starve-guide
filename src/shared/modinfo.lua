-- Appended to the edition-specific metadata at build time.
author = "smallling"
version = "0.1.0"
forumthread = ""

configuration_options = {
    {
        name = "mode",
        label = "提示模式 / Mode",
        options = {
            { description = "新手指引 / Guide", data = "guide" },
            { description = "仅预警 / Alerts", data = "alerts" },
        },
        default = "guide",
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
