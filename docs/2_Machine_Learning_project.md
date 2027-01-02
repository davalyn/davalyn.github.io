# Machine Learning for COVID-19 classification

## Learning objective

This project develops my ability to apply machine-learning methods to biological data using R. Building on my experience with R and RNA-seq analysis, I focused on how a supervised algorithm can identify patterns in gene-expression profiles and use them to classify samples.

## Connection to my future plans

My longer-term goal is to work in the medical or life-sciences sector in a data science role, such as computational biology or biomedical data science. I am particularly interested in applying machine learning to molecular data, including gene-expression and sequencing datasets. Machine learning is therefore a relevant skill for my future because it can help identify patterns in high-dimensional biological data and support the development of predictive models.

I chose this project to build on my existing experience with R and RNA-seq analysis and to learn how to move from exploring gene-expression data to training and evaluating a supervised classifier. This is a useful foundation for the type of work I would like to do during my future internship and career. The project is a first step: I still want to develop my knowledge of model validation, feature selection and the interpretation of biological predictors.

## Learning approach

With 32 hours available for this project, my initial plan was as follows. During implementation, I used `caret` for the train/test split and `randomForest` to fit the model. The initial plan included comparing different models. In the final analysis, I trained one Random Forest model. The evaluation therefore describes this model's performance; it does not show that it is better than alternative algorithms.

| Activity | Time |
|---|---:|
| Machine Learning theory and fundamentals | 4 hours |
| Learning the modelling workflow and R packages | 5 hours |
| Finding and exploring a dataset | 3 hours |
| Data preprocessing | 5 hours |
| Applying Random Forest | 6 hours |
| Evaluating model performance and interpreting results | 5 hours |
| Reporting the results | 4 hours |
| **Total** | **32 hours** |

I planned to complete the work in the following sequence within the available 32 hours:

1. **Start:** spend the first 4 hours learning the machine-learning concepts needed for classification.
2. **Preparation:** use the next 8 hours to learn the R workflow and packages, find a suitable dataset and inspect it.
3. **Analysis:** use the following 11 hours for preprocessing and fitting the Random Forest model.
4. **Evaluation and reporting:** reserve the final 9 hours for evaluating the model, interpreting its limitations and writing up the results.

This order allowed me to establish the theory and understand the dataset before modelling, and to reserve time at the end for critical evaluation rather than focusing only on model performance.

## Applied machine-learning analysis

I used the publicly available GEO dataset GSE152641 to address the following research question:

*"Can a Random Forest model distinguish between COVID-19 patients and healthy controls using whole-blood gene-expression data?"*

The analysis is documented in this R Markdown chapter, including the code, data processing, visualisations, model evaluation and interpretation. It demonstrates how I processed a biological dataset, applied a classifier and critically assessed its performance.



## Importing Packages and Data

In this step, I load the required packages and import gene-expression data from GEO dataset [GSE152641](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE152641). The study profiled whole-blood RNA from 62 patients with COVID-19 and 24 healthy controls [@gse152641].


``` r
library(edgeR)
library(randomForest)
library(caret)
library(pROC)
library(AnnotationDbi)
library(org.Hs.eg.db)
library(ggplot2)

# Import count data
filepath <- "data/GSE152641_Inflammatix_COVID19_counts_entrez.csv.gz"

covid19_exp <- read.csv(gzfile(filepath), check.names = FALSE)

# Create count matrix
counts <- as.matrix(covid19_exp[, -1])
rownames(counts) <- as.character(covid19_exp[[1]])
storage.mode(counts) <- "numeric"

# Check dimensions
dim(counts)
```

```
## [1] 20460    86
```

## Retrieving Metadata and Groups

In this step, we retrieve the metadata from GEO. This allows us to determine which samples originate from COVID-19 patients and which are healthy controls.


``` r
# Read metadata
geo <- readLines("data/GSE152641_family.soft")

# Find sample names and disease groups
sample_names <- grep("!Sample_title", geo, value = TRUE)
groups <- grep("disease:", geo, value = TRUE)

# Remove unnecessary text
sample_names <- sub("!Sample_title = ", "", sample_names)
groups <- sub(".*disease: ", "", groups)

# Combine information
samples <- data.frame(
  sample = sample_names,
  group = groups)

# Match samples with count data
samples <- samples[match(colnames(counts), samples$sample), ]

# Check that every count-matrix sample has matching metadata
stopifnot(!anyNA(samples$sample))
stopifnot(identical(as.character(samples$sample), colnames(counts)))
stopifnot(!anyNA(samples$group))
stopifnot(nrow(samples) == ncol(counts))

# Show group distribution
table(samples$group)
```

