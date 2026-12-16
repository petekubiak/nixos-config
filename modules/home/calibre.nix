{ pkgs, lib, ... }:
let
  # DeDRM: strips Adobe ADEPT (and other) DRM on import.
  # The release zip wraps the actual plugin zip, so pull that out.
  dedrmTools = pkgs.fetchurl {
    url = "https://github.com/noDRM/DeDRM_tools/releases/download/v10.0.9/DeDRM_tools_10.0.9.zip";
    hash = "sha256-1G5/+UpG3IceubfmOebaGIOCPNWp1wXVP1G9nCUaq9o=";
  };
  dedrmPlugin = pkgs.runCommand "DeDRM_plugin.zip" { nativeBuildInputs = [ pkgs.unzip ]; } ''
    unzip -p ${dedrmTools} DeDRM_plugin.zip > $out
  '';

  # ACSM Input (formerly DeACSM): turns the .acsm files Kobo's website hands
  # out into Adobe-protected EPUBs, without needing Adobe/ByteBooks Digital
  # Editions. DeDRM picks up its key automatically.
  acsmPlugin = pkgs.fetchurl {
    url = "https://github.com/Leseratte10/acsm-calibre-plugin/releases/download/v0.1.1/ACSM_Input_v0.1.1.zip";
    hash = "sha256-acG+uPYHLp2sHcGRuRd858ZkcFtxpeAJqPHBTPGbYoM=";
  };

  plugins = [
    acsmPlugin
    dedrmPlugin
  ];

  # Changes whenever a plugin version changes, so we only reinstall then.
  stamp = builtins.hashString "sha256" (lib.concatMapStrings toString plugins);
in
{
  home.packages = [ pkgs.calibre ];

  # Calibre keeps installed plugins as mutable state in ~/.config/calibre
  # (plugins/*.zip plus customize.py.json), alongside each plugin's own
  # settings and keys. So rather than owning those files, register the pinned
  # zips with calibre-customize, which leaves the plugin settings untouched.
  home.activation.calibrePlugins = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    stampFile="$HOME/.config/calibre/.nix-plugins-stamp"
    if [ "$(cat "$stampFile" 2>/dev/null)" != "${stamp}" ]; then
      ${lib.concatMapStrings (p: ''
        run ${pkgs.calibre}/bin/calibre-customize --add-plugin ${p}
      '') plugins}
      run mkdir -p "$(dirname "$stampFile")"
      run sh -c 'echo "${stamp}" > "$1"' _ "$stampFile"
    fi
  '';
}
