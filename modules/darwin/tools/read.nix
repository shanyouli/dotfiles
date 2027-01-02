{
  lib,
  config,
  my,
  ...
}:
with lib;
with my;
let
  cfg = config.modules.macos.tools.read;
in
{
  options.modules.macos.tools.read = {
    enable = mkEnableOption "Whether to use read tools.";
  };
  config = mkIf cfg.enable {
    homebrew.brews = [ "darkline-cli" ];
    homebrew.casks = [
      "darkline" # "skim" # PDF
      "calibre" # "koodo-reader", 书籍管理和阅读
      # "shanyouli/tap/alexandria" # 阅读工具
      "readest"
    ];
  };
}
