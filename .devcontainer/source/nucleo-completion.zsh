# Réglages zsh pour la complétion des commandes nucleo-* (sourcé par /etc/zsh/zshrc).
zstyle ':completion:*:nucleo-*:*' group-name ''
zstyle ':completion:*:nucleo-*:*' format '%B%F{cyan}-- %d --%f%b'
zstyle ':completion:*:nucleo-*:*' complete-options true
