#!/usr/bin/env bash
set -uo pipefail

lets_bin="$1"
stub="$(mktemp -d)"
cat >"$stub/nix" <<EOF
#!$BASH
[ "\$1" = run ] || exit 1
printf '%s:' "\${5#.#}"
shift 6
[ "\$#" = 0 ] || printf '[%s]' "\$@"
EOF
chmod +x "$stub/nix"
PATH="$stub:$PATH"
export PATH
touch flake.nix

fail=0
check() {
  if [ "$2" = "$3" ]; then
    printf '  ✅ %s\n' "$1"
  else
    printf '  ❌ %s\n     expected: [%s]\n     got:      [%s]\n' "$@"
    fail=1
  fi
}
runs() {
  local expected="$1"
  shift
  check "lets $*" "$expected" "$("$lets_bin" "$@" 2>&1)"
}
completes() {
  local expected="$1" got
  shift
  got="$("$lets_bin" __complete lets "$@" | cut -f1 | paste -sd' ' -)"
  check "lets $*<TAB>" "$expected" "$got"
}

runs "test:[--watch]" test --watch
runs "test_unit:[--watch]" test unit --watch
runs "test_unit:[--watch]" test --watch unit
runs "test_unit:[-w][a b][--watch]" test -w unit "a b" --watch
runs "test_unit_db:[--watch][--watch]" test --watch unit --watch db
runs "test_unit:[--watch]" check --watch unit

runs "test:[--reporter][unit]" test --reporter unit
runs "test_unit:[--reporter][dot]" test --reporter dot unit
runs "test_unit:[--reporter][unit]" test --reporter unit unit
runs "test_unit:[--reporter=dot]" test --reporter=dot unit
runs "test:[-r][unit]" test -r unit
runs "test_unit:[-rdot]" test -rdot unit
runs "test:[-wr][unit]" test -wr unit
runs "test_unit:[-wr][dot]" test -wr dot unit

runs "test_unit:[--coverage]" test --coverage unit
runs "test_unit:[--nope]" test --nope unit
runs "test_unit:[--help]" test --help unit
runs "test_e2e:[--watch]" test --watch e2e
runs "test_e2e:[--reporter]" test --reporter e2e
runs "image_build:[--tag][v1]" image --tag v1 build
runs 'ERROR: unknown task "image"' image --tag build

runs "test:[--watch][--][unit]" test --watch -- unit
runs "test:[--][unit]" test -- unit
runs "test:[--watch][other][unit]" test --watch other unit
runs "test:[-][unit]" test - unit
runs "test:[--reporter]" test --reporter
runs 'ERROR: unknown option "--watch"' --watch test unit

completes "e2e unit" test --watch ""
completes "db" test --watch unit ""
completes "--coverage --reporter -r --watch -w" test --watch unit "-"
completes "dot tap" test --watch unit --reporter ""
completes "--coverage --reporter -r --watch -w" test --reporter dot unit "-"
completes "--reporter -r --watch -w" test --reporter unit "-"
completes "--reporter -r --watch -w" test -- unit "-"
completes "--watch" test --watch unit --watch db "-"
completes "--coverage --reporter -r --watch -w" -e A=1 test --watch unit "-"

if [ "$fail" = 0 ]; then
  echo "✅ sub-command assertions passed"
else
  echo "❌ sub-command assertions failed" >&2
fi
exit "$fail"
