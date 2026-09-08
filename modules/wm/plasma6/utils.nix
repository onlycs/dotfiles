{ lib }:
let
  fix0 = n: if n == 0 then 10 else n;
  keys = lib.lists.range 0 9;

  escRegex = s: builtins.replaceStrings [ "." "+" ] [ "\\." "\\+" ] s;
  regexconcat = strs: builtins.concatStringsSep "|" strs;
  csv = strs: builtins.concatStringsSep ", " strs;

  desktopShortcuts =
    action: modifier:
    builtins.listToAttrs (
      map (n: {
        name = "${action} ${toString (fix0 n)}";
        value = "${modifier}+${toString n}";
      }) keys
    );

  taskManagerEntries = builtins.listToAttrs (
    map (n: {
      name = "activate task manager entry ${toString (fix0 n)}";
      value = [ ];
    }) keys
  );

  hotkey = name: key: command: {
    inherit name key command;
  };
in
{
  inherit
    fix0
    keys
    escRegex
    regexconcat
    csv
    desktopShortcuts
    taskManagerEntries
    hotkey
    ;
}
