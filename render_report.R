country <- "Netherlands"
year <- 2021
months <- c(1, 2, 3)
filename <- "COVID19_report.html"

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