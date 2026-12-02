# Contribuer

Tout ce qui fabrique l'image est dans `.devcontainer/source/`.

## Lancer les tests

```sh
bats tests/
python3 -m unittest discover -s tests -p 'test_*.py'
node --test tests/*.test.mjs
```

## Construire l'image et lancer le smoke-test hors ligne

```sh
docker build -t nucleo-wb55-devcontainer:dev .devcontainer/source
docker run --rm --network none -u vscode -v "$PWD":/work:ro -w /work \
  nucleo-wb55-devcontainer:dev .devcontainer/smoke-test.sh
```

## Publier une nouvelle image

1. Mettre à jour la version `AAAA.MM.N` dans `.devcontainer/devcontainer.json` et `exemples/devcontainer.json`, puis fusionner sur `main`.
2. Poser et pousser le tag `devcontainer-AAAA.MM.N` : le workflow `devcontainer-publish.yml` reconstruit l'image sans cache, passe le smoke-test et pousse `ghcr.io/stm32-arduino/nucleo-wb55-devcontainer:AAAA.MM.N`.
3. À la première publication, rendre le paquet **public** dans les réglages du paquet sur GitHub.
4. Mettre à jour la ligne `image` dans `.devcontainer/devcontainer.json` de `stm32-arduino/nucleo-wb55-starter`.
