# Credit for this setup goes to Sophia (https://xn--55q89qy6p.com/Soph/nixos/src/commit/81cc2ee42c12489ce41a96384e9c7933e48c543e/nixosModules/meta/vr/default.nix) using EUPL
{
  config, 
  lib, 
  pkgs,
  ...
}:
let
  vr-mode = import ./vr-mode.nix { inherit pkgs; inherit lib; };
in {
  options.strdst-global-programs.vr.enable = lib.mkEnableOption "STRDST VR";
  
  config = lib.mkIf config.strdst-global-programs.vr.enable {
    # https://lvra.gitlab.io/docs/fossvr/xrizer/
    nixpkgs.overlays = lib.mkAfter [
      (final: prev: {
        oscavmgr = prev.oscavmgr.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            ./check-address-before-setting.patch
            ./check-received-osc-path-before-writing.patch
          ];
        });
      })
    ];

    environment.variables = {
      STEAMVR_LH_ENABLE = "1";
      XRT_OPOSITOR_COMPUTE = "1";
      WMR_HANDTRACKING = "0";
    };
    systemd.user.services.monado.environment = {
      STEAMVR_LH_ENABLE = "1";
      XRT_OPOSITOR_COMPUTE = "1";
      WMR_HANDTRACKING = "0";
    };

    environment.systemPackages = [
      pkgs.android-tools
      pkgs.xrizer
      pkgs.oscavmgr
      pkgs.motoc
      pkgs.wayvr
      pkgs.obah
      vr-mode
    ];

    # PRESSURE_VESSEL_FILESYSTEMS_RW=$XDG_RUNTIME_DIR/wivrn/comp_ipc %command%
    services.wivrn = {
      enable = true;
      openFirewall = true;
      autoStart = true;
      package = (pkgs.wivrn.override { cudaSupport = true; });
      monadoEnvironment = {
        WIVRN_USE_STEAMVR_LH = "1";
        LH_DISCOVER_WAIT_MS = "6000";
      };

      config = {
        enable = true;
        json = {
          # 200 Mb/s
          bitrate = 200000000;
          encoders = [
            {
              encoder = "nvenc";
              codec = "h264";
            }
          ];
          application = [
            vr-mode
          ];
          use-steamvr-lh = true;
          openvr-compat-path = "${pkgs.xrizer}/lib/xrizer";
        };
      };
    };

    hardware.graphics.extraPackages = with pkgs; [
      monado-vulkan-layers
    ];

    # Clicking "applications" crashes in wlx-overlay-s because too many files
    # This is an attempt at fixing
    security.pam.loginLimits = [
      {
        domain = "*";
        type = "soft";
        item = "nofile";
        value = "8192";
      }
    ];
  };
}
