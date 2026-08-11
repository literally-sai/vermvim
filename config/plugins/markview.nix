{
  plugins.markview.enable = true;

  autoCmd = [
    {
      event = "BufWritePost";
      pattern = [
        "*.md"
        "*.tex"
      ];
      desc = "Refresh Markview split window on file save";
      callback.__raw = ''
        function()
          local ok = pcall(require, "markview")
          if not ok then
            return
          end
          pcall(vim.cmd, "Markview splitRedraw")
        end
      '';
    }
  ];
}
