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
  cfp = config.modules.shell.multiplexer;
  cfg = cfp.rex;
in
{
  options.modules.shell.multiplexer.rex = {
    # NOTE：目前 macos 端有 client 工具，其他操作系统仅有 服务端
    # 使用 nix 安装方法： ‘nix profile add https://pkgs.superlogical.com/rex/nix/stable.tar.gz’
    # or 执行 shell: curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh
    enable = mkEnableOption "一款提供 api 的 终端复用工具";
    client.enable = mkBoolOpt cfg.enable;
    package = mkPackageOption pkgs "rex-app" {
      nullable = true;
      extraDescription = "If this value is null, 表示目前不支持使用 nix 管理，但可以使用 homebrew 安装";
    };
  };
  config = mkIf cfg.enable (mkMerge [
    {
      modules.shell.multiplexer.rex.package = mkDefault null;

      modules.editor.emacs.extraPkgs = epkgs: [
        (epkgs.rexel.override { inherit (epkgs.unstable) ghostel; })
      ];
    }
  ]);
}
