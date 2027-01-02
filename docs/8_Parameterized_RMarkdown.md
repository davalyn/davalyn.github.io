# Parameterized RMarkdown

In this section, I analyse the daily number of reported COVID-19 cases and COVID-19-related deaths in European countries using data from the European Centre for Disease Prevention and Control (ECDC).

## Introduction

For this assignment, I created a parameterized R Markdown report that can be adjusted to a selected country, year and one or more months. Based on these parameters, the report filters the data and generates two graphs: one showing daily reported COVID-19 cases and another showing daily reported COVID-19-related deaths.

I also created a separate R script that uses `rmarkdown::render()` to generate reports with different parameter values. This makes it possible to reuse the same report template for multiple selections without manually changing the report itself.

## Data preparation

The dataset contains daily information about COVID-19 cases and deaths in EU/EEA countries. The ECDC archived this dataset on 27 October 2022 and stopped updating it from 1 November 2022 [@ecdcDailyArchive]. I loaded the required R packages and imported the archived dataset using `read.csv()`.

```r
library(ggplot2)
library(dplyr)

covid_data <- read.csv(
  "https://opendata.ecdc.europa.eu/covid19/nationalcasedeath_eueea_daily_ei/csv"
)
```

Next, I used `filter()` from the dplyr package to select the relevant observations. The dataset was filtered based on the selected country, year and months.

```r
covid_selected <- covid_data %>%
  filter(
    countriesAndTerritories == params$country,
    year == params$year,
    month %in% params$months
  )
```

The `%in%` operator allows the report to select multiple months instead of only one month.

Finally, I converted the `dateRep` column into a date format using `as.Date()`. This makes it possible to treat the observations as dates when displaying them in the graphs.

```r
covid_selected$dateRep <- as.Date(
  covid_selected$dateRep,
  format = "%d/%m/%Y"
)

covid_selected <- covid_selected %>%
  arrange(dateRep)
```

Arranging the observations by date ensures that the line graphs follow chronological order when multiple months are selected.

## Parameterized report

To make the report flexible, I added three parameters to the YAML header of `COVID19_report.Rmd`: country, year and months. The current defaults are Netherlands, 2021 and October–December.

```yaml
---
title: "COVID-19 report"
output: html_document
params:
  country: "Netherlands"
  year: 2021
  months: [10, 11, 12]
---
```

These parameters have default values, which are used when the report is knitted without specifying alternative values. Inside the R code chunks, I accessed the parameters using `params$`. This allows the filtering process and graph titles to change automatically based on the selected values.

To generate reports with different parameter values, I created a separate R script called `render_report.R`. In this script, I used `rmarkdown::render()` and passed the desired values through `params = list()`.

For example:

```r
rmarkdown::render(
  "code/COVID19_report.Rmd",
  params = list(
    country = "Netherlands",
    year = 2021,
    months = c(1, 2, 3)
  )
)
```

By supplying parameter values when rendering, I can generate reports for different countries, years and combinations of months while keeping the report template unchanged. The separate script also makes it easier to automate the generation of multiple reports.

## Results

The parameterized report generates two graphs based on the selected country, year and months. The first graph displays the number of daily reported COVID-19 cases, and the second displays the number of daily reported COVID-19-related deaths. Both graphs use the `dateRep` variable on the x-axis to display observations in chronological order.

The committed `render_report.R` script renders one configuration: Netherlands, 2021, January–March, and writes the resulting HTML file directly to `docs/` so it is published with the portfolio. A rendered example containing the two graphs is available in the [published HTML report](https://davalyn.github.io/COVID19_report.html). The YAML defaults in `COVID19_report.Rmd` are Netherlands, 2021, October–December. These are the two configurations documented in the repository; I do not claim additional test runs for other countries or periods.

**Video demonstration**

The following video demonstrates how the parameterized report works. I show how changing the country, year and selected months generates a new report automatically, without modifying the original R Markdown template.

<video width="100%" controls preload="metadata">
  <source src="videos/parameterized_report.mp4" type="video/mp4">
  Your browser does not support HTML5 video. Please check that the video file is available.
</video>

## Reflection

During this assignment, I learned how to create a parameterized R Markdown report using YAML parameters and how to use these parameters in R code to filter data and generate graphs based on different selections.

One challenge was displaying the dates correctly in the graphs. Initially, the `dateRep` variable was stored as character data, which caused problems when creating a line graph. I solved this by converting the variable into a date format using `as.Date()` and arranging the observations chronologically.

I also learned how to use `rmarkdown::render()` from a separate R script. This separates the report template from the values used to generate a specific report and makes the analysis easier to reuse. The current script contains one `render()` call; generating a batch of reports would require additional calls or a loop. For a fully reproducible report, the data source and software dependencies also need to remain available and be documented.
