-- =============================================================================
-- 全局按键映射
--
-- 约定：
--   <leader>       = 空格
--   <localleader>  = 反斜杠
--   which-key 分组：<leader>b buffer / c code / g goto / s search /
--                   u ui / w windows
-- 文件类型相关的 LSP 映射在 LspAttach 时按 buffer 注册（见本文件末尾）。
-- =============================================================================

local map = vim.keymap.set

-- 必须在插件创建映射前设置 leader（config 先于 plugins 加载）
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- =============================================================================
-- 基础编辑
-- =============================================================================

-- 插入模式方向键：用 <C-h/j/k/l> 代替方向键，手无需离开主键区
map("i", "<C-h>", "<Left>", { desc = "Move left" })
map("i", "<C-l>", "<Right>", { desc = "Move right" })
map("i", "<C-j>", "<Down>", { desc = "Move down" })
map("i", "<C-k>", "<Up>", { desc = "Move up" })

-- 窗口导航（普通模式 <C-h/j/k/l> 在分屏间移动）
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })

-- 可视模式下缩进后保持选中，方便连续调整缩进
map("v", "<", "<gv", { desc = "Indent left and reselect" })
map("v", ">", ">gv", { desc = "Indent right and reselect" })

-- =============================================================================
-- Buffer 管理
-- =============================================================================

map("n", "<leader>bn", "<cmd>enew<cr>", { desc = "New Buffer" })
map("n", "<leader>bd", "<cmd>bd<cr>", { desc = "Delete Buffer" })
map("n", "]b", "<cmd>bn<cr>", { desc = "Next Buffer" })
map("n", "[b", "<cmd>bp<cr>", { desc = "Previous Buffer" })

-- =============================================================================
-- Window 管理
-- =============================================================================

map("n", "<leader>wd", "<C-w>c", { desc = "Close Window" })
map("n", "<leader>wo", "<C-w>o", { desc = "Close other Window" })
-- 窗口尺寸微调（每次 2 行 / 2 列）
map("n", "<leader>wk", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<leader>wj", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<leader>wl", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<leader>wh", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- =============================================================================
-- Diagnostic 导航
-- =============================================================================

-- 悬浮显示当前行诊断详情
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Float Diagnostic" })
-- 上一个 / 下一个诊断（跳转时同时弹出诊断悬浮窗）
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous Diagnostic" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next Diagnostic" })

-- =============================================================================
-- Diff
-- =============================================================================

-- 对比当前 buffer 与磁盘上已保存的文件（DiffOrig 命令定义见 lua/plugins/init.lua）
map("n", "<leader>ud", "<cmd>DiffOrig<cr>", { desc = "DiffOrig" })

-- =============================================================================
-- flash.nvim —— 快速跳转
-- =============================================================================

-- s：普通跳转（字符/单词标签）；x：可视模式下在选区范围内跳转；o：操作符模式
map({ "n", "x", "o" }, "s", function()
  require("flash").jump()
end, { desc = "Flash" })
-- S：基于 treesitter 节点的跳转
map({ "n", "x", "o" }, "S", function()
  require("flash").treesitter()
end, { desc = "Flash Treesitter" })
-- R：treesitter 搜索（可视 / 操作符模式）
map({ "x", "o" }, "R", function()
  require("flash").treesitter_search()
end, { desc = "Treesitter Search" })
-- r：操作符模式下的远程跳转目标
map("o", "r", function()
  require("flash").remote()
end, { desc = "Remote Flash" })
-- <C-s>：命令行模式下切换 flash 搜索
map({ "c" }, "<c-s>", function()
  require("flash").toggle()
end, { desc = "Toggle Flash Search" })

-- =============================================================================
-- 格式化
-- =============================================================================

-- 按文件类型分发到对应 formatter（具体实现见 lua/config/format.lua）
map("n", "<leader>cf", function()
  require("config.format").format()
end, { desc = "Code Format" })

-- =============================================================================
-- snacks.nvim —— picker / notifier / words / git
-- =============================================================================

