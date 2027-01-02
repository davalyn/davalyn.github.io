# Reproducible Science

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
# Inspect the imported data types for the variables used in the analysis
str(data[c("RawData", "compName", "compConcentration")])
```

```
## tibble [360 × 3] (S3: tbl_df/tbl/data.frame)
##  $ RawData          : num [1:360] 44 37 45 47 41 35 41 36 40 38 ...
##  $ compName         : chr [1:360] "2,6-diisopropylnaphthalene" "2,6-diisopropylnaphthalene" "2,6-diisopropylnaphthalene" "2,6-diisopropylnaphthalene" ...
##  $ compConcentration: chr [1:360] "4.99" "4.99" "4.99" "4.99" ...
```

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

I create scatterplots to visualise the relationship between chemical concentration and the measured response (`RawData`). The concentration column is stored as text and includes decimal commas in some rows, so I convert decimal commas to decimal points before parsing it. Because the chemicals use different concentration units, I use separate panels for each chemical and unit. The assignment asks for a log10 transformation, so the main dose-response plots use a logarithmic x-axis and include only measurements with a positive concentration. Zero-concentration controls cannot be displayed on a log10 axis; I therefore show these controls in a separate plot. Rows missing a variable needed for a particular plot are excluded from that plot, and the number of excluded positive-dose rows is reported in the code output.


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

# Confirm the variables now have the intended data types
str(data[c("RawData", "compName", "compConcentration")])
```

```
## tibble [360 × 3] (S3: tbl_df/tbl/data.frame)
##  $ RawData          : num [1:360] 44 37 45 47 41 35 41 36 40 38 ...
##  $ compName         : chr [1:360] "2,6-diisopropylnaphthalene" "2,6-diisopropylnaphthalene" "2,6-diisopropylnaphthalene" "2,6-diisopropylnaphthalene" ...
##  $ compConcentration: num [1:360] 4.99 4.99 4.99 4.99 4.99 4.99 4.99 4.99 4.99 4.99 ...
```

``` r
# Check which units are present before plotting
table(data$compUnit, useNA = "ifany")
```

```
## 
##  nM pct 
## 270  90
```

``` r
# A log10 axis can only display positive concentrations
positive_plot_complete <- complete.cases(
  data[, c("RawData", "compName", "compConcentration", "compUnit", "expType")]
)
positive_concentration <- data[positive_plot_complete &
                                 data$compConcentration > 0, ]

cat("Positive-dose plot:", nrow(positive_concentration),
    "complete observations;",
    sum(!positive_plot_complete & !is.na(data$compConcentration) &
          data$compConcentration > 0),
    "positive-dose rows excluded because a plotted variable is missing.\\n")
```

```
## Positive-dose plot: 325 complete observations; 5 positive-dose rows excluded because a plotted variable is missing.\n
```

``` r
ggplot(positive_concentration, aes(
  x = compConcentration, y = RawData,
  colour = compName, shape = expType)) +
  geom_jitter(width = 0, height = 0.15, alpha = 0.7) +
  facet_wrap(vars(compName, compUnit), scales = "free_x") +
  scale_x_log10() +
  labs(x = "Concentration (log10 scale; unit shown in each panel)",
       y = "RawData", colour = "Chemical", shape = "Experiment type") +
  theme_bw()
```

<img src="4_Reproducible_science_files/figure-html/unnamed-chunk-3-1.png" alt="" width="672" />

``` r
# Show zero-concentration controls separately because log10(0) is undefined
zero_control_complete <- complete.cases(
  data[, c("RawData", "compName", "compConcentration", "compUnit", "expType")]
)
zero_controls <- data[zero_control_complete &
                        data$compConcentration == 0 &
                        data$expType != "experiment", ]

ggplot(zero_controls, aes(
  x = expType, y = RawData,
  colour = compName, shape = expType)) +
  geom_jitter(width = 0.15, height = 0, alpha = 0.7) +
  facet_wrap(vars(compName, compUnit), scales = "free_y") +
  labs(x = "Zero-concentration control", y = "RawData",
       colour = "Chemical", shape = "Experiment type") +
  theme_bw()
```

<img src="4_Reproducible_science_files/figure-html/unnamed-chunk-3-2.png" alt="" width="672" />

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

