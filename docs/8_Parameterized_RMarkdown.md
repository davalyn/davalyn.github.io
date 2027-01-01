# Parameterized RMarkdown

In this section, I analyse the daily number of reported COVID-19 cases and COVID-19-related deaths in European countries. The data is obtained from the European Centre for Disease Prevention and Control (ECDC).

## Introduction

In this assignment, I created a parameterized R Markdown report to explore COVID-19 cases and deaths in European countries. The purpose was to create a report that can be adjusted using different parameters. The user can select a country, year and one or more months. Based on these selections, the report filters the data and generates two graphs: one showing the number of daily reported COVID-19 cases and another showing the number of daily reported COVID-19-related deaths.

I also used `rmarkdown::render()` to generate reports with different parameter values from a separate R script. This separates the report template from the values used for a particular report.

## Data preparation

The dataset was obtained from the European Centre for Disease Prevention and Control (ECDC). It contains daily information about COVID-19 cases and deaths in European countries.

First, I loaded the required R packages and imported the dataset using `read.csv()`.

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

Arranging the observations by date helps ensure that the line graphs follow chronological order when multiple months are selected.

## Parameterized report

To make the report flexible, I added three parameters to the YAML header of the `COVID19_report.Rmd` file: country, year and months.

```yaml
---
title: "COVID-19 report"
output: html_document
params:
  country: "Austria"
  year: 2022
  months: [10]
---
```

These parameters have default values, which are used when the report is knitted without specifying alternative values.

Inside the R code chunks, I accessed the parameters using `params$`. This allows the filtering process and graph titles to change automatically based on the selected values.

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

This makes it possible to generate reports for different countries, years and combinations of months without manually changing the YAML header. The parameter values are supplied when rendering, while the report template remains unchanged.

## Results

The parameterized report generates two graphs based on the selected country, year and months.

The first graph displays the number of daily reported COVID-19 cases. The second graph displays the number of daily reported COVID-19-related deaths.

Both graphs use the `dateRep` variable on the x-axis, allowing observations to be displayed in chronological order, including when multiple months are selected.

The report was tested using different parameter combinations:

- Austria, 2022, October, November and December.
- Netherlands, 2021, January, February and March.

Both tests successfully generated reports with the corresponding data and graphs. This demonstrates that the report worked with these tested combinations of countries, years and months.

## Reflection

During this assignment, I learned how to create a parameterized R Markdown report using YAML parameters. I learned how to use these parameters in R code to filter a dataset and generate graphs based on different selections.

One challenge was displaying the dates correctly in the graphs. Initially, the `dateRep` variable was stored as character data, which caused problems when creating a line graph. I solved this by converting the variable into a date format using `as.Date()`. I also arranged the filtered observations by date to make the chronological order explicit.

I learned how to use `rmarkdown::render()` to generate reports with different parameter values from a separate R script. This approach makes it easier to reuse the same report structure for different selections.

Overall, this assignment helped me understand how parameterized reports can make data analysis more flexible and repeatable. For a fully reproducible report, the data source and software dependencies also need to remain available and be documented.
