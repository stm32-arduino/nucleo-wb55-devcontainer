# Image du Codespace Arduino P-NUCLEO-WB55 : PlatformIO, toolchain STM32,
# core STM32duino et bibliothèque STM32duinoBLE sont installés à la
# construction pour que compiler ne demande aucun accès réseau.
# Contexte de construction : .devcontainer/source/.
#
# amd64 seulement (architecture de Codespaces).

FROM mcr.microsoft.com/devcontainers/python@sha256:b8311f1315c58c26a06e05fb44fe3f649e1df1ecceb86646d8b9f6a95c94ad07

LABEL org.opencontainers.image.source="https://github.com/stm32-arduino/nucleo-wb55-devcontainer" \
      org.opencontainers.image.description="Environnement Arduino P-NUCLEO-WB55 : PlatformIO, toolchain STM32 et STM32duinoBLE"

RUN [ "$(dpkg --print-architecture)" = amd64 ] \
    || { echo "Image amd64 seulement" >&2; exit 1; }

ARG NUCLEO_PYTHON=3.15
RUN [ "$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')" = "$NUCLEO_PYTHON" ] \
    || { echo "Python $NUCLEO_PYTHON attendu, obtenu : $(python3 --version)" >&2; exit 1; }

ENV PLATFORMIO_CORE_DIR=/opt/platformio \
    PLATFORMIO_SETTING_ENABLE_TELEMETRY=No \
    PLATFORMIO_SETTING_CHECK_PLATFORMIO_INTERVAL=36500

RUN set -eu; \
    mkdir -p /opt/nucleo /opt/platformio; \
    chown vscode:vscode /opt/nucleo /opt/platformio; \
    ln -s /opt/nucleo/venv/bin/pio /usr/local/bin/pio
USER vscode

ARG NUCLEO_PIO=6.1.19
RUN set -eu; \
    python -m venv /opt/nucleo/venv; \
    /opt/nucleo/venv/bin/pip install --no-cache-dir "platformio==${NUCLEO_PIO}"; \
    [ "$(pio --version)" = "PlatformIO Core, version ${NUCLEO_PIO}" ]

# Bibliothèque BLE officielle STM32duino, installée hors ligne dans /opt/nucleo/libs.
ARG NUCLEO_BLE=1.5.0
RUN set -eu; \
    mkdir -p /opt/nucleo/libs /opt/nucleo/exemples; \
    pio pkg install --storage-dir /opt/nucleo/libs -l "stm32duino/STM32duinoBLE@${NUCLEO_BLE}"; \
    ble_dir=$(dirname "$(grep -lx 'name=STM32duinoBLE' /opt/nucleo/libs/*/library.properties | head -n1)"); \
    ln -s "$ble_dir/examples/Central" /opt/nucleo/exemples/BLE_Central; \
    ln -s "$ble_dir/examples/Peripheral" /opt/nucleo/exemples/BLE_Peripheral

# Compilation d'amorçage : télécharge la plateforme ststm32, le core STM32duino
# et la toolchain ARM dans /opt/platformio, puis exporte le c_cpp_properties.json
# brut généré par PlatformIO avant de jeter le projet temporaire.
COPY --chown=vscode:vscode amorcage /tmp/amorcage
RUN set -eu; \
    cd /tmp/amorcage; \
    pio run -e nucleo_wb55rg_p; \
    pio project init --ide vscode --silent; \
    cp .vscode/c_cpp_properties.json /opt/nucleo/c_cpp_properties.raw.json; \
    cd /; \
    rm -rf /tmp/amorcage
USER root

# bats : permet de lancer la suite de tests des commandes dans l'image.
RUN apt-get update \
    && apt-get install -y --no-install-recommends bats \
    && rm -rf /var/lib/apt/lists/*

# Exemples de base pour la P-NUCLEO-WB55 (LEDs, boutons, liaison série).
COPY --chown=vscode:vscode exemples /opt/nucleo/exemples

# Commandes et bibliothèques partagées (placées après les couches lourdes).
COPY nucleo-commun.sh /usr/local/lib/nucleo/nucleo-commun.sh
COPY nucleo_serveur.py /usr/local/lib/nucleo/nucleo_serveur.py
COPY nucleo_intellisense.py /usr/local/lib/nucleo/nucleo_intellisense.py
COPY nucleo-exemples nucleo-compiler nucleo-copier nucleo-sauver nucleo-serveur nucleo-televerser nucleo-intellisense /usr/local/bin/

# Configuration IntelliSense C/C++ (ms-vscode.cpptools) pré-générée pour la
# P-NUCLEO-WB55RG : inclut Arduino.h, STM32duino et STM32duinoBLE hors ligne.
RUN set -eu; \
    python3 /usr/local/lib/nucleo/nucleo_intellisense.py \
      --source /opt/nucleo/c_cpp_properties.raw.json \
      --sortie /opt/nucleo/c_cpp_properties.json; \
    rm -f /opt/nucleo/c_cpp_properties.raw.json; \
    chown vscode:vscode /opt/nucleo/c_cpp_properties.json

# Page « Téléverser » (copie sur NODE_WB55RG + console série Web Serial).
COPY --chown=vscode:vscode flasher /opt/nucleo/flasher

# Message d'accueil du premier terminal.
COPY first-run-notice.txt /usr/local/etc/vscode-dev-containers/first-run-notice.txt

# zsh (avec oh-my-zsh) par défaut, historique conservé dans /workspaces,
# complétion zsh et bash des commandes nucleo-*.
COPY nucleo-historique.sh /usr/local/lib/nucleo/nucleo-historique.sh
COPY nucleo-completion.zsh /usr/local/lib/nucleo/nucleo-completion.zsh
COPY nucleo-completion.bash /usr/local/lib/nucleo/nucleo-completion.bash
COPY _nucleo /usr/local/share/zsh/site-functions/_nucleo
RUN set -eu; \
    chsh -s /usr/bin/zsh vscode; \
    chmod 644 /usr/local/share/zsh/site-functions/_nucleo; \
    rm -f /home/vscode/.zcompdump*; \
    printf '%s\n' '[ -r /usr/local/lib/nucleo/nucleo-historique.sh ] && . /usr/local/lib/nucleo/nucleo-historique.sh' \
      | tee -a /etc/zsh/zshenv /etc/bash.bashrc >/dev/null; \
    printf '%s\n' '[ -r /usr/local/lib/nucleo/nucleo-completion.zsh ] && . /usr/local/lib/nucleo/nucleo-completion.zsh' \
      >> /etc/zsh/zshrc; \
    printf '%s\n' '[ -r /usr/local/lib/nucleo/nucleo-completion.bash ] && . /usr/local/lib/nucleo/nucleo-completion.bash' \
      >> /etc/bash.bashrc
