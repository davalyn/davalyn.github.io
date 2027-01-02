# Data management

In this section, I demonstrate how I applied the Guerrilla Analytics data management principles to two projects: the RNA-seq formative assignment from DAUR2 and my DSFB2 portfolio repository.

The main principles I focused on are:

- **Use relative paths:** 
- **Preserve original data:** 
- **Maintain a clear project structure:** 
- **Use one RStudio project per project:** 
- **Keep data documentation close to the data:** 

By applying these principles, I aimed to create clear project structures, document the organisation of the folders and make files easier to locate and understand.

## RNA-seq DAUR2

For this assignment, I applied the Guerrilla Analytics data management principles to the RNA-seq formative assignment from the DAUR2. I created a structured folder hierarchy on my laptop to organise the files used in the RNA-seq workflow. Instead of downloading all the original data, I created empty files with the same names as the files on the server. 

### Folder structure

The folder structure was inspected using the `dir_tree()` function from the `fs` package:

``` r
fs::dir_tree("~/RNAseq_DAUR2")
```

The screenshot shows the organisation of the directories and files, including the locations of the different RNA-seq data files.

<img src="images/folder_structure1.png" alt="" width="80%" />

### README file

A README file was created to document the folder structure and describe the contents of the different directories. It explains where the different types of RNA-seq files, such as FASTQ, BAM and count files, are stored.

<img src="images/readme1.png" alt="" width="70%" />

## Portfolio repository

I also applied the Guerrilla Analytics data management principles to my DSFB2 portfolio. The repository contains the source files, datasets, supporting code and media used throughout the portfolio, as well as the rendered website files.

The files are organised into separate directories according to their purpose. This keeps the project structure clear and makes it easier to distinguish between source material, supporting files and published output. This repository also has a README file that describes the project and explains its organisation.

### Folder structure

The repository structure was also inspected using the same `dir_tree()` function from the `fs` package. The screenshot below shows the directory structure and the files contained in the repository.

<img src="images/folder_structure2.png" alt="" width="40%" />

### README file

The README file documents the purpose and contents of the portfolio repository. It describes the different chapters, explains the organisation of the main directories and provides instructions for rebuilding the website.

<img src="images/readme2.png" alt="" width="90%" />

## Reflection

Applying the Guerrilla Analytics principles to both projects showed me the importance of a clear and consistent folder structure. Separating source files, datasets, supporting code and output makes it easier to locate files and understand their purpose. The README files provide additional documentation about the contents and organisation of each project. This helps other users understand the structure without having to inspect every file individually.
