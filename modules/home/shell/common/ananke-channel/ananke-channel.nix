{
  anankeSystemOptions,
  config,
  lib,
  options,
  paths,
  pkgs,
  ...
}:
let
  homePrefix = [
    "home-manager"
    "users"
    config.home.username
  ];

  metadata = import ./ananke-metadata.nix {
    inherit lib homePrefix;
    inherit (paths) root;
  };

  trees = {
    system = anankeSystemOptions;
    home = options.ananke;
  };

  docs = pkgs.nixosOptionsDoc {
    options = trees;

    # Keep incomplete descriptions visible while the documentation grows.
    warningsAreErrors = false;

    transformOptions =
      opt:
      let
        loc = metadata.optionPath opt.loc;
      in
      opt
      // {
        inherit loc;
        name = lib.showOption loc;
        declarations = map metadata.relativeFile opt.declarations;
      };
  };

  # Limit the snapshot to documented options. No flake evaluation during a search.
  snapshot = pkgs.writeText "ananke-metadata.json" (
    builtins.toJSON (builtins.intersectAttrs docs.optionsNix (metadata.index trees))
  );
in
{
  config = lib.mkIf (config.programs.nix-search-tv.enable && config.programs.television.enable) {
    # nix-search-tv discovers options_file indexes automatically.
    programs.nix-search-tv.settings.experimental.options_file.ananke =
      "${docs.optionsJSON}/share/doc/nixos/options.json";

    programs.television.channels.ananke = {
      metadata = {
        name = "ananke";
        description = "Search Ananke system and Home Manager options";
        requirements = [ "nix-search-tv" ];
      };

      source.command = "nix-search-tv print --indexes ananke";
      preview.command = ''
        entry='{}'
        nix-search-tv preview --indexes ananke "$entry"
        printf '\nDeclared in: '
        nix-search-tv source --indexes ananke "$entry"
        printf '\n\n'
        ${lib.getExe pkgs.jq} -r --arg entry "$entry" -f ${./ananke-preview.jq} ${snapshot}
      '';

      ui.input_bar.prompt = "Ananke > ";
    };
  };
}
