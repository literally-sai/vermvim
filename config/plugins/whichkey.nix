{
  plugins.which-key = {
    enable = true;
    settings = {
      preset = "modern";

      delay = 150;

      win = {
        border = "rounded";
        padding = [
          1
          2
        ];
      };

      icons.mappings = true;

      spec = [
        {
          __unkeyed-1 = "<leader>b";
          group = "Buffers";
        }
        {
          __unkeyed-1 = "<leader>c";
          group = "Code";
        }
        {
          __unkeyed-1 = "<leader>d";
          group = "Diagnostics";
        }
        {
          __unkeyed-1 = "<leader>f";
          group = "Find & Format";
        }
        {
          __unkeyed-1 = "<leader>g";
          group = "Git";
        }
        {
          __unkeyed-1 = "<leader>l";
          group = "Line numbers";
        }
        {
          __unkeyed-1 = "<leader>m";
          group = "Markdown & Math";
        }
        {
          __unkeyed-1 = "<leader>r";
          group = "Rust";
        }
        {
          __unkeyed-1 = "<leader>s";
          group = "Symbols";
        }
        {
          __unkeyed-1 = "<leader>t";
          group = "Toggle & Theme";
        }
        {
          __unkeyed-1 = "<leader>y";
          group = "Yank";
        }
        {
          __unkeyed-1 = "g";
          group = "Goto";
        }
        {
          __unkeyed-1 = "[";
          group = "Previous";
        }
        {
          __unkeyed-1 = "]";
          group = "Next";
        }
      ];
    };
  };
}
