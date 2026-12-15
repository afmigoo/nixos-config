{ pkgs, ... }:

{
  # waybar power-profiles-daemon module
  services.power-profiles-daemon.enable = true;

  # Battery and power alerts as notifications (poweralertd needs upower)
  services.upower.enable = true;
  systemd.user.services.poweralertd = {
    description = "UPower notification daemon";
    wantedBy = [ "sway-session.target" ];
    partOf = [ "sway-session.target" ];
    after = [ "sway-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.poweralertd}/bin/poweralertd";
      Restart = "on-failure";
    };
  };

  environment.systemPackages = with pkgs; [
    brightnessctl # brightness keys
  ];
}
