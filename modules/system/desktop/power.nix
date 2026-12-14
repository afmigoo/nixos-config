{ pkgs, ... }:

{
  # waybar power-profiles-daemon module
  services.power-profiles-daemon.enable = true;

  # Battery and power alerts as notifications (poweralertd needs upower)
  services.upower.enable = true;
  systemd.user.services.poweralertd = {
    description = "UPower notification daemon";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.poweralertd}/bin/poweralertd";
      Restart = "on-failure";
    };
  };

  environment.systemPackages = with pkgs; [
    brightnessctl # brightness keys
  ];
}
