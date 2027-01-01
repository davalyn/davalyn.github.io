# Combining disease-trend estimates with country-level data using SQL {#sql}

## Loading the datasets

I combine two historical Google disease-trend datasets with country-level indicators from Gapminder. The Google Flu Trends and Google Dengue Trends files contain weekly activity estimates derived from search-query patterns; these values are not counts of laboratory-confirmed infections or official disease incidence [@copeland2013]. Their annual means should therefore be interpreted as averages of search-based activity estimates, not as the number of cases.


``` r
library(tidyverse)
library(dslabs)

dengue <- read_csv("data/dengue_data.csv", skip = 11)
flu <- read_csv("data/flu_data.csv", skip = 11)
gapminder_data <- gapminder
```

## Checking and making the datasets tidy

The dengue and flu datasets are initially stored in wide format, with each country represented by a separate column. I transform these datasets into long format using `pivot_longer()`.


``` r
dengue_tidy <- dengue %>%
  pivot_longer(cols = -Date, names_to = "country", values_to = "dengue")

flu_tidy <- flu %>%
  pivot_longer(cols = -Date,names_to = "country", values_to = "flu")
```

The Gapminder dataset is already in tidy format.

## Standardizing country and date variables

The dengue and flu datasets contain weekly dates, while Gapminder contains yearly data. We standardize the country and year variables to make the datasets compatible for joining.


``` r
dengue_tidy <- dengue_tidy %>%
  mutate(country = as.character(country), 
         year = as.integer(substr(Date, 1, 4)))

flu_tidy <- flu_tidy %>%
  mutate(country = as.character(country), 
         year = as.integer(substr(Date, 1, 4)))

gapminder_tidy <- gapminder_data %>%
  mutate(country = as.character(country))
```



The datasets now have matching data types for `country` and `year`.

## Checking country names



The country names were checked across all three datasets using `unique()`. The datasets contain different numbers of countries, but four countries are present in all three: Argentina, Bolivia, Brazil and Mexico.

## Preparing the datasets for joining

Only countries present in all three datasets are selected. The weekly dengue and flu data are summarized into yearly averages to match the yearly Gapminder data.


``` r
# Select countries present in all three datasets
common_countries <- unique(dengue_tidy$country[
  dengue_tidy$country %in% flu_tidy$country &
  dengue_tidy$country %in% gapminder_tidy$country])

# Filter all datasets
dengue_tidy <- dengue_tidy %>%
  filter(country %in% common_countries)

flu_tidy <- flu_tidy %>%
  filter(country %in% common_countries)

gapminder_tidy <- gapminder_tidy %>%
  filter(country %in% common_countries)

# Calculate yearly averages
dengue_yearly <- dengue_tidy %>%
  group_by(country, year) %>%
  summarise(dengue = mean(dengue, na.rm = TRUE), .groups = "drop")

flu_yearly <- flu_tidy %>%
  group_by(country, year) %>%
  summarise(flu = mean(flu, na.rm = TRUE), .groups = "drop")
```

The dengue and flu datasets now contain yearly averages for each country. This allows them to be joined with Gapminder using `country` and `year`.

## Saving the datasets

The three prepared datasets are saved as CSV files so they can be imported into PostgreSQL.


``` r
write_csv(dengue_yearly, "data/dengue_yearly.csv")
write_csv(flu_yearly, "data/flu_yearly.csv")
write_csv(gapminder_tidy, "data/gapminder.csv")
```

## Importing and joining the datasets using SQL

The three CSV files were imported into the PostgreSQL database `workflowsdb` using DBeaver. Each dataset was stored in a separate table: `dengue_yearly`, `flu_yearly` and `gapminder`.

Before joining, the key columns should be checked for duplicate country-year combinations. Duplicate keys can cause a many-to-many join and multiply rows, which would distort the resulting dataset. The following query can be run for each of the three tables; a correct one-row-per-country-year table should return no records.

