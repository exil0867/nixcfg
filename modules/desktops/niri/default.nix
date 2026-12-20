{
  lib,
  config,
  pkgs,
  unstable,
  inputs,
  vars,
  ...
}: {
  programs.niri.enable = true;
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  home-manager.users.${vars.user} = {
    programs.alacritty.enable = true;
    programs.fuzzel.enable = true;
    programs.waybar.enable = true;
    services.mako.enable = true;
    home.packages = with unstable; [
      xwayland-satellite
      wl-clipboard
    ];
    wayland.windowManager.niri = {
      enable = true;
      enableDefaultConfig = true;
      checkConfig = true;
      # extraConfig = ''
      #   spawn-at-startup "mako"
      # '';
    };
  };
}
