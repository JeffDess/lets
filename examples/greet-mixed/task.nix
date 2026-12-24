{ mkTask, ... }:
{
  greet = mkTask {
    description = "Hello world with options around a positional";
    args = {
      firstname = {
        type = "positional";
        index = 1;
        default = "World";
      };
      lastname = {
        short = "n";
      };
      uppercase = {
        type = "flag";
        short = "u";
      };
    };
    run = ''
      # shellcheck disable=SC2154
      msg="Hello $firstname''${lastname:+ $lastname}!"
      if [ "$uppercase" = true ]; then
        msg="''${msg^^}"
      fi
      echo "$msg''${*:+ (the rest: $(printf '[%s]' "$@"))}"
    '';
  };

  greet_env = mkTask {
    description = "Hello world with a required env file";
    envFiles = [ "greet.env" ];
    run = ''
      echo "Hello $*"
    '';
  };
}
