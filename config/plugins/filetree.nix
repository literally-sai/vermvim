{
  plugins.nvim-tree = {
    enable = true;
    settings = {
      sync_root_with_cwd = true;
      respect_buf_cwd = true;

      view.side = "right";
      view.width = 32;

      update_focused_file = {
        enable = true;
        update_root = false;
      };
      renderer = {
        group_empty = true;
        highlight_git = true;
        indent_markers.enable = true;
      };

      diagnostics.enable = true;

      filters = {
        dotfiles = false;
        custom = [
          "^.git$"
          "^node_modules$"
          "^target$"
        ];
      };

      actions.open_file.quit_on_open = false;
    };
  };
}
