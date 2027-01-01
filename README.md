<div align="center">

<img src="https://raw.githubusercontent.com/marsian83/mars/main/mars/.local/share/mars/brand/mars-mark.svg" width="80" alt="The Mars mark: a rust-coloured planet">

# Mars Store data

**The app catalog and icons the Mars Store reads, rebuilt every day.**

Part of [Mars](https://github.com/marsian83/mars) · Website at [getmars.dev](https://getmars.dev)

</div>

Nothing here is edited by hand. The `catalog` workflow rebuilds it every day from [Mars](https://github.com/marsian83/mars), with the builder in [`src/mars-shell/core/storebuild`](https://github.com/marsian83/mars/tree/main/src/mars-shell/core/storebuild) and the hand-picked apps in [`curated.toml`](https://github.com/marsian83/mars/blob/main/mars/.local/share/mars/store/curated.toml).

| What | Where |
|---|---|
| **Catalog** | The `catalog` release, replaced in place each day: [`catalog-v1.mcat.gz`](https://github.com/marsian83/mars-store-data/releases/download/catalog/catalog-v1.mcat.gz). The `v1` is the format's major version, and a new major gets its own file beside the old one. |
| **Driver catalog** | [`drivers-v1.toml`](https://github.com/marsian83/mars-store-data/releases/download/catalog/drivers-v1.toml) in the same release: a copy of Mars's [`drivers.toml`](https://github.com/marsian83/mars/blob/main/mars/.local/share/mars/store/drivers.toml), published only once it passes its checks. A changed file must also raise its `serial`. A refused one leaves the last good copy up and fails the run. |
| **Icons** | 128 px PNGs in [`icons/`](icons), named by a hash of their content, so a file never changes. Each run adds only new ones, and on the first of every month `main` is squashed to the icons the current catalog still names. |

When a hand-picked app stops resolving, the workflow opens a pull request on Mars that drops it.
