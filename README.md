# nucleo-wb55-devcontainer

Image du Codespace pour programmer la carte **P-NUCLEO-WB55** (`nucleo_wb55rg_p`, microcontrôleur STM32WB55RG) en Arduino sans rien installer : PlatformIO, la toolchain ARM STM32, le core STM32duino et `STM32duinoBLE` sont pré-installés dans l'image. Compiler ne demande aucun accès réseau.

L'image est publiée sur `ghcr.io/stm32-arduino/nucleo-wb55-devcontainer`, avec un tag `AAAA.MM.N` (jamais de `latest`). Elle est conçue pour le dépôt modèle `stm32-arduino/nucleo-wb55-starter`.

## Commandes disponibles dans le terminal

| Commande | Rôle |
| --- | --- |
| `nucleo-exemples [filtre]` | liste les exemples disponibles (`Base/...`, `BLE_Central/...`, `BLE_Peripheral/...`) |
| `nucleo-compiler [GROUPE/Exemple]` | compile votre programme (`src/`), ou un exemple tel quel |
| `nucleo-copier [--remplacer] GROUPE/Exemple` | copie un exemple dans `src/` pour le modifier |
| `nucleo-televerser` | prépare l'envoi sur la carte : page « Téléverser » (copie sur `NODE_WB55RG` + console série Web Serial) ou glisser-déposer de `.nucleo/firmware.bin` |
| `nucleo-sauver ["message"]` | sauvegarde le travail sur GitHub |
| `nucleo-serveur start\|stop\|status` | gère le serveur de la page « Téléverser » (port 8080) |
| `nucleo-intellisense` | installe `.vscode/c_cpp_properties.json` (lancé automatiquement à la création du Codespace) |

Le terminal est **zsh avec oh-my-zsh** et dispose de la **complétion** des commandes `nucleo-*` (options décrites en français, groupes et exemples insensibles à la casse, disponible aussi en bash). L'historique est conservé dans `/workspaces/.zsh_history`.

L'image installe les extensions VS Code utiles : **C/C++** (`ms-vscode.cpptools`, avec IntelliSense pré-configuré hors ligne pour STM32duino et `STM32duinoBLE`), les tâches en **barre d'état** (`actboy168.tasks`) et en **barre latérale** (`iulian-radu-at.vscode-tasks-sidebar`), **EditorConfig**, le **pack français**, ainsi que **Copilot Chat sans complétion automatique** (tuteur IA cadré par `AGENTS.md` et `.github/copilot-instructions.md`).

## Contribuer

Voir [CONTRIBUTING.md](CONTRIBUTING.md) pour les tests, la construction locale et la publication d'une nouvelle version de l'image.
