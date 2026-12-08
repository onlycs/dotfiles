# Replacements for the Hyprland-only tools (hyprshot, hyprpicker), which need
# wlr-screencopy and don't work on KWin.
{ pkgs }:
let
  spectacle = "${pkgs.kdePackages.spectacle}/bin/spectacle";
  wlCopy = "${pkgs.wl-clipboard}/bin/wl-copy";
in
{
  # Print: region screenshot to ~/Pictures/Screenshots, copy it, open in Gwenview.
  screenshot = pkgs.writeShellScript "screenshot-region" ''
    dir="$HOME/Pictures/Screenshots"
    mkdir -p "$dir"
    file="$dir/$(date +%Y-%m-%d-%H%M%S).png"
    ${spectacle} --background --nonotify --region --output "$file" || exit 1
    [ -s "$file" ] || exit 0
    ${wlCopy} --type image/png < "$file"
    ${pkgs.kdePackages.gwenview}/bin/gwenview "$file" &
  '';

  # Super+Print: OCR a region into the clipboard.
  ocr = pkgs.writeShellScript "ocr-region" ''
    tmp="$(mktemp --suffix=.png)"
    trap 'rm -f "$tmp"' EXIT
    ${spectacle} --background --nonotify --region --output "$tmp" || exit 1
    [ -s "$tmp" ] || exit 0
    ${pkgs.tesseract}/bin/tesseract "$tmp" - | ${wlCopy}
  '';

  # Super+C: pick a color with KWin's built-in picker, copy it as #RRGGBB.
  colorPicker = pkgs.writeShellScript "color-picker" ''
    # Replies "(u) <argb>" once you click.
    argb="$(${pkgs.systemd}/bin/busctl --user --timeout=120 call \
      org.kde.KWin /ColorPicker org.kde.kwin.ColorPicker pick | ${pkgs.gawk}/bin/awk '{print $2}')"
    [ -n "$argb" ] || exit 1
    printf '#%06X' $(( argb & 0xFFFFFF )) | ${wlCopy}
  '';
}
