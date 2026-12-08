{ inputs, ... }:
{
  nixpkgs.overlays = [
    inputs.frc-nix.overlays.default
    inputs.antigravity-nix.overlays.default
    inputs.headlamp.overlays.default
    inputs.claude-code.overlays.default
    inputs.kwi.overlays.default
    (final: prev: {
      sequoia-sq = prev.sequoia-sq.overrideAttrs (_: {
        cargoBuildNoDefaultFeatures = true;
        cargoBuildFeatures = [ "crypto-openssl" ];
        cargoCheckNoDefaultFeatures = true;
        cargoCheckFeatures = [ "crypto-openssl" ];
      });

      sops-sq = final.writeShellApplication {
        name = "sops-sq";
        runtimeInputs = [ final.sequoia-sq ];
        text = builtins.readFile ./sops-sq.sh;
      };

      sops = prev.sops.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [
          final.makeWrapper
        ];

        postFixup = (old.postFixup or "") + ''
          wrapProgram $out/bin/sops \
            --set SOPS_GPG_EXEC ${final.sops-sq}/bin/sops-sq
        '';
      });
    })
  ];
}