```
## 
##         COVID19 Healthy control 
##              62              24
```

## Data Quality Checks

We check whether the expression matrix and metadata have been imported correctly and matched with each other. The checks below stop the analysis if sample matching or group information is incomplete.


``` r
# Check whether sample names match
all(colnames(counts) == samples$sample)
```

```
## [1] TRUE
```

``` r
# Check missing group information
sum(is.na(samples$group))
```

```
## [1] 0
```

``` r
# Check for duplicated sample identifiers
anyDuplicated(samples$sample)
```

```
## [1] 0
```

``` r
# Check number of samples per group
table(samples$group)
```

```
## 
##         COVID19 Healthy control 
##              62              24
```

## Data Filtering and Normalisation

I first split the samples and filter genes using only the training set. The GEO dataset contains whole-blood samples, so the classification concerns blood-based host-response profiles rather than different tissue types.


``` r
# Set a seed to ensure reproducible results
set.seed(123)

# Convert the sample groups into a factor
outcome <- factor(samples$group)

# Split the data into 80% training and 20% testing
train_index <- createDataPartition(outcome, p = 0.8, list = FALSE)

# Filter genes using only the training samples
keep <- filterByExpr(DGEList(counts = counts[, train_index],
                             group = outcome[train_index]))

# Keep the selected genes in all samples
y <- DGEList(counts = counts[keep, ])

# Use a training sample as the reference for TMM normalization
y <- calcNormFactors(y, method = "TMM", refColumn = train_index[1])

# Convert counts to logCPM and transpose the matrix
expression <- t(cpm(y, log = TRUE))

# Show the number of samples and genes after filtering
dim(expression)
```

```
## [1]    86 15282
```

``` r
# Prepare training and test sets
x_train <- expression[train_index, ]
x_test <- expression[-train_index, ]
y_train <- outcome[train_index]
y_test <- outcome[-train_index]
```

## Training the Random Forest Model

We check the distribution of the training & test sets and then train the Random Forest model.


``` r
# Check training and test sets
dim(x_train)
```

```
## [1]    70 15282
```

``` r
dim(x_test)
```

```
## [1]    16 15282
```

``` r
table(y_train)
```

```
## y_train
##         COVID19 Healthy control 
##              50              20
```

``` r
table(y_test)
```

```
## y_test
##         COVID19 Healthy control 
##              12               4
```

``` r
# Train Random Forest model
set.seed(123)

rf_model <- randomForest(x = x_train, y = y_train,
                         ntree = 500, importance = TRUE)
rf_model
```

```
## 
## Call:
##  randomForest(x = x_train, y = y_train, ntree = 500, importance = TRUE) 
##                Type of random forest: classification
##                      Number of trees: 500
## No. of variables tried at each split: 123
## 
##         OOB estimate of  error rate: 7.14%
## Confusion matrix:
##                 COVID19 Healthy control class.error
## COVID19              48               2        0.04
## Healthy control       3              17        0.15
```

The model was fitted with 500 trees. I did not tune this value systematically. The output reports 123 candidate variables per split (`mtry`), which is the Random Forest classification default of the square root of the 15,282 filtered genes (rounded down).

## Evaluating the Model on the Test Set

We test how well the model can distinguish between COVID-19 patients and healthy controls using data it's never seen before.


``` r
# Predict the groups of the test samples
predictions <- predict(rf_model, newdata = x_test)

# Compare predicted groups with actual groups
confusionMatrix(predictions, y_test, positive = "COVID19")
```

```
## Confusion Matrix and Statistics
## 
##                  Reference
## Prediction        COVID19 Healthy control
##   COVID19              12               1
##   Healthy control       0               3
##                                           
##                Accuracy : 0.9375          
##                  95% CI : (0.6977, 0.9984)
##     No Information Rate : 0.75            
##     P-Value [Acc > NIR] : 0.06348         
##                                           
##                   Kappa : 0.8182          
##                                           
##  Mcnemar's Test P-Value : 1.00000         
##                                           
##             Sensitivity : 1.0000          
##             Specificity : 0.7500          
##          Pos Pred Value : 0.9231          
##          Neg Pred Value : 1.0000          
##              Prevalence : 0.7500          
##          Detection Rate : 0.7500          
##    Detection Prevalence : 0.8125          
##       Balanced Accuracy : 0.8750          
##                                           
##        'Positive' Class : COVID19         
## 
```

