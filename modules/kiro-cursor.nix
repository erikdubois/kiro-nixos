# Bibata everywhere: the "default" cursor theme that programs without a setting of their own use, as in Kiro's
# /usr/share/icons/default/index.theme; the login screen needs it too. A cursor chosen in lxappearance or Xfce still wins.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.kiro.cursor.enable = lib.mkEnableOption "Bibata-Modern-Ice as the default cursor";

  config = lib.mkIf config.kiro.cursor.enable {
    environment.systemPackages = [
      pkgs.bibata-cursors
      (pkgs.writeTextDir "share/icons/default/index.theme" ''
        [Icon Theme]
        Inherits=Bibata-Modern-Ice
      '')
    ];
  };
}
