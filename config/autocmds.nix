{
  autoCmd = [
    {
      event = "FileType";
      pattern = [
        "markdown"
        "tex"
        "plaintex"
        "latex"
        "vimwiki"
      ];
      desc = "Enable conceal for prose/markup filetypes only";
      callback.__raw = ''
        function()
          vim.opt_local.conceallevel = 2
          vim.opt_local.concealcursor = "nc"
          vim.opt_local.wrap = true
          vim.opt_local.linebreak = true
          vim.opt_local.spell = true
        end
      '';
    }
    {
      event = "TextYankPost";
      pattern = [ "*" ];
      desc = "Highlight yanked text";
      callback.__raw = ''
        function()
          vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 })
        end
      '';
    }
    {
      event = "BufReadPost";
      pattern = [ "*" ];
      desc = "Restore last cursor position";
      callback.__raw = ''
        function(args)
          local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
          local lcount = vim.api.nvim_buf_line_count(args.buf)
          if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
          end
        end
      '';
    }
  ];
}
