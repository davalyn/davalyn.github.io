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

## Repository structure

- `*.Rmd`: source chapters used to build the Bookdown portfolio.
- `data/`: datasets used in the assignments.
- `code/`: supporting R scripts and the parameterized COVID-19 report.
- `images/`: figures and screenshots included in the portfolio.
- `docs/`: rendered website files served by GitHub Pages.
- `_bookdown.yml`: Bookdown configuration, including the output directory.
- `references.bib`: bibliography used for citations in the portfolio.

## Rebuilding the website

The portfolio is written in R Markdown and built with Bookdown. From the repository root, render the book with:

```r
bookdown::render_book("index.Rmd")
source("render_report.R")
```

The `_bookdown.yml` configuration sets `docs/` as the output directory. The second command renders the parameterized COVID-19 report and copies it into `docs/`. Review the rendered portfolio and report before publishing the updated files.

## Reproducibility and version control

Git and GitHub are used for version control and to make the source material and rendered portfolio publicly accessible. Data, code and figures are organised in separate folders to keep the repository structured and understandable.
