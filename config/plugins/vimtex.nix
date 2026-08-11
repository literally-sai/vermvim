{ pkgs, lib, ... }:
{
  plugins.vimtex = {
    enable = true;

    texlivePackage = pkgs.texliveMedium;

    settings = {
      compiler = "latexmk";

      view_method = if pkgs.stdenv.hostPlatform.isDarwin then "skim" else "zathura";

      quickfix_mode = 0;
      quickfix_open_on_warning = 0;
    };
  };

  extraPackages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.zathura
  ];
}
