# Stage released content only. Never copy the checkout or private comment state.
output <- "_site"
if (dir.exists(output) && length(list.files(output, all.files = TRUE, no.. = TRUE))) {
  stop("Start with an empty _site directory")
}
today <- format(Sys.time(), "%Y-%m-%d", tz = "UTC")
posts <- list.dirs("posts", recursive = FALSE, full.names = FALSE)
posts <- posts[grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-zA-Z0-9_-]+$", posts)]
posts <- posts[substr(posts, 1, 10) <= today]
pages <- c("index.html", "about.html", "privacy.html", "tools.html", "posts/index.html",
           list.files("tags", pattern = "[.]html$", full.names = TRUE),
           file.path("posts", posts, "index.html"))
files <- c(pages, "assets/style.css")
for (post in file.path("posts", posts)) {
  files <- c(files, list.files(file.path(post, "index__files"), recursive = TRUE,
                               pattern = "[.]png$", full.names = TRUE),
             list.files(file.path(post, "data"), recursive = TRUE,
                        pattern = "[.](csv|rds)$", full.names = TRUE))
}
for (file in files) {
  target <- file.path(output, file)
  dir.create(dirname(target), recursive = TRUE, showWarnings = FALSE)
  stopifnot(file.copy(file, target))
}
stopifnot(file.create(file.path(output, ".nojekyll")))
message("Staged ", length(posts), " released posts")

source("R/table-styles.R")
ranking <- file.path(output, "posts/2026-06-10-housing_1/index.html")
if (file.exists(ranking)) prepare_table_styles(ranking)