```sql
-- Check whether a table contains duplicate country-year keys
SELECT country, year, COUNT(*) AS number_of_rows
FROM dengue_yearly
GROUP BY country, year
HAVING COUNT(*) > 1;
```

The same check can be repeated for `flu_yearly` and `gapminder`. After checking the keys, the tables can be combined using an `INNER JOIN` on both `country` and `year`.

I can also check the expected size of the result directly in PostgreSQL:

```sql
SELECT COUNT(*) AS number_of_joined_rows
FROM dengue_yearly AS dengue
INNER JOIN flu_yearly AS flu
    ON dengue.country = flu.country
    AND dengue.year = flu.year
INNER JOIN gapminder AS gapminder
    ON dengue.country = gapminder.country
    AND dengue.year = gapminder.year;
```

The exported CSV contains 56 rows, corresponding to four shared countries across 14 years (2002–2015).

```sql
SELECT
    dengue.country,
    dengue.year,
    dengue.dengue,
    flu.flu,
    gapminder.life_expectancy,
    gapminder.fertility,
    gapminder.population,
    gapminder.gdp
FROM dengue_yearly AS dengue
INNER JOIN flu_yearly AS flu
    ON dengue.country = flu.country
    AND dengue.year = flu.year
INNER JOIN gapminder AS gapminder
    ON dengue.country = gapminder.country
    AND dengue.year = gapminder.year;
```

## Visualizing the joined data

The joined result exported from PostgreSQL is saved as `data/joined_data.csv`. The file contains 56 country-year rows: four countries across 14 years (2002–2015). I load this exported result into R and visualise the two Google activity estimates separately.


``` r
joined_data <- read_csv("data/joined_data.csv")

nrow(joined_data)
```

```
## [1] 56
```

``` r
# Dengue
ggplot(joined_data, aes(x = year, y = dengue, color = country)) +
  geom_line() +
  geom_point() +
  labs(title = "Google Dengue Trends activity estimate", x = "Year", y = "Mean weekly activity estimate") +
  theme_minimal()
```

<img src="5_SQL_files/figure-html/visualize_dat-1.png" alt="" width="672" />

``` r
# Flu
ggplot(joined_data, aes(x = year, y = flu, color = country)) +
  geom_line() +
  geom_point() +
  labs(title = "Google Flu Trends activity estimate", x = "Year", y = "Mean weekly activity estimate") +
  theme_minimal()
```

<img src="5_SQL_files/figure-html/visualize_dat-2.png" alt="" width="672" />

``` r
# Exploratory comparison with a Gapminder indicator
ggplot(joined_data, aes(x = life_expectancy, y = dengue, colour = country)) +
  geom_point(size = 2) +
  labs(
    title = "Dengue-search activity estimate and life expectancy",
    x = "Life expectancy (years)",
    y = "Annual mean Google Dengue Trends estimate"
  ) +
  theme_minimal()
```

<img src="5_SQL_files/figure-html/visualize_dat-3.png" alt="" width="672" />

## Conclusion

The datasets were combined using PostgreSQL and the exported result was imported into R for visualisation. The 56 rows represent the four countries and 14 years shared by all three datasets. The line graphs show annual averages of the weekly Google activity estimates, not annual counts of dengue or influenza cases. The additional scatterplot uses a Gapminder indicator from the joined table to illustrate that the combined dataset can also be explored across variables. It is descriptive only and does not imply that life expectancy causes, predicts or measures dengue activity.

An `INNER JOIN` retains only country-year combinations present in all three tables. It therefore excludes unmatched records. Checking that each table has unique country-year keys is important to avoid unintentionally multiplying rows during the join. In addition, summarising weekly observations as yearly averages makes the datasets compatible with Gapminder, but it removes seasonal and within-year variation. The resulting graphs are descriptive and do not establish a causal relationship between dengue, flu and the Gapminder indicators.

This assignment helped me gain experience with importing, tidying, aggregating and combining datasets using R and PostgreSQL. I also learned why join keys and the level of temporal aggregation need to be considered when interpreting the results.
