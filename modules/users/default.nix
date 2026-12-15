{ ... }:

# Loads every user folder here, including git-ignored private ones.
let
  entries = builtins.readDir ./.;
  isUserDir = name: entries.${name} == "directory" && name != "shared";
  userDirs = builtins.filter isUserDir (builtins.attrNames entries);
in
{
  imports = [ ./shared ] ++ map (name: ./. + "/${name}") userDirs;
}
