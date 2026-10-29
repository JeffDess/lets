{
  loadDir,
  mkTask,
  tasks,
  ...
}:
loadDir ./.
// {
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
}
