#!/usr/bin/env bats

setup() {
  SRC="$BATS_TEST_DIRNAME/../.devcontainer/source"
  TMP="$(mktemp -d)"
  export NUCLEO_EXEMPLES="$TMP/exemples"
  mkdir -p \
    "$NUCLEO_EXEMPLES/Base/Blink" \
    "$NUCLEO_EXEMPLES/Base/Boutons" \
    "$NUCLEO_EXEMPLES/BLE_Peripheral/LED"
}

teardown() {
  rm -rf "$TMP"
}

@test "bash : complétion des commandes nucleo-*" {
  run bash -c '
    source "$1/nucleo-completion.bash"
    for cmd in nucleo-exemples nucleo-compiler nucleo-copier nucleo-televerser nucleo-sauver nucleo-serveur nucleo-intellisense; do
      complete -p "$cmd" >/dev/null || exit 1
    done
    COMP_WORDS=(nucleo-compiler base/)
    COMP_CWORD=1
    _nucleo_compiler_complete
    printf "%s\n" "${COMPREPLY[@]}"
  ' _ "$SRC"
  [ "$status" -eq 0 ]
  [ "$output" = $'Base/Blink\nBase/Boutons' ]
}

@test "zsh : _nucleo enregistre toutes les commandes" {
  command -v zsh >/dev/null 2>&1 || skip "zsh absent"
  run zsh -n "$SRC/_nucleo"
  [ "$status" -eq 0 ]
  run zsh -n "$SRC/nucleo-completion.zsh"
  [ "$status" -eq 0 ]
  run zsh -f -c '
    fpath=("$1" $fpath)
    autoload -Uz compinit
    compinit -u -d "$2/zcompdump"
    for cmd in nucleo-exemples nucleo-compiler nucleo-copier nucleo-televerser nucleo-sauver nucleo-serveur nucleo-intellisense; do
      [ "${_comps[$cmd]:-}" = _nucleo ] || exit 1
    done
  ' _ "$SRC" "$TMP"
  [ "$status" -eq 0 ]
}
