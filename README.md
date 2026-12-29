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

## AT Protocol comments

The Pages build stages released posts, then runs the pinned [litedown adapter](https://github.com/CathalByrneGit/atproto-comments/tree/905fde53418537bd368e74f62e487e755f593abf/examples/litedown). It sends public post URLs to the index and reads records from their authors’ servers. Readers can use the saved discussion without JavaScript. Under the Open policy the browser also refreshes on load and supports create-only sign-in, comments and replies. The browser checks the public fingerprints of hidden records and blocked authors. Treat these as discoverable by anyone with a candidate identifier. Other policies use static rendering only.

The build pins external theme scripts in `R/theme-scripts.json`. Review new dependencies and update their resolved URL and SHA-384 integrity value when upgrading the theme. Test changes with a clean build. Keep all sites on this origin trusted because they share browser storage.

### Review locally

For read-only external threads, edit `R/discussions.json`. Use the released path (for example `/posts/example/`) as the key. Its value may contain `document` (the Standard.site document AT URI) and/or `post` (the Bluesky announcement's `uri` and `cid` as an object). Select only verified article bindings. The article URL must match exactly. An empty map leaves native comments alone. The extra section refreshes on builds and follows the same block and hide lists. No external thread appears in the native reply form.

Keep the comments checkout beside this blog and run `npm ci` there with Node 24. Use Python 3 and the blog's R packages. From a clean blog build with an empty or absent `_site`, run

```sh
Rscript build.R
Rscript --vanilla R/stage.R
Rscript --vanilla R/comments.R
node ../atproto-comments/dashboard/server.mjs --state .reader/blog
```

Open the private dashboard link locally. Hide a comment or block an author, then rerun `Rscript --vanilla R/comments.R` to check the staged pages. Keep the entire `.reader/` directory private and backed up. The staging script copies HTML, the theme stylesheet, PNG figures and the frozen CSV and RDS data. Extend its file list when introducing other public assets.

### Publish decisions

Open is the default. Valid comments and replies appear automatically on the next build. The hosted runner starts fresh on each deployment. To apply local decisions, replace the repository Actions secret `COMMENTS_MODERATION` with the contents of `.reader/blog/moderation.json` and rerun **Deploy Blog**. With the GitHub CLI installed and authenticated, use

```sh
gh secret set COMMENTS_MODERATION < .reader/blog/moderation.json
gh workflow run deploy.yml --ref main
```

The runner receives the saved policy and decisions for filtering. Never upload the ledger, reports or held bodies. Without the secret, all validated threads are displayed. Decisions in the local dashboard do not automatically update the hosted copy. The fresh runner depends on current discovery, so an index outage can temporarily omit comments. The next daily deployment retries discovery.
