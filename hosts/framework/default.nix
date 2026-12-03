{ pkgs, lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  home-manager.users.pete.imports = [
    ../../modules/home/claude.nix
    ../../modules/home/gh.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  programs = {
    _1password.enable = true;
    _1password-gui = {
      enable = true;
      polkitPolicyOwners = [ "pete" ];
    };
  };

  # Laptop power management and firmware updates
  services = {
    power-profiles-daemon.enable = true;
    fwupd.enable = true;

    # Secret Service provider (used by gh to store its token)
    gnome.gnome-keyring.enable = true;
  };

  # Fingerprint scanner
  services.fprintd.enable = true;
  security.pam.services = {
    greetd.fprintAuth = false;
    hyprlock.fprintAuth = false;
  };

  # Monitor positioning
  home-manager.users.pete.wayland.windowManager.hyprland.extraConfig = /* lua */ ''
    -- Home setup
    hl.monitor({ output = "desc:GIGA-BYTE TECHNOLOGY CO. LTD. AORUS AD27QD 19270B000840", mode = "preferred", position = "auto-left", scale = 1})

    -- Office setup
    hl.monitor({ output = "desc:Dell Inc. DELL S2722QC 9KN3MD3", mode = "preferred", position = "auto-left", scale = "auto"})
  '';

  # Applications
  home-manager.users.pete.home.packages = [
    pkgs.zoom-us
    pkgs.google-chrome
  ];

  # Office printing
  services.printing.browsed.enable = false;
  system = {
    nssModules = [ pkgs.nssmdns ];
    nssDatabases.hosts = lib.mkBefore [ "mdns4 [NOTFOUND=return]" ];
  };

  environment.etc."mdns.allow".text = ''
    .local.
    .local
  '';

  system.stateVersion = "26.05";
}
