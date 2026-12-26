# Coloration WESL dans Neovim

## Objectif

Ouvrir ou créer un fichier `.wesl` dans Neovim et bénéficier d’une coloration syntaxique sans serveur de langage. La première version cible Neovim 0.12, notamment la version 0.12.2 testée pendant l’exploration.

## Intégration

- Le plugin enregistre l’extension `.wesl` comme type de fichier `wesl`, puis démarre Tree-sitter uniquement sur les buffers de ce type lorsque les ressources nécessaires sont disponibles.
- La grammaire et les requêtes de coloration proviennent de [`webgpu-tools/tree-sitter-wesl`](https://github.com/webgpu-tools/tree-sitter-wesl), dans `queries/nvim` pour les requêtes. Le projet ne maintient ni copie de la grammaire ni syntaxe Vim parallèle.
- Le README documente l’installation du plugin et l’enregistrement du parseur personnalisé avec `nvim-treesitter` (branche `main`). Le plugin n’installe rien au démarrage et ne charge pas `nvim-treesitter` lui-même : il utilise les API de Neovim.
- Si le parseur ou les requêtes de coloration manquent, le fichier s’ouvre normalement avec le type `wesl`, sans coloration Tree-sitter. Le README indique comment vérifier cette situation. Une erreur de requête présente mais invalide ne doit pas être masquée comme une dépendance absente.
- Aucun changement pour `.wgsl` ou les autres types de fichiers. L’indentation spécifique, le LSP (`wgsl-analyzer`) et CoC sont hors périmètre.

## Critères d’acceptation

Des tests Neovim headless vérifient :

1. La détection `wesl` à l’ouverture d’un fichier existant et d’un nouveau fichier `.wesl`.
2. L’activation de la coloration avec les ressources amont : un shader de test est analysé sans erreur et les requêtes capturent `import`, le nom de l’attribut `@if` et `fn` dans les groupes attendus.
3. L’ouverture sans erreur et sans coloration Tree-sitter quand le parseur ou les requêtes manquent.
4. L’absence de changement de type de fichier ou d’activation de la coloration WESL sur `.wgsl`.
