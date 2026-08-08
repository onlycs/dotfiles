{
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
      "Host *" = {
        IdentityAgent = "~/.bitwarden-ssh-agent.sock";
      };
    };
    enableDefaultConfig = false;
  };
}
