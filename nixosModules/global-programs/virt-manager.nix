{
  config, 
  lib, 
  pkgs, 
  ...
}:{
  options.strdst-global-programs.virt-manager.enable = lib.mkEnableOption "STRDST Virt-Manager";
  
  config = lib.mkIf config.strdst-global-programs.virt-manager.enable {
    environment.systemPackages = with pkgs; [
      virt-viewer
      qemu_full
      guestfs-tools
      edk2-uefi-shell
    ];
    virtualisation.libvirtd = {
      enable = true;
      qemu.swtpm.enable = true;
    };
    programs.virt-manager.enable = true;
  };
}