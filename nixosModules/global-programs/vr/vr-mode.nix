# Credit for this setup goes to Sophia (https://xn--55q89qy6p.com/Soph/nixos/src/commit/a662e94a26ea1661c448d941516657b23588e8b4/packages/soph-vr-mode/default.nix) using EUPL
{ pkgs, lib, ... }:
let
  s_calibration = pkgs.writeShellScriptBin "calibration" ''
    cd ~
    mkdir -p .local/share/monado
    cd .local/share/monado
    ${pkgs.motoc}/bin/motoc continue
    echo "\n---\nExited with code: $?\n---\n"
    read -p "Press enter to exit"
  '';
  s_overlay = pkgs.writeShellScriptBin "overlay" ''
    cd ~
    mkdir -p .local/share/monado
    cd .local/share/monado
    ${lib.getExe pkgs.wayvr} --replace
    echo "\n---\nExited with code: $?\n---\n"
    read -p "Press enter to exit"
  '';
  # s_vrcft = pkgs.writeShellScriptBin "vrcft" ''
  #   cd ~
  #   mkdir -p .local/share/monado
  #   cd .local/share/monado
  #   ${lib.getExe pkgs.oscavmgr} openxr
  #   echo "\n---\nExited with code: $?\n---\n"
  #   read -p "Press enter to exit"
  # '';

  c_runInTerm = pkgs.writeShellScriptBin "runInTerm" ''
    cd ~
    mkdir -p .local/share/monado
    cd .local/share/monado
    echo Launching services...
    sleep 0.1
    ${pkgs.gnome-terminal}/bin/gnome-terminal --tab --title=VR-Calibration -- ${s_calibration}/bin/calibration
    sleep 0.1
    ${pkgs.gnome-terminal}/bin/gnome-terminal --tab --title=VR-Overlay -- ${s_overlay}/bin/overlay
    sleep 0.1
    echo "Done!"
    read -p "Press enter to exit"
  '';
in
pkgs.stdenv.mkDerivation {
  pname = "vr-mode";
  version = "0.1.0";

  src = pkgs.writeShellScriptBin "vr-mode" "${pkgs.gnome-terminal}/bin/gnome-terminal --title=VR-Mode -- ${c_runInTerm}/bin/runInTerm";

  dontUnpack = true;

  runtimeDependencies = with pkgs; [
    bash
    gnome-terminal
    motoc
    wayvr
    c_runInTerm
    s_calibration
    s_overlay
    # s_vrcft
    # oscavmgr
  ];

  installPhase = ''
    install -D $src/bin/vr-mode $out/bin/vr-mode
  '';

  nativeBuildInputs = with pkgs; [
    makeWrapper
    copyDesktopItems
  ];

  meta.mainProgram = "vr-mode";

  desktopItems = [
    (pkgs.makeDesktopItem {
      name = "vr-mode";
      desktopName = "VR Mode";
      comment = "Spawn all VR tools in one easy script";
      exec = "vr-mode";
      terminal = false;
      categories = [
        "Utility"
      ];
    })
  ];
}

