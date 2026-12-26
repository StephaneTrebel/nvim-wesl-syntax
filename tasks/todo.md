# Intégration WESL pour Neovim

- [x] Vérifier les solutions existantes et valider le périmètre : coloration sans LSP.
- [x] Isoler le travail et rédiger la spécification.
- [x] Relire la spécification avec Stéphane, puis détailler le plan d’implémentation.
- [x] Ajouter la détection `.wesl`, l’activation Tree-sitter et le guide d’installation.
- [x] Vérifier en mode headless avec et sans parseur, puis documenter les résultats.

## Revue

Sous Neovim 0.12.2, les tests échouaient avant l’ajout de la détection et de l’activation Tree-sitter. Les cinq modes passent avec les fichiers installés par `:TSInstall wesl` dans un environnement XDG isolé. Le chargement normal du plugin et l’activation de la coloration après redémarrage ont aussi été vérifiés. La configuration Neovim personnelle, le LSP et CoC n’ont pas été modifiés.
