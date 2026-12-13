#!/bin/bash
# Static check (no docker, no app): every place that names the shipped version agrees on it,
# and the image overrides upstream's dependency pins that @mastra/factory 0.34.0 outgrew.
#   test/pins_test.sh
cd "$(dirname "$0")/.."
VER=0.34.0 REV=1
fail=0
ok() { echo "ok   $1"; }
no() { echo "FAIL $1"; fail=1; }
chk() { [ -f "$3" ] || { echo "skip $1 ($3 not in this repo)"; return; }
  grep -q -- "$2" "$3" && ok "$1" || no "$1 ($3 lacks: $2)"; }

chk "template.json pins image tag"   "mastra-factory-railway:$VER-r$REV\"" template.json
chk "build.yml pushes the tag"       "mastra-factory-railway:$VER-r$REV$" .github/workflows/build.yml
grep -q "mastra-factory-railway:0.29.0" .github/workflows/build.yml && no "build.yml still names 0.29.0" || ok "build.yml has no 0.29.0"
chk "overview names @mastra/factory" "\`@mastra/factory\` $VER" TEMPLATE_OVERVIEW.md
chk "README names @mastra/factory"   "\`@mastra/factory\` $VER" README.md
chk "template.json note names it"    "@mastra/factory $VER" template.json
# upstream pins core 1.84 and friends; factory 0.34.0 needs core 1.89.0 exactly.
chk "image bumps @mastra/factory"    "'@mastra/factory': '$VER'" image/bump-deps.mjs
chk "image bumps @mastra/core"       "'@mastra/core': '1.89.0'" image/bump-deps.mjs
chk "image bumps @mastra/deployer"   "'@mastra/deployer': '1.89.0'" image/bump-deps.mjs
chk "image bumps platform-workspace" "'@mastra/platform-workspace': '2.0.1'" image/bump-deps.mjs
chk "Dockerfile runs bump-deps"      "bump-deps.mjs" image/Dockerfile
exit $fail
