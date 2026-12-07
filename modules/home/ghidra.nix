{ pkgs-ghidra, ... }:
{

  home.packages = [
    pkgs-ghidra.ghidra
  ];

  home.file."ghidra_scripts/HorizontalScroll.java".source = ./ghidra/HorizontalScroll.java;
}
