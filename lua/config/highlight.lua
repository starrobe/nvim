-- =============================================================================
-- 语法高亮开关（模拟 Vim/vi 的 :syntax off / :syntax on）
--
-- 背景：Neovim 的语法高亮有三个独立来源，`:syntax off` 只能关闭第一个：
--   1. 传统正则语法高亮（Comment / String / Keyword 等标准 group）
--   2. treesitter 高亮（@xxx capture group）
--   3. LSP 语义 token 高亮（@lsp.xxx group）
--
-- 实现思路：在「渲染层」操作 highlight group，而非切换语法引擎：
--   - 关闭：清空所有语法相关 group，关闭 LSP 语义 token 引擎，并停止
--     treesitter highlighter（parser 仍按需服务于折叠 / 缩进 / 导航）
--   - 开启：恢复默认/colorscheme 的 group 定义，重新启用语义 token，
--     并为已加载的 buffer 启动 treesitter highlighter
--   这样 UI 高亮（搜索、选区、diff、诊断、光标行等）不受影响，
--   行为符合 `:syntax off` 的语义。
--
-- 恢复配色后需要重新应用透明背景与 config/colors.lua 的颜色覆盖，
-- 因为重载配色会重置它们（由 restore_syntax_groups 负责）。
-- =============================================================================

local M = {}

-- 当前状态：默认关闭语法高亮（Neutral 风格）
local enabled = false

-- 拦截语法高亮关闭期间的 treesitter.start 调用：
-- Neovim 0.13 内置 ftplugin（lua/markdown/help/query）以及 snacks.quickfile
-- 会在 FileType/BufRead 时自动启动 highlighter，这里在关闭状态下直接跳过，
-- 保证 highlighter 只在 <leader>us 开启语法高亮后才启动。
local raw_treesitter_start = vim.treesitter.start
vim.treesitter.start = function(buf, lang)
  if not enabled then
    return
  end
  return raw_treesitter_start(buf, lang)
end

-- -----------------------------------------------------------------------------
-- 传统正则语法高亮使用的标准 group（见 :h group-name）
-- -----------------------------------------------------------------------------
local std_syntax_groups = {
  "Comment",
  "Constant",
  "String",
  "Character",
  "Number",
  "Boolean",
  "Float",
  "Identifier",
  "Function",
  "Statement",
  "Conditional",
  "Repeat",
  "Label",
  "Operator",
  "Keyword",
  "Exception",
  "PreProc",
  "Include",
  "Define",
  "Macro",
  "PreCondit",
  "Type",
  "StorageClass",
  "Structure",
  "Typedef",
  "Special",
  "SpecialChar",
  "Tag",
  "Delimiter",
  "SpecialComment",
  "Debug",
  "Underlined",
  "Ignore",
  "Error",
  "Todo",
}

--- 清空所有语法相关 group
--- 覆盖三类来源：传统正则标准 group + treesitter(@xxx) + LSP 语义(@lsp.xxx)
local function clear_syntax_groups()
  for _, group in ipairs(std_syntax_groups) do
    vim.api.nvim_set_hl(0, group, {})
  end
  -- 所有 @ 前缀 group（包括 treesitter capture 与 LSP 语义 token 的 group）
  for _, group in ipairs(vim.fn.getcompletion("@", "highlight")) do
    vim.api.nvim_set_hl(0, group, {})
  end
  -- 注释颜色由 colors.lua 统一维护，清空后重新应用，保证关闭语法高亮时注释仍着色
  pcall(function()
    require("config.colors").apply_comment()
  end)
end

--- 恢复所有语法 group 的定义（含 @xxx 与 @lsp.xxx 的 link）
--- 有 colorscheme 时重载之；未使用 colorscheme（Neutral 默认）时执行 hi clear
--- 恢复 Neovim 内置默认配色。随后重新应用被配色重置的透明背景与颜色覆盖。
local function restore_syntax_groups()
  if vim.g.colors_name and vim.g.colors_name ~= "" then
    vim.cmd.colorscheme(vim.g.colors_name)
  else
    -- 未使用 colorscheme（Neutral 默认）：hi clear 可恢复 Neovim 默认配色
    vim.cmd("highlight clear")
  end
  -- 恢复配色会重置 UI 覆盖与透明背景，需重新应用
  pcall(function()
    require("config.transparent").reapply()
  end)
  pcall(function()
    require("config.colors").apply()
  end)
end

--- 按需启动/停止所有已加载 buffer 的 treesitter highlighter
--- 语法高亮默认关闭时不启动 highlighter（parser 仍按需服务于折叠/缩进/导航）；
--- 仅在 <leader>us 开启语法高亮时启动，关闭时停止以减少无效高亮计算。
--- @param enable boolean
local function update_treesitter_highlighters(enable)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then
      if enable then
        -- 没有对应 parser 的 buffer 会报错，忽略即可
        pcall(vim.treesitter.start, buf)
      else
        pcall(vim.treesitter.stop, buf)
      end
    end
  end
end

-- -----------------------------------------------------------------------------
-- 公共 API
-- -----------------------------------------------------------------------------

--- 开启/关闭语法高亮（幂等：状态未变化时直接返回）
--- @param enable boolean true 开启，false 关闭
function M.set_enabled(enable)
  if enable == enabled then
    return
  end
  enabled = enable
  if enable then
    vim.lsp.semantic_tokens.enable(true)
    restore_syntax_groups()
    update_treesitter_highlighters(true)
  else
    vim.lsp.semantic_tokens.enable(false)
    clear_syntax_groups()
    update_treesitter_highlighters(false)
  end
end

--- 切换语法高亮
function M.toggle()
  M.set_enabled(not enabled)
end

--- 查询当前语法高亮是否开启
--- @return boolean
function M.is_enabled()
  return enabled
end

--- 应用当前状态（启动时调用）
--- 无条件应用，绕过 set_enabled 的幂等检查，确保初始 group 状态与 enabled 一致。
function M.apply()
  if enabled then
    vim.lsp.semantic_tokens.enable(true)
    restore_syntax_groups()
    update_treesitter_highlighters(true)
  else
    vim.lsp.semantic_tokens.enable(false)
    clear_syntax_groups()
    update_treesitter_highlighters(false)
  end
end

return M
