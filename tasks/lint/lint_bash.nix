{
  pkgs,
  mkTask,
  tasks,
  ...
}:
{
  lint_bash = mkTask {
    description = "Lint bash fragments in Nix files and all .sh files";
    runtimeInputs = with pkgs; [
      bash
      fd
      shfmt
      shellcheck
      tasks.lint_nix-bash.app
    ];
    run = ''
      lint_nix-bash

      fd --hidden --exclude .git --type f --extension sh --print0 |
        xargs -0 -r sh -c 'shfmt -d -i 2 "$@" && shellcheck "$@"' _

      echo "✅ Bash linter passed"
    '';
  };
}
