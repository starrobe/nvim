-- =============================================================================
-- 代码格式化
--
-- 按当前 buffer 的 filetype 分发到具体 formatter：
--   - 登记在 formatters 表中的语言：调用对应 CLI 工具（通过 stdin/stdout 重写 buffer）
--   - 未登记的语言：回退到 LSP 格式化（vim.lsp.buf.format）
--
-- 添加新语言：用 make_stdin_formatter({ "命令", "固定参数" }) 生成函数，
-- 再登记到 formatters[filetype] 即可。
--
-- 注意：Neovim 0.13+ 的 vim.async 在 await 恢复后处于 fast event context，
-- 不能直接调用 buffer API，因此写回 buffer 前用 vim.schedule 切回主事件循环。
-- =============================================================================

local M = {}

--- 生成通用 stdin formatter
--- 把当前 buffer 内容通过 stdin 交给 CLI，成功（退出码 0）后用 stdout 替换 buffer。
---
--- @param base_cmd string[] 命令及固定参数（不含 --stdin-filepath 和末尾的 "-"）
--- @return fun() 可调用的格式化函数
local function make_stdin_formatter(base_cmd)
  return function()
    local file = vim.api.nvim_buf_get_name(0)
    local args = vim.deepcopy(base_cmd)
    -- 把文件路径传给工具，便于其按路径/语言自动识别配置
    if file ~= "" then
      vim.list_extend(args, { "--stdin-filepath", file })
    end
    -- 末尾 "-"：要求工具从 stdin 读取源码
    vim.list_extend(args, { "-" })

    -- 捕获发起格式化的 buffer：await 期间可能切换 buffer，不能写回当前的 0 号 buffer
    local bufnr = vim.api.nvim_get_current_buf()
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

    -- vim.async（0.13+）：以协程方式等待子进程结束，替代回调函数
    vim.async.run(function()
      -- pawait：进程启动失败（如命令不存在）时不抛错，返回 ok=false 与错误信息
      -- 参数 3 表示 vim.system 的回调在第三个参数位置（cmd, opts, on_exit）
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
          -- 去掉末尾换行后按行切分，整体替换 buffer 内容
          vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, vim.split(out.stdout:gsub("\n$", ""), "\n", { plain = true }))
        else
          -- 进程未启动（ok=false）时 out 是错误信息字符串；否则取 stderr
          local err = ok and (out.stderr or "") or tostring(out)
          vim.notify("格式化失败: " .. err, vim.log.levels.ERROR)
        end
      end)
    end)
  end
end

-- -----------------------------------------------------------------------------
-- formatter 注册表：filetype -> 格式化函数
-- -----------------------------------------------------------------------------
local formatters = {}

-- Lua：stylua，2 空格缩进（与 after/ftplugin/lua.lua 保持一致）
formatters.lua = make_stdin_formatter({ "stylua", "--indent-type", "Spaces", "--indent-width", "2" })

-- JS / TS / Vue：oxfmt（prettier 兼容）
for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" }) do
  formatters[ft] = make_stdin_formatter({ "oxfmt" })
end

--- 格式化当前 buffer（入口函数，供 <leader>cf 调用）
--- 已登记的语言使用对应 CLI formatter，其余语言走 LSP 格式化。
function M.format()
  local formatter = formatters[vim.bo.filetype]
  if formatter then
    formatter()
  else
    vim.lsp.buf.format()
  end
end

return M
