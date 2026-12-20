{ lib, ... }:

# Default apps, the same for every user. Without this the choice is
# alphabetical: Chromium for links, the wrong app for JSON.
let
  opens = app: types: lib.genAttrs types (_: app);
in
{
  xdg.mime.defaultApplications =
    opens "firefox-esr.desktop" [
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "text/html"
      "application/xhtml+xml"
      "application/pdf"
      "image/png"
      "image/jpeg"
      "image/gif"
      "image/webp"
      "image/avif"
      "image/bmp"
      "image/svg+xml"
    ]
    // opens "thunar.desktop" [ "inode/directory" ]
    // opens "nvim.desktop" [
      "text/plain"
      "text/markdown"
      "text/x-python"
      "text/rust"
      "text/x-nix"
      "text/x-log"
      "text/x-csrc"
      "text/x-c++src"
      "text/css"
      "text/javascript"
      "application/json"
      "application/yaml"
      "application/toml"
      "application/xml"
      "application/x-shellscript"
      "text/x-shellscript"
    ]
    // opens "engrampa.desktop" [
      "application/zip"
      "application/x-tar"
      "application/x-compressed-tar"
      "application/x-bzip2-compressed-tar"
      "application/x-xz-compressed-tar"
      "application/x-zstd-compressed-tar"
      "application/gzip"
      "application/x-7z-compressed"
      "application/vnd.rar"
    ];

  # nvim needs a terminal when another app opens a file in it
  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "foot.desktop" ];
  };
}
