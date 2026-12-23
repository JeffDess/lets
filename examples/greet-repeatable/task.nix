{ mkTask, ... }:
{
  greet = mkTask {
    description = "Hello world with a repeatable option";
    args = {
      name = {
        description = "Who to greet";
        short = "n";
        repeatable = true;
      };
    };
    run = ''
      for n in "''${name[@]}"; do
        echo "Hello $n"
      done
    '';
  };
  fallback = mkTask {
    description = "Fall back to a single value";
    args.name = {
      repeatable = true;
      default = [
        "$LETS_GREET_NAME"
        "boss"
      ];
      aliases.boss = "Jeff";
    };
    run = ''printf '<%s>\n' "''${name[@]}"'';
  };
  environment = mkTask {
    description = "Default to a variable named like the option";
    args.LETS_GREET_NAME = {
      repeatable = true;
      default = [ "$LETS_GREET_NAME" ];
    };
    run = ''echo "''${#LETS_GREET_NAME[@]}: ''${LETS_GREET_NAME[*]}"'';
  };
  required = mkTask {
    description = "Require at least one value";
    args.name = {
      repeatable = true;
      required = true;
    };
    run = ''echo "''${#name[@]}: ''${name[*]}"'';
  };
  last = mkTask {
    description = "Keep the last value of a regular option";
    args.name = { };
    run = ''echo "$name"'';
  };
}
