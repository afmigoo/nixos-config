{ pkgs, ... }:

{
  # Sway, configured system-wide from /etc/sway (see files.nix).
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  # User services here start and stop with sway-session.target, not the usual
  # graphical-session.target: that one can survive a logout (for example while
  # tmux runs), and then they don't come back on the next login.

  # Polkit agent: shows the password dialog when an app asks for admin rights.
  # Runs as a user service so systemd restarts it if it crashes.
  systemd.user.services.polkit-mate-agent = {
    description = "MATE polkit authentication agent";
    wantedBy = [ "sway-session.target" ];
    partOf = [ "sway-session.target" ];
    after = [ "sway-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.mate-polkit}/libexec/polkit-mate-authentication-agent-1";
      Restart = "on-failure";
    };
  };

  # Rotating wallpaper, one copy per logged-in user.
  systemd.user.services.rotating-bg = {
    description = "Rotating sway wallpaper";
    wantedBy = [ "sway-session.target" ];
    partOf = [ "sway-session.target" ];
    after = [ "sway-session.target" ];
    path = with pkgs; [ bash swaybg findutils coreutils ];
    serviceConfig = {
      ExecStart = "/etc/sway/scripts/rotating-bg.sh";
      Restart = "on-failure";
    };
  };
}
