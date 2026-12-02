#!/usr/bin/env bash
# Test de fumée hors ligne de l'image P-NUCLEO-WB55.
set -u

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PIO=$(sed -n 's/^ARG NUCLEO_PIO=//p' "$(dirname "${BASH_SOURCE[0]}")/source/Dockerfile")
BLE=$(sed -n 's/^ARG NUCLEO_BLE=//p' "$(dirname "${BASH_SOURCE[0]}")/source/Dockerfile")
PYTHON=$(sed -n 's/^ARG NUCLEO_PYTHON=//p' "$(dirname "${BASH_SOURCE[0]}")/source/Dockerfile")
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echec() { echo "✗ $*" >&2; exit 1; }
ok() { echo "✅ $*"; }

EXEMPLES=${NUCLEO_SMOKE_EXEMPLES:-tous}
case "$EXEMPLES" in
  tous | aucun) ;;
  *) echec "NUCLEO_SMOKE_EXEMPLES vaut tous ou aucun (obtenu : « $EXEMPLES »)" ;;
esac

[ -n "$PIO" ] && [ -n "$BLE" ] && [ -n "$PYTHON" ] || echec "ARG NUCLEO_* introuvables dans le Dockerfile"
command -v pio >/dev/null 2>&1 || echec "pio est introuvable"
[ "$(pio --version)" = "PlatformIO Core, version $PIO" ] \
  || echec "pio --version devrait afficher $PIO, obtenu : $(pio --version)"
ok "PlatformIO $PIO"

[ "$(id -un)" = vscode ] || echec "le smoke-test tourne en vscode (obtenu : $(id -un))"
ok "utilisateur vscode"

for py in python3 python /opt/nucleo/venv/bin/python; do
  v=$("$py" -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>/dev/null)
  [ "$v" = "$PYTHON" ] || echec "$py devrait être Python $PYTHON, obtenu : ${v:-introuvable}"
done
INTERPRETE=$(readlink -f "$(command -v python3)")
[ "$INTERPRETE" != "$(readlink -f /usr/bin/python3 2>/dev/null)" ] \
  || echec "python3 ne devrait pas être celui de Debian (/usr/bin/python3)"
[ "$(readlink -f /opt/nucleo/venv/bin/python)" = "$INTERPRETE" ] \
  || echec "le venv de PlatformIO devrait utiliser $INTERPRETE"
[ "$(zsh -lc 'readlink -f "$(command -v python3)"' 2>/dev/null)" = "$INTERPRETE" ] \
  || echec "dans un shell de connexion zsh, python3 devrait être $INTERPRETE"
ok "Python $PYTHON ($INTERPRETE)"

