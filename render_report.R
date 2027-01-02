country <- "Italy"
year <- 2021
months <- c(1, 2, 3)
filename <- "COVID19_report_Italy.html"

# Generate report
rmarkdown::render(
  "code/COVID19_report.Rmd",
  output_file = filename,
  output_dir = "docs",
  params = list(
    country = country,
    year = year,
    months = months
  )
)