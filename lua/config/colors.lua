-- =============================================================================
-- 颜色补充（无 colorscheme 的 Neutral 风格）
--
-- 本模块覆盖 UI 提示、消息区、搜索、选区、补全菜单、浮窗/标签页、目录、
-- 行号/空白、diff、诊断、LSP、多光标以及注释颜色（Comment / @comment）。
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
  -- NormalFloat 背景色（供浮窗标题/页脚及补全菜单使用）
  local float_bg = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false }).bg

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
  -- Question：hit-enter 提示 —— 显式使用 Normal 前景色（清空会回退到 MsgArea 的 slate）
  vim.api.nvim_set_hl(0, "Question", { link = "Normal" })
  -- MoreMsg：more-prompt，以及 progress message 标题（如 :packupdate 的 "vim.pack"）
  vim.api.nvim_set_hl(0, "MoreMsg", { fg = c.teal })

  -- 模式显示（showmode 的 -- INSERT -- / -- NORMAL -- 等）—— 同样 link 到 Normal 保持白色
  vim.api.nvim_set_hl(0, "ModeMsg", { link = "Normal" })

  -- 错误/警告信息（E37 等）—— 灰调，与诊断色 Error/Warn 保持一致
  vim.api.nvim_set_hl(0, "ErrorMsg", { fg = c.rose })
  vim.api.nvim_set_hl(0, "WarningMsg", { fg = c.amber })
  -- 成功消息，以及 progress message 在 status=success 时的标题（如 :packupdate 100%）
  vim.api.nvim_set_hl(0, "OkMsg", { fg = c.sage })

  -- 消息区域 / 命令行输入使用 Normal 前景色（cmdline 输入文字跟随 MsgArea）
  vim.api.nvim_set_hl(0, "MsgArea", { link = "Normal" })
  -- 消息分隔线与 shell 命令的 stdout / stderr 消息
  vim.api.nvim_set_hl(0, "MsgSeparator", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "StdoutMsg", { fg = c.slate })
  vim.api.nvim_set_hl(0, "StderrMsg", { fg = c.rose })

  -- ---------------------------------------------------------------------------
  -- 搜索与不可见字符
  -- ---------------------------------------------------------------------------
  -- 搜索当前匹配（默认亮黄 bg）/ 不可见字符（默认亮青）—— 改为灰调
  vim.api.nvim_set_hl(0, "IncSearch", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "CurSearch", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "Search", { bg = c.graphite }) -- Substitute link 到 Search，一并变灰
  vim.api.nvim_set_hl(0, "SpecialKey", { fg = c.graphite })

  -- ---------------------------------------------------------------------------
  -- 选区与匹配
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "Visual", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "VisualNOS", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "MatchParen", { bg = c.graphite, bold = true })
  vim.api.nvim_set_hl(0, "Conceal", { fg = c.slate })
  vim.api.nvim_set_hl(0, "Title", { fg = c.lavender, bold = true })
  vim.api.nvim_set_hl(0, "WildMenu", { bg = c.graphite, bold = true })

  -- ---------------------------------------------------------------------------
  -- 补全菜单
  -- ---------------------------------------------------------------------------
  -- 菜单背景沿用 NormalFloat 的深色底，选中项用 graphite 背景块
  vim.api.nvim_set_hl(0, "Pmenu", { bg = float_bg })
  vim.api.nvim_set_hl(0, "PmenuSel", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "PmenuKind", { fg = c.lavender, bg = float_bg })
  vim.api.nvim_set_hl(0, "PmenuKindSel", { link = "PmenuSel" })
  vim.api.nvim_set_hl(0, "PmenuExtra", { fg = c.slate, bg = float_bg })
  vim.api.nvim_set_hl(0, "PmenuExtraSel", { link = "PmenuSel" })
  vim.api.nvim_set_hl(0, "PmenuSbar", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "PmenuThumb", { bg = c.slate })
  vim.api.nvim_set_hl(0, "PmenuBorder", { fg = c.graphite, bg = float_bg })
  vim.api.nvim_set_hl(0, "PmenuShadow", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "PmenuShadowThrough", { bg = c.graphite })
  -- 去掉匹配字串的加粗高亮：直接 link 回 Pmenu / PmenuSel
  vim.api.nvim_set_hl(0, "PmenuMatch", { link = "Pmenu" })
  vim.api.nvim_set_hl(0, "PmenuMatchSel", { link = "PmenuSel" })
  -- 0.13 补全提示 / 预插入 / snippet 占位符
  vim.api.nvim_set_hl(0, "ComplHint", { fg = c.slate })
  vim.api.nvim_set_hl(0, "ComplHintMore", { fg = c.teal })
  vim.api.nvim_set_hl(0, "ComplMatchIns", { fg = c.amber, bold = true })
  vim.api.nvim_set_hl(0, "PreInsert", { fg = c.sage })
  vim.api.nvim_set_hl(0, "SnippetTabstop", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "SnippetTabstopActive", { bg = c.graphite, bold = true, underline = true })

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
  -- 浮动窗口 / 标签页 / 窗口顶部栏
  -- ---------------------------------------------------------------------------
  -- FloatTitle / FloatFooter 默认 bg 为 nil（透明），设为 NormalFloat 的背景使其不透明
  if float_bg then
    vim.api.nvim_set_hl(0, "FloatTitle", { bg = float_bg, update = true })
    vim.api.nvim_set_hl(0, "FloatFooter", { bg = float_bg, update = true })
  end
  vim.api.nvim_set_hl(0, "FloatBorder", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "FloatShadow", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "FloatShadowThrough", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "TabLine", { fg = c.slate })
  vim.api.nvim_set_hl(0, "TabLineSel", { fg = c.lavender, bold = true })
  vim.api.nvim_set_hl(0, "WinBar", { fg = c.slate, bold = true })
  vim.api.nvim_set_hl(0, "WinBarNC", { fg = c.graphite })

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
  -- 空白区 / 行号 / 折叠 / 窗口分隔
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "EndOfBuffer", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "NonText", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "Whitespace", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "Folded", { fg = c.slate, bg = c.graphite })
  vim.api.nvim_set_hl(0, "FoldColumn", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "LineNr", { fg = c.slate })
  vim.api.nvim_set_hl(0, "LineNrAbove", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "LineNrBelow", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "CursorLineNr", { fg = c.lavender, bold = true })
  vim.api.nvim_set_hl(0, "WinSeparator", { fg = c.graphite })

  -- ---------------------------------------------------------------------------
  -- 光标行 / 参考线 / quickfix
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "CursorLine", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "ColorColumn", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "QuickFixLine", { bg = c.graphite })

  -- ---------------------------------------------------------------------------
  -- Diff（用于 :DiffOrig / diff 模式）
  -- ---------------------------------------------------------------------------
  -- 直接复用现有调色板：行级用语义前景色；inline 变化与删除行块用 graphite 背景
  vim.api.nvim_set_hl(0, "DiffAdd", { fg = c.sage })
  vim.api.nvim_set_hl(0, "DiffChange", { fg = c.amber })
  vim.api.nvim_set_hl(0, "DiffText", { fg = c.amber, bg = c.graphite })
  vim.api.nvim_set_hl(0, "DiffDelete", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "DiffTextAdd", { fg = c.sage, bg = c.graphite })

  -- ---------------------------------------------------------------------------
  -- packupdate 确认界面（nvim-pack filetype）
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "Added", { fg = c.sage })
  vim.api.nvim_set_hl(0, "Removed", { fg = c.rose })

  -- ---------------------------------------------------------------------------
  -- LSP / 多光标
  -- ---------------------------------------------------------------------------
  vim.api.nvim_set_hl(0, "LspInlayHint", { fg = c.slate, italic = true })
  vim.api.nvim_set_hl(0, "LspCodeLens", { fg = c.slate })
  vim.api.nvim_set_hl(0, "LspCodeLensSeparator", { fg = c.graphite })
  vim.api.nvim_set_hl(0, "LspReferenceText", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "LspReferenceRead", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "LspReferenceTarget", { bg = c.graphite })
  vim.api.nvim_set_hl(0, "LspReferenceWrite", { bg = c.graphite, underline = true })
  vim.api.nvim_set_hl(0, "LspSignatureActiveParameter", { fg = c.lavender, bold = true })
  vim.api.nvim_set_hl(0, "MCursor", { fg = c.teal, bold = true })
  vim.api.nvim_set_hl(0, "MCursorVisual", { bg = c.graphite })
end

return M
