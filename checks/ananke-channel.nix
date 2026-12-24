{ pkgs }:
let
  inherit (pkgs) lib;
  homePrefix = [
    "home-manager"
    "users"
    "akio"
  ];
  common = ../modules/home/shell/common/ananke-channel;
  metadata = import (common + "/ananke-metadata.nix") {
    inherit lib homePrefix;
    root = "/fixture";
  };

  evaluated = lib.evalModules {
    prefix = homePrefix;
    modules = [
      {
        _file = "/fixture/options.nix";
        options.ananke = {
          untouched = lib.mkEnableOption "untouched";
          explicit = lib.mkEnableOption "explicit";
          forced = lib.mkEnableOption "forced";
          profile = lib.mkEnableOption "profile";
          unset = lib.mkOption { type = lib.types.bool; };
          merged = lib.mkOption { type = lib.types.listOf lib.types.str; };
          tied = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ "default" ];
          };
          nested = lib.mkOption {
            type = lib.types.submodule {
              options.enable = lib.mkEnableOption "nested";
            };
          };
        };
      }
      {
        _file = "/fixture/profile.nix";
        config.ananke = {
          explicit = lib.mkDefault true;
          forced = true;
          profile = lib.mkDefault true;
          merged = [ "a" ];
        };
      }
      {
        _file = "/fixture/host.nix";
        config.ananke = {
          explicit = false;
          forced = lib.mkForce false;
          merged = [ "b" ];
          tied = lib.mkOptionDefault [ "extra" ];
          nested.enable = true;
        };
      }
    ];
  };

  data = metadata.index evaluated.options.ananke;
  sample = pkgs.writeText "ananke-test.json" (builtins.toJSON data);
in
assert data."ananke.untouched".origin == "default";
assert data."ananke.untouched".priority == 1500;
assert data."ananke.explicit".origin == "configured";
assert !data."ananke.explicit".current;
assert data."ananke.explicit".files == [ "host.nix" ];
assert data."ananke.forced".priority == 50;
assert data."ananke.forced".files == [ "host.nix" ];
assert data."ananke.profile".priority == 1000;
assert data."ananke.profile".origin == "configured";
assert data."ananke.unset".origin == "unset";
assert data."ananke.tied".origin == "merged-default";
assert data."ananke.nested.enable".current;
assert !(data."ananke.merged" ? current);
assert
  lib.sort builtins.lessThan data."ananke.merged".files == [
    "host.nix"
    "profile.nix"
  ];
pkgs.runCommand "ananke-channel" { nativeBuildInputs = [ pkgs.jq ]; } ''
  jq -r --arg entry ananke.explicit -f ${common}/ananke-preview.jq ${sample} > "$out"
  grep -Fx 'Current Boolean: false' "$out"
  grep -Fx 'Winning priority: 100' "$out"
  grep -Fx '  host.nix' "$out"
''
