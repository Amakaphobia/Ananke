{ config, lib, ... }:
let
  cfg = config.ananke.profiles.home.shell.addons;
in
{
  imports = [
    ../common
  ];

  options.ananke.profiles.home.shell.addons = {
    enable = lib.mkEnableOption "shell addons";
  };
  config = lib.mkIf cfg.enable {
    programs = {
      # direnv
      direnv.enableZshIntegration = lib.mkDefault cfg.direnv.enable;
      # eza
      eza.enableZshIntegration = lib.mkDefault cfg.eza.enable;
      # FZF
      fzf.enableZshIntegration = lib.mkDefault cfg.fzf.enable;
      # navi
      navi.enableZshIntegration = lib.mkDefault cfg.navi.enable;
      # starship
      starship.enableZshIntegration = lib.mkDefault cfg.starship.enable;

      # stop television from overlapping with fzf
      television.enableZshIntegration = lib.mkDefault (!config.programs.fzf.enable);

      # make zsh command duration and exit status available to starship
      zsh.initContent = lib.mkIf cfg.starship.enable (
        lib.mkAfter ''
          autoload -Uz add-zsh-hook

          _ananke_starship_export_command_info() {
            if [[ -v STARSHIP_CMD_STATUS && -v STARSHIP_DURATION ]]; then
              export ANANKE_CMD_STATUS="$STARSHIP_CMD_STATUS"
              export ANANKE_CMD_DURATION="$STARSHIP_DURATION"
            else
              unset ANANKE_CMD_STATUS ANANKE_CMD_DURATION
            fi
          }

          add-zsh-hook precmd _ananke_starship_export_command_info
           
          autoload -Uz add-zle-hook-widget

          _ananke_transient_prompt() {
            local PROMPT=$'\n%F{green}%1~%f %B%F{magenta}-->%f%b '
            local RPROMPT=""
            zle .reset-prompt
            zle -R
          }

          add-zle-hook-widget line-finish _ananke_transient_prompt
        ''
      );
      # zoxide
      zoxide.enableZshIntegration = lib.mkDefault cfg.zoxide.enable;
    };
  };
}
