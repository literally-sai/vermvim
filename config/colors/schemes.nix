{ pkgs, ... }:
{
  colorscheme = "rose";

  extraPlugins =
    let
      themesDir = ./themes;
      allFiles = builtins.attrNames (builtins.readDir themesDir);
      themeFiles = builtins.filter (name: builtins.match ".*\\.nix" name != null) allFiles;
      themeNames = map (name: builtins.head (builtins.split "\\.nix" name)) themeFiles;

      cleanBase16Plugin = pkgs.vimUtils.buildVimPlugin {
        pname = "clean-base16-themes";
        version = "local";

        nvimSkipModule = [ "video_script" ];

        src = pkgs.runCommand "clean-base16-themes-src" { } ''
          mkdir -p $out

          cp -r ${pkgs.vimPlugins.base16-nvim}/* $out/
          chmod -R u+w $out

          cd $out/colors
          for file in base16-*; do
            if [ -f "$file" ]; then
              new_name="''${file#base16-}"
              mv "$file" "$new_name"
              sed -i "s/base16-//g" "$new_name"
            fi
          done
          cd - > /dev/null

          ${builtins.concatStringsSep "\n" (
            map (
              name:
              let
                palette = import "${themesDir}/${name}.nix";
              in
              ''
                cat > $out/colors/${name}.lua <<'EOF'
                vim.cmd([[hi clear]])

                if vim.fn.exists('syntax_on') == 1 then
                  vim.cmd([[syntax reset]])
                end

                vim.o.background = 'dark' -- Adjust to 'light' if needed
                vim.o.termguicolors = true

                local palette = {
                  ${builtins.concatStringsSep "\n " (
                    builtins.attrValues (builtins.mapAttrs (key: value: "${key} = '${value}',") palette)
                  )}
                }

                require('base16-colorscheme').setup(palette)
                vim.g.colors_name = '${name}'
                EOF
              ''
            ) themeNames
          )}
        '';
      };
    in
    [ cleanBase16Plugin ];

  extraConfigLua = "";
}