As a simple baseline, I also compare the Random Forest with a majority-class classifier. This baseline always predicts the most common class in the training data.


``` r
training_class_counts <- table(y_train)
baseline_class <- names(training_class_counts)[which.max(training_class_counts)]
baseline_predictions <- factor(
  rep(baseline_class, length(y_test)),
  levels = levels(y_test)
)

confusionMatrix(baseline_predictions, y_test, positive = "COVID19")
```

```
## Confusion Matrix and Statistics
## 
##                  Reference
## Prediction        COVID19 Healthy control
##   COVID19              12               4
##   Healthy control       0               0
##                                           
##                Accuracy : 0.75            
##                  95% CI : (0.4762, 0.9273)
##     No Information Rate : 0.75            
##     P-Value [Acc > NIR] : 0.6302          
##                                           
##                   Kappa : 0               
##                                           
##  Mcnemar's Test P-Value : 0.1336          
##                                           
##             Sensitivity : 1.00            
##             Specificity : 0.00            
##          Pos Pred Value : 0.75            
##          Neg Pred Value :   NA            
##              Prevalence : 0.75            
##          Detection Rate : 0.75            
##    Detection Prevalence : 1.00            
##       Balanced Accuracy : 0.50            
##                                           
##        'Positive' Class : COVID19         
## 
```

The test set contains 12 COVID-19 samples and four healthy controls. The majority-class baseline therefore achieves 75% accuracy by predicting every sample as COVID-19, but its specificity is 0% and its balanced accuracy is 50%. The Random Forest performs better on this split, with 93.75% accuracy, 75% specificity and 87.5% balanced accuracy. The small test set still makes these estimates uncertain.

## Calculating the ROC Curve and AUC

We evaluate the model's ability to distinguish between the groups using the ROC curve and AUC.


``` r
# Calculate probabilities
probabilities <- predict(rf_model, x_test, 
                         type = "prob")[, "COVID19"]

# Calculate ROC curve
roc_model <- roc(y_test, probabilities,
                 levels = c("Healthy control", "COVID19"),
                 direction = "<")

# Calculate AUC and confidence interval
auc(roc_model)
```

```
## Area under the curve: 0.9792
```

``` r
ci.auc(roc_model, method = "delong")
```

```
## 95% CI: 0.9214-1 (DeLong)
```

``` r
# Plot ROC curve
plot(roc_model, 
     main = "ROC Curve - Random Forest", 
     col = "blue", print.auc = TRUE)
```

<img src="2_Machine_Learning_project_files/figure-html/roc_analysis-1.png" alt="" width="672" />

## Identifying and Visualising the Most Important Genes

We identify the ten most important genes based on Mean Decrease Gini, convert the Entrez Gene IDs into gene symbols and visualise the results.


``` r
# Calculate gene importance
gene_importance <- as.data.frame(importance(rf_model))

# Select top 10 genes
top_genes <- head(gene_importance[order(gene_importance$MeanDecreaseGini, 
                                        decreasing = TRUE), ], 10)

# Convert Entrez IDs to gene symbols
top_genes$SYMBOL <- mapIds(org.Hs.eg.db,
                           keys = rownames(top_genes),
                           column = "SYMBOL",
                           keytype = "ENTREZID",
                           multiVals = "first")

# Show the selected genes and their relative importance
knitr::kable(
  top_genes[, c("SYMBOL", "MeanDecreaseGini")],
  digits = 2,
  caption = "Ten genes with the highest Mean Decrease Gini in this fitted model"
)
```



