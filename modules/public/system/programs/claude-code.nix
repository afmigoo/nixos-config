{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.claude-code ];

  environment.etc."claude-code/managed-settings.json".text = builtins.toJSON {
    attribution = {
      commit = "";
      pr = "";
    };
  };
}
