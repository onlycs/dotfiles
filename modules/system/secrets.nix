{ config, pkgs, ... }: {
  sops = {
    environment.SOPS_GPG_EXEC = "${pkgs.sops-sq}/bin/sops-sq";
    defaultSopsFile = ../../secrets/secrets.yaml;
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    secrets.cloudflare-env = { };
    secrets.wghome-env = { };
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "angad@angad.page";

    certs."dev.angad.page" = {
      domain = "dev.angad.page";
      extraDomainNames = [ "*.dev.angad.page" ];
      dnsProvider = "cloudflare";
      environmentFile = config.sops.secrets.cloudflare-env.path;
    };
  };
}
