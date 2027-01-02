# R Package

## Introduction

I developed the R package **cleanDataTools** to bring simple, reusable data-checking and cleaning functions together and make them available through GitHub.

I chose to develop a package containing simple functions for checking and cleaning datasets. Before starting an analysis, it is useful to assess the quality of a dataset. Missing values and duplicate observations, for example, can affect subsequent analyses and their results.

With cleanDataTools, I bring several commonly used data-cleaning operations together in one reusable package.

## Functions

My package contains four self-written functions. Each function is stored in a separate `.R` file in the package's `R` directory.

| Function | Description |
|---|---|
| `count_missing()` | Counts the number of missing values (`NA`) in each column. |
| `remove_missing()` | Removes rows containing one or more missing values. |
| `count_duplicates()` | Counts the number of duplicated rows, excluding the first occurrence of each row. |
| `remove_duplicates()` | Removes duplicate rows while keeping the first occurrence. |

Together, these functions provide a small set of reusable operations for inspecting and cleaning tabular data before further analysis. The functions are intentionally small wrappers around base R operations. They expect a data frame and do not yet provide extensive input validation or configurable handling of missing values; these are limitations I would address before using the package in a larger production workflow.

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

To check whether my functions work correctly, I wrote a test for each function using `testthat`. The tests check whether missing values are counted correctly, duplicate rows are removed and the correct number of duplicate rows is reported.

During review, I identified an edge case in `remove_duplicates()`: without `drop = FALSE`, subsetting a one-column data frame can return a vector instead of a data frame. I corrected this behaviour and added a regression test to ensure that the result remains a data frame.

I then ran the full package check with GitHub Actions using `R CMD check`. The package was installed, the R files passed syntax checking and the test suite completed successfully. The check reported `Status: OK`, with six passing test expectations and no failures, warnings or skipped tests:

```text
R CMD check: Status: OK
[ FAIL 0 | WARN 0 | SKIP 0 | PASS 6 ]
```

The earlier local screenshot below shows the initial run of the four original tests. The later automated check also includes the one-column regression test. The complete check result is available in the [latest successful GitHub Actions workflow](https://github.com/davalyn/cleanDataTools/actions/runs/53207739532). This workflow also runs `devtools::install_github("davalyn/cleanDataTools")` from a clean GitHub Actions environment and verifies that the installed `remove_duplicates()` keeps a one-column data frame as a data frame; that installation smoke test passed.

![](images/passing_tests.png){ width=50% }

The tests provide evidence that the functions behave as expected for the cases they cover. They do not prove that every possible input or edge case is handled correctly. In particular, the package could be extended with tests for empty data frames, columns without names and datasets without missing or duplicated values.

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

In the original local installation check, I tested all four functions. The current source, including the one-column regression fix, has since passed package installation and `R CMD check` in GitHub Actions. The GitHub Actions workflow also verified installation from GitHub using `devtools::install_github()` and successfully loaded and exercised the installed package.

![](images/repo_overview.png){ width=100% }

**GitHub repository:** [cleanDataTools](https://github.com/davalyn/cleanDataTools) · [Package README](https://github.com/davalyn/cleanDataTools#readme)

## Reflection

During this assignment, I learned how an R package is structured and which components are needed to make custom functions available to others in an organised way.

Working with separate function files, roxygen2 documentation and automated tests was particularly educational. I also learned how GitHub can be used to share code and how a package can be installed directly from a repository.

An important insight is that reusable functions can make data-cleaning steps more consistent across analyses. Documentation and tests make the intended behaviour easier to understand and check. At the same time, the reliability of a package depends on the quality and coverage of its tests; the current test suite covers the four functions and the one-column regression case, but it does not cover every possible input.

In the future, I can further expand cleanDataTools by adding additional data-cleaning functions and tests for more edge cases. This would make the package more robust and useful for future data analyses.
