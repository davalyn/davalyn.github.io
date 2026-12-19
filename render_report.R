rmarkdown::render(
  "code/COVID19_report.Rmd",
  params = list(
    country = "Netherlands",
    year = 2021,
    months = c(1, 2, 3)
  )
)
