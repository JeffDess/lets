{ pkgs, mkTask, ... }:
{
  lint_nix-bash = mkTask {
    description = "Lint bash fragments embedded in Nix files";
    runtimeInputs = with pkgs; [
      findutils
      gawk
      shfmt
      shellcheck
    ];
    run = builtins.readFile ./lint-nix-bash-fragments.sh;
  };
}
