{
  pkgs,
  home,
  config,
  ...
}:
{
  home.packages = with pkgs; [
    ardour
    zrythm
    qjackctl
    polyphone

    # plugins
    surge-xt # Powerful hybrid synth (LV2, VST3, CLAP)
    vital # Wavetable synth (LV2, VST3, CLAP)
    helm # Polyphonic synth (LV2, VST)
    zynaddsubfx # Classic software synthesizer (LV2)
    sfizz # SFZ sample player (LV2, VST3)
    fluidsynth # SoundFont player
    cardinal
    geonkick

    # Soundfont
    soundfont-arachno
    soundfont-generaluser-gs
    soundfont-fluid
    soundfont-ydp-grand
  ];

  home.sessionVariables =
    let
      makePluginPath =
        format:
        (pkgs.lib.makeSearchPath format [
          "$HOME/.nix-profile/lib"
          "/run/current-system/sw/lib"
          "/etc/profiles/per-user/$USER/lib"
        ])
        + ":$HOME/.${format}";
    in
    {
      DSSI_PATH = makePluginPath "dssi";
      LADSPA_PATH = makePluginPath "ladspa";
      LV2_PATH = makePluginPath "lv2";
      LXVST_PATH = makePluginPath "lxvst";
      VST_PATH = makePluginPath "vst";
      VST3_PATH = makePluginPath "vst3";
      CLAP_PATH = makePluginPath "clap";
    };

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
