country <- "Spain"
year <- 2021
months <- c(4, 5, 6)
filename <- "COVID19_Spain.html"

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