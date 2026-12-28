-- =============================================================================
-- 基础配置入口
--
-- 负责按顺序加载编辑器选项、按键映射、诊断配置，并应用各外观模块
-- （语法高亮 / 透明背景 / 颜色补充）的初始状态。
-- =============================================================================

-- 编辑器选项与全局按键映射
require("config.options")
require("config.keymaps")

-- -----------------------------------------------------------------------------
-- 诊断显示配置
-- -----------------------------------------------------------------------------
-- signs          = false        不在符号列显示诊断图标（保持素净观感）
-- float.source   = "if_many"    存在多个诊断来源时才在悬浮窗显示来源
-- float.header   = ""           悬浮窗不显示 header
-- float.prefix   = ""           悬浮窗不显示 "ERROR:" 之类前缀
-- severity_sort  = true         按严重程度排序诊断
-- virtual_text   = true         在行内以虚拟文本显示诊断信息
vim.diagnostic.config({
  signs = false,
  float = {
    source = "if_many",
    header = "",
    prefix = "",
  },
  severity_sort = true,
  virtual_text = true,
})

-- -----------------------------------------------------------------------------
-- 外观模块初始状态（Neutral 风格）
-- -----------------------------------------------------------------------------
-- highlight    默认关闭语法高亮（实现 :syntax off 的效果）
-- transparent  默认开启透明背景（透出终端背景）
-- colors       无 colorscheme 时补充 UI / 诊断 / gitsigns 等颜色
--
-- 注意：colors.apply 放在最后，确保其颜色覆盖不被前面的步骤重置。
require("config.highlight").apply()
require("config.transparent").apply()
require("config.colors").apply()
