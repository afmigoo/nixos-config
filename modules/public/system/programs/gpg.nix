{ pkgs, ... }:

{
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-rofi;
    settings = {
      default-cache-ttl = 60;
      max-cache-ttl = 300;
    };
  };

  environment.systemPackages = [ pkgs.pass ];
}
