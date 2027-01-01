# Reproducing analyses and evaluating scientific reproducibility {#reproducible-science}

In this section, I demonstrate my understanding of reproducible science through two assignments. First, I reproduce a data analysis using *C. elegans* data. Second, I assess the reproducibility of a published scientific article and attempt to reproduce its R code.

## Reproducing a data analysis

### Data import

First, I import the dataset using the `readxl` package.




``` r
data <- read_excel("data/CE.LIQ.FLOW.062_Tidydata.xlsx", sheet = "expParameters")
```

### Data inspection

I inspect the first rows and the structure of the dataset to check whether the data has been imported correctly and whether the variables have the correct data types.


``` r
head(data)
```

```
## # A tibble: 6 × 34
##   plateRow plateColumn vialNr dropCode expType    expReplicate expName        
##   <lgl>    <lgl>        <dbl> <chr>    <chr>             <dbl> <chr>          
## 1 NA       NA               1 a        experiment            3 CE.LIQ.FLOW.062
## 2 NA       NA               1 b        experiment            3 CE.LIQ.FLOW.062
## 3 NA       NA               1 c        experiment            3 CE.LIQ.FLOW.062
## 4 NA       NA               1 d        experiment            3 CE.LIQ.FLOW.062
## 5 NA       NA               1 e        experiment            3 CE.LIQ.FLOW.062
## 6 NA       NA               2 a        experiment            3 CE.LIQ.FLOW.062
## # ℹ 27 more variables: expDate <dttm>, expResearcher <chr>, expTime <dbl>,
## #   expUnit <chr>, expVolumeCounted <dbl>, RawData <dbl>, compCASRN <chr>,
## #   compName <chr>, compConcentration <chr>, compUnit <chr>,
## #   compDelivery <chr>, compVehicle <chr>, elegansStrain <chr>,
## #   elegansInput <dbl>, bacterialStrain <chr>, bacterialTreatment <chr>,
## #   bacterialOD600 <dbl>, bacterialConcX <dbl>, bacterialVolume <dbl>,
## #   bacterialVolUnit <chr>, incubationVial <chr>, incubationVolume <dbl>, …
```

### Scatterplot of the raw data

I create scatterplots to visualise the relationship between chemical concentration and the measured response (`RawData`). The concentration column is stored as text and includes decimal commas in some rows, so I convert decimal commas to decimal points before parsing it. I also inspect the concentration units: because some chemicals are expressed in different units (for example, percentages and nanomolar concentrations), I use separate panels with independent x-axis scales rather than plotting unlike units on one common axis. A pseudo-log transformation keeps zero-concentration controls visible.


``` r
concentration_text <- trimws(as.character(data$compConcentration))
concentration_text[is.na(data$compConcentration) | concentration_text == ""] <- NA_character_
concentration_text <- gsub(",", ".", concentration_text, fixed = TRUE)

concentration_numeric <- suppressWarnings(as.numeric(concentration_text))
conversion_failed <- !is.na(concentration_text) & is.na(concentration_numeric)

if (any(conversion_failed)) {
  stop("Some non-missing concentration values could not be converted to numeric.")
}

data$compConcentration <- concentration_numeric

# Check which units are present before plotting
table(data$compUnit, useNA = "ifany")
```

```
## 
##  nM pct 
## 270  90
```

``` r
ggplot(data, aes(
  x = compConcentration, y = RawData,
  colour = compName, shape = expType)) +
  geom_point(alpha = 0.7) +
  facet_wrap(vars(compName, compUnit), scales = "free_x") +
  scale_x_continuous(trans = scales::pseudo_log_trans(sigma = 0.1)) +
  labs(x = "Concentration (unit shown in each panel; pseudo-log scale)",
       y = "RawData", colour = "Chemical", shape = "Experiment type") +
  theme_bw()
```

```
## Warning: Removed 5 rows containing missing values or values outside the scale range
## (`geom_point()`).
```

<img src="4_Reproducible_science_files/figure-html/unnamed-chunk-3-1.png" alt="" width="672" />

### Data normalisation

I normalise the data using the mean of the negative control. This makes the mean value of the negative control equal to 1, expressing all other measurements as a fraction of this value.


``` r
negative_mean <- mean(data$RawData[data$expType == "controlNegative"], na.rm = TRUE)

# Check that the reference value is usable before normalisation
stopifnot(is.finite(negative_mean), negative_mean > 0)

data$normalised <- data$RawData / negative_mean

mean(data$normalised[data$expType == "controlNegative"], na.rm = TRUE)
```

```
## [1] 1
```

### Scatterplot of the normalised data

I create a second scatterplot to visualise the normalised measurements. The same unit-specific panels and pseudo-log transformation are used for the normalised measurements.


``` r
ggplot(data, aes(x = compConcentration, y = normalised,
                 colour = compName, shape = expType)) +
  geom_point(alpha = 0.7) +
  facet_wrap(vars(compName, compUnit), scales = "free_x") +
  scale_x_continuous(trans = scales::pseudo_log_trans(sigma = 0.1)) +
  labs(x = "Concentration (unit shown in each panel; pseudo-log scale)",
       y = "Normalised RawData", colour = "Chemical", shape = "Experiment type") +
  theme_bw()
```

