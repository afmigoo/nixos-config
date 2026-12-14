{ pkgs, ... }:

{
  # Sway, configured system-wide from /etc/sway (see files.nix).
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  # Polkit agent: shows the password dialog when an app asks for admin rights.
  # Runs as a user service so systemd restarts it if it crashes.
  systemd.user.services.polkit-mate-agent = {
    description = "MATE polkit authentication agent";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.mate-polkit}/libexec/polkit-mate-authentication-agent-1";
      Restart = "on-failure";
    };
  };

  # Rotating wallpaper, one copy per logged-in user.
  # Tied to the session: stops on logout instead of piling up.
  systemd.user.services.rotating-bg = {
    description = "Rotating sway wallpaper";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    path = with pkgs; [ bash swaybg findutils coreutils ];
    serviceConfig = {
      ExecStart = "/etc/sway/scripts/rotating-bg.sh";
      Restart = "on-failure";
    };
  };
}
