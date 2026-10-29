scope@{
  lib,
  mkTask,
  tasks,
  ...
}:
let
  isTask = name: type: type == "regular" && name != "default.nix" && lib.hasSuffix ".nix" name;
  files = lib.attrNames (lib.filterAttrs isTask (builtins.readDir ./.));
in
builtins.foldl' (acc: name: acc // import (./. + "/${name}") scope) {
  lint = mkTask {
    description = "Run all lint tasks";
    keepGoing = true;
    runtimeInputs = with tasks; [
      lint_nix.app
      lint_bash.app
      lint_editor.app
      lint_yaml.app
    ];
    run = ''
      lint_nix
      lint_bash
      lint_editor
      lint_yaml
    '';
  };
} files
