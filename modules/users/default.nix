{ ... }:

# Loads shared/ and every user folder next to it.
# Only public users are in git (see .gitignore); private user folders
# that exist on a machine are loaded too, without being named here.
let
  entries = builtins.readDir ./.;
  isUserDir = name: entries.${name} == "directory" && name != "shared";
  userDirs = builtins.filter isUserDir (builtins.attrNames entries);
in
{
  imports = [ ./shared ] ++ map (name: ./. + "/${name}") userDirs;
}
