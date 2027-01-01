output_path <- rmarkdown::render(
  "code/COVID19_report.Rmd",
  params = list(
    country = "Netherlands",
    year = 2021,
    months = c(1, 2, 3)
  )
)

# Copy the rendered report into the GitHub Pages output directory
dir.create("docs", showWarnings = FALSE)
file.copy(
  from = output_path,
  to = file.path("docs", "COVID19_report.html"),
  overwrite = TRUE
)
