# Changelog

All notable changes to this project are documented in this file.

## [0.4.1] - 2026-12-21

### Bug Fixes

- *(tasks)* Use powershell instead of depreacted wslview for browse on Windows

## [0.4.0] - 2026-11-04

### Features

- Add task aliases
- Run tasks added since the shell started
- Add lint_yaml base task
- Add loadDir to the task scope

### Documentation

- Document task aliases
- Document the lint_yaml base task
- Document loadDir

## [0.3.0] - 2026-10-22

### Features

- Load env files into tasks
- Pick env files at runtime
- Set env variables from the command line
- Load secrets through a decoder
- Add "update flake" task
- *(mkTask)* Add keepGoing to run every composed task

### Bug Fixes

- Skip CI on tag pushes
- *(lint)* Render Nix escapes and nested interpolations in bash fragments
- Load tasks from a single file
- Drop support for x86_64-darwin

### Documentation

- Describe env files, secrets and the POSIX format
- Make lets follow the consumer's flake-parts
- Describe what lets test runs

## [0.2.1] - 2026-10-17

### Bug Fixes

- Lint inline run fragments in lint_nix-bash
- Report lint_nix-bash result like the other linters

### Performance

- Use gitMinimal in the tasks with git in runtimeInputs

## [0.2.0] - 2026-10-17

### Features

- Support darwin/aarch64 systems
- Run `lets` command from anywhere on the project
- Add browse base task
- Add argument aliases
- Add lint_commits base task
- Add shorthand options to lint_commit
- Allow combined short arguments in tasks

### Bug Fixes

- Task description is not escaped in help output
- Builtins ignore NO_COLOR in output
- Some linters do not fail even with errors
- Dedup euo pipefail in scripts and tasks
- Error/log are not handling color correctly
- Flake-parts module doesn't provide packages.default
- Version and release outputs don't handle multiline
- Reject reserved task name and handle duplication
- Reject empty required positionals
- Allow shell syntax in argument descriptions
- Show task description in single task help
- Ignore untracked files in the version clean-tree check

### Documentation

- Add shell completions and auto-doc to feature list
- Remove help and show from base tasks

## [0.1.0] - 2026-06-29

### Features

- Add release and version tasks and flow
- Syntax highlighting for version and relase output preview
- Add test task
- Add log helper functions
- Add shell completions
- Simplified setup with mkFlake
- Simplified baseTasks composition
- Remove builtin subcommands to standardize root API
- Format error output from builtins

### Bug Fixes

- Wrong positional argument indentation in help output
- Mute Rust info and warn logs in version and release output
- Devshell is composed correctly

### Performance

- Dedup extra nixpkgs of pre-commit-hooks

### Documentation

- Add complete standalone files for backing up examples in README
- Detail composable task library pattern
- Better flake composability instructions
- Rewrite of README intro

## [0.0.1] - 2026-06-24

### Features

- Initial commit
- Use underscore as task_type separator instead of dash
- Auto-discovery of tasks
- Add declarative flags
- [**breaking**] Rename flags -> args in task params
- [**breaking**] Support positional arguments
- Add text formating
- Add editorconfig config + hook/task/ci
- Add --task option in help
- Add show command
- Alias help subcommand with -h/--help flag
- Alias show subcommand with -s/--show flag
- Add project versioning & version flag

### Bug Fixes

- Mute dirty git warning
- Add shellcheck hint in .envrc
- Hello pkg is required in flake check
- Don't crash commands because of shellcheck failures
- --task=... isn't recognized as option

### Documentation

- Add CI examples and tips in readme
- Add missing "app" in task references
- More simple quickstart
- Restructure readme for better progressive disclosure
- Add editor support section and bash injection in task.run
- Mention support for inline arguments
