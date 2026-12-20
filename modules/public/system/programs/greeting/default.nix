{ pkgs, ... }:

# Greeting with ASCII art and system info, shown when a terminal opens.
# To add art, put a .txt file into files/art.
let
  runtimeEnv.GREETING_FILES = "${./files}";

  sysinfo = pkgs.writeShellApplication {
    name = "shell-greeting-sysinfo";
    inherit runtimeEnv;
    runtimeInputs = with pkgs; [ gawk gettext gnugrep ]; # gettext: envsubst
    text = builtins.readFile ./shell-greeting-sysinfo.sh;
  };

  greeting = pkgs.writeShellApplication {
    name = "shell-greeting";
    inherit runtimeEnv;
    runtimeInputs = [ pkgs.findutils sysinfo ];
    text = builtins.readFile ./shell-greeting.sh;
  };
in
{
  environment.systemPackages = [ greeting sysinfo ];

  programs.zsh.interactiveShellInit = "shell-greeting";
}
