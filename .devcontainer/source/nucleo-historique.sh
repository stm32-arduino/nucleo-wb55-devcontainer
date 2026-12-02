# Historique des shells conservé dans /workspaces (volume persistant du Codespace).
_nucleo_ws="${NUCLEO_WORKSPACES:-/workspaces}"
if [ -d "$_nucleo_ws" ] && [ -w "$_nucleo_ws" ]; then
  if [ -n "${ZSH_VERSION-}" ]; then
    HISTFILE="$_nucleo_ws/.zsh_history"
  elif [ -n "${BASH_VERSION-}" ]; then
    HISTFILE="$_nucleo_ws/.bash_history"
    shopt -s histappend
    case ";${PROMPT_COMMAND-};" in
      *";history -a;"*) ;;
      *) PROMPT_COMMAND="history -a${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
    esac
  fi
fi
unset _nucleo_ws
