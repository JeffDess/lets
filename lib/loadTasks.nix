{
  pkgs,
  src,
  system ? pkgs.stdenv.hostPlatform.system,
  specialArgs ? { },
  extraTasks ? { },
  envFiles ? [ ],
  secrets ? null,
}:
let
  inherit (pkgs) lib;
  decoder = import ./secrets.nix { inherit pkgs; } secrets;
  mkTask = import ./mkTask.nix { inherit pkgs envFiles secrets; };
  mkTasks = import ./mkTasks.nix;

  reserved = [
    "completions"
    "default"
    "help"
    "lets"
    "show"
  ];

  scope =
    tasks:
    {
      inherit
        pkgs
        lib
        system
        mkTask
        tasks
        ;
      loadDir = dir: loadDir dir tasks;
    }
    // specialArgs;

  apply = tasks: x: if builtins.isFunction x then x (scope tasks) else x;

  loadDir =
    dir: tasks:
    let
      entries = builtins.readDir dir;
      isTask =
        name: type:
        (type == "regular" && name != "default.nix" && lib.hasSuffix ".nix" name)
        || (type == "directory" && builtins.pathExists (dir + "/${name}/default.nix"));
      taskFiles = lib.filter (name: isTask name entries.${name}) (builtins.attrNames entries);
      perFile = map (name: apply tasks (import (dir + "/${name}"))) taskFiles;
      allKeys = lib.concatMap builtins.attrNames perFile;
      dupKeys = lib.unique (lib.filter (k: builtins.length (lib.filter (n: n == k) allKeys) > 1) allKeys);
    in
    lib.throwIf (dupKeys != [ ])
      "lets: task name(s) defined in more than one file: ${lib.concatStringsSep ", " dupKeys}"
      (lib.foldl' (acc: s: acc // s) { } perFile);

  loadPath =
    tasks:
    if builtins.readFileType src == "directory" then loadDir src tasks else apply tasks (import src);

  result = mkTasks (
    tasks: extraTasks // (if builtins.isPath src then loadPath tasks else apply tasks src)
  );

  aliases = lib.concatMap (t: t.aliases or [ ]) (builtins.attrValues result);
  names = builtins.attrNames result ++ aliases;
  aliasesUsed = lib.unique (
    lib.filter (a: builtins.length (lib.filter (n: n == a) names) > 1) aliases
  );
  aliasesMsg = "lets: task alias(es) already used: ${lib.concatStringsSep ", " aliasesUsed}";

  reservedUsed = lib.filter (n: builtins.elem n reserved) names;
  reservedMsg =
    "lets: task name(s) reserved by lets builtins: "
    + lib.concatStringsSep ", " reservedUsed
    + " (help/show/completions are flag apps; lets/default are packages)";
  envFilesErrors = import ./envFiles.nix { inherit lib; } envFiles;
in
builtins.seq decoder (
  lib.throwIf (envFilesErrors != [ ]) (lib.concatStringsSep "\n" envFilesErrors) (
    lib.throwIf (reservedUsed != [ ]) reservedMsg (lib.throwIf (aliasesUsed != [ ]) aliasesMsg result)
  )
)
