{ pkgs }:
let
  inherit (pkgs) lib;
  render = import ../../lib/render.nix { inherit pkgs; };

  renderDeploy =
    description:
    render {
      tasks.deploy = {
        inherit description;
        run = "true";
        runtimeInputs = [ ];
        args = { };
      };
    };

  helpLinesOf = description: (renderDeploy description).helpLines;

  aliasRender = render {
    tasks.browse = {
      description = "Browse";
      args.url = {
        type = "positional";
        index = 1;
        aliases = {
          docs = "https://example.com/docs";
          literal = tricky;
        };
      };
    };
  };
  taskAliasRender = render {
    tasks.lint_nix = {
      description = "Lint Nix files";
      aliases = [
        "nix_lint"
        "ln"
      ];
    };
  };
  repeatableRender = render {
    tasks.greet = {
      description = "Greet";
      args.name.repeatable = true;
    };
  };
  tricky = ''Deploy to "prod" with $HOME and $(whoami)'';
in
{
  ### Aliases ###

  testAliasValuesEscapedInHelp = {
    expr = lib.hasInfix (lib.escapeShellArg "          literal -> ${tricky}") aliasRender.helpLines;
    expected = true;
  };

  testAliasesInHelp = {
    expr = lib.hasInfix "docs -> https://example.com/docs" aliasRender.helpLines;
    expected = true;
  };

  testAliasesInShow = {
    expr = lib.hasInfix "docs -> https://example.com/docs" aliasRender.showDispatch;
    expected = true;
  };

  ### Repeatable ###

  testRepeatableInHelp = {
    expr = lib.hasInfix "(repeatable)" repeatableRender.helpLines;
    expected = true;
  };

  testRepeatableInShow = {
    expr = lib.hasInfix "(repeatable)" repeatableRender.showDispatch;
    expected = true;
  };

  ### Task aliases ###

  testTaskAliasesInHelpListing = {
    expr = lib.hasInfix (lib.escapeShellArg "lint nix, nix lint, ln") taskAliasRender.helpLines;
    expected = true;
  };

  testTaskHelpMatchesAliases = {
    expr = lib.hasInfix "lint_nix|nix_lint|ln)" taskAliasRender.taskHelp;
    expected = true;
  };

  testShowMatchesAliases = {
    expr = lib.hasInfix "lint_nix|nix_lint|ln)" taskAliasRender.showDispatch;
    expected = true;
  };

  ### Help description escaping ###

  testHelpDescriptionEscaped = {
    expr = lib.hasInfix (lib.escapeShellArg tricky) (helpLinesOf tricky);
    expected = true;
  };

  testHelpDescriptionNotInterpolatedRaw = {
    expr = lib.hasInfix ("\"" + tricky) (helpLinesOf tricky);
    expected = false;
  };

  ### Single task description ###

  testTaskHelpShowsDescription = {
    expr = lib.hasInfix (lib.escapeShellArg tricky) (renderDeploy tricky).taskHelp;
    expected = true;
  };

  testShowShowsDescription = {
    expr = lib.hasInfix (lib.escapeShellArg tricky) (renderDeploy tricky).showDispatch;
    expected = true;
  };
}
