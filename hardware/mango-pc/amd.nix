{
  config,
  lib,
  pkgs,
  ...
}:
{

  # Enable OpenGL
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      libglvnd
      libva-vdpau-driver
      libvdpau-va-gl
      vulkan-loader
      vulkan-validation-layers
      vulkan-extension-layer
      mesa
      vulkan-tools
      rocmPackages.clr.icd
    ];
  };

  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;
  hardware.amdgpu = {
    opencl.enable = true;
    overdrive.enable = true;
  };

  boot.initrd.kernelModules = [ "amdgpu" ];
  boot.blacklistedKernelModules = [ ];
  boot.kernelParams = [ "amdgpu.aspm=0" ];

  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = [ "amdgpu" ];
}
