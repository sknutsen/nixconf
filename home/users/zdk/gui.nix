{
  inputs,
  lib,
  pkgs,
  ...
}: {
  config,
  ...
}: let
  zdesktopStyling =
    config.zdesktop.applySystemTheme
    && (config.programs.zdkhypr.enable || config.programs.zdkshell.enable);
in {
  imports = [
    ../../modules/browser
    inputs.helium-browser.homeModules.default
    ../../modules/comms
    (import ../../modules/desktop {inherit inputs lib pkgs;})
    ../../modules/media
    ../../modules/terminal
  ];

  # Helium ships Ubuntu's libvulkan, which never looks in /run/opengl-driver.
  # Dawn then reports WebGPU as enabled and requestAdapter() returns nothing.
  # Nixpkgs' loader finds RADV/ANV, and WebGPU on this Chromium only comes up
  # when the Vulkan feature is on. Same loader swap Nixpkgs uses for Chromium.
  programs.helium = {
    package = inputs.helium-browser.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      postInstall =
        old.postInstall or ""
        + ''
          ln -sfn ${lib.getLib pkgs.vulkan-loader}/lib/libvulkan.so.1 "$out/opt/helium/libvulkan.so.1"
        '';
    });
    flags = [ "--enable-features=Vulkan" ];
  };

  home = {
    packages = with pkgs;
      [
        gimp3
        tradeskillmaster
        wowup-cf
        handbrake
        thunderbird
        yaak
        (t3code.override {
          enableCursorCli = true;
          enableJujutsu = true;
        })
      ]
      ++ lib.optionals (!zdesktopStyling) [
        nwg-look
        libsForQt5.qt5ct
        libsForQt5.qtstyleplugin-kvantum
        kdePackages.qt6ct
        kdePackages.qtstyleplugin-kvantum
      ];
  };

  programs = {
    cursor = {
      enable = true;
    };

    rofi = {
      enable = true;
      theme = lib.mkIf (!zdesktopStyling) "material";
    };
  };
}