I create a second set of scatterplots to visualise the normalised measurements. As above, the dose-response plot uses a log10 x-axis for positive concentrations, while zero-concentration controls are shown separately.


``` r
normalised_plot_complete <- complete.cases(
  data[, c("normalised", "compName", "compConcentration", "compUnit", "expType")]
)
positive_concentration_norm <- data[normalised_plot_complete &
                                    data$compConcentration > 0, ]
zero_controls_norm <- data[zero_control_complete &
                             data$compConcentration == 0 &
                             data$expType != "experiment", ]

ggplot(positive_concentration_norm, aes(
  x = compConcentration, y = normalised,
  colour = compName, shape = expType)) +
  geom_jitter(width = 0, height = 0.02, alpha = 0.7) +
  facet_wrap(vars(compName, compUnit), scales = "free_x") +
  scale_x_log10() +
  labs(x = "Concentration (log10 scale; unit shown in each panel)",
       y = "Normalised RawData", colour = "Chemical", shape = "Experiment type") +
  theme_bw()
```

<img src="4_Reproducible_science_files/figure-html/unnamed-chunk-5-1.png" alt="" width="672" />

``` r
# Normalised zero-concentration controls
ggplot(zero_controls_norm, aes(
  x = expType, y = normalised,
  colour = compName, shape = expType)) +
  geom_jitter(width = 0.15, height = 0, alpha = 0.7) +
  facet_wrap(vars(compName, compUnit), scales = "free_y") +
  labs(x = "Zero-concentration control", y = "Normalised RawData",
       colour = "Chemical", shape = "Experiment type") +
  theme_bw()
```

<img src="4_Reproducible_science_files/figure-html/unnamed-chunk-5-2.png" alt="" width="672" />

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

This is a descriptive comparison of the control measurements, not a statistical test. In this dataset, the mean normalised responses are 1.00 for the negative control, approximately 0.58 for the positive control and approximately 1.07 for vehicle control A. The vehicle-control mean is therefore close to the negative-control baseline in this dataset, while the positive control shows a lower mean response. These values should be interpreted descriptively; they do not establish statistical significance. The comparison makes the vehicle-control measurements visible rather than treating normalisation as a substitute for checking them.

### Plan for further research: dose-response analysis

For further research, a dose-response analysis could be performed to estimate the IC50 using the `drc` R package. I would carry out the analysis separately for each chemical because the chemicals can have different concentration ranges and units.

1. Inspect the concentration units and select one chemical. Keep only experimental observations for that chemical with positive, numeric concentrations; zero-dose controls cannot be included in a logarithmic dose-response model.
2. Inspect the response values and replicate distribution at each concentration. Decide whether the response should be analysed as raw offspring counts or as values normalised to the negative control, and document that choice.
3. Fit a four-parameter log-logistic model using `drc::drm()` and `drc::LL.4()`. Check whether the fitted curve and its upper and lower limits are biologically plausible.
4. Plot the fitted curve together with the observations and inspect residuals and model fit. If the model does not describe the data adequately, investigate the data and model assumptions before interpreting an estimate.
5. Estimate the concentration at which the normalised response reaches 0.5 (half of the negative-control mean) with `drc::ED(..., 0.5, type = "absolute")`. Report its confidence interval and concentration unit, and compare the estimate with the tested concentration range. This defines the IC50 relative to the negative-control baseline; only report it when the fitted curve supports that interpretation.

The following is an illustrative code structure; it has not been run as part of this portfolio:

```r
library(drc)

chemical_data <- subset(
  data,
  compName == "CHEMICAL_NAME" &
    expType == "experiment" &
    !is.na(compConcentration) &
    compConcentration > 0 &
    !is.na(normalised)
)

dose_model <- drm(
  normalised ~ compConcentration,
  data = chemical_data,
  fct = LL.4(names = c("Slope", "Lower", "Upper", "IC50"))
)

# Estimate the concentration at which the normalised response is 0.5
# (50% of the negative-control mean)
plot(dose_model, type = "all")
ED(dose_model, 0.5, type = "absolute", interval = "delta")
```

Before using this workflow, I would replace `CHEMICAL_NAME` with one of the chemical names in the dataset and check that enough distinct positive concentrations and replicates are available.

