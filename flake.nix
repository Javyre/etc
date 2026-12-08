{
  description = "Jv System Config";

  inputs = {
    # nixpkgs-gtk-unbroken.url = "github:nixos/nixpkgs/d7f52a7a640bc54c7bb414cca603835bf8dd4b10";
    nixpkgs.url = "github:nixos/nixpkgs/master";
    llm-agents.url = "github:numtide/llm-agents.nix";
    # nixpkgs-master.url = "github:nixos/nixpkgs?ref=master";
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-24.11";
    codex-nix = {
      url = "github:secbear/codex-nix/main";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mac-app-util = {
      url = "github:hraban/mac-app-util";
      # SBCL >= 2.6.6 fixes static-space allocation on macOS 27 ARM64.
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helix = {
      url = "github:helix-editor/helix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    quil = {
      url = "git+file:///Users/javyre/src/quil2";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    # nixos-generators = {
    #   url = "github:nix-community/nixos-generators";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
  };

  outputs =
    inputs@{ ... }:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      { withSystem, lib, ... }:
      {
        imports = [
          ./nix/flake-parts-hm.nix
          ./nix/flake-parts-os.nix
        ];

        # In case someone wants to use this :)
        # add this flake as an input to yours and then
        # ```nix
        # imports = [ inputs.<nameofinput>.flakeModules.hm ];
        # ```
        flake.flakeModules.hm = ./nix/flake-parts-hm.nix;

        # apply with `nix run .#apply-home`
        hm-configs."javyre@jv-mbpm3" = {
          system = "aarch64-darwin";
          module = {
            imports = [
              ./nix/hm-common.nix
              ./nix/hm-macos.nix
              ./nix/hm-quil.nix
            ];
            home.username = "javyre";
            home.homeDirectory = "/Users/javyre";
          };
        };

        hm-configs."jv@jv-vm" = {
          system = "aarch64-darwin";
          module = {
            imports = [
              ./nix/hm-common.nix
            ];
            home.username = "jv";
            home.homeDirectory = "/home/jv";
          };
        };

        # apply with `nix run .#apply-os`
        os-configs."jv-vm" = {
          system = "aarch64-linux";
          module = {
            imports = [
              ./nix/os-common.nix
            ];
          };
        };

        systems = [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ];
        perSystem =
          { system, pkgs, ... }:
          {
            formatter = pkgs.nixfmt-tree;
            # packages.gen-qemu = inputs.nixos-generators.nixosGenerate {
            #   inherit system;
            #   # specialArgs = { inherit pkgs; };
            #   format = "qcow-efi";
            #   modules = [
            #     {
            #       # Pin nixpkgs to the flake input, so that the packages
            #       # installed come from the flake inputs.nixpkgs.url.
            #       nix.registry.nixpkgs.flake = inputs.nixpkgs;
            #       # set disk size to to 20G
            #       virtualisation.diskSize = 20 * 1024;
            #       # boot.binfmt.emulatedSystems = [ system ];
            #     }
            #     ./nix/nixos.nix
            #   ];
            # };
          };
      }
    );
}