```
## Warning: Removed 5 rows containing missing values or values outside the scale range
## (`geom_point()`).
```

<img src="4_Reproducible_science_files/figure-html/unnamed-chunk-5-1.png" alt="" width="672" />

### Explanation of the analysis

- The negative control in this experiment is S-medium without added chemicals. This serves as a baseline to measure normal reproduction. The positive control is ethanol and is used to check whether the experiment can detect a particular effect.

The negative control provides the baseline, the positive control checks whether the assay can detect an effect, and the vehicle control helps identify an effect caused by the solvent itself. Normalising against the negative control sets its mean response to 1; it does not remove a possible solvent effect. I therefore summarise the available control groups separately after normalisation.


``` r
control_data <- data[!is.na(data$expType) & data$expType != "experiment", ]

control_summary <- do.call(rbind, lapply(
  split(control_data, control_data$expType),
  function(group_data) {
    data.frame(
      expType = group_data$expType[1],
      n = sum(!is.na(group_data$RawData)),
      mean_raw = mean(group_data$RawData, na.rm = TRUE),
      mean_normalised = mean(group_data$normalised, na.rm = TRUE)
    )
  }
))

control_summary
```

```
##                         expType  n mean_raw mean_normalised
## controlNegative controlNegative 30 85.90000       1.0000000
## controlPositive controlPositive 30 49.40000       0.5750873
## controlVehicleA controlVehicleA 30 91.83333       1.0690726
```

This is a descriptive comparison of the control measurements, not a statistical test. It makes the vehicle-control measurements visible alongside the other controls rather than treating normalisation as a substitute for checking them.

### Plan for further research: dose-response analysis

For further research, a dose-response analysis could be performed to determine the IC50 using the `drc` R package.

1. Install the `drc` package.
2. Select a chemical and use its corresponding concentrations and measurements.
3. Fit a dose-response model using a log-logistic model.
4. Visualise the dose-response curve.
5. Calculate the IC50 concentration.

## Assessing reproducibility

### Article

Marinos et al. (2020). *Defining the nutritional input for genome-scale metabolic models: A roadmap.*

[Article](https://doi.org/10.1371/journal.pone.0236890) | [GitHub repository](https://github.com/maringos/StepDiet)

### Research question

*How can the nutritional composition of a growth medium be accurately translated into input data for genome-scale metabolic models?*

### Methods and results

The researchers present a workflow for translating the nutritional composition of a growth medium into model inputs for genome-scale metabolic modelling. Their case study uses *E. coli* and LB medium and applies constraint-based modelling, including Flux Balance Analysis, to investigate how the representation of nutrients affects predicted growth. This is a model-based analysis; predicted growth should not be confused with a direct measurement of bacterial growth.

### Transparency criteria

| Criterion | Assessment | Explanation |
|---|---|---|
| Study Purpose | Yes | The research objective is clearly described. |
| Data Availability Statement | Yes | A separate statement about data availability is provided. |
| Data Location | Yes | The article links to a public GitHub repository containing project materials. |
| Study Location | Not applicable / unclear | The paper describes a computational modelling workflow; a physical study location is not central to the analysis. |
| Author Contact | Yes | Corresponding-author contact details are provided. |
| Ethics Statement | Not identified | I did not identify a separate ethics statement in the material reviewed; this may not be relevant to the computational modelling work. |
| Funding Statement | Yes | Funding from the Deutsche Forschungsgemeinschaft is mentioned. |
| Code Availability | Yes | The R scripts are publicly available on GitHub. |

### Reviewing the R code

<h4>Code description</h4>

The repository contains R scripts for the computational workflow described in the article. The analysis uses a genome-scale metabolic model and Flux Balance Analysis to calculate predicted growth under different nutrient-input assumptions. The scripts then summarise and visualise model outputs. This description is based on the article and repository materials; it should not be read as a claim that I independently verified every modelling step.

<h4>Readability</h4>

**Score: 3/5**

The code contains comments and is divided into sections, which helps the reader follow the workflow. However, some modelling functions and calculations are difficult to interpret without additional explanation of the model inputs and assumptions. I also had to adjust file paths to match my local folder structure. Clearer documentation of the expected directory structure and the role of the main functions would improve readability.

<h4>Reproducibility</h4>

**Score: 2/5**

I attempted to run the analysis in RStudio, but encountered installation problems with `glpkAPI`, a dependency used by the optimisation workflow. As a result, I was unable to reproduce the figures and cannot claim that I independently verified the reported results. The availability of code and data is an important first step, but it does not by itself guarantee computational reproducibility. A complete reproduction would also require documented package and system dependencies, a clearly specified execution order, stable input paths and confirmation that the scripts run from a clean environment.

My assessment is therefore limited to the transparency of the materials and my attempted execution. The score reflects the difficulty I encountered in reproducing the analysis in my environment, not proof that the authors' code cannot run in another correctly configured environment.
