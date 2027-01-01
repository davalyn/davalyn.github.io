# Machine Learning for COVID-19 classification

<h4>Which new skill do you want to learn and why?</h4>

I want to learn how to apply machine learning to biological data using R. I already have experience with R and RNA-seq data analysis, but machine learning is a new skill for me. Since I want to further develop my skills in bioinformatics and computational biology, I would like to learn how algorithms can recognise patterns and make predictions.

<h4>How are you going to learn this skill and what is your plan?</h4>

With 32 hours available for this project, my initial plan was as follows. During implementation, I used `caret` for the train/test split and `randomForest` to fit the model. The final workflow below documents the methods that were actually used.

| Activity | Time |
|---|---:|
| Machine Learning theory and fundamentals | 4 hours |
| Learning the modelling workflow and R packages | 5 hours |
| Finding and exploring a dataset | 3 hours |
| Data preprocessing | 5 hours |
| Applying Random Forest | 6 hours |
| Evaluating and comparing models | 5 hours |
| Reporting the results | 4 hours |
| **Total** | **32 hours** |

<h4>How are you going to demonstrate that you have mastered this skill?</h4>

I want to use a publicly available gene expression dataset to answer the following research question:

*"Can machine learning algorithms distinguish between healthy and COVID-19-affected tissue based on gene expression data?"*

The final product will be a self-written R Markdown document in which I present the code, data processing, visualisations, results and conclusions. This will demonstrate that I can independently process a dataset, apply machine learning and correctly interpret the results.



## Importing Packages and Data

In this step, we load the required packages and import the gene expression data from GEO dataset GSE152641.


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

We first split the data and filter genes exclusively based on the training set.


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

The results should be interpreted with caution due to the limited size of the test set. It consisted of only 16 samples, including 12 COVID-19 patients and four healthy controls. As a result, a single misclassified sample has a relatively large impact on the performance metrics. Specificity is particularly uncertain for this reason. Furthermore, the model was evaluated on a random test split from the same GEO dataset as the training data. Samples may share study-specific characteristics, such as recruitment, sample handling and sequencing procedures. Therefore, this split does not establish that the model generalises to a different hospital, cohort or technical platform, and no independent external validation was performed.

During preprocessing, genes were selected based on the training set. TMM normalisation factors were calculated for all samples, using a training sample as the reference and without using the group labels. Although this step is not supervised by the outcome, the test samples contribute to estimating their own normalisation factors. The test set is therefore not completely isolated from preprocessing. A stricter prospective workflow would define and document a training-derived normalisation strategy and apply it to future samples without using information from the evaluation cohort.

In addition, the ten most important genes were selected based on Mean Decrease Gini. This measure describes how useful features were for the fitted Random Forest model; it does not establish a causal relationship or prove that the genes are specific biomarkers for COVID-19. Feature importance can also be unstable when predictors are correlated. The selected genes should therefore be treated as exploratory candidates that require biological interpretation and validation in independent data.

## Conclusion

The Random Forest model was able to distinguish COVID-19 patients from healthy controls based on bulk RNA-seq gene expression data. The model achieved an accuracy of 93.75%, a sensitivity of 100%, a specificity of 75%, and an AUC of 0.9792.

These results indicate good classification performance within this dataset. However, the small test set, uncertainty around specificity, possible study-specific effects and the absence of external validation mean that it cannot yet be concluded that the model will perform reliably in new patient groups. The findings should be regarded as a proof of concept rather than a clinically validated diagnostic model. Independent validation and a preprocessing workflow that keeps the evaluation cohort separate are required before considering clinical application.
