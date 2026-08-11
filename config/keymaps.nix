{ pkgs, ... }:
let
  mkFlycheck = scope: ''
    function()
      local clients = vim.lsp.get_clients({ bufnr = 0, name = "rust_analyzer" })
      if #clients == 0 then
        vim.notify("rust-analyzer is not attached to this buffer", vim.log.levels.WARN)
        return
      end
      local params = ${
        if scope == "file" then
          "{ textDocument = vim.lsp.util.make_text_document_params() }"
        else
          "vim.empty_dict()"
      }
      for _, client in ipairs(clients) do
        client:notify("rust-analyzer/runFlycheck", params)
      end
      vim.notify("rust-analyzer: checking ${scope}...", vim.log.levels.INFO)
    end
  '';

  clearFlycheck = ''
    function()
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0, name = "rust_analyzer" })) do
        if not pcall(function() client:notify("rust-analyzer/clearFlycheck", vim.empty_dict()) end) then
          client.notify("rust-analyzer/clearFlycheck", vim.empty_dict())
        end
      end
      vim.notify("rust-analyzer: check diagnostics cleared", vim.log.levels.INFO)
    end
  '';

  smartBufDelete = ''
    function()
      local cur = vim.api.nvim_get_current_buf()

      if vim.bo[cur].modified then
        local choice = vim.fn.confirm("Buffer has unsaved changes.", "&Save\n&Discard\n&Cancel", 3)
        if choice == 1 then
          vim.cmd("write")
        elseif choice ~= 2 then
          return
        end
      end

      local target = nil
      local alt = vim.fn.bufnr("#")
      if alt ~= -1 and alt ~= cur and vim.api.nvim_buf_is_loaded(alt) and vim.bo[alt].buflisted then
        target = alt
      else
        for _, b in ipairs(vim.api.nvim_list_bufs()) do
          if b ~= cur and vim.bo[b].buflisted and vim.api.nvim_buf_is_loaded(b) then
            target = b
            break
          end
        end
      end

      if target == nil then
        target = vim.api.nvim_create_buf(true, false)
      end

      for _, win in ipairs(vim.fn.win_findbuf(cur)) do
        vim.api.nvim_win_set_buf(win, target)
      end

      pcall(vim.api.nvim_buf_delete, cur, { force = true })
    end
  '';
