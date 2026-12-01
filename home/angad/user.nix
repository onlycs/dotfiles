{ pkgs, ... }:
let
  user = "angad";
  full = "Angad Tendulkar";
  face = pkgs.runCommand "face.png" {
    nativeBuildInputs = [ pkgs.imagemagick ];
  } ''magick convert ${../../assets/profile.jpg} -resize 512 "$out"'';
in
{
  users.users.${user} = {
    description = full;
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "input"
      "adbusers"
      "dialout"
      "ydotool"
    ];
    shell = pkgs.nushell;
  };
  system.activationScripts.setUserFace = ''
    mkdir -p /var/lib/AccountsService/icons
    mkdir -p /var/lib/AccountsService/users
    cp ${face} /var/lib/AccountsService/icons/${user}
    cat > /var/lib/AccountsService/users/${user} <<EOF
    [User]
    Icon=/var/lib/AccountsService/icons/${user}
    SystemAccount=false
    EOF
  '';
}
