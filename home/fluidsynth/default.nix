{
  pkgs,
  home,
  config,
  ...
}:
{
  services.fluidsynth = {
    enable = true;
    # Choose "pipewire-pulse" (default on modern NixOS) or "pulseaudio"
    soundService = "pipewire-pulse";
    # Point directly to a Nix store SoundFont package
    soundFont = "${pkgs.soundfont-fluid}/share/soundfonts/FluidR3_GM2-2.sf2";
    extraOptions = [
      "-a"
      "pipewire"
      "-r"
      "48000"
    ];
  };
}