## Assessing reproducibility

### Article

Marinos et al. (2020). *Defining the nutritional input for genome-scale metabolic models: A roadmap.*

[Article](https://doi.org/10.1371/journal.pone.0236890) | [GitHub repository](https://github.com/maringos/StepDiet)

### Research question

*How can the nutritional composition of a growth medium be accurately translated into input data for genome-scale metabolic models?*

### Methods and results

The researchers present a workflow for translating the nutritional composition of a growth medium into model inputs for genome-scale metabolic modelling. Their case study uses *E. coli* and LB medium and applies constraint-based modelling, including Flux Balance Analysis, to investigate how the representation of nutrients affects predicted growth. This is a model-based analysis; predicted growth should not be confused with a direct measurement of bacterial growth.

### Transparency criteria

| Criterion | Assessment / found value | Explanation |
|---|---|---|
| Study Purpose | Yes | The research objective is clearly described in the introduction. |
| Data Availability Statement | Yes | A separate statement about data availability is provided. |
| Data Location | [StepDiet repository, article-linked version](https://github.com/maringos/StepDiet/tree/3385525); model files: [BiGG database](http://bigg.ucsd.edu/). | The article points to the R scripts and supplementary data in the StepDiet repository (commit 3385525). The metabolic model files are obtained separately from BiGG. |
| Study Location | No | The manuscript describes an in-silico modelling workflow and does not report a geographical study location. A physical study site is not applicable to this analysis. |
| Author Review | `s.waschina@nutrinf.uni-kiel.de` (Silvio Waschina) and `c.kaleta@iem.uni-kiel.de` (Christoph Kaleta). | Both corresponding-author addresses use their university/institute domains and are presented with the authors’ academic affiliations. |
| Ethics Statement | No | I did not identify a separate ethics statement in the manuscript. The study is a computational modelling analysis rather than a study involving newly recruited human participants. |
| Funding Statement | Yes | Funding from the Deutsche Forschungsgemeinschaft is mentioned. |
| Code Availability | Yes | The R scripts are publicly available in the [StepDiet repository](https://github.com/maringos/StepDiet). |

### Reviewing the R code

<h4>Code description</h4>

The repository contains R scripts for the computational workflow described in the article. The analysis uses a genome-scale metabolic model and Flux Balance Analysis to calculate predicted growth under different nutrient-input assumptions. The scripts then summarise and visualise model outputs. The [repository README](https://github.com/maringos/StepDiet/blob/master/README.md) states that the *E. coli* models are downloaded separately from the BiGG database rather than included in the repository. The scripts also contain hard-coded local directory paths, which need to be adapted before they can be run in another environment. This description is based on the article and repository materials; it should not be read as a claim that I independently verified every modelling step.

<h4>Readability</h4>

**Score: 3/5**

The code contains comments and is divided into sections, which helps the reader follow the workflow. However, some modelling functions and calculations are difficult to interpret without additional explanation of the model inputs and assumptions. I also had to adjust file paths to match my local folder structure. Clearer documentation of the expected directory structure and the role of the main functions would improve readability.

<h4>Reproducibility</h4>

**Score: 2/5**

I attempted to run the analysis in RStudio, but encountered installation problems with `glpkAPI`, a dependency used by the optimisation workflow. As a result, I was unable to reproduce the figures and cannot claim that I independently verified the reported results. The availability of code and data is an important first step, but it does not by itself guarantee computational reproducibility. A complete reproduction would also require documented package and system dependencies, a clearly specified execution order, stable input paths and confirmation that the scripts run from a clean environment.

I also inspected the repository scripts to identify the dependency involved. The R scripts load `glpkAPI` and configure `sybil` to use it as the optimisation solver. CRAN records that `glpkAPI` was removed from its active repository on 20 March 2026 because outstanding issues had not been corrected; earlier source releases remain available in the CRAN archive [@cranGlpkapi2026]. This provides context for the installation barrier I encountered. I did not verify that installing an archived source release together with the required system GLPK library resolves the problem in my environment, so I cannot claim that I reproduced the article's figures.

My assessment is therefore limited to the transparency of the materials and my attempted execution. The score reflects the difficulty I encountered in reproducing the analysis in my environment, not proof that the authors' code cannot run in another correctly configured environment.
