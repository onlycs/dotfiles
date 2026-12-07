{ pkgs, ... }: {
  programs.ssh = {
    enable = true;
    settings = {
      "Host launchpad" = {
        HostName = "launchpad.angad.page";
        User = "angad";
        IdentitiesOnly = true;
      };
      "Host jensanity" = {
        HostName = "jensanity";
        User = "angad";
        ProxyJump = "launchpad";
      };
      "Host databahn" = {
        HostName = "databahn";
        User = "angad";
        ProxyJump = "launchpad";
      };
    };
    enableDefaultConfig = false;
  };

  home.sessionVariables = {
    SSH_ASKPASS = "${pkgs.seahorse}/libexec/seahorse/ssh-askpass";
    SSH_ASKPASS_REQUIRE = "force";
  };
}
