-- =============================================================================
-- 颜色补充（无 colorscheme 的 Neutral 风格）
--
-- 本模块覆盖 UI 提示、搜索、diff、诊断、补全菜单、snacks notifier 等
-- 「非语法高亮」group，以及注释颜色（Comment / @comment）。
-- 注释颜色不受语法高亮开关影响：关闭语法高亮时仍保留。
--
-- 调色板集中定义在下方 c 表中，所有 group 统一引用，便于调整整体色相。
-- 注意：M.apply 应在 colorscheme 加载（或 hi clear）之后调用；
-- 若配色被重载，需要重新调用本模块。
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 调色板（灰调、低饱和）
-- -----------------------------------------------------------------------------
local c = {
  rose = "#a06b75", -- 错误
  amber = "#a38f63", -- 警告
  teal = "#6b94a0", -- 信息
  lavender = "#9a86c0", -- 提示 / 目录
  sage = "#6aa184", -- ok
  slate = "#7a8590", -- 注释（灰蓝灰，低饱和且与正文区分）
  graphite = "#4f5258", -- 选区 / 搜索 / 不可见字符 / diff 背景
}

local M = {}

--- 应用所有颜色覆盖（需在 colorscheme / hi clear 之后调用）
function M.apply()
  -- ---------------------------------------------------------------------------
  -- 注释（不受语法高亮开关影响）
  -- ---------------------------------------------------------------------------
  -- 同时覆盖传统正则语法（Comment）、treesitter（@comment / @comment.documentation）
  -- 与 LSP 语义 token（@lsp.type.comment）的注释 group
  local comment_hl = { fg = c.slate, italic = true }
  vim.api.nvim_set_hl(0, "Comment", comment_hl)
  vim.api.nvim_set_hl(0, "@comment", comment_hl)
  vim.api.nvim_set_hl(0, "@comment.documentation", comment_hl)
  vim.api.nvim_set_hl(0, "@lsp.type.comment", comment_hl)

  -- ---------------------------------------------------------------------------
  -- 提示与消息
  -- ---------------------------------------------------------------------------
  -- 提示符颜色（hit-enter / more-prompt）—— 清为默认色
  vim.api.nvim_set_hl(0, "Question", {})
  vim.api.nvim_set_hl(0, "MoreMsg", {})

  -- 模式显示（showmode 的 -- INSERT -- / -- NORMAL -- 等）—— 清为默认色
  vim.api.nvim_set_hl(0, "ModeMsg", {})

  -- 错误/警告信息（E37 等）—— 灰调，与诊断色 Error/Warn 保持一致
  vim.api.nvim_set_hl(0, "ErrorMsg", { fg = c.rose })
  vim.api.nvim_set_hl(0, "WarningMsg", { fg = c.amber })

  -- ---------------------------------------------------------------------------
  -- 搜索与不可见字符
  -- ---------------------------------------------------------------------------
  -- 搜索当前匹配（默认亮黄 bg）/ 不可见字符（默认亮青）—— 改为灰调
  vim.api.nvim_set_hl(0, "IncSearch", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "CurSearch", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "Search", { bg = c.graphite }) -- Substitute link 到 Search，一并变灰
  vim.api.nvim_set_hl(0, "SpecialKey", { fg = c.graphite })

  -- ---------------------------------------------------------------------------
  -- 补全菜单
  -- ---------------------------------------------------------------------------
  -- 去掉匹配字串的加粗高亮：直接 link 回 Pmenu / PmenuSel
  vim.api.nvim_set_hl(0, "PmenuMatch", { link = "Pmenu" })
  vim.api.nvim_set_hl(0, "PmenuMatchSel", { link = "PmenuSel" })

  -- ---------------------------------------------------------------------------
  -- snacks.nvim notifier
  -- ---------------------------------------------------------------------------
  -- 正文 / 标题 / 页脚 / 边框保留不透明背景（link 到 NormalFloat），仅取消诊断色；
  -- 图标 link 到无颜色的 SnacksNotifierPlain。
  -- 注意：notifier 首次通知时会用 default link 重新挂上这些 group，
  -- 空定义会被 default 覆盖，因此这里使用非默认 link。
  vim.api.nvim_set_hl(0, "SnacksNotifierPlain", {})
  for _, level in ipairs({ "Error", "Warn", "Info", "Debug", "Trace" }) do
    for _, part in ipairs({ "", "Title", "Footer", "Border" }) do
      vim.api.nvim_set_hl(0, "SnacksNotifier" .. part .. level, { link = "NormalFloat" })
    end
    vim.api.nvim_set_hl(0, "SnacksNotifierIcon" .. level, { link = "SnacksNotifierPlain" })
  end
  -- 通知历史窗口：正文不透明背景，标题/时间取消颜色
  vim.api.nvim_set_hl(0, "SnacksNotifierHistory", { link = "NormalFloat" })
  vim.api.nvim_set_hl(0, "SnacksNotifierHistoryTitle", { link = "SnacksNotifierPlain" })
  vim.api.nvim_set_hl(0, "SnacksNotifierHistoryDateTime", { link = "SnacksNotifierPlain" })

  -- ---------------------------------------------------------------------------
  -- 浮动窗口
  -- ---------------------------------------------------------------------------
  -- FloatTitle / FloatFooter 默认 bg 为 nil（透明），设为 NormalFloat 的背景使其不透明
  local float_bg = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false }).bg
  if float_bg then
    vim.api.nvim_set_hl(0, "FloatTitle", { bg = float_bg, update = true })
    vim.api.nvim_set_hl(0, "FloatFooter", { bg = float_bg, update = true })
  end

  -- ---------------------------------------------------------------------------
  -- 诊断
  -- ---------------------------------------------------------------------------
  -- 基座 DiagnosticXxx 的 fg 由 virtual text / float 的 default link 继承；
  -- 下划线 squiggle 颜色由 DiagnosticUnderlineXxx 的 sp 控制（update 保留 underline）。
  local diag_colors = {
    { "Error", c.rose }, -- 玫瑰红
    { "Warn", c.amber }, -- 灰琥珀
    { "Info", c.teal }, -- 灰青
    { "Hint", c.lavender }, -- 灰紫（同 Directory）
    { "Ok", c.sage }, -- 灰绿
  }
  for _, d in ipairs(diag_colors) do
    vim.api.nvim_set_hl(0, "Diagnostic" .. d[1], { fg = d[2] })
    vim.api.nvim_set_hl(0, "DiagnosticUnderline" .. d[1], { sp = d[2], update = true })
  end

  -- ---------------------------------------------------------------------------
  -- 目录
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "Directory", { fg = c.lavender })

  -- ---------------------------------------------------------------------------
  -- Diff（用于 :DiffOrig / diff 模式）
  -- ---------------------------------------------------------------------------
  -- 直接复用现有调色板：行级用语义前景色；inline 变化与删除行块用 graphite 背景
  vim.api.nvim_set_hl(0, "DiffAdd", { fg = c.sage })
  vim.api.nvim_set_hl(0, "DiffChange", { fg = c.amber })
  vim.api.nvim_set_hl(0, "DiffText", { fg = c.amber, bg = c.graphite })
  vim.api.nvim_set_hl(0, "DiffDelete", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "DiffTextAdd", { fg = c.sage, bg = c.graphite })
end

return M
