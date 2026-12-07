{ pkgs, ... }:
{
  home.username = "angad";
  home.homeDirectory = "/home/angad";

  imports = [
    ../../modules/cli/cli-tools
    ../../modules/cli/git
    ../../modules/cli/ssh
    ../../modules/cli/zsh
    ../../modules/cli/nushell
    # ../../modules/wm/hyprland/home.nix
    # ../../modules/wm/shell/home.nix
    ../../modules/wm/plasma6/home.nix
    ../../modules/cli/kitty
    ../../modules/gui/apps
    ../../modules/gui/zed-editor
    ../../modules/gui/zen-browser
    # ../../modules/gui/gtk # Plasma themes GTK apps (Breeze) itself
    ../../modules/wm/easyeffects/home.nix
  ];

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    enableNushellIntegration = true;
    nix-direnv.enable = true;
  };

  home.shellAliases = {
    rebuild = "sudo SSH_AUTH_SOCK='/home/angad/.bitwarden-ssh-agent.sock' nixos-rebuild switch --flake ~/.dotfiles";
  };

  # Host-specific environment variables
  home.sessionVariables = {
    EDITOR = "vim";
  };

  # home.packages = with pkgs; [ gcr ];

  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-qt;
  };

  xdg.desktopEntries.aptakube = {
    name = "Aptakube";
    exec = "env GDK_BACKEND=x11 aptakube %U";
    terminal = false;
    categories = [ "Development" ];
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  home.stateVersion = "26.11";
}
