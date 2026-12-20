{ pkgs, ... }:

{
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  environment.systemPackages = with pkgs; [
    pamixer # volume keys
    playerctl # media keys
    pavucontrol # volume mixer window
  ];
}
