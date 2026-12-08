return {
  "OXY2DEV/markview.nvim",
  ft = { "markdown", "md" },
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
  },
  init = function()
    -- Render LSP hover and signature help popups with markview. Markview skips
    -- "nofile" buffers on its own, so these floats are rendered on demand.
    vim.api.nvim_create_autocmd("LspAttach", {
      once = true,
      callback = function()
        local open_floating_preview = vim.lsp.util.open_floating_preview
        ---@diagnostic disable-next-line: duplicate-set-field
        vim.lsp.util.open_floating_preview = function(contents, syntax, opts, ...)
          local buf, win = open_floating_preview(contents, syntax, opts, ...)
          local is_lsp_float = syntax == "markdown"
            and win
            and vim.api.nvim_win_is_valid(win)
            and vim.w[win].lsp_floating_bufnr ~= nil
            and vim.api.nvim_win_get_buf(win) == buf
          if is_lsp_float then
            local ok, markview = pcall(require, "markview")
            if ok then
              -- Markview places signs; an auto sign column would narrow the
              -- popup and wrap its full-width rules.
              vim.wo[win].signcolumn = "no"
              -- Keep the cursor line rendered when the popup is focused.
              vim.wo[win].concealcursor = "n"
              -- Same look as markdown files, minus the heading level icon.
              local headings = {}
              for level = 1, 6 do
                headings["heading_" .. level] = { icon = "" }
              end
              local config = vim.tbl_deep_extend(
                "force",
                require("markview.spec").config,
                { markdown = { headings = headings } }
              )
              pcall(markview.render, buf, { enable = true, hybrid_mode = false }, config)
            end
          end
          return buf, win
        end
      end,
    })
  end,
  config = function()
    require("markview").setup({
      experimental = {
        check_rtp = false, -- Disable the warning if issues persist
      },
      preview = {
        icon_provider = "internal", -- Use devicons for file icons
        enable = true,
        filetypes = { "markdown", "md" },
      },
    })
  end,
}
