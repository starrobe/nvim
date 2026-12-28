-- =============================================================================
-- clangd 配置（C / C++ LSP）
--
-- 位于 after/lsp/ 下，会被 vim.lsp.enable("clangd") 自动加载并传给服务器。
-- =============================================================================

return {
  cmd = {
    "clangd",
    "--background-index", -- 在后台建立项目索引，加快跳转
    "--clang-tidy", -- 启用 clang-tidy 诊断检查
    "--header-insertion=iwyu", -- 补全头文件时按 include-what-you-use 规则插入
    "--completion-style=detailed", -- 补全时显示更详细的函数签名信息
  },
}
