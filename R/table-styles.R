# Some lt versions serialize these two authored predicates as strings, which
# would require runtime code evaluation. Emit only these exact functions before
# the widget build computes integrity hashes for the generated inline scripts.
prepare_table_styles <- function(page) {
  lines <- readLines(page, warn = FALSE, encoding = "UTF-8")
  original <- lines
  for (country in c("Ireland", "Denmark")) {
    pattern <- sprintf('      "test": "v => v == \'%s\'",', country)
    replacement <- sprintf('      "test": v => v == \'%s\',', country)
    lines[lines == pattern] <- replacement
  }
  if (!identical(lines, original)) writeLines(lines, page, useBytes = TRUE)
}
