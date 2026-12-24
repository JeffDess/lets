{ lib }:
let
  args = import ./args.nix { inherit lib; };
  inherit (args)
    isFlag
    isPositional
    isRepeatable
    longOf
    reqColOf
    ;

  esc = lib.escapeShellArg; # Single-quote escaping, for whole bash tokens.

  # Backslash escaping, for embedding inside a double-quoted context (${VAR:-HERE}).
  escDq = lib.escape [
    "\\"
    "\""
    "$"
    "`"
  ];

  defaultElems =
    f:
    let
      d = f.default or "";
    in
    map toString (if builtins.isList d then d else [ d ]);
  isEnvRef = el: lib.hasPrefix "$" el;
  envVarOf = el: lib.removeSuffix "}" (lib.removePrefix "{" (lib.removePrefix "$" el));
  literalDefaults = f: builtins.filter (el: !isEnvRef el) (defaultElems f);
in
{ name, normArgs }:
let
  resolvedName = name;
  argNames = builtins.attrNames normArgs;

  optNames = builtins.filter (n: !isPositional normArgs.${n}) argNames;
  posNames = builtins.sort (a: b: (normArgs.${a}.index or 0) < (normArgs.${b}.index or 0)) (
    builtins.filter (n: isPositional normArgs.${n}) argNames
  );

  # NOTE: Bind -h to --help only when no argument claims the short "h".
  usesShortH = lib.any (n: (normArgs.${n}.short or "") == "h") argNames;
  helpPat = (if usesShortH then "" else "-h|") + "--help";

  valueExpr =
    f:
    let
      envRefs = builtins.filter isEnvRef (defaultElems f);
      defaults = literalDefaults f;
      terminal = escDq (if defaults == [ ] then "" else lib.last defaults);
      chain = lib.foldr (el: acc: "\${" + envVarOf el + ":-" + acc + "}") terminal envRefs;
    in
    "\"" + chain + "\"";

  defDisplay =
    f:
    let
      defaults = builtins.filter (el: el != "") (literalDefaults f);
    in
    if isFlag f || defaults == [ ] then "" else "  (default: ${lib.last defaults})";

  hasRepeatableDefault = f: isRepeatable f && f ? default;

  initLines = lib.concatMap (
    n:
    let
      f = normArgs.${n};
      value = if isFlag f then lib.boolToString (f.default or false) else valueExpr f;
    in
    lib.optional (hasRepeatableDefault f) "_lets_default_${n}=${value}"
    ++ [
      "# shellcheck disable=SC2034"
      "${n}=${if isRepeatable f then "()" else value}"
    ]
  ) argNames;

  repeatableDefaults = lib.concatMap (n: [
    "if [ \"\${#${n}[@]}\" -eq 0 ] && [ -n \"$_lets_default_${n}\" ]; then"
    "  # shellcheck disable=SC2034"
    "  ${n}=(\"$_lets_default_${n}\")"
    "fi"
  ]) (builtins.filter (n: hasRepeatableDefault normArgs.${n}) argNames);

  assign = n: value: if isRepeatable normArgs.${n} then "${n}+=(${value})" else "${n}=${value}";

  posPlaceholders = lib.concatStrings (
    map (n: if (normArgs.${n}.required or false) then " <${n}>" else " [${n}]") posNames
  );

  # NOTE: Help text is printed single-quoted on purpose; silence SC2016 when it
  # looks like an expansion (e.g. a description mentioning $VAR).
  helpLine =
    line:
    lib.optional (lib.hasInfix "$" line || lib.hasInfix "`" line) "# shellcheck disable=SC2016"
    ++ [ "printf '%s\\n' ${esc line}" ];

  aliasLines = f: lib.concatMap (line: helpLine "          ${line}") (args.aliasHelp f);

  valOptNames = builtins.filter (n: !isFlag normArgs.${n}) optNames;
  flagNames = builtins.filter (n: isFlag normArgs.${n}) optNames;
  usageOptLine =
    n:
    let
      f = normArgs.${n};
      shortCol = if f ? short then "-${f.short}, " else "    ";
      valCol = if isFlag f then "" else " <value>";
      line = "  ${shortCol}${longOf n}${valCol}   ${f.description or ""}${defDisplay f}${reqColOf f}";
    in
    helpLine line ++ aliasLines f;
  usagePosLine =
    n:
    let
      f = normArgs.${n};
      line = "      <${n}>   ${f.description or ""}${defDisplay f}${reqColOf f}";
    in
    helpLine line ++ aliasLines f;
  usageLines = [
    "printf '%s\\n' ${esc "Usage: ${resolvedName}${lib.optionalString (optNames != [ ]) " [options]"}${posPlaceholders}"}"
  ]
  ++ lib.optional (valOptNames != [ ]) "printf '%s\\n' ${esc "Options:"}"
  ++ lib.concatMap usageOptLine valOptNames
  ++ lib.optional (flagNames != [ ]) "printf '%s\\n' ${esc "Flags:"}"
  ++ lib.concatMap usageOptLine flagNames
  ++ lib.optional (posNames != [ ]) "printf '%s\\n' ${esc "Arguments:"}"
  ++ lib.concatMap usagePosLine posNames;

  optClauses =
    on:
    lib.concatMap (
      n:
      let
        f = normArgs.${n};
        long = longOf n;
        pat = (if f ? short then "-${f.short}|" else "") + long;
      in
      if isFlag f then
        [ "  ${pat})" ] ++ on.flag n ++ [ "    ;;" ]
      else
        [ "  ${pat})" ]
        ++ on.value n
        ++ [
          "    ;;"
          "  ${long}=*)"
        ]
        ++ on.inline n
        ++ [ "    ;;" ]
    ) optNames;

  caseClauses = optClauses {
    flag = n: [
      "    # shellcheck disable=SC2034"
      "    ${n}=true"
      "    shift"
    ];
    value = n: [
      "    if [ \"$#\" -lt 2 ]; then error \"$1 requires a value\"; exit 1; fi"
      "    # shellcheck disable=SC2034"
      "    ${assign n "\"$2\""}"
      "    shift 2"
    ];
    inline = n: [
      "    # shellcheck disable=SC2034"
      "    ${assign n "\"\${1#*=}\""}"
      "    shift"
    ];
  };

  # NOTE: Split a combined short form like getopt: `-ab` -> `-a -b`, and the
  # rest is the value when the first letter takes one (`-nFoo` -> `-n Foo`).
  valShorts = map (n: normArgs.${n}.short) (builtins.filter (n: normArgs.${n} ? short) valOptNames);
  flagShorts =
    lib.optional (!usesShortH) "h"
    ++ map (n: normArgs.${n}.short) (builtins.filter (n: normArgs.${n} ? short) flagNames);
  bundleRegex =
    let
      flags = "[${lib.concatStrings flagShorts}]";
      values = "[${lib.concatStrings valShorts}]";
    in
    if valShorts == [ ] then
      "^-${flags}+$"
    else if flagShorts == [ ] then
      "^-${values}"
    else
      "^-(${flags}+$|${flags}*${values})";

  # NOTE: Unknown options are kept as is once a word was seen, so that tasks can
  # forward "$@" to another tool. A bundle is only split when all of it is known.
  seenWord = "[ \"\${#_lets_words[@]}\" -gt 0 ]";
  keepClause = [
    "    _lets_words+=(\"$1\")"
    "    shift"
  ];
  wordClause = [ "  *)" ] ++ keepClause ++ [ "    ;;" ];
  unknownClause =
    onFirst:
    [
      "  -*)"
      "    ${seenWord} || ${onFirst}"
    ]
    ++ keepClause
    ++ [ "    ;;" ];

  bundleClause = [
    "  -[!-]?*)"
    "    if ${seenWord} && ! [[ $1 =~ ${bundleRegex} ]]; then"
  ]
  ++ map (l: "  " + l) keepClause
  ++ [
    "      continue"
    "    fi"
  ]
  ++ (
    if valShorts == [ ] then
      [ "    set -- \"\${1:0:2}\" \"-\${1:2}\" \"\${@:2}\"" ]
    else
      [
        "    case \"\${1:1:1}\" in"
        "    ${lib.concatStringsSep " | " valShorts}) set -- \"\${1:0:2}\" \"\${1:2}\" \"\${@:2}\" ;;"
        "    *) set -- \"\${1:0:2}\" \"-\${1:2}\" \"\${@:2}\" ;;"
        "    esac"
      ]
  )
  ++ [ "    ;;" ];

  scanClauses = optClauses {
    flag = _: [ "    shift" ];
    value = _: [
      "    [ \"$#\" -ge 2 ] || return 1"
      "    shift 2"
    ];
    inline = _: [ "    shift" ];
  };

  scanFunction = [
    "_lets_wants_help() {"
  ]
  ++ map (l: "  " + l) (
    [
      "local _lets_words=()"
      "while [ \"$#\" -gt 0 ]; do"
      "  case \"$1\" in"
      "  ${helpPat}) return 0 ;;"
    ]
    ++ scanClauses
    ++ [ "  --) return 1 ;;" ]
    ++ bundleClause
    ++ unknownClause "return 1"
    ++ wordClause
    ++ [
      "  esac"
      "done"
      "return 1"
    ]
  )
  ++ [ "}" ];

  positionalBindings = lib.concatMap (
    n:
    let
      f = normArgs.${n};
    in
    [ "# shellcheck disable=SC2034" ]
    ++ (
      if (f.required or false) then
        [
          "if [ \"$#\" -gt 0 ]; then ${n}=\"$1\"; shift; else error \"<${n}> is required\"; exit 1; fi"
        ]
      else
        [ "if [ \"$#\" -gt 0 ]; then ${n}=\"$1\"; shift; fi" ]
    )
  ) posNames;

  requiredChecks = lib.concatMap (
    n:
    let
      f = normArgs.${n};
      label = if isPositional f then "<${n}>" else longOf n;
      check = value: "if [ -z \"${value}\" ]; then error \"${label} is required\"; exit 1; fi";
    in
    lib.optionals ((f.required or false) && !isFlag f) (
      if isRepeatable f then
        [
          "for _lets_value in \"\${${n}[@]:-}\"; do"
          "  ${check "$_lets_value"}"
          "done"
        ]
      else
        [ (check "\${${n}-}") ]
    )
  ) argNames;

  aliasBindings = lib.concatMap (
    n:
    let
      aliases = normArgs.${n}.aliases or { };
      repeatable = isRepeatable normArgs.${n};
      target = if repeatable then "${n}[_lets_i]" else n;
      resolve = [
        "# shellcheck disable=SC2016"
        "case \"\${${target}}\" in"
      ]
      ++ lib.mapAttrsToList (alias: value: "  ${esc alias}) ${target}=${esc value} ;;") aliases
      ++ [ "esac" ];
    in
    lib.optionals (aliases != { }) (
      if repeatable then
        [ "for _lets_i in \"\${!${n}[@]}\"; do" ] ++ map (l: "  " + l) resolve ++ [ "done" ]
      else
        resolve
    )
  ) argNames;
in
{
  wantsHelp = lib.concatStringsSep "\n" scanFunction;
  parse = lib.concatStringsSep "\n" (
    initLines
    ++ [
      ""
      "_lets_words=()"
      "while [ \"$#\" -gt 0 ]; do"
      "  case \"$1\" in"
      "  ${helpPat})"
    ]
    ++ map (l: "    " + l) usageLines
    ++ [
      "    exit 0"
      "    ;;"
    ]
    ++ caseClauses
    ++ [
      "  --)"
      "    shift"
      "    break"
      "    ;;"
    ]
    ++ bundleClause
    ++ unknownClause "{ error \"unknown option: $1\"; exit 1; }"
    ++ wordClause
    ++ [
      "  esac"
      "done"
      "set -- \"\${_lets_words[@]}\" \"$@\""
    ]
    ++ lib.optional (posNames != [ ]) ""
    ++ positionalBindings
    ++ repeatableDefaults
    ++ aliasBindings
    ++ requiredChecks
  );
}
