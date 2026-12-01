# mars-store-data

The app catalog and icons the Mars Store reads. Nothing here is edited by hand: the
`catalog` workflow rebuilds it every day from
[marsian83/dotfiles](https://github.com/marsian83/dotfiles) (the builder in
`src/mars-shell/core/storebuild`, the hand-picked links and lists in
`mars/.local/share/mars/store/curated.toml`).

- **Catalog**: the asset of the `catalog` release, replaced in place each day:
  `https://github.com/marsian83/mars-store-data/releases/download/catalog/catalog-v1.mcat.gz`.
  The `v1` is the format's major version; a new major gets its own file next to the old one.
- **Icons**: 128 px PNGs named by a hash of their content, so a file never changes:
  `https://raw.githubusercontent.com/marsian83/mars-store-data/main/icons/HASH.png`.
  Each run adds only new files. On the first of every month `main` is replaced by a single
  commit holding only the icons the current catalog names.

Broken curated lines come back to the dotfiles repo as a pull request that drops them.
