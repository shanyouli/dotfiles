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
  cfg = config.modules.macos.tools.hammerspoon;
  cfmLua = config.modules.dev.lua;
  useDevLua =
    cfmLua.enable && ((versions.majorMinor cfmLua.package.version) == "5.4") && (!cfg.useV2);
  luaEnv = if useDevLua then cfmLua.finalPkg else pkgs.lua5_4.withPackages cfg.luaExtensions;
in
{
  options.modules.macos.tools.hammerspoon = {
    enable = mkBoolOpt false;
    useV2 = mkBoolOpt false; # 是否使用 hammerspoon2,默认使用 hammerspoon
    luaExtensions = mkOption {
      default = _self: [ ];
      example = literalExpression "ps: [ps.lyaml]";
      type = selectorFunction;
    };
    cmd = mkOption {
      default = { };
      type = types.attrsOf types.str;
      example = literalExpression ''
        {
          emacscmd = "/bin/emacs";
        }
      '';
    };
  };

  config = mkIf cfg.enable (mkMerge [
    { homebrew.brews = [ "blueutil" ]; }
    (mkIf cfg.useV2 { homebrew.casks = [ "shanyouli/tap/hammerspoon2" ]; })
    (mkIf (!cfg.useV2) {
      homebrew.casks = [ "hammerspoon" ];
      # 使用 hammerspoon 来管理 如何打开 url
      # user.packages = [pkgs.defaultbrowser];
      home.configFile."hammerspoon/nixpath.lua".text = ''
        return {
          prefixes = {"${luaEnv}"},
          ${concatStringsSep ",\n" (
            mapAttrsToList (n: v: ''${n} = "${v}"'') (filterAttrs (_n: v: v != "") cfg.cmd)
          )}
        }
      '';
      my.user.init.InitHammerspoon = {
        desc = "change hammerspoon config Dir";
        text = ''
          defaults write org.hammerspoon.Hammerspoon MJConfigFile "${config.home.configDir}/hammerspoon/init.lua"
        '';
      };
      modules.macos.tools.hammerspoon.luaExtensions =
        ps: with ps; [
          fennel
          jeejah
        ];
    })
    (mkIf useDevLua { modules.dev.lua.extraPkgs = cfg.luaExtensions; })
  ]);
}
