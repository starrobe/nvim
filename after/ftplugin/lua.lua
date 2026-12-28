-- =============================================================================
-- Lua 文件类型的缩进覆盖（ftplugin）
--
-- 仅对 filetype=lua 的 buffer 生效，覆盖 options.lua 中全局的 4 空格缩进。
-- 如需调整 stylua 格式化结果，请同步修改 lua/config/format.lua 中的参数。
-- =============================================================================

-- 使用 2 空格缩进（符合 Lua 社区惯例）
vim.bo.shiftwidth = 2
vim.bo.tabstop = 2
vim.bo.softtabstop = 2
vim.bo.expandtab = true