-- 文件查找
map("n", "<leader><space>", function()
  Snacks.picker.files()
end, { desc = "Files" })
-- Buffer 列表
map("n", "<leader>sb", function()
  Snacks.picker.buffers()
end, { desc = "Buffers" })
-- 帮助文档搜索
map("n", "<leader>sh", function()
  Snacks.picker.help()
end, { desc = "Help Pages" })
-- 诊断列表
map("n", "<leader>sd", function()
  Snacks.picker.diagnostics()
end, { desc = "Diagnostics" })
-- 全局文本搜索
map("n", "<leader>ss", function()
  Snacks.picker.grep()
end, { desc = "Grep" })
-- 搜索光标下单词（普通模式）或当前选区（可视模式）
map({ "n", "x" }, "<leader>sw", function()
  Snacks.picker.grep_word()
end, { desc = "Visual selection or word" })
-- 通知历史
map("n", "<leader>sn", function()
  Snacks.notifier.show_history()
end, { desc = "Notifications History" })
-- 跳转到下一个 / 上一个 LSP 引用
map("n", "]]", function()
  Snacks.words.jump(vim.v.count1)
end, { desc = "Next Reference" })
map("n", "[[", function()
  Snacks.words.jump(-vim.v.count1)
end, { desc = "Pre Reference" })
-- 悬浮显示当前行 git blame
map("n", "<leader>ub", function()
  Snacks.git.blame_line()
end, { desc = "Git Blame Line" })

-- =============================================================================
-- 补全（原生 vim.lsp.completion）
-- =============================================================================

-- 手动触发补全：<C-Space> 在多数终端会被发送为 NUL（<C-@>），两者都映射以确保可用
map("i", "<C-Space>", function()
  vim.lsp.completion.get()
end, { desc = "Trigger completion" })
map("i", "<C-@>", function()
  vim.lsp.completion.get()
end, { desc = "Trigger completion (C-Space fallback)" })

-- Enter 确认补全项：补全菜单可见时等效 <C-y>（接受选中项），否则执行普通换行
-- 原生默认确认键是 <C-y>，这里改为更顺手的 Enter
map("i", "<CR>", function()
  return vim.fn.pumvisible() == 1 and "<C-y>" or "<CR>"
end, { expr = true, desc = "Accept completion" })

-- Tab / S-Tab：优先在补全菜单上下移动 → 其次跳转 snippet 占位符 → 否则执行普通 Tab
-- expr 映射返回的按键不会被再映射，因此退化为 <Tab> 时不会递归
local function completion_tab_next()
  if vim.fn.pumvisible() == 1 then
    return "<C-n>"
  end
  if vim.snippet.active({ direction = 1 }) then
    return "<Cmd>lua vim.snippet.jump(1)<CR>"
  end
  return "<Tab>"
end
local function completion_tab_prev()
  if vim.fn.pumvisible() == 1 then
    return "<C-p>"
  end
  if vim.snippet.active({ direction = -1 }) then
    return "<Cmd>lua vim.snippet.jump(-1)<CR>"
  end
  return "<Tab>"
end
map({ "i", "s" }, "<Tab>", completion_tab_next, { expr = true, silent = true, desc = "Completion next / snippet jump" })
map(
  { "i", "s" },
  "<S-Tab>",
  completion_tab_prev,
  { expr = true, silent = true, desc = "Completion prev / snippet jump back" }
)

-- =============================================================================
-- LSP buffer 局部映射
-- =============================================================================

-- 移除 Neovim 默认的 gr* 映射（导航已迁移到 <leader>c / <leader>g 分组）
for _, key in ipairs({ "grn", "gra", "grx", "grr", "gri", "grt" }) do
  pcall(vim.keymap.del, "n", key)
  pcall(vim.keymap.del, "x", key)
end

-- 仅在 LSP 附加到 buffer 时注册 buffer 局部映射（避免全局覆盖、无需 LSP 的 buffer 不生效）
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
  callback = function(ev)
    -- <leader>c 代码操作类
    map("n", "<leader>ca", vim.lsp.buf.code_action, { buf = ev.buf, desc = "Code Action" })
    map("n", "<leader>cr", vim.lsp.buf.rename, { buf = ev.buf, desc = "Rename" })
    map("n", "<leader>cl", vim.lsp.codelens.run, { buf = ev.buf, desc = "Run CodeLens" })
    -- <leader>g 跳转类
    map("n", "<leader>gd", vim.lsp.buf.definition, { buf = ev.buf, desc = "Definition" })
    map("n", "<leader>gD", vim.lsp.buf.declaration, { buf = ev.buf, desc = "Declaration" })
    map("n", "<leader>gt", vim.lsp.buf.type_definition, { buf = ev.buf, desc = "Type Definition" })
    map("n", "<leader>gi", vim.lsp.buf.implementation, { buf = ev.buf, desc = "Implementation" })
    map("n", "<leader>gr", vim.lsp.buf.references, { buf = ev.buf, desc = "References" })
  end,
})