BLE_PROPS=$(grep -lx 'name=STM32duinoBLE' /opt/nucleo/libs/*/library.properties 2>/dev/null | head -n1)
[ -n "$BLE_PROPS" ] || echec "STM32duinoBLE introuvable dans /opt/nucleo/libs"
grep -qx "version=$BLE" "$BLE_PROPS" \
  || echec "STM32duinoBLE devrait être en version $BLE"
ok "STM32duinoBLE $BLE"

cp -r "$RACINE/.devcontainer/source/amorcage" "$TMP/projet"
cd "$TMP/projet" || exit 1

pio run -e nucleo_wb55rg_p >"$TMP/base.log" 2>&1 || { tail -30 "$TMP/base.log" >&2; echec "compilation du projet d'amorçage"; }
ok "projet d'amorçage compilé"

nucleo-exemples base | grep -qx Base/Blink || echec "nucleo-exemples base devrait lister Base/Blink"
nucleo-exemples ble | grep -qx BLE_Peripheral/LED || echec "nucleo-exemples ble devrait lister BLE_Peripheral/LED"
ok "nucleo-exemples"

nucleo-compiler base/blink >"$TMP/cmd.log" 2>&1 || { tail -30 "$TMP/cmd.log" >&2; echec "nucleo-compiler base/blink"; }
{ [ -s .nucleo/firmware.bin ] && grep -q '"programme": "Base/Blink"' .nucleo/firmware.json; } \
  || echec "nucleo-compiler n'a pas écrit .nucleo/firmware.bin et firmware.json"
ok "nucleo-compiler base/blink"

if [ "$EXEMPLES" != aucun ]; then
  for ex in Base/Blink Base/Boutons Base/SerialEcho BLE_Peripheral/LED BLE_Central/Scan; do
    debut=$SECONDS
    PLATFORMIO_SRC_DIR="/opt/nucleo/exemples/$ex" pio run -e nucleo_wb55rg_p >"$TMP/ex.log" 2>&1 </dev/null \
      || { tail -30 "$TMP/ex.log" >&2; echec "compilation de $ex"; }
    printf '%s %ss\n' "$ex" "$((SECONDS - debut))"
  done
  ok "exemples Base et BLE compilés hors ligne"
else
  ok "boucle des exemples sautée (NUCLEO_SMOKE_EXEMPLES=aucun)"
fi

getent passwd vscode | grep -q ':/usr/bin/zsh$' || echec "le shell de connexion de vscode devrait être /usr/bin/zsh"
[ -d "$HOME/.oh-my-zsh" ] || echec "oh-my-zsh devrait être installé"
mkdir "$TMP/ws"
[ "$(NUCLEO_WORKSPACES="$TMP/ws" zsh -ic 'print -r -- $HISTFILE' 2>/dev/null)" = "$TMP/ws/.zsh_history" ] \
  || echec "zsh devrait écrire son historique dans /workspaces/.zsh_history"
[ "$(NUCLEO_WORKSPACES="$TMP/ws" bash -ic 'echo "$HISTFILE"' 2>/dev/null)" = "$TMP/ws/.bash_history" ] \
  || echec "bash devrait écrire son historique dans /workspaces/.bash_history"
ok "zsh, oh-my-zsh et historique dans /workspaces"

CPP_PROPS=/opt/nucleo/c_cpp_properties.json
[ -s "$CPP_PROPS" ] || echec "modèle IntelliSense absent : $CPP_PROPS"
python3 - "$CPP_PROPS" <<'PY' || echec "modèle IntelliSense invalide"
import json, os, shlex, sys
from pathlib import Path

data = json.load(open(sys.argv[1], encoding="utf-8"))
assert data.get("version") == 4
configs = data.get("configurations") or []
assert configs and configs[0].get("name") == "Nucleo-WB55"
cfg = configs[0]
assert cfg.get("intelliSenseMode") == "linux-gcc-arm"

compiler = Path(shlex.split(cfg["compilerPath"])[0])
assert compiler.is_file() and os.access(compiler, os.X_OK), f"compilateur non exécutable : {compiler}"

includes = cfg.get("includePath") or []
forced = cfg.get("forcedInclude") or []
assert "${workspaceFolder}/src" in includes
for p in includes + forced:
    if p.startswith("${workspaceFolder}"):
        continue
    assert Path(p).exists(), f"chemin inexistant : {p}"

reel_includes = [Path(p) for p in includes if not p.startswith("${workspaceFolder}")]
for entete in ("Arduino.h", "variant_P_NUCLEO_WB55RG.h", "STM32duinoBLE.h", "Wire.h", "SPI.h"):
    assert any((d / entete).is_file() for d in reel_includes), f"en-tête introuvable : {entete}"
assert any(Path(p).name == "Arduino.h" and Path(p).is_file() for p in forced)

defines = set(cfg.get("defines") or [])
for macro in ("STM32WB55xx", "STM32WB", "ARDUINO_ARCH_STM32"):
    assert any(d == macro or d.startswith(macro + "=") for d in defines), f"macro absente : {macro} (présentes : {sorted(defines)})"
PY
ok "modèle IntelliSense C/C++ (/opt/nucleo/c_cpp_properties.json)"

nucleo-intellisense || echec "nucleo-intellisense a échoué"
cmp -s "$CPP_PROPS" "$TMP/projet/.vscode/c_cpp_properties.json" \
  || echec "nucleo-intellisense n'a pas copié le modèle"
mkdir -p "$TMP/vide"
(cd "$TMP/vide" && nucleo-intellisense) || echec "nucleo-intellisense devrait sortir en 0 hors projet"
[ ! -e "$TMP/vide/.vscode" ] || echec "nucleo-intellisense ne devrait rien créer hors projet"
ok "nucleo-intellisense"

[ -r /usr/local/share/zsh/site-functions/_nucleo ] || echec "complétion zsh absente"
zsh -fc '
  autoload -Uz compinit
  compinit -d "'"$TMP"'/zcompdump"
  for cmd in nucleo-exemples nucleo-compiler nucleo-copier nucleo-televerser nucleo-sauver nucleo-serveur nucleo-intellisense; do
    [ "${_comps[$cmd]:-}" = _nucleo ] || { echo "manquant en zsh : $cmd" >&2; exit 1; }
  done
' || echec "complétion zsh non enregistrée"
bash -ic '
  for cmd in nucleo-exemples nucleo-compiler nucleo-copier nucleo-televerser nucleo-sauver nucleo-serveur nucleo-intellisense; do
    complete -p "$cmd" >/dev/null 2>&1 || { echo "manquant en bash : $cmd" >&2; exit 1; }
  done
  COMP_WORDS=(nucleo-compiler base/)
  COMP_CWORD=1
  _nucleo_compiler_complete
  printf "%s\n" "${COMPREPLY[@]}" | grep -qx Base/Blink
' 2>/dev/null || echec "complétion bash invalide"
ok "complétion shell (zsh et bash)"
