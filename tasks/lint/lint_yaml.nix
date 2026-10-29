{ pkgs, mkTask, ... }:
{
  lint_yaml = mkTask {
    description = "Lint YAML files with yamllint";
    runtimeInputs = with pkgs; [ yamllint ];
    args = {
      directory = {
        short = "d";
        default = ".";
      };
    };
    run = ''
      info "Running yamllint on:"
      # shellcheck disable=SC2154
      yamllint --list-files "$directory" | sort | xargs -I {} echo "  {}"
      echo
      yamllint "$directory"
      echo "✅ YAML linter passed"
    '';
  };
}