Table: (\#tab:gene_importance)Ten genes with the highest Mean Decrease Gini in this fitted model

|       |SYMBOL  | MeanDecreaseGini|
|:------|:-------|----------------:|
|57326  |PBXIP1  |             0.43|
|10721  |POLQ    |             0.41|
|26519  |TIMM10  |             0.33|
|8360   |H4C4    |             0.31|
|1938   |EEF2    |             0.23|
|340152 |ZC3H12D |             0.23|
|27334  |P2RY10  |             0.23|
|959    |CD40LG  |             0.21|
|1975   |EIF4B   |             0.20|
|7259   |TSPYL1  |             0.19|

``` r
# Plot top 10 most important genes
ggplot(top_genes, aes(reorder(SYMBOL, MeanDecreaseGini), MeanDecreaseGini)) +
  geom_col() +
  coord_flip() +
  labs(title = "Top 10 most important genes",
       x = "Gene", y = "Mean Decrease Gini") +
  theme_minimal()
```

<img src="2_Machine_Learning_project_files/figure-html/gene_importance-1.png" alt="" width="672" />

---

## Discussion

This study investigated whether a Random Forest model can distinguish COVID-19 patients from healthy controls based on gene expression profiles derived from bulk RNA-seq data. The GEO dataset GSE152641 was used for this purpose. The data were divided into a training set (80%) and a test set (20%). The AUC of 0.9792 had a 95% confidence interval ranging from 0.9214 to 1.0000 (DeLong method). This indicates that the model has strong discriminatory ability. However, the relatively wide confidence interval indicates that there is still some uncertainty regarding the exact AUC. This is partly due to the limited size of the test set.

The model achieved an accuracy of 93.75% and an AUC of 0.9792 on the test set. This indicates good discriminatory ability between COVID-19 patients and healthy controls within this dataset. Sensitivity was 100%, meaning that all COVID-19 patients in the test set were correctly classified. Specificity was 75%, with three out of four healthy controls correctly classified. One healthy control was incorrectly predicted to be a COVID-19 patient. The balanced accuracy was 87.5%.

Although the accuracy was high, it was not statistically significantly higher than the No Information Rate of 75% (p = 0.06348). This means that, based on this test set, there is insufficient statistical evidence to conclude that the accuracy is higher than that of a model that always predicts the most common class.

The results should be interpreted with caution due to the limited size of the test set. It consisted of only 16 samples, including 12 COVID-19 patients and four healthy controls. As a result, a single misclassified sample has a relatively large impact on the performance metrics. Specificity is particularly uncertain for this reason. Furthermore, the model was evaluated on a random test split from the same GEO dataset as the training data. Although gene filtering used training samples only, TMM normalisation was calculated using all samples, including the test samples. The test-set labels were not used, but the test expression distributions contributed to the normalisation factors; a stricter prospective workflow would estimate and apply preprocessing using training data only. Samples may share study-specific characteristics, such as recruitment, sample handling and sequencing procedures. Therefore, this split does not establish that the model generalises to a different hospital, cohort or technical platform, and no independent external validation was performed.

During preprocessing, genes were selected based on the training set. TMM normalisation factors were calculated for all samples, using a training sample as the reference and without using the group labels. Although this step is not supervised by the outcome, the test samples contribute to estimating their own normalisation factors. The test set is therefore not completely isolated from preprocessing. A stricter prospective workflow would define and document a training-derived normalisation strategy and apply it to future samples without using information from the evaluation cohort.

In addition, the ten most important genes were selected based on Mean Decrease Gini. This measure describes how useful features were for the fitted Random Forest model; it does not establish a causal relationship or prove that the genes are specific biomarkers for COVID-19. Feature importance can also be unstable when predictors are correlated. The selected genes should therefore be treated as exploratory candidates that require biological interpretation and validation in independent data.

## Conclusion

The Random Forest model was able to distinguish COVID-19 patients from healthy controls based on bulk RNA-seq gene expression data. The model achieved an accuracy of 93.75%, a sensitivity of 100%, a specificity of 75%, and an AUC of 0.9792.

These results indicate good classification performance within this dataset. However, the small test set, uncertainty around specificity, possible study-specific effects and the absence of external validation mean that it cannot yet be concluded that the model will perform reliably in new patient groups. The findings should be regarded as a proof of concept rather than a clinically validated diagnostic model. Independent validation and a preprocessing workflow that keeps the evaluation cohort separate are required before considering clinical application.

## Reflection

This project gave me practical experience with a supervised machine-learning workflow for high-dimensional biological data. I learned to define a prediction target, match GEO sample metadata to the count matrix, split the data, filter genes, normalise counts, fit a Random Forest and evaluate predictions using a confusion matrix and ROC/AUC analysis.

An important lesson was that a high AUC does not by itself establish that a model is reliable or clinically useful. The holdout set contained only 16 samples and came from the same study as the training data. I would therefore treat this analysis as a proof of concept. A stronger follow-up would use an independent cohort, assess preprocessing without using the held-out samples and compare several algorithms using a consistent validation strategy.
