#!/usr/bin/env bats

setup() {
  export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.org
  export GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.org
  SRC="$BATS_TEST_DIRNAME/../.devcontainer/source"
  export PATH="$SRC:$PATH"
  TMP="$(mktemp -d)"
  export NUCLEO_CPP_PROPERTIES="$TMP/modele.json"
  cat > "$NUCLEO_CPP_PROPERTIES" <<'JSON'
{
  "configurations": [{"name": "Nucleo-WB55", "includePath": ["${workspaceFolder}/src"]}],
  "version": 4
}
JSON
  DEPOT="$TMP/depot"
  mkdir -p "$DEPOT/src"
  echo '[env:nucleo_wb55rg_p]' > "$DEPOT/platformio.ini"
  echo 'void setup(){}' > "$DEPOT/src/main.cpp"
  git -C "$DEPOT" init -q
  git -C "$DEPOT" add -A
  git -C "$DEPOT" commit -q -m init
  cd "$DEPOT"
}

teardown() {
  cd /
  rm -rf "$TMP"
}

@test "installe le modèle et l'ignore dans git" {
  run nucleo-intellisense
  [ "$status" -eq 0 ]
  cmp -s "$NUCLEO_CPP_PROPERTIES" .vscode/c_cpp_properties.json
  [ -z "$(git status --porcelain)" ]
}

@test "respecte une configuration personnalisée" {
  mkdir -p .vscode
  printf '{"configurations": [{"name": "Perso"}], "version": 4}\n' > .vscode/c_cpp_properties.json
  run nucleo-intellisense
  [ "$status" -eq 0 ]
  grep -q '"Perso"' .vscode/c_cpp_properties.json
}

@test "ne fait rien hors projet PlatformIO" {
  mkdir -p "$TMP/vide"
  cd "$TMP/vide"
  run nucleo-intellisense
  [ "$status" -eq 0 ]
  [ ! -e .vscode ]
}
