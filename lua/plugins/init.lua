-- =============================================================================
-- 插件声明与配置
--
-- 目录：
--   1. 插件声明（vim.pack.add）
--   2. 自定义命令（DiffOrig）与插件管理命令说明
--   3. which-key.nvim
--   4. LSP（启用 server / 补全 / 自定义命令）
--   5. snacks.nvim（模块配置与自定义 toggle）
--   6. nvim-treesitter（parser 安装与 FileType 集成）
--
-- 插件管理（Neovim 0.13+ 内置）：
--   :packupdate     更新/安装插件
--   :packdel ++all  清理未启用的插件
-- 更新 nvim-treesitter 或其它插件后，如 query 与已装 parser 不匹配，执行 :TSUpdate
-- =============================================================================

-- 把 GitHub 简写展开为完整仓库地址
local gh = function(x)
  return "https://github.com/" .. x
end

-- =============================================================================
-- 1. 插件声明
-- =============================================================================

vim.pack.add({
  -- 配色（默认不使用，保留以便按需启用）
  gh("folke/tokyonight.nvim"),
  gh("ellisonleao/gruvbox.nvim"),
  -- 按键提示 / 快速跳转 / UI 套件
  gh("folke/which-key.nvim"),
  gh("folke/flash.nvim"),
  gh("folke/snacks.nvim"),
  -- 图标（snacks 优先使用 mini.icons，nvim-web-devicons 作为兜底）
  gh("nvim-tree/nvim-web-devicons"),
  gh("nvim-mini/mini.icons"),
  -- LSP 配置与语法树
  gh("neovim/nvim-lspconfig"),
  gh("nvim-treesitter/nvim-treesitter"),
  -- Git 集成（plugin/gitsigns.lua 会自动调用 setup()）
  gh("lewis6991/gitsigns.nvim"),
})

-- 未使用 colorscheme（Neutral 风格）；需要恢复主题时取消注释
-- vim.cmd.colorscheme("tokyonight-storm")
-- 内置的撤销历史可视化插件（按需启用）
-- vim.cmd.packadd("nvim.undotree")

-- =============================================================================
-- 2. 自定义命令与插件管理
-- =============================================================================

--- :DiffOrig —— 对比当前 buffer 与磁盘上已保存的文件
--- 左侧为当前 buffer，右侧为磁盘文件内容（只读的 nofile buffer + diffthis）
vim.api.nvim_create_user_command("DiffOrig", function()
  -- 获取当前缓冲区的文件名（未命名 buffer 无法读取磁盘文件）
  local filename = vim.api.nvim_buf_get_name(0)
  if filename == "" then
    vim.notify("Current buffer has no file name, please save first.", vim.log.levels.ERROR)
    return
  end

  -- 垂直分割新窗口，设置 buftype=nofile（不关联文件，避免写入磁盘）
  vim.cmd("vert new")
  vim.cmd("set buftype=nofile")

  -- 读取原文件内容（使用 ++edit 避免编码相关的警告）
  vim.cmd("read ++edit " .. vim.fn.fnameescape(filename))
  -- 删除 read 产生的第一行空行
  vim.cmd("0d_")

  -- 两个窗口均启用 diff 对比：先标记新窗口，切回原窗口再标记
  vim.cmd("diffthis")
  vim.cmd("wincmd p")
  vim.cmd("diffthis")
end, {
  desc = "Diff current buffer against saved file",
})

-- 插件管理使用内置命令（Neovim 0.13+）：
--   :packupdate     更新/安装插件
--   :packdel ++all  清理未启用的插件

-- =============================================================================
-- 3. which-key.nvim —— 按键提示
-- =============================================================================

local wk = require("which-key")
wk.setup({
  -- 使用 helix 风格的紧凑布局
  preset = "helix",
  icons = {
    -- 禁用所有 mapping 图标（保持素净）
    mappings = false,
  },
  win = {
    border = "none", -- 无边框
    padding = { 1, 2 }, -- 上下 1 行、左右 2 列内边距
  },
})

-- 注册分组名称，供 which-key 展示
wk.add({
  {
    mode = { "n", "v" },
    { "]", group = "next" },
    { "[", group = "previous" },
    { "<leader>b", group = "buffer" },
    { "<leader>c", group = "code" },
    -- { "<leader>f", group = "find" },
    { "<leader>g", group = "goto" },
    { "<leader>s", group = "search" },
    { "<leader>u", group = "ui" },
    { "<leader>w", group = "windows" },
  },
})

-- =============================================================================
-- 4. LSP
-- =============================================================================

-- 启用语言服务器（配置来自 nvim-lspconfig + after/lsp/ 下的覆盖）
vim.lsp.enable({ "lua_ls", "clangd", "ty", "ruff", "ts_ls", "marksman" })

-- lua_ls 补全函数时会发送 VS Code 的命令 editor.action.triggerParameterHints，
-- 这里将其映射到 Neovim 的签名帮助悬浮窗
vim.lsp.commands["editor.action.triggerParameterHints"] = function()
  vim.lsp.buf.signature_help()
end

