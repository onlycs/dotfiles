{ inputs, ... }:
{
  nixpkgs.overlays = [
    inputs.frc-nix.overlays.default
    inputs.antigravity-nix.overlays.default
    inputs.headlamp.overlays.default
    inputs.claude-code.overlays.default
  ];
}
