{ ... }:

{
  programs.nushell = {
    enable = true;
    configFile.text = ''
      $env.config = {
        show_banner: false,
        hooks: {
          pre_prompt: [{ ||
            if (which direnv | is-empty) {
              return
            }

            direnv export json | from json | default {} | load-env
            if ($env.PATH | describe) == "string" {
              $env.PATH = ($env.PATH | split row (char esep))
            }
          }]
        }
      };
    '';
    envFile.text = ''
      $env.EDITOR = "vim"
      $env.FJ_FALLBACK_HOST = "https://codeberg.org"

      use std "path add"
      path add ~/.local/bin
    '';
  };
}
