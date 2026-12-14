{ pkgs, ... }:

{
  # Sway, configured system-wide from /etc/sway (see desktop-files.nix).
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  # greetd login manager. `--config` forces the shared /etc/sway/config,
  # so a user's own ~/.config/sway/config is ignored.
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd 'sway --config /etc/sway/config'";
      user = "greeter";
    };
  };

  # Screen locker (also sets up PAM so it can check passwords)
  programs.gtklock.enable = true;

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

  # Audio: pamixer, wpctl and the waybar volume module need PipeWire
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # waybar power-profiles-daemon module
  services.power-profiles-daemon.enable = true;

  # Programs used by the sway config, scripts and waybar
  environment.systemPackages = with pkgs; [
    swayidle
    swaybg
    mako
    foot
    fuzzel
    waybar
    autotiling
    pamixer
    playerctl
    brightnessctl
    pavucontrol
    thunar
    grim
    slurp
    swappy
    jq
  ];

  fonts.packages = with pkgs; [
    noto-fonts # sway and mako
    font-awesome # waybar icons
    roboto # waybar
    intel-one-mono # foot
    nerd-fonts.symbols-only # power menu icons
  ];
}
