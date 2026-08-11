{ pkgs, ... }:
let

  firstOf =
    names:
    builtins.listToAttrs (
      builtins.genList (i: {
        name = "__unkeyed-${toString (i + 1)}";
        value = builtins.elemAt names i;
      }) (builtins.length names)
    )
    // {
      stop_after_first = true;
    };

  prettierChain = firstOf [
    "prettierd"
    "prettier"
  ];
  xmlChain = firstOf [
    "xmlformat"
    "xmllint"
  ];
in
{
  plugins.conform-nvim = {
    enable = true;
    settings = {
      default_format_opts.lsp_format = "fallback";
      formatters_by_ft = {
        javascript = prettierChain;
        javascriptreact = prettierChain;
        typescript = prettierChain;
        typescriptreact = prettierChain;
        css = prettierChain;
        html = prettierChain;
        markdown = prettierChain;
        yaml = prettierChain;
        xml = xmlChain;
        json = [ "jq" ];
        rust = [ "rustfmt" ];
        nix = [ "nixfmt" ];
        c = [ "clang_format" ];
        cpp = [ "clang_format" ];
        lua = [ "stylua" ];

      };
      formatters = {
        clang_format = {
          prepend_args = [ "-style={SortIncludes: Never}" ];
        };
      };
    };
  };

  extraPackages = [
    pkgs.prettierd
    pkgs.prettier
    pkgs.xmlformat
    pkgs.libxml2
    pkgs.jq
    pkgs.nixfmt-rfc-style
    pkgs.stylua
    pkgs.clang-tools
    pkgs.rustfmt
  ];
}
