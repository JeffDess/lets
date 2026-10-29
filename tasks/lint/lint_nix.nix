{ pkgs, mkTask, ... }:
{
  lint_nix = mkTask {
    description = "Lint Nix files with statix and deadnix";
    runtimeInputs = with pkgs; [
      statix
      deadnix
    ];
    run = ''
      statix check .
      deadnix --fail .
      echo "✅ Nix linter passed"
    '';
  };
}
