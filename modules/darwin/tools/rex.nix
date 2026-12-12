{
  lib,
  config,
  my,
  ...
}:
with lib;
with my;
let
  cfp = config.modules.macos.tools;
  cfg = cfp.rex;
  cfs = config.modules.shell.multiplexer.rex;
in
{
  options.modules.macos.tools.rex = {
    enable = mkBoolOpt cfs.enable;
  };
  config = mkIf cfg.enable (mkMerge [
    { modules.shell.env.REX_SERVER = "unix://$HOME/Library/Application Support/rex/server.sock"; }
    (mkIf (cfs.package == null) { homebrew.casks = [ "rex-app" ]; })
  ]);
}
