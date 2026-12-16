{ pkgs, ... }:
let
  ghidra = pkgs.symlinkJoin {
    name = "ghidra-wrapped";
    paths = [ pkgs.ghidra ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    # I get a blank grey window without this environment variable
    postBuild = ''
      wrapProgram $out/bin/ghidra \
       --set _JAVA_AWT_WM_NONREPARENTING 1 \
       --set JAVA_TOOL_OPTIONS "-Dghidra.unix.default.cacerts=${./ghidra/ghidrapi.crt}"
    '';
  };
in
{

  home.packages = [
    ghidra
  ];

  home.file."ghidra_scripts/HorizontalScroll.java".source = ./ghidra/HorizontalScroll.java;
}
