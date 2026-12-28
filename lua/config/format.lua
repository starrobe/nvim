-- =============================================================================
-- 格式化：按文件类型分发到具体 formatter
-- 未列出的语言统一走 LSP format（vim.lsp.buf.format）
-- 添加新语言：用 make_stdin_formatter 生成函数，加进 formatters 表即可
-- =============================================================================

local M = {}

-- 通用 stdin formatter：把 buffer 内容交给 CLI，成功后替换
-- base_cmd：命令 + 固定参数（不含 --stdin-filepath 和 -）
local function make_stdin_formatter(base_cmd)
  return function()
    local file = vim.api.nvim_buf_get_name(0)
    local args = vim.deepcopy(base_cmd)
    if file ~= "" then
      vim.list_extend(args, { "--stdin-filepath", file })
    end
    vim.list_extend(args, { "-" }) -- 从 stdin 读取
    -- 捕获发起格式化的 buffer，避免 await 期间切换 buffer 后写错目标
    local bufnr = vim.api.nvim_get_current_buf()
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    -- vim.async（0.13+）替代 vim.system 回调：await 子进程结果，代码更线性且天然支持取消
    vim.async.run(function()
      local ok, out = vim.async.pawait(3, vim.system, args, {
        stdin = lines,
        text = true,
      })
      -- await 恢复后处于 fast event context，需 schedule 后才能调用 buffer API
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(bufnr) then
          return
        end
        if ok and out.code == 0 then
          vim.api.nvim_buf_set_lines(
            bufnr,
            0,
            -1,
            false,
            vim.split(out.stdout:gsub("\n$", ""), "\n", { plain = true })
          )
        else
          local err = ok and (out.stderr or "") or tostring(out)
          vim.notify("格式化失败: " .. err, vim.log.levels.ERROR)
        end
      end)
    end)
  end
end

local formatters = {}

-- Lua：stylua（2 空格，见 after/ftplugin/lua.lua）
formatters.lua = make_stdin_formatter({ "stylua", "--indent-type", "Spaces", "--indent-width", "2" })

-- JS/TS/Vue：oxfmt（prettier 兼容）
for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" }) do
  formatters[ft] = make_stdin_formatter({ "oxfmt" })
end

function M.format()
  local formatter = formatters[vim.bo.filetype]
  if formatter then
    formatter()
  else
    vim.lsp.buf.format()
  end
end

return M
