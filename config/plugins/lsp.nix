{ pkgs, ... }:
{
  plugins.lsp = {
    enable = true;
    inlayHints = true;
    servers = {
      rust_analyzer = {
        enable = true;
        installCargo = false;
        installRustc = false;
        settings = {
          checkOnSave = false;
          check = {
            command = "clippy";
            extraArgs = [
              "--no-deps"
            ];
          };
          cargo = {
            targetDir = true;
            buildScripts.enable = true;
          };
          cachePriming.enable = false;
          procMacro.enable = true;
          files.excludeDirs = [
            ".direnv"
            ".git"
            "target"
            "node_modules"
          ];
          diagnostics.enable = true;
          inlayHints.closureReturnTypeHints.enable = "with_block";
        };
      };
      clangd = {
        enable = true;
        cmd = [
          "clangd"
          "--background-index"
          "--clang-tidy"
          "--completion-style=detailed"
          "--function-arg-placeholders"
          "--fallback-style=llvm"
          "--header-insertion=iwyu"
          "--pch-storage=memory"
          "--log=error"
        ];
        extraOptions = {
          init_options = {
            fallbackFlags = [ "-std=c++23" ];
          };
        };
      };
      lua_ls = {
        enable = true;
        settings = {
          diagnostics.globals = [ "vim" ];
          workspace.checkThirdParty = false;
          telemetry.enable = false;
        };
      };
      nil_ls = {
        enable = true;
        settings.nix.flake.autoArchive = true;
      };
      ts_ls.enable = true;
      cssls.enable = true;
      jsonls.enable = true;
      dockerls.enable = true;
      docker_compose_language_service.enable = true;
      tailwindcss.enable = true;
      html.enable = true;
      emmet_ls.enable = true;
      terraformls.enable = true;
      texlab.enable = true;
    };
  };
  plugins = {
    lsp-format.enable = false;
    lspsaga = {
      enable = true;
      settings.lightbulb.enable = false;
    };
  };
  extraConfigLua = ''
    vim.diagnostic.config({
      virtual_text = { spacing = 2, prefix = "●" },
      severity_sort = true,
      float = { border = "rounded", source = true },
    })
  '';
  extraPackages = [
    pkgs.texlab
  ];
}
