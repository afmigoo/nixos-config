{ ... }:

# Loads every user folder here. Other repos in modules/ have their own users/.
let
  entries = builtins.readDir ./.;
  isUserDir = name: entries.${name} == "directory" && name != "shared";
  userDirs = builtins.filter isUserDir (builtins.attrNames entries);
in
{
  imports = [ ./shared ] ++ map (name: ./. + "/${name}") userDirs;
}
