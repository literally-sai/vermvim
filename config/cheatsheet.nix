{
  extraConfigLua = ''
    local MODES = { "n", "i", "v", "x", "s", "o", "t", "c" }

    local MODE_LABEL = {
      n = "normal", i = "insert", v = "visual", x = "visual-block",
      s = "select", o = "operator", t = "terminal", c = "command",
    }

    local function pretty_lhs(lhs)
      local ok, out = pcall(vim.fn.keytrans, lhs)
      if not ok or out == nil then
        out = lhs
      end
      local leader = vim.g.mapleader
      if leader == " " then
        if out:sub(1, 1) == " " then
          out = "<leader>" .. out:sub(2)
        elseif out:sub(1, 7) == "<Space>" then
          out = "<leader>" .. out:sub(8)
        end
      elseif type(leader) == "string" and leader ~= "" and out:sub(1, #leader) == leader then
        out = "<leader>" .. out:sub(#leader + 1)
      end
      return out
    end

    local function collect(mode_filter)
      local seen, items = {}, {}

      local function add(map, mode)
        if not map.desc or map.desc == "" then
          return
        end
        local lhs = pretty_lhs(map.lhs)
        local id = mode .. "\0" .. lhs .. "\0" .. map.desc
        if seen[id] then
          return
        end
        seen[id] = true
        local cat, action = map.desc:match("^([^:]+):%s*(.+)$")
        if not cat then
          cat, action = "General", map.desc
        end
        items[#items + 1] = { mode = mode, lhs = lhs, cat = cat, action = action }
      end

      for _, mode in ipairs(MODES) do
        if mode_filter == nil or mode_filter == mode then
          for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
            add(map, mode)
          end
          -- Buffer-local maps: LSP attach, nvim-tree, vimtex, terminal, etc.
          for _, map in ipairs(vim.api.nvim_buf_get_keymap(0, mode)) do
            add(map, mode)
          end
        end
      end
      return items
    end

    local function build(items)
      local groups, order = {}, {}
      local keyw = 8
      for _, it in ipairs(items) do
        if not groups[it.cat] then
          groups[it.cat] = {}
          order[#order + 1] = it.cat
        end
        table.insert(groups[it.cat], it)
        if #it.lhs > keyw then
          keyw = #it.lhs
        end
      end
      keyw = math.min(keyw, 26)
      table.sort(order)

      local lines, marks = {}, {}
      local function push(text, hl, from, to)
        lines[#lines + 1] = text
        if hl then
          marks[#marks + 1] = { row = #lines - 1, from = from or 0, to = to or #text, hl = hl }
        end
      end

      push(("  %d mappings  ·  / to search  ·  q to close"):format(#items), "Comment")
      push("")

      for _, cat in ipairs(order) do
        local entries = groups[cat]
        table.sort(entries, function(a, b)
          if a.lhs == b.lhs then
            return a.mode < b.mode
          end
          return a.lhs < b.lhs
        end)
        push("  " .. cat, "Title")
        for _, it in ipairs(entries) do
          local pad = string.rep(" ", math.max(1, keyw - #it.lhs + 2))
          local mode_tag = "[" .. it.mode .. "]"
          local text = "    " .. it.lhs .. pad .. mode_tag .. "  " .. it.action

          local key_from = 4
          local key_to = key_from + #it.lhs
          local mode_from = key_to + #pad
          local mode_to = mode_from + #mode_tag

          lines[#lines + 1] = text
          local row = #lines - 1
          marks[#marks + 1] = { row = row, from = key_from, to = key_to, hl = "Identifier" }
          marks[#marks + 1] = { row = row, from = mode_from, to = mode_to, hl = "Comment" }
        end
        push("")
      end
      return lines, marks
    end

    function _G.CheatsheetOpen(mode_filter)
      if mode_filter and not MODE_LABEL[mode_filter] then
        vim.notify("Unknown mode: " .. mode_filter, vim.log.levels.ERROR)
        return
      end

      local items = collect(mode_filter)
      if #items == 0 then
        vim.notify("No described keymaps found", vim.log.levels.WARN)
        return
      end

      local lines, marks = build(items)
      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

      local ns = vim.api.nvim_create_namespace("cheatsheet")
      for _, m in ipairs(marks) do
        pcall(vim.api.nvim_buf_set_extmark, buf, ns, m.row, m.from, {
          end_col = m.to,
          hl_group = m.hl,
        })
      end

      vim.bo[buf].modifiable = false
      vim.bo[buf].bufhidden = "wipe"
      vim.bo[buf].filetype = "cheatsheet"

      local widest = 0
      for _, l in ipairs(lines) do
        if #l > widest then
          widest = #l
        end
      end

      local width = math.min(math.max(widest + 4, 64), math.floor(vim.o.columns * 0.9))
      local height = math.min(#lines + 2, math.floor(vim.o.lines * 0.8))
      local title = mode_filter
        and ("  Keymaps · " .. (MODE_LABEL[mode_filter] or mode_filter) .. " mode  ")
        or "  Keymaps  "

      local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = math.floor((vim.o.lines - height) / 2) - 1,
        col = math.floor((vim.o.columns - width) / 2),
        style = "minimal",
        border = "rounded",
        title = title,
        title_pos = "center",
      })

      vim.wo[win].cursorline = true
      vim.wo[win].wrap = false

      for _, key in ipairs({ "q", "<Esc>" }) do
        vim.keymap.set("n", key, function()
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
          end
        end, { buffer = buf, nowait = true, silent = true })
      end
    end

    vim.api.nvim_create_user_command("Cheatsheet", function(opts)
      _G.CheatsheetOpen(opts.args ~= "" and opts.args or nil)
    end, {
      nargs = "?",
      desc = "Show all described keymaps",
      complete = function(arg_lead)
        return vim.tbl_filter(function(m)
          return vim.startswith(m, arg_lead or "")
        end, MODES)
      end,
    })
  '';
}
