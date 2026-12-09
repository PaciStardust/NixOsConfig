# Credit for this setup goes to Sophia (https://xn--55q89qy6p.com/Soph/nixos/src/commit/a662e94a26ea1661c448d941516657b23588e8b4/homeManagerModules/meta/vr/default.nix) using EUPL
{
  config, 
  lib, 
  pkgs,
  ...
}:{
  options.strdst-services.vr.enable = lib.mkEnableOption "STRDST VR";
  
  config = lib.mkIf config.strdst-services.vr.enable {
    xdg.configFile."openvr/openvrpaths.vrpath".force = true;
    xdg.configFile."openvr/openvrpaths.vrpath".text = ''
      {
        "config" :
        [
          "~/.local/share/Steam/config"
        ],
        "external_drivers" : null,
        "jsonid" : "vrpathreg",
        "log" :
        [
          "~/.local/share/Steam/logs"
        ],
        "runtime" :
        [
          "${pkgs.opencomposite}/lib/opencomposite"
        ],
        "version" : 1
      }
    '';

    # xdg.configFile."wayvr/openxr_actions.json5".force = true;
    # xdg.configFile."wayvr/openxr_actions.json5".source = ./vr-overlaybinds.json5;
  };
}
