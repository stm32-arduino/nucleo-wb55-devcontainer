#!/usr/bin/env bats

setup() {
  export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.org
  export GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.org
  SRC="$BATS_TEST_DIRNAME/../.devcontainer/source"
  export PATH="$BATS_TEST_DIRNAME/stubs:$SRC:$PATH"
  TMP="$(mktemp -d)"
  export NUCLEO_EXEMPLES="$TMP/exemples"
  export PIO_STUB_LOG="$TMP/pio.log"
  export SERVEUR_STUB_LOG="$TMP/serveur.log"
  mkdir -p "$NUCLEO_EXEMPLES/Base/Blink" "$NUCLEO_EXEMPLES/BLE_Peripheral/LED"
  echo '// blink' > "$NUCLEO_EXEMPLES/Base/Blink/Blink.ino"
  echo '// led' > "$NUCLEO_EXEMPLES/BLE_Peripheral/LED/LED.ino"
  DEPOT="$TMP/depot"
  mkdir -p "$DEPOT/src"
  echo '[env:nucleo_wb55rg_p]' > "$DEPOT/platformio.ini"
  echo 'void setup(){}' > "$DEPOT/src/main.cpp"
  printf '.nucleo/\n.pio/\n' > "$DEPOT/.gitignore"
  git -C "$DEPOT" init -q
  git -C "$DEPOT" add -A
  git -C "$DEPOT" commit -q -m init
  cd "$DEPOT"
}

teardown() {
  cd /
  rm -rf "$TMP"
}

@test "exemples liste et filtre sans casse" {
  run nucleo-exemples
  [ "$status" -eq 0 ]
  [ "$output" = $'BLE_Peripheral/LED\nBase/Blink' ]

  run nucleo-exemples ble
  [ "$status" -eq 0 ]
  [ "$output" = "BLE_Peripheral/LED" ]
}

@test "compiler src et exemple" {
  run nucleo-compiler
  [ "$status" -eq 0 ]
  grep -q '"programme": "src"' .nucleo/firmware.json
  [ -s .nucleo/firmware.bin ]

  run nucleo-compiler base/blink
  [ "$status" -eq 0 ]
  grep -qx "PLATFORMIO_SRC_DIR=$NUCLEO_EXEMPLES/Base/Blink" "$PIO_STUB_LOG"
  grep -q '"programme": "Base/Blink"' .nucleo/firmware.json
}

@test "echec compilation conserve le binaire précédent" {
  nucleo-compiler
  avant=$(cat .nucleo/firmware.bin)
  PIO_STUB_ECHEC=1 run nucleo-compiler
  [ "$status" -ne 0 ]
  [ "$(cat .nucleo/firmware.bin)" = "$avant" ]
}

@test "copier protège src modifié et accepte --remplacer" {
  echo '// modif' >> src/main.cpp
  run nucleo-copier Base/Blink
  [ "$status" -eq 1 ]
  [[ "$output" == *"--remplacer"* ]]

  run nucleo-copier --remplacer base/blink
  [ "$status" -eq 0 ]
  [ "$(ls src)" = Blink.ino ]
}

@test "televerser lance le serveur et affiche l'adresse Codespace" {
  run nucleo-televerser
  [ "$status" -eq 1 ]

  nucleo-compiler
  CODESPACE_NAME=mon-cs GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN=app.github.dev run nucleo-televerser
  [ "$status" -eq 0 ]
  [[ "$output" == *"https://mon-cs-8080.app.github.dev/"* ]]
  [[ "$output" == *"NODE_WB55RG"* ]]
  grep -qx "start" "$SERVEUR_STUB_LOG"
}
