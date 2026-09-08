{
  lib,
  pkgs,
  ...
}:

let
  zshTransientPrompt = pkgs.fetchFromGitHub {
    owner = "olets";
    repo = "zsh-transient-prompt";
    rev = "v1.0.1";
    hash = "sha256-v4RuB/LL5/6d0FPDPrheFN5o1ZXKjIbfThz/sKSEuII=";
  };
in

{
  programs.zsh = {
    enable = true;
    syntaxHighlighting.enable = true;
    initContent = lib.mkMerge [
      (lib.mkOrder 900 ''
        # Remove Zsh's extra space after the right prompt.
        ZLE_RPROMPT_INDENT=0
      '')

      (lib.mkOrder 1100 ''
        # Keep Starship on the active line and reduce previous prompts to `~>`.
        TRANSIENT_PROMPT_PROMPT=$PROMPT
        TRANSIENT_PROMPT_RPROMPT=$RPROMPT
        TRANSIENT_PROMPT_TRANSIENT_PROMPT='%(?.%F{green}.%F{red})~>%f '
        TRANSIENT_PROMPT_TRANSIENT_RPROMPT=
        source ${zshTransientPrompt}/transient-prompt.plugin.zsh
      '')
    ];
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    presets = [
      # "pure-preset"
      "nerd-font-symbols"
    ];

    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_state$git_status$character";
      right_format = "$cmd_duration$nix_shell$time";

      character = {
        success_symbol = "[~>](green)";
        error_symbol = "[~>](red)";
      };
      cmd_duration = {
        min_time = 1000;
        format = "[$duration]($style) ";
      };

      git_branch.format = "[$symbol$branch(:$remote_branch)]($style) ";
      nix_shell.format = "[$symbol$state]($style) ";

      time = {
        disabled = false;
        format = "[$time]($style)";
        style = "bright-black";
        time_format = "%I:%M:%S %p";
      };

      directory = {
        truncate_to_repo = false;
        truncation_symbol = "…/";
        format = "([$path ]($style))";
        substitutions = [
          {
            from = "^~$";
            to = "";
            regex = true;
          }
        ];
      };
    };
  };
}