in
{
  keymaps = [
    {
      mode = "n";
      key = "<leader>?";
      action.__raw = "function() _G.CheatsheetOpen() end";
      options = {
        desc = "Help: show all keymaps (grouped cheatsheet)";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>fk";
      action = "<cmd>Telescope keymaps<CR>";
      options = {
        desc = "Help: fuzzy-search keymaps (Telescope)";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>fh";
      action = "<cmd>Telescope help_tags<CR>";
      options = {
        desc = "Help: search Neovim help tags";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>fo";
      action.__raw = ''
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end
      '';
      options = {
        desc = "Format: run conform on this buffer";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<S-l>";
      action = "<cmd>bnext<CR>";
      options = {
        desc = "Buffer: go to next";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<S-h>";
      action = "<cmd>bprevious<CR>";
      options = {
        desc = "Buffer: go to previous";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>x";
      action.__raw = smartBufDelete;
      options = {
        desc = "Buffer: close (keeps window layout, prompts if unsaved)";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>bb";
      action = "<cmd>Telescope buffers<CR>";
      options = {
        desc = "Buffer: pick from open buffers";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>ff";
      action = "<cmd>Telescope find_files<CR>";
      options = {
        desc = "Find: files by name (includes hidden)";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>fg";
      action = "<cmd>Telescope live_grep<CR>";
      options = {
        desc = "Find: text across the project (ripgrep)";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>fr";
      action = ''<cmd>lua require("telescope.builtin").oldfiles()<CR>'';
      options = {
        desc = "Find: recently opened files";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<C-c>";
      action = "<cmd>%y+<CR>";
      options = {
        desc = "Yank: whole buffer to system clipboard";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>th";
      action = ''<cmd>lua require("telescope.builtin").colorscheme({ enable_preview = true })<CR>'';
      options = {
        desc = "Toggle: pick colorscheme (live preview)";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>ln";
      action.__raw = ''
        function()
          vim.o.relativenumber = not vim.o.relativenumber
        end
      '';
      options = {
        desc = "Toggle: relative line numbers on/off";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>ns";
      action = "<cmd>nohlsearch<CR>";
      options = {
        desc = "Search: clear the match highlight";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<Esc>";
      action = "<cmd>nohlsearch<CR>";
      options = {
        desc = "Search: clear the match highlight";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<C-n>";
      action = "<cmd>NvimTreeToggle<CR>";
      options = {
        desc = "Explorer: toggle the file tree";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>e";
      action = ''<cmd>lua if require("nvim-tree.view").is_visible() then require("nvim-tree.api").tree.focus() else vim.cmd("NvimTreeOpen") end<CR>'';
      options = {
        # Was <C-a>, which shadows increment-number.
        desc = "Explorer: open the file tree and focus it";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>ao";
      action = "<cmd>AerialToggle<CR>";
      options = {
        desc = "Explorer: toggle the Aerial symbol outline";
        silent = true;
      };
    }
    {
      mode = [
        "n"
        "i"
        "v"
        "s"
        "t"
      ];
      key = "<M-i>";
      action = ''<Cmd>exe v:count1 . "ToggleTerm direction=float"<CR>'';
      options = {
        desc = "Terminal: toggle floating (prefix a count for term N)";
        silent = true;
      };
    }
    {
      mode = [
        "n"
        "i"
        "v"
        "s"
        "t"
      ];
      key = "<M-h>";
      action = ''<Cmd>exe v:count1 . "ToggleTerm direction=horizontal"<CR>'';
      options = {
        desc = "Terminal: toggle horizontal split";
        silent = true;
      };
    }
    {
      mode = [
        "n"
        "i"
        "v"
        "s"
        "t"
      ];
      key = "<M-v>";
      action = ''<Cmd>exe v:count1 . "ToggleTerm direction=vertical"<CR>'';
      options = {
        desc = "Terminal: toggle vertical split";
        silent = true;
      };
    }
    {
      mode = [
        "n"
        "i"
        "v"
        "s"
        "t"
      ];
      key = "<M-t>";
      action = ''<Cmd>exe v:count1 . "ToggleTerm direction=tab"<CR>'';
      options = {
        desc = "Terminal: toggle full tab";
        silent = true;
      };
    }
    {
      mode = "t";
      key = "<Esc><Esc>";
      action = ''<C-\><C-n>'';
      options = {
        desc = "Terminal: leave insert and return to normal mode";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gg";
      action = "<cmd>LazyGit<CR>";
      options = {
        desc = "Git: open LazyGit";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gb";
      action = ''<cmd>lua require("gitsigns").blame_line({ full = true })<CR>'';
      options = {
        desc = "Git: blame the current line";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>gp";
      action = ''<cmd>lua require("gitsigns").preview_hunk()<CR>'';
      options = {
        desc = "Git: preview the hunk under the cursor";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "K";
      action.__raw = "vim.lsp.buf.hover";
      options = {
        desc = "LSP: show hover documentation for the symbol";
        silent = true;
      };
    }
    {
      mode = "i";
      key = "<C-k>";
      action.__raw = "vim.lsp.buf.signature_help";
      options = {
        desc = "LSP: show function signature while typing args";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "gd";
      action.__raw = "vim.lsp.buf.definition";
      options = {
        desc = "Goto: definition of the symbol under cursor";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "gD";
      action.__raw = "vim.lsp.buf.declaration";
      options = {
        desc = "Goto: declaration (header/extern, not the body)";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "gi";
      action.__raw = "vim.lsp.buf.implementation";
      options = {
        desc = "Goto: implementation of a trait/interface method";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "gr";
      action = "<cmd>Telescope lsp_references<CR>";
      options = {
        desc = "Goto: list every reference to this symbol";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>ca";
      action.__raw = "vim.lsp.buf.code_action";
      options = {
        desc = "Code: show available quick fixes and refactors";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>cr";
      action.__raw = "vim.lsp.buf.rename";
      options = {
        desc = "Code: rename symbol across the project";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>ss";
      action = "<cmd>Telescope lsp_document_symbols<CR>";
      options = {
        desc = "Symbols: search within this file";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>sw";
      action = "<cmd>Telescope lsp_workspace_symbols<CR>";
      options = {
        desc = "Symbols: search across the whole workspace";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>dd";
      action.__raw = ''
        function()
          vim.diagnostic.open_float({ scope = "line", border = "rounded", source = true })
        end
      '';
      options = {
        desc = "Diagnostics: show full message for this line";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>dl";
      action = "<cmd>Trouble diagnostics toggle<CR>";
      options = {
        desc = "Diagnostics: toggle the Trouble list for the project";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "]d";
      action.__raw = "function() vim.diagnostic.jump({ count = 1, float = true }) end";
      options = {
        desc = "Next: diagnostic";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "[d";
      action.__raw = "function() vim.diagnostic.jump({ count = -1, float = true }) end";
      options = {
        desc = "Previous: diagnostic";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>rc";
      action.__raw = mkFlycheck "file";
      options = {
        desc = "Rust: run cargo clippy on this file's crate";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>rw";
      action.__raw = mkFlycheck "workspace";
      options = {
        desc = "Rust: run cargo clippy on the whole workspace";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>rC";
      action.__raw = clearFlycheck;
      options = {
        desc = "Rust: clear all check diagnostics";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<C-h>";
      action = "<cmd>wincmd h<CR>";
      options = {
        desc = "Window: focus the split to the left";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<C-l>";
      action = "<cmd>wincmd l<CR>";
      options = {
        desc = "Window: focus the split to the right";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<C-j>";
      action = "<cmd>wincmd j<CR>";
      options = {
        desc = "Window: focus the split below";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<C-k>";
      action = "<cmd>wincmd k<CR>";
      options = {
        desc = "Window: focus the split above";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>md";
      action = "<cmd>Markview splitToggle<CR>";
      options = {
        desc = "Markdown: toggle the rendered split preview";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>mp";
      action.__raw = ''
        function()
          require("nabla").popup()
        end
      '';
      options = {
        desc = "Markdown: render the LaTeX math block at the cursor";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<A-Up>";
      action = "<cmd>m .-2<CR>==";
      options = {
        desc = "Edit: move this line up (re-indents)";
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<A-Down>";
      action = "<cmd>m .+1<CR>==";
      options = {
        desc = "Edit: move this line down (re-indents)";
        silent = true;
      };
    }
    {
      mode = "i";
      key = "<A-Up>";
      action = "<Esc><cmd>m .-2<CR>==gi";
      options = {
        desc = "Edit: move this line up, stay in insert";
        silent = true;
      };
    }
    {
      mode = "i";
      key = "<A-Down>";
      action = "<Esc><cmd>m .+1<CR>==gi";
      options = {
        desc = "Edit: move this line down, stay in insert";
        silent = true;
      };
    }
    {
      mode = "v";
      key = "<A-Up>";
      action = ":m '<-2<CR>gv=gv";
      options = {
        desc = "Edit: move the selection up, keep it selected";
        silent = true;
      };
    }
    {
      mode = "v";
      key = "<A-Down>";
      action = ":m '>+1<CR>gv=gv";
      options = {
        desc = "Edit: move the selection down, keep it selected";
        silent = true;
      };
    }
    {
      mode = "v";
      key = "<";
      action = "<gv";
      options = {
        desc = "Edit: indent left without losing the selection";
        silent = true;
      };
    }
    {
      mode = "v";
      key = ">";
      action = ">gv";
      options = {
        desc = "Edit: indent right without losing the selection";
        silent = true;
      };
    }
  ];

  extraConfigLua = ''
    vim.cmd([[cnoreabbrev <expr> W ((getcmdtype() == ':' && getcmdline() ==# 'W') ? 'w !sudo tee % > /dev/null' : 'W')]])
    vim.cmd([[cnoreabbrev <expr> Q ((getcmdtype() == ':' && getcmdline() ==# 'Q') ? 'q!' : 'Q')]])
    vim.cmd([[cnoreabbrev <expr> Wq ((getcmdtype() == ':' && getcmdline() ==# 'Wq') ? 'wq' : 'Wq')]])
  '';

  extraPlugins = [
    pkgs.vimPlugins.nabla-nvim
  ];
}
