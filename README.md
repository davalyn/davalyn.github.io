# DSFB2 Portfolio

This repository contains my portfolio for **Data Science for Biology 2 (DSFB2)**. It documents my development in biological data analysis, programming, data management and reproducible research.

## Published portfolio

The portfolio is published with GitHub Pages:

**https://davalyn.github.io/**

## Portfolio contents

The Bookdown website contains the following sections:

1. **CV and future career plan** – education, technical skills, projects and professional direction.
2. **Machine-learning project** – applying a machine-learning workflow to a biological classification problem.
3. **Data management** – applying data-management principles to the DAUR2 RNA-seq project and this portfolio repository.
4. **Reproducible science** – reproducing an analysis and evaluating the reproducibility of published research.
5. **SQL and relational data** – preparing datasets, importing them into PostgreSQL, joining tables and visualising the exported results.
6. **R package development** – developing and documenting the `cleanDataTools` package.
7. **Projecticum: AI in radiology** – translating an Excel-based health technology assessment model into an R package and an interactive Shiny dashboard.
8. **Parameterized R Markdown** – generating reports using user-defined parameters.
9. **References** – the bibliography containing the sources cited throughout the portfolio.

## Repository structure

The repository is organised into separate folders for source files, datasets, supporting code, media and the published website.

```text
davalyn.github.io/
├── code/
│   └── COVID19_report.Rmd
├── data/
│   ├── GSE152641_Inflammatix_COVID19_counts_entrez.csv.gz
│   ├── gapminder.csv
│   └── ...
├── docs/
│   ├── index.html
│   └── ...
├── images/
├── videos/
├── 1_CV.Rmd
├── 2_Machine_Learning_project.Rmd
├── 3_Data_management.Rmd
├── 4_Reproducible_science.Rmd
├── 5_SQL.Rmd
├── 6_R_package.Rmd
├── 7_Projecticum.Rmd
├── 8_Parameterized_RMarkdown.Rmd
├── 9_References.Rmd
├── index.Rmd
├── references.bib
├── render_report.R
└── _bookdown.yml
```

The numbered `.Rmd` files contain the source material for the portfolio chapters. Chapters 1–8 cover the portfolio assignments, while Chapter 9 contains the references used throughout the portfolio. The `references.bib` file stores the bibliographic information used for citations and the reference list. The `data/` directory stores the datasets used in the analyses, while `code/` contains supporting files. Images and videos are stored separately. Finally, `docs/` contains the rendered output published through GitHub Pages.

## Rebuilding the website

The portfolio is written in R Markdown and built with Bookdown. From the repository root, render the book with:

```r
bookdown::render_book("index.Rmd")
source("render_report.R")
```

The `_bookdown.yml` configuration sets `docs/` as the output directory. The second command renders the parameterized COVID-19 report and copies it into `docs/`. Review the rendered portfolio and report before publishing the updated files.

## Reproducibility and version control

Git and GitHub are used for version control and to make the source material and rendered portfolio publicly accessible. Data, code and figures are organised in separate folders to keep the repository structured and understandable.
