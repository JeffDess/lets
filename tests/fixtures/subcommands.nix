{ pkgs }:
let
  mkTask = import ../../lib/mkTask.nix { inherit pkgs; };
  build = cfg: (mkTask cfg).__build "ignored";
  args = {
    watch = {
      type = "flag";
      short = "w";
    };
    reporter = {
      short = "r";
      choices = [
        "dot"
        "tap"
      ];
    };
  };
in
import ../../lib/mkLets.nix {
  inherit pkgs;
  tasks = {
    test = build {
      description = "Run all tests";
      inherit args;
      run = "true";
    };
    test_unit = build {
      description = "Run unit tests";
      aliases = [ "check_unit" ];
      args = args // {
        coverage.type = "flag";
      };
      run = "true";
    };
    test_unit_db = build {
      description = "Run database unit tests";
      args.watch.type = "flag";
      run = "true";
    };
    test_e2e = build {
      description = "Run end-to-end tests";
      args.reporter = {
        type = "flag";
        short = "r";
      };
      run = "true";
    };
    image_build = build {
      description = "Build the image";
      args.tag = { };
      run = "true";
    };
  };
}
