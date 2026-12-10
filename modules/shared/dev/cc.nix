{
  pkgs,
  lib,
  config,
  my,
  ...
}:
with lib;
with my;
let
  cfm = config.modules;
  cfg = cfm.dev.cc;
in
{
  options.modules.dev.cc = {
    enable = mkEnableOption "Whether to c/c++ dev";
  };
  config = mkIf cfg.enable {
    # gcc
    home.packages =
      with pkgs;
      [
        cmake
        llvmPackages.libcxx
      ]
      ++ optionals stdenvNoCC.hostPlatform.isLinux [
        bear
        gdb
        clang
      ];
    modules.editor.vscode.extensions =
      with pkgs.vscode-extensions;
      let
        cpp =
          if pkgs.stdenvNoCC.hostPlatform.isLinux then
            ms-vscode.cpptools
          else
            pkgs.vscode-utils.extensionFromVscodeMarketplace {
              name = "cpptools";
              publisher = "ms-vscode";
              version = "1.18.5";
              sha256 = "sha256-Ke0PCq9vJtqi1keqzTbVlils8g5UVvMw14b8Y0Rb49Y=";
            };
      in
      [ cpp ];
  };
}
