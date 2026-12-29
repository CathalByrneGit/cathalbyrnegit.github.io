# Run after R/stage.R, never against the source tree.
tool <- Sys.getenv("COMMENTS_TOOL", "../atproto-comments")
source(file.path(tool, "examples/litedown/comments.R"))
state <- ".reader/blog"
if (identical(Sys.getenv("GITHUB_ACTIONS"), "true")) {
  state <- tempfile("comments-")
  stopifnot(dir.create(state, mode = "0700"))
  rules <- Sys.getenv("COMMENTS_MODERATION")
  Sys.unsetenv("COMMENTS_MODERATION")
  if (nzchar(rules)) writeLines(rules, file.path(state, "moderation.json"), useBytes = TRUE)
}
add_comments("https://cathalbyrnegit.github.io/", output = "_site",
             state = state, moderation = "open")

# External threads are read-only and refresh at build time.
status <- system2("node", shQuote(c(
  file.path(tool, "examples/litedown/external.mjs"), "_site", state,
  "https://cathalbyrnegit.github.io", "R/discussions.json"
)))
if (status != 0L) stop("External discussion build failed")

# Use the same policy for static rendering and live refresh.
status <- system2("node", shQuote(c(
  file.path(tool, "examples/browser/install.mjs"), "_site", state,
  "https://cathalbyrnegit.github.io", "R/theme-scripts.json"
)))
if (status != 0L) stop("Browser widget build failed")
