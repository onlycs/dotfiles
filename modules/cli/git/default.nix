{
  pkgs,
  ...
}:
{
  programs.git = {
    enable = true;

    signing = {
      key = "1C5ADE62BC38DC6EF9347C8143493A9A77837A6E";
      signByDefault = true;
    };

    settings = {
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;

      user = {
        name = "Angad Tendulkar";
        email = "angad@angad.page";
      };
    };

    settings = {
      url."git@codeberg.org:".insteadOf = "https://codeberg.org/";
    };
  };
}
