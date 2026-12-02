# shellcheck shell=bash
# Complétion bash des commandes nucleo-* (sourcé par /etc/bash.bashrc).

_nucleo_filtrer_icase() {
  local cur="$1"
  shift
  local cur_min="${cur,,}" item
  COMPREPLY=()
  for item in "$@"; do
    case "${item,,}" in
      "$cur_min"*) COMPREPLY+=("$item") ;;
    esac
  done
}

_nucleo_groupes_bash() {
  local base="${NUCLEO_EXEMPLES:-/opt/nucleo/exemples}" d
  for d in "$base"/*/; do
    [ -d "$d" ] || continue
    d=${d%/}
    printf '%s\n' "${d##*/}"
  done | LC_ALL=C sort
}

_nucleo_exemples_bash() {
  local base="${NUCLEO_EXEMPLES:-/opt/nucleo/exemples}" d ex rest comp
  for d in "$base"/*/*/; do
    [ -d "$d" ] || continue
    d=${d%/}
    ex="${d##*/}"
    rest="${d%/*}"
    comp="${rest##*/}"
    printf '%s/%s\n' "$comp" "$ex"
  done | LC_ALL=C sort
}

_nucleo_exemples_complete() {
  local cur="${COMP_WORDS[COMP_CWORD]}"
  [ "$COMP_CWORD" -eq 1 ] || return 0
  if [[ "$cur" == -* ]]; then
    _nucleo_filtrer_icase "$cur" -h --help
    return 0
  fi
  local -a groupes
  mapfile -t groupes < <(_nucleo_groupes_bash)
  _nucleo_filtrer_icase "$cur" "${groupes[@]}"
}

_nucleo_compiler_complete() {
  local cur="${COMP_WORDS[COMP_CWORD]}"
  [ "$COMP_CWORD" -eq 1 ] || return 0
  if [[ "$cur" == -* ]]; then
    _nucleo_filtrer_icase "$cur" -h --help
    return 0
  fi
  local -a exs
  mapfile -t exs < <(_nucleo_exemples_bash)
  _nucleo_filtrer_icase "$cur" "${exs[@]}"
}

_nucleo_copier_complete() {
  local cur="${COMP_WORDS[COMP_CWORD]}"
  local i a_remplacer=0 nb_pos=0
  for ((i = 1; i < COMP_CWORD; i++)); do
    case "${COMP_WORDS[i]}" in
      --remplacer) a_remplacer=1 ;;
      -h|--help) return 0 ;;
      -*) ;;
      *) nb_pos=$((nb_pos + 1)) ;;
    esac
  done
  if [[ "$cur" == -* ]]; then
    if [ "$a_remplacer" -eq 0 ]; then
      _nucleo_filtrer_icase "$cur" --remplacer -h --help
    else
      _nucleo_filtrer_icase "$cur" -h --help
    fi
    return 0
  fi
  [ "$nb_pos" -eq 0 ] || return 0
  local -a exs
  mapfile -t exs < <(_nucleo_exemples_bash)
  _nucleo_filtrer_icase "$cur" "${exs[@]}"
}

_nucleo_serveur_complete() {
  local cur="${COMP_WORDS[COMP_CWORD]}"
  [ "$COMP_CWORD" -eq 1 ] || return 0
  if [[ "$cur" == -* ]]; then
    _nucleo_filtrer_icase "$cur" -h --help
  else
    _nucleo_filtrer_icase "$cur" start stop status
  fi
}

_nucleo_aide_seule_complete() {
  local cur="${COMP_WORDS[COMP_CWORD]}"
  [ "$COMP_CWORD" -eq 1 ] || return 0
  if [[ "$cur" == -* ]]; then
    _nucleo_filtrer_icase "$cur" -h --help
  else
    COMPREPLY=()
  fi
}

complete -F _nucleo_exemples_complete nucleo-exemples
complete -F _nucleo_compiler_complete nucleo-compiler
complete -F _nucleo_copier_complete nucleo-copier
complete -F _nucleo_serveur_complete nucleo-serveur
complete -F _nucleo_aide_seule_complete nucleo-televerser
complete -F _nucleo_aide_seule_complete nucleo-sauver
complete -F _nucleo_aide_seule_complete nucleo-intellisense
