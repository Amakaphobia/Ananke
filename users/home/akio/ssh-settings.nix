{ config, lib, ... }:
let
  cfg = config.ananke.profiles.home.cli.ssh.akio;
in
{

  options.ananke.profiles.home.cli.ssh.akio = {
    enable = lib.mkEnableOption "akio's ssh settings";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.ananke.profiles.home.cli.ssh-agent.enable;
        message = "SSH is not installed. See: config.ananke.profiles.home.cli.ssh-agent.enable";
      }
    ];

    programs.ssh = {
      settings = {
        # Github
        "github.com" = {
          # git@github.com:owner/repo
          User = "git";
          HostName = "github.com";

          # Keep GitHub access independent of the private flake input.
          IdentityFile = "~/.ssh/github_nyx_ed25519";
          # do not try other known ssh keys
          IdentitiesOnly = true;
          # allow to remember key for 1 hour after first unlock
          AddKeysToAgent = "1h";
        };
      };
    };
  };

}
