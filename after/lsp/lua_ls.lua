-- =============================================================================
-- lua_ls 配置（Lua LSP）
--
-- 位于 after/lsp/ 下，会被 vim.lsp.enable("lua_ls") 自动加载并传给服务器。
-- =============================================================================

return {
  settings = {
    Lua = {
      -- 诊断设置
      diagnostics = {
        -- 声明自定义全局变量，避免 lua_ls 报 undefined-global
        globals = { "Snacks" },
      },
      -- 运行时设置
      runtime = {
        -- Neovim 内置 LuaJIT，按 LuaJIT 语法分析
        version = "LuaJIT",
        -- 让 lua-ls 像 Neovim 一样解析模块（见 :h lua-module-load）
        path = {
          "lua/?.lua",
          "lua/?/init.lua",
        },
      },
      -- 工作区设置
      workspace = {
        -- 不提示下载第三方库/检查依赖
        checkThirdParty = false,
        -- 把 Neovim 运行时加入库路径，以识别 vim.* API
        library = {
          vim.env.VIMRUNTIME,
        },
      },
      -- 补全设置
      completion = {
        -- 补全函数调用时用 snippet 占位符替换（配合 Tab 跳转）
        callSnippet = "Replace",
      },
    },
  },
}
