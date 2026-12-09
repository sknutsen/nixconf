{
  description = "nixos config";

  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };

    # NixOS-WSL module for nixosConfigurations.wsl (CLI host, not a custom installer)
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland.url = "github:hyprwm/Hyprland";

    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      # IMPORTANT: we're using "libgbm" and is only available in unstable so ensure
      # to have it up-to-date or simply don't specify the nixpkgs input
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Linux .deb repackage. Not in nixpkgs yet; no Darwin build.
    helium-browser = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zdesktop = {
      url = "github:sknutsen/zdesktop";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pi-config = {
      url = "github:sknutsen/pi";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agent-kit = {
      url = "github:sknutsen/agent-kit";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Non-flakes
    theme-bobthefish.url = "github:oh-my-fish/theme-bobthefish/e3b4d4eafc23516e35f162686f08a42edf844e40";
    theme-bobthefish.flake = false;
    fish-fzf.url = "github:jethrokuan/fzf/24f4739fc1dffafcc0da3ccfbbd14d9c7d31827a";
    fish-fzf.flake = false;
    fish-foreign-env.url = "github:oh-my-fish/plugin-foreign-env/dddd9213272a0ab848d474d0cbde12ad034e65bc";
    fish-foreign-env.flake = false;

    dotfiles = {
      url = "github:sknutsen/dotfiles";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    darwin,
    ...
  } @ inputs: let
    overlays = [
      (final: prev: {
        openldap = prev.openldap.overrideAttrs (_: {
          doCheck = false;
        });
        # nixpkgs #576851: python3.14-diff-cover 10.5.1 HTML snapshot tests fail,
        # which blocks sqlfluff (nvf extra SQL diagnostics). pytestCheckHook
        # runs from preDistPhases, so doCheck = false does not skip it.
        pythonPackagesExtensions =
          prev.pythonPackagesExtensions
          ++ [
            (python-final: python-prev: {
              diff-cover = python-prev.diff-cover.overridePythonAttrs (_: {
                dontUsePytestCheck = true;
              });
            })
          ];
        # nixpkgs #581089 (142808aff, 2026-11-02). wasm-pack 0.15.1 honors
        # CARGO_BUILD_TARGET, so Yaak's wasm crates build for the host and
        # emit no .wasm. Remove once this pin is newer than that commit.
        yaak = prev.yaak.overrideAttrs (old: {
          postPatch =
            old.postPatch
            or ""
            + ''
              substituteInPlace crates/yaak-templates/build-wasm.cjs crates/yaak-wasm/build-wasm.cjs \
                --replace-fail 'execSync("wasm-pack build' 'execSync("CARGO_BUILD_TARGET=wasm32-unknown-unknown wasm-pack build'
            '';
        });
        # HandBrake's ffmpeg patch set is for 8.1.2. ffmpeg_8 in this
        # nixpkgs is 8.1.3, and A15-lavc-pgssubdec no longer applies.
        handbrake = prev.handbrake.override {
          ffmpeg_8-full = prev.ffmpeg_8-full.override {
            version = "8.1.2";
            hash = "sha256-wJ3c8VVo/tK84K7bKYs/UWcln4mSO+tf/w5NLNjKhiI=";
          };
        };
        # nixpkgs-unstable is still on 5.30.4; pin the latest GitHub release.
        railway = final.callPackage ./home/packages/railway.nix {};
      }
      // prev.lib.optionalAttrs prev.stdenv.hostPlatform.isLinux {
        # Official Linux desktop app. The Lutris Wine build still calls the
        # retired /v2 API and stays on "connecting" after login.
        tradeskillmaster = final.callPackage ./home/packages/tradeskillmaster.nix {};
      })
    ];

    mkSystem = import ./lib/mkSystem.nix {
      inherit overlays nixpkgs inputs;
    };
  in {
    nixosConfigurations = {
      pingu = mkSystem "pingu" {
        system = "x86_64-linux";
        user = "zdk";
      };

      socrates = mkSystem "socrates" {
        system = "x86_64-linux";
        user = "zdk";
      };

      wsl = mkSystem "wsl" {
        system = "x86_64-linux";
        user = "zdk";
        wsl = true;
      };
    };

    darwinConfigurations = {
      remorse = mkSystem "remorse" {
        system = "aarch64-darwin";
        user = "zdk";
        darwin = true;
      };
    };
  };
}
