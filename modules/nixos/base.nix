{ pkgs, ... }:
{
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/London";

  i18n = {
    defaultLocale = "en_GB.UTF-8";

    extraLocaleSettings = {
      LC_ADDRESS = "en_GB.UTF-8";
      LC_IDENTIFICATION = "en_GB.UTF-8";
      LC_MEASUREMENT = "en_GB.UTF-8";
      LC_MONETARY = "en_GB.UTF-8";
      LC_NAME = "en_GB.UTF-8";
      LC_NUMERIC = "en_GB.UTF-8";
      LC_PAPER = "en_GB.UTF-8";
      LC_TELEPHONE = "en_GB.UTF-8";
      LC_TIME = "en_GB.UTF-8";
    };
  };

  services = {
    xserver.xkb = {
      layout = "gb";
      variant = "";
    };

    udev.packages = [
      (pkgs.writeTextFile {
        name = "probe-rs-udev-rules";
        destination = "/etc/udev/rules.d/69-probe-rs.rules";
        text = ''
          # Arm DAPLink / BBC micro:bit CMSIS-DAP
          ATTRS{idVendor}=="0d28", ATTRS{idProduct}=="0204", TAG+="uaccess"
          # SEGGER J-Link (all products)
          ATTRS{idVendor}=="1366", TAG+="uaccess"
        '';
      })
    ];
  };

  # Printing
  services = {
    printing.enable = true;

    avahi = {
      enable = true;
    };
  };

  console.keyMap = "uk";

  users.users."pete" = {
    isNormalUser = true;
    description = "Pete";
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout"
    ];
    shell = pkgs.zsh;
    packages = [ ];
  };

  programs.zsh.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    helix
    git
  ];

}
