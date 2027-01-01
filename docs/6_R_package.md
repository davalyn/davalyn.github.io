# R Package

## Introduction

For this assignment, I developed my own R package: **cleanDataTools**. The goal of this assignment was to learn how to create an R package and make it available to others through GitHub.

I chose to develop a package containing simple functions for checking and cleaning datasets. Before starting an analysis, it is useful to assess the quality of a dataset. Missing values and duplicate observations, for example, can affect subsequent analyses and their results.

With cleanDataTools, I aim to bring several commonly used data-cleaning operations together in one reusable package.

## Functions

My package contains four self-written functions. Each function is stored in a separate `.R` file in the package's `R` directory.

| Function | Description |
|---|---|
| `count_missing()` | Counts the number of missing values (`NA`) in each column. |
| `remove_missing()` | Removes rows containing one or more missing values. |
| `count_duplicates()` | Counts the number of duplicate rows in a dataset. |
| `remove_duplicates()` | Removes duplicate rows while keeping the first occurrence. |

Together, these functions provide a small set of reusable operations for inspecting and cleaning tabular data before further analysis.

## Package structure

During the development of the package, I used the R packages `usethis` and `devtools`. These packages helped me set up the package structure and manage its different components.

The structure of my package looks as follows:

![](images/package_structure.png){ width=40% }

The main components are:

- **DESCRIPTION:** Contains package metadata, such as its name, version, author and description.
- **R:** Contains the four separate files with my functions.
- **man:** Contains the generated documentation for the functions.
- **NAMESPACE:** Specifies which functions are made available to package users.
- **tests:** Contains tests used to check whether the functions work correctly.
- **vignettes:** Contains explanations and examples of how to use the package.

## Documentation

For the documentation of my functions, I used roxygen2 comments. These describe, among other things, the parameters, output and examples of the functions.

I then used the `devtools::document()` command to generate the documentation files and the NAMESPACE file. This keeps the documentation close to the function code and makes it possible to regenerate the help files when the documentation comments are updated.

## Testing

To check whether my functions work correctly, I wrote a test for each function using `testthat`. The tests check, among other things, whether missing values are counted correctly, duplicate rows are removed and the correct number of duplicate rows is reported.

When running `devtools::test()`, all four tests passed.

![](images/passing_tests.png){ width=50% }

These tests provide evidence that the functions behave as expected for the cases covered by the test suite. They do not prove that every possible input or edge case is handled correctly.

## Vignette

I also added a vignette explaining what the package does and how the different functions can be used. The vignette includes examples that allow users to try out the functions themselves.

I checked whether the vignette was available using:

```r
browseVignettes("cleanDataTools")
```

## Publishing on GitHub

As the final step, I published my package in a public GitHub repository. This allows others to inspect the source code and install the package directly from GitHub.

The package can be installed from R using:

```r
devtools::install_github("davalyn/cleanDataTools")
```

After installation, the package can be loaded using:

```r
library(cleanDataTools)
```

I tested the installation myself and then ran all four functions again. All functions produced the expected results.

![](images/repo_overview.png){ width=100% }

**GitHub-repository:** [cleanDataTools](https://github.com/davalyn/cleanDataTools)

## Reflection

During this assignment, I learned how an R package is structured and which components are needed to make custom functions available to others in an organised way.

Working with separate function files, roxygen2 documentation and automated tests was particularly educational. I also learned how GitHub can be used to share code and how a package can be installed directly from a repository.

An important insight is that reusable functions can make data-cleaning steps more consistent across analyses. Documentation and tests also make the intended behaviour easier to understand and check. At the same time, the reliability of a package depends on the quality and coverage of its tests; the four passing tests only cover the cases I implemented.

In the future, I can further expand cleanDataTools by adding additional data-cleaning functions and tests for more edge cases. This would make the package more useful for future data analyses.
