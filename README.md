# cathalbyrnegit.github.io

Personal website and blog, built with [litedown](https://pkg.yihui.org/litedown/).

Live at **[cathalbyrnegit.github.io](https://cathalbyrnegit.github.io)**

---

## Current series: The Architecture of Profit in Irish Housing

An eight-part analysis of Irish property developer profitability, built entirely from primary public data — CSO National Accounts (CNAPA01), Eurostat Structural Business Statistics (sbs\_ovw\_act), CSO land price series (ARA02, RZLPA01), and company filings.

| Post | Title | Date |
|------|-------|------|
| 0 | Overview, methodology and series map | 2026-06-10 |
| 1 | 81 Cents: What Ireland's Developers Actually Keep | 2026-06-10 |
| 2 | Seventh in Europe, and Falling Further Behind | 2026-06-11 |
| 3 | The Permission and the Profit | 2026-06-12 |
| 4 | 61 Representations a Year | 2026-06-13 |
| 5 | €15 Million In, €525 Million Out | 2026-06-14 |
| 6 | Reaping Where They Never Sowed | 2026-06-15 |
| 7 | The Oldest Idea in Economics | 2026-06-16 |

Posts release daily. All figures are independently verifiable from the cited primary sources.

---

## Structure

```
posts/
  YYYY-MM-DD-slug/
    index.Rmd        source — tags: ["..."] in frontmatter
    index.html       rendered (committed)
    data/            frozen primary data (rds + csv mirrors)
tags/                generated — one page per tag, never committed
  <slug>.Rmd/.html   e.g. tags/irish-housing.html
assets/
  style.css          site theme
data/
  refresh.R          the only place API calls live — run manually
R/
  tags.R             shared post-frontmatter/tag helpers
_litedown.yml        site config
build.R              local and CI build script — also generates tags/
```

Each post's `tags:` frontmatter is rendered as clickable `#hashtag` links wherever the post is listed (homepage, `/posts/`), pointing at a generated archive page for that tag. Tag pages are rebuilt fresh from scratch on every build (see `R/tags.R`), so renaming or removing a tag never leaves a stale page behind.

## Data freeze

All primary data is committed as frozen `.rds` files under `posts/2026-06-10-housing_1/data/`. Rendering the article figures makes no network calls — published figures cannot change unless `data/refresh.R` is run deliberately, the diff is reviewed, and the result is committed. See `data/MANIFEST.csv` for MD5 hashes and refresh dates.

To refresh:

```r
Rscript data/refresh.R   # from the repo root
# review the printed diff and git diff posts/.../data/csv/
# check post prose still matches, then commit
```

## Local build

```r
install.packages(c("litedown","lt","gglite","xfun","csodata","eurostat",
                   "dplyr","tidyr","stringr","ggplot2","ggrepel","ggtext"))
remotes::install_github("davidsjoberg/ggbump")  # not on CRAN
litedown::fuse_site(".")
```

## Deploy

Pushes to `main` trigger a GitHub Actions build and deploy to GitHub Pages. Posts dated in the future are excluded from each deployment automatically — the full series can sit on `main` and release itself daily at 06:30 UTC.

---

## Live AT Protocol comments

The [browser widget](https://github.com/CathalByrneGit/atproto-comments/tree/be216318b5bd382c3bea6089dae717c9b71fe352/examples/browser) loads native comments directly from the public index and supported account servers on page load, on manual refresh and after posting. New comments do not need a site rebuild. JavaScript is required for comments. The article itself works without it.

The Pages build installs scripts, OAuth metadata and exclusion fingerprints on released posts. It does not retrieve or embed threads. There are no external discussion imports. The policy defaults to open. Only open discussions support this live widget. Other policies disable it.

### Build locally

Keep the comments checkout beside this blog and run `npm ci` there with Node 24. From a clean blog checkout with R dependencies installed, run

```sh
Rscript build.R
Rscript --vanilla R/stage.R
Rscript --vanilla R/comments.R
```

The installer pins theme scripts using `R/theme-scripts.json`. Review new dependencies and update their resolved URLs and hashes. Keep the entire OAuth origin trusted. Only deploy `_site`.

### Moderation

Keep `.reader/blog/moderation.json` private. Use the existing hidden record URI and blocked account DID arrays. To publish changed decisions, update the Actions secret and rerun the workflow.

```sh
gh secret set COMMENTS_MODERATION < .reader/blog/moderation.json
gh workflow run deploy.yml --ref main
```

Changes to moderation need a deployment. Fingerprints are visible and can be checked against known identifiers. The build does not populate a private review queue.
