{ pkgs, mkTask, ... }:
{
  lint_editor = mkTask {
    description = "Lint with editorconfig-checker";
    runtimeInputs = with pkgs; [ editorconfig-checker ];
    run = ''
      set -euo pipefail
      editorconfig-checker
      echo "✅ Editorconfig linter passed"
    '';
  };
}
