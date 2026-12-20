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

  # Tracks the last active player for waybar's mpris module and playerctl
  systemd.user.services.playerctld = {
    description = "Follow the active media player";
    wantedBy = [ "sway-session.target" ];
    partOf = [ "sway-session.target" ];
    after = [ "sway-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.playerctl}/bin/playerctld";
      Restart = "on-failure";
    };
  };
}
