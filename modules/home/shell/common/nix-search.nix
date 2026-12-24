{
  config,
  paths,
  lib,
  ...
}:
let
  cfg = config.ananke.profiles.home.shell.addons;
  helper = import (paths.lib + "/helper.nix") { inherit lib; };
in
{
  options.ananke.profiles.home.shell.addons.nixsearch = {
    enable = helper.mkDefaultOnOption "nixsearch";
  };

  config = lib.mkIf (cfg.enable && cfg.nixsearch.enable) {
    programs = {

      nix-search-tv = {
        enable = true;
        enableTelevisionIntegration = true;

        settings.indexes = [
          "nixpkgs"
          "nixos"
          "home-manager"
          "nur"
          "noogle"
          # "darwin"
        ];

      };

      zsh.initContent = lib.mkIf config.programs.nix-search-tv.enableTelevisionIntegration (
        lib.mkAfter ''
          ns(){
            local channel="nix-search-tv"

            if [[ "$1" == "-a" ]]; then
              channel="ananke"
              shift
            fi

            tv "$channel" --input="$*"
          }
        ''
      );
    };
  };
}
