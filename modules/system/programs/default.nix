{ pkgs, ... }:

# Installed for every user. Programs with real config get their own file.
{
  imports = [
    ./firefox.nix
    ./greeting
    ./happ
    ./neovim.nix
    ./qbittorrent.nix
    ./throne.nix
    ./tmux.nix
    ./wireshark.nix
    ./zsh.nix
  ];

  programs.git.enable = true;

  environment.systemPackages = with pkgs; [
    htop
    nvd
    opencode
    opentofu
    sops
    yt-dlp

    # Network tools
    apacheHttpd # ab (HTTP benchmark), htpasswd; the server is not started
    bmon # bandwidth monitor
    dnsutils # dig, nslookup
    nmap
    siege # HTTP load testing
    socat
    tcpdump
    traceroute

    # CLI tools
    _7zz # 7zip, the command is 7zz
    claude-code
    diceware # random passphrases
    fastfetch # system summary
    ffmpeg
    file # detects a file's real type
    iotop # disk usage per process, needs sudo
    lsof
    ncdu
    pciutils # lspci
    shellcheck
    sl # steam train for mistyped ls
    unzip
    usbutils # lsusb
    yq # jq for YAML

    # Desktop apps
    cheese # webcam
    chromium
    discord
    galculator
    gimp
    libreoffice
    obs-studio
    remmina # remote desktop (RDP, VNC, SSH)
    telegram-desktop
    vlc
    vscodium # the command is codium
  ];

  allowedUnfree = [ "claude-code" "discord" "discord-unwrapped" ];
}
