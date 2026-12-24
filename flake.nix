{
  description = "First Flake";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # hardware config
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence = {
      url = "github:nix-community/impermanence";

      # using "" because I dont want the devolepment packages
      inputs.nixpkgs.follows = "";
      inputs.home-manager.follows = "";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Secure Boot
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # home
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # nix-index-database comma
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.11";
    };
    # tidal integration
    vim-tidal = {
      url = "github:tidalcycles/vim-tidal";
      flake = false;
    };
    # make firefox addons available via the nur overlay
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # my Assets
    wallpapers = {
      url = "github:Amakaphobia/anankeAssets";
      flake = false;
    };
    secrets = {
      url = "git+ssh://git@github.com/Amakaphobia/anankeSecrets.git";
      flake = false;
    };
    # load betterfox
    betterfox = {
      url = "github:yokoffing/Betterfox/154.0";
      flake = false;
    };
    # customizable spotify wrapper
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # @ syntax : name all of it inputs, but pull out the named variables and make them locally available
  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      nixos-hardware,
      nur,
      stylix,
      ...
    }:
    let
      system = "x86_64-linux";

      legacy = nixpkgs.legacyPackages.${system};

      # java jdk
      jdk = legacy.zulu25.override {
        enableJavaFX = true;
        # withWebKit = true; # Uncomment if you need JavaFX WebView
      };

      paths = {
        root = ./.;
        wallpaper = inputs.wallpapers.outPath;
        secrets = inputs.secrets.outPath;
        icons = ./assets/icons;
        profiles = ./profiles;
        modules = ./modules;
        users = ./users;
        hosts = ./hosts;
        scripts = ./scripts;
        lib = ./lib;
        themes = ./themes;
      };
    in
    {
      nixosConfigurations.nyx = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit
            inputs
            paths
            ;
        };
        modules = [
          nixos-hardware.nixosModules.lenovo-thinkpad-x13-intel
          inputs.disko.nixosModules.disko
          inputs.sops-nix.nixosModules.sops
          inputs.impermanence.nixosModules.impermanence
          inputs.lanzaboote.nixosModules.lanzaboote

          ./hosts/nyx

          home-manager.nixosModules.home-manager

          # exposing my own options
          (
            { options, ... }:
            {
              # Home Manager has a separate option tree.
              home-manager.extraSpecialArgs.anankeSystemOptions = options.ananke;
            }
          )

          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [
                stylix.homeModules.stylix
                inputs.nixvim.homeModules.nixvim
                inputs.spicetify-nix.homeManagerModules.spicetify
                inputs.nix-index-database.homeModules.nix-index
              ];
              extraSpecialArgs = {
                inherit
                  inputs
                  paths
                  ;
              };
              users.akio = import ./users/home/akio;
              backupFileExtension = "backup";
            };
          }
          nur.modules.nixos.default
        ];
      };

      checks.${system} = import ./checks {
        inherit self paths;

        pkgs = legacy;
        nixosConfiguration = self.nixosConfigurations.nyx;
      };
      packages.${system}.javafx-jdk = jdk;

      devShells.${system}.java = legacy.mkShell {
        packages = [
          jdk
          legacy.maven
        ];
        JAVA_HOME = jdk.home;
        LD_LIBRARY_PATH = legacy.lib.makeLibraryPath (
          with legacy;
          [
            # X11 and graphics
            libx11
            libxxf86vm
            libxtst
            libglvnd

            # GTK and desktop integration
            gtk3
            glib
            pango
            at-spi2-core
            cairo
            gdk-pixbuf
          ]
        );
      };

      formatter.${system} = legacy.nixfmt-tree;
    };
}