-- 原生 LSP 补全（Neovim 内置 vim.lsp.completion），附加到 buffer 时启用
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, ev.data.client_id, ev.buf, {
        -- 根据服务器声明的 triggerCharacters 自动触发补全
        autotrigger = true,
        -- commit_characters（0.13 新增，默认 true）：输入服务器声明的提交字符
        -- （如 . ( [ 等）会自动确认当前选中项并插入该字符，等价于先 <C-y> 再输入。
        -- 这里保持默认；如需关闭可显式设置 commit_characters = false。
        -- convert：把 LSP CompletionItem 转换为 complete-items；
        -- 去掉 kind（Keyword/Snippet 等），只保留单词 label 和右侧 menu 说明
        convert = function(item)
          return { abbr = item.label, kind = "" }
        end,
      })
    end
  end,
})

-- =============================================================================
-- 5. snacks.nvim
-- =============================================================================

require("snacks").setup({
  -- 大文件优化：自动关闭 treesitter/语法高亮等重特性
  bigfile = { enabled = true },
  -- -- 缩进参考线（默认关闭，可通过 <leader>ui 手动开启）
  -- indent = { enabled = true },
  -- 输入框（vim.ui.input 等）
  input = { enabled = true },
  -- 模糊查找 picker
  picker = {
    enabled = true,
    -- 自定义 picker 布局：左下方输入框 + 列表
    layout = {
      layout = {
        box = "vertical",
        border = "none",
        backdrop = false, -- 不显示遮罩
        row = -1, -- 贴近底部
        col = 0,
        width = 0.4, -- 宽度占 40%
        height = 0.3, -- 高度占 30%
        { win = "input", height = 1, border = "vpad" },
        { win = "list", border = "hpad" },
      },
    },
    icons = {
      -- 文件列表不显示文件图标（保持素净）
      files = { enabled = false },
    },
  },
  -- 右上角通知
  notifier = { enabled = true },
  -- 各悬浮窗口的样式（无遮罩、vpad 边框留白）
  styles = {
    blame_line = { border = "vpad", backdrop = false },
    notification = { border = "vpad" },
    notification_history = { border = "vpad", backdrop = false },
  },
  -- :e 打开文件时不弹窗，直接打开（quickfile）
  quickfile = { enabled = true },
  -- 代码作用域（缩进范围）识别
  scope = { enabled = true },
  -- 平滑滚动
  scroll = { enabled = true },
  -- 自定义状态列（配合 laststatus=0 的无状态栏风格）
  statuscolumn = { enabled = true },
  -- 光标下单词高亮与引用跳转（[[ / ]]）
  words = { enabled = true },
})

-- 内置 toggle：显示当前状态并绑定 <leader>u* 快捷键
Snacks.toggle.inlay_hints():map("<leader>uh") -- 内联提示（inlay hints）
Snacks.toggle.indent():map("<leader>ui") -- 缩进参考线
Snacks.toggle.diagnostics():map("<leader>ud") -- 诊断显示

-- 自定义 toggle：Git Blame（读取/切换 gitsigns 的 current_line_blame）
Snacks.toggle
  .new({
    id = "git_blame",
    name = "Git Blame",
    get = function()
      return require("gitsigns.config").config.current_line_blame
    end,
    set = function(state)
      require("gitsigns").toggle_current_line_blame(state)
    end,
  })
  :map("<leader>ub")

-- 自定义 toggle：语法高亮（调用 config.highlight 的开关）
Snacks.toggle
  .new({
    id = "syntax_highlight",
    name = "Syntax Highlight",
    get = function()
      return require("config.highlight").is_enabled()
    end,
    set = function(state)
      require("config.highlight").set_enabled(state)
    end,
  })
  :map("<leader>us")

-- 自定义 toggle：透明背景（调用 config.transparent 的开关）
Snacks.toggle
  .new({
    id = "transparent",
    name = "Transparent Background",
    get = function()
      return require("config.transparent").is_enabled()
    end,
    set = function(state)
      require("config.transparent").set_enabled(state)
    end,
  })
  :map("<leader>ut")

-- =============================================================================
-- 6. nvim-treesitter
-- =============================================================================

-- 需要安装的 parser 列表：
--   markdown_inline / regex 是注入用 parser，不是独立 filetype
local ensure_installed = {
  "bash",
  "c",
  "cpp",
  "lua",
  "markdown",
  "markdown_inline",
  "query",
  "python",
  "regex",
  "rust",
  "vim",
  "vimdoc",
}

-- 安装缺失的 parser（已安装的不会更新；更新插件后需手动执行 :TSUpdate）
require("nvim-treesitter").install(ensure_installed)

-- 仅真正的 filetype 触发 treesitter（排除 markdown_inline / regex）
local ts_filetypes = vim.tbl_filter(function(ft)
  return ft ~= "markdown_inline" and ft ~= "regex"
end, ensure_installed)

-- 折叠选项（foldmethod/foldexpr）是窗口局部的：每次 FileType 先复位为按缩进折叠，
-- 避免同一窗口切换到非 treesitter 文件时残留 expr 折叠。
vim.api.nvim_create_autocmd("FileType", {
  callback = function()
    vim.wo.foldmethod = "indent"
    vim.wo.foldexpr = "0"
  end,
})

-- 对 treesitter 支持的 filetype：启动高亮、按语法树折叠、使用 treesitter 缩进
vim.api.nvim_create_autocmd("FileType", {
  pattern = ts_filetypes,
  callback = function()
    vim.treesitter.start()
    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.wo.foldmethod = "expr"
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})
