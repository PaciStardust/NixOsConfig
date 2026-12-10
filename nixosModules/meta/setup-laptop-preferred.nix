{
  config, 
  lib,
  ...
}:{
  imports = [
    ./setup-desktop-preferred.nix
  ];

  options.strdst-meta.setup-laptop-preferred.enable = lib.mkEnableOption "STRDST META-Setup Laptop-Preferred";
  
  config = lib.mkIf config.strdst-meta.setup-laptop-preferred.enable {
    strdst-meta.setup-desktop-preferred.enable = true;

    services.tuned.enable = true;
    powerManagement.powertop = {
      enable = true;
    };
  };
}
