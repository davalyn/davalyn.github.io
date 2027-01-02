# Data management

In this section, I demonstrate how I applied the Guerrilla Analytics data management principles to two projects: the RNA-seq formative assignment from DAUR2 and my DSFB2 portfolio repository.

The aim was to make project files easier to locate and understand by using a clear folder structure and README documentation.

## RNA-seq DAUR2

For this assignment, I applied the Guerrilla Analytics data management principles to the RNA-seq formative assignment from the DAUR2 module. I created a structured folder hierarchy on my laptop to keep the files for the RNA-seq workflow organised. I also created a README file describing the contents and organisation of the folders.

### Folder structure

The folder structure was inspected using the `dir_tree()` function from the `fs` package. This provides a compact overview of the directories and files in the project. The screenshot shows the overall structure; it is not intended to document every file individually.

<img src="images/folder_structure1.png" alt="" width="80%" />

### README file

The README file provides an overview of the folder structure and explains where the different files are stored. This makes it easier to understand the project organisation without having to inspect every folder individually.

<img src="images/readme1.png" alt="" width="70%" />

## Portfolio repository

I also applied the same principles to my DSFB2 portfolio repository. I keep source chapters, data, supporting code, images and rendered website files in separate folders. This separates the editable source material from the published output and makes the repository easier to navigate. I added a README file to describe the repository and explain its organisation.

### Folder structure

The current repository structure can be inspected directly with `fs::dir_tree()`. Unlike a static screenshot, this output is generated from the repository at render time and therefore stays aligned with the files in the project.


``` r
fs::dir_tree(".", recurse = 1)
```

```
## .
## ├── 1_CV.Rmd
## ├── 1_CV.md
## ├── 2_Machine_Learning_project.Rmd
## ├── 2_Machine_Learning_project.md
## ├── 2_Machine_Learning_project_files
## │   └── figure-html
## ├── 3_Data_management.Rmd
## ├── 404.html
## ├── 4_Reproducible_science.Rmd
## ├── 4_Reproducible_science_files
## │   └── figure-html
## ├── 5_SQL.Rmd
## ├── 5_SQL_files
## │   └── figure-html
## ├── 6_R_package.Rmd
## ├── 7_Projecticum.Rmd
## ├── 8_Parameterized_RMarkdown.Rmd
## ├── 9_References.Rmd
## ├── README.md
## ├── _bookdown.yml
## ├── _bookdown_files
## ├── _main.rds
## ├── code
## │   ├── COVID19_report.Rmd
## │   └── COVID19_report.html
## ├── data
## │   ├── CE.LIQ.FLOW.062_Tidydata.xlsx
## │   ├── GSE152641_Inflammatix_COVID19_counts_entrez.csv.gz
## │   ├── GSE152641_family.soft
## │   ├── README.md
## │   ├── dengue_data.csv
## │   ├── dengue_yearly.csv
## │   ├── flu_data.csv
## │   ├── flu_yearly.csv
## │   ├── gapminder.csv
## │   └── joined_data.csv
## ├── davalyn.github.io.Rproj
## ├── docs
## │   ├── 1_CV.md
## │   ├── 1a_CV.md
## │   ├── 2_Machine_Learning_project.md
## │   ├── 2_Machine_Learning_project_files
## │   ├── 3_Data_management.md
## │   ├── 4_Reproducible_science.md
## │   ├── 4_Reproducible_science_files
## │   ├── 5_SQL.md
## │   ├── 5_SQL_files
## │   ├── 6_R_package.md
## │   ├── 7_Projecticum.md
## │   ├── 7_References.md
## │   ├── 8_Parameterized_RMarkdown.md
## │   ├── 9_References.md
## │   ├── COVID19_Netherlands.html
## │   ├── COVID19_report.html
## │   ├── COVID19_report_Germany.html
## │   ├── COVID19_report_Italy.html
## │   ├── _main.html
## │   ├── _main_files
## │   ├── cv.html
## │   ├── data-management.html
## │   ├── images
## │   ├── index.html
## │   ├── index.md
## │   ├── libs
## │   ├── machine-learning-for-covid-19-classification.html
## │   ├── parameterized-rmarkdown.html
## │   ├── projecticum-ai-in-radiology.html
## │   ├── r-package.html
## │   ├── reference-keys.txt
## │   ├── references-1.html
## │   ├── references-2.html
## │   ├── references.html
## │   ├── reproducible-science.html
## │   ├── rmd.html
## │   ├── search_index.json
## │   ├── sql.html
## │   └── videos
## ├── images
## │   ├── folder_structure1.png
## │   ├── folder_structure2.png
## │   ├── package_structure.png
## │   ├── passing_tests.png
## │   ├── readme1.png
## │   ├── readme2.png
## │   ├── repo_overview.png
## │   └── welcome_picture.png
## ├── index.Rmd
## ├── index.md
## ├── reference-keys.txt
## ├── references.bib
## ├── render_report.R
## ├── renderb836257eae76.rds
## ├── search_index.json
## └── videos
##     └── parameterized_report.mp4
```

