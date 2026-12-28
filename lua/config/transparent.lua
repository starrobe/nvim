-- =============================================================================
-- 透明背景开关
--
-- 背景：Vim/vi 默认不设置背景色，因此能透出终端背景；而 Neovim 的
-- colorscheme 通常会给 Normal 等 group 设置不透明背景色，遮住终端透明。
--
-- 实现思路：在渲染层把「编辑器背景」相关 group 的背景色清为 NONE，
-- 并把原始值保存在 saved 表中，关闭时按保存值还原。
--   - 不依赖重载 colorscheme
--   - 不影响其它 UI 高亮（搜索、选区、diff、浮动窗口等保持原样）
-- =============================================================================

local M = {}

-- 当前状态：默认开启透明背景（Neutral 风格）
local enabled = true

-- -----------------------------------------------------------------------------
-- 需要透明的编辑器背景 group
-- -----------------------------------------------------------------------------
local bg_groups = {
  "Normal", -- 正文背景
  "NormalNC", -- 非当前窗口背景
  "SignColumn", -- 符号列（gitsigns 等）
  "FoldColumn", -- 折叠列
  "TabLineFill", -- 标签页空白处
}

-- 保存的原始背景色：group -> 颜色值（供关闭透明时还原）
local saved = {}

--- 保存原始背景色并清空，使背景透明
local function clear_bg()
  saved = {}
  for _, group in ipairs(bg_groups) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    saved[group] = hl.bg
    if hl.bg then
      -- update = true：只更新 bg，保留该 group 的其它属性（如 fg）
      vim.api.nvim_set_hl(0, group, { bg = "NONE", update = true })
    end
  end
end

--- 按保存值还原背景色
local function restore_bg()
  for _, group in ipairs(bg_groups) do
    local bg = saved[group]
    if bg then
      vim.api.nvim_set_hl(0, group, { bg = bg, update = true })
    end
  end
  saved = {}
end

-- -----------------------------------------------------------------------------
-- 公共 API
-- -----------------------------------------------------------------------------

--- 开启/关闭透明背景（幂等：状态未变化时直接返回）
--- @param enable boolean true 开启透明，false 还原背景
function M.set_enabled(enable)
  if enable == enabled then
    return
  end
  enabled = enable
  if enable then
    clear_bg()
  else
    restore_bg()
  end
end

--- 切换透明背景
function M.toggle()
  M.set_enabled(not enabled)
end

--- 重新应用当前状态（供其它模块重载配色后调用，避免透明被覆盖）
function M.reapply()
  if enabled then
    clear_bg()
  end
end

--- 查询当前透明背景是否开启
--- @return boolean
function M.is_enabled()
  return enabled
end

--- 应用当前状态（启动时调用）
--- 无条件应用，绕过 set_enabled 的幂等检查，确保初始 group 状态与 enabled 一致。
function M.apply()
  if enabled then
    clear_bg()
  else
    restore_bg()
  end
end

return M
