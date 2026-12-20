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

  # Balanced on the charger, power saver on battery. Acts only when the charger
  # state changes, so a profile picked by hand stays until then.
  systemd.services.power-profile-switch = {
    description = "Set power profile from charger state";
    wantedBy = [ "graphical.target" ]; # the daemon starts after multi-user
    wants = [ "power-profiles-daemon.service" ];
    after = [ "power-profiles-daemon.service" ];
    unitConfig = {
      ConditionPathExists = "/sys/class/power_supply/AC/online";
      StartLimitIntervalSec = 0; # a loose plug can fire many events
    };
    serviceConfig.Type = "oneshot";
    path = [ pkgs.power-profiles-daemon ];
    script = ''
      online=$(cat /sys/class/power_supply/AC/online)
      last=/run/power-profile-switch
      if [ "$online" = "$(cat $last 2>/dev/null)" ]; then exit 0; fi
      if [ "$online" = 1 ]; then
        powerprofilesctl set balanced
      else
        powerprofilesctl set power-saver
      fi
      echo "$online" > $last
    '';
  };
  services.udev.extraRules = ''
    ACTION=="change", SUBSYSTEM=="power_supply", KERNEL=="AC", RUN+="${pkgs.systemd}/bin/systemctl --no-block start power-profile-switch.service"
  '';

  # Less battery wear: stop charging at 80%, start again below 40%
  systemd.services.battery-threshold = {
    description = "Set battery charge thresholds";
    wantedBy = [ "multi-user.target" ];
    unitConfig.ConditionPathExists = "/sys/class/power_supply/BAT0/charge_control_end_threshold";
    serviceConfig.Type = "oneshot";
    script = ''
      bat=/sys/class/power_supply/BAT0
      echo 80 > $bat/charge_control_end_threshold
      echo 40 > $bat/charge_control_start_threshold
      if [ -w $bat/charge_types ]; then
        echo Custom > $bat/charge_types
      fi
    '';
  };

  # TODO: compare TLP with my setup (idle watts on battery). It replaces
  # power-profiles-daemon and both services above.
  # services.tlp = {
  #   enable = true;
  #   settings = {
  #     START_CHARGE_THRESH_BAT0 = 40;
  #     STOP_CHARGE_THRESH_BAT0 = 80;
  #   };
  # };
}