### README file

The README documents the purpose of the repository, the contents of the portfolio and the folder structure. I display its current contents directly from the file so that the documentation shown here does not become an outdated screenshot.


``` r
cat(readLines("README.md"), sep = "\n")
```

````
## # DSFB2 Portfolio
## 
## This repository contains my portfolio for **Data Science for Biology 2 (DSFB2)**. It documents my development in biological data analysis, programming, data management and reproducible research.
## 
## ## Published portfolio
## 
## The portfolio is published with GitHub Pages:
## 
## **https://davalyn.github.io/**
## 
## ## Portfolio contents
## 
## The Bookdown website contains the following sections:
## 
## 1. **CV and future career plan** – education, technical skills, projects and professional direction.
## 2. **Machine-learning project** – applying a machine-learning workflow to a biological classification problem.
## 3. **Data management** – applying data-management principles to the DAUR2 RNA-seq project and this portfolio repository.
## 4. **Reproducible science** – reproducing an analysis and evaluating the reproducibility of published research.
## 5. **SQL and relational data** – preparing datasets, importing them into PostgreSQL, joining tables and visualising the exported results.
## 6. **R package development** – developing and documenting the `cleanDataTools` package.
## 7. **Projecticum: AI in radiology** – translating an Excel-based health technology assessment model into an R package and an interactive Shiny dashboard.
## 8. **Parameterized R Markdown** – generating reports using user-defined parameters.
## 
## ## Repository structure
## 
## - `*.Rmd`: source chapters used to build the Bookdown portfolio.
## - `data/`: datasets used in the assignments.
## - `code/`: supporting R scripts and the parameterized COVID-19 report.
## - `images/`: figures and screenshots included in the portfolio.
## - `docs/`: rendered website files served by GitHub Pages.
## - `_bookdown.yml`: Bookdown configuration, including the output directory.
## - `references.bib`: bibliography used for citations in the portfolio.
## 
## ## Rebuilding the website
## 
## The portfolio is written in R Markdown and built with Bookdown. From the repository root, render the book with:
## 
## ```r
## bookdown::render_book("index.Rmd")
## source("render_report.R")
## ```
## 
## The `_bookdown.yml` configuration sets `docs/` as the output directory. The second command renders the parameterized COVID-19 report and copies it into `docs/`. Review the rendered portfolio and report before publishing the updated files.
## 
## ## Reproducibility and version control
## 
## Git and GitHub are used for version control and to make the source material and rendered portfolio publicly accessible. Data, code and figures are organised in separate folders to keep the repository structured and understandable.
````

## Reflection

Applying these principles to both projects showed me that good data management is important for small analysis projects as well as for projects involving large datasets. A clear and consistent folder structure makes it easier to locate input data, intermediate files and results. Keeping a README with the relevant project information also helps other people understand where files belong and how the project is organised.

These choices apply several specific Guerrilla Analytics principles [@workflowsLesson3]:

- **Use simple, visual project structures:** I separate source chapters, data, supporting code, images and rendered website files instead of mixing them in one folder.
- **Keep information close to the data:** the root README explains the portfolio, while a separate [data README](https://github.com/davalyn/davalyn.github.io/blob/main/data/README.md) records the source, purpose and limitations of each dataset.
- **Link stored data to the analysis and work products:** the R Markdown chapters read the files from the `data/` directory and document the transformations that produce the reported results.
- **Use version control:** Git and GitHub track changes to the source chapters and supporting code.

The directory structure and README improve clarity and maintainability, but they do not guarantee full reproducibility by themselves. Software dependencies, data availability and the steps needed to regenerate the results must also be documented.
