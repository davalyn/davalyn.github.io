# Data management

In this section, I demonstrate how I applied the Guerilla Analytics data management principles to two projects: the RNA-seq formative assignment from DAUR2 and my DSFB2 portfolio repository.

The focus of this assignment was on making files easier to locate and understand through a consistent folder structure and README documentation.

## RNA-seq DAUR2

For this assignment, I applied the Guerilla Analytics data management principles to the RNA-seq formative assignment from the DAUR2 module. I created a structured folder hierarchy on my laptop to organise the different files, including FASTQ, BAM and count files. I also created a README file describing the contents and organisation of the folders.

### Folder structure

The folder structure was inspected using the `dir_tree()` function from the `fs` package. This provides a compact overview of the directories and files in the project.

<img src="images/folder_structure1.png" alt="" width="80%" />

### README file

The README file provides an overview of the folder structure and explains where the different files are stored. This makes it easier to understand the project organisation without having to inspect every folder individually.

<img src="images/readme1.png" alt="" width="70%" />

## Portfolio repository

I also applied the Guerilla Analytics data management principles to my DSFB2 portfolio repository. I organised the files into separate folders to maintain a clear and consistent structure. A README file was added to describe the repository and explain its organisation.

### Folder structure

The folder structure of my portfolio repository was inspected using the `dir_tree()` function from the `fs` package.

<img src="images/folder_structure2.png" alt="" width="50%" />

### README file

The README file describes the contents of my portfolio repository and provides an overview of its organisation.

<img src="images/readme2.png" alt="" width="80%" />

## Reflection

Applying the same principles to both projects showed me that data management is relevant not only to large datasets, but also to the organisation of an analysis project and its supporting documentation. A consistent folder structure makes it easier to locate input data, intermediate files and results, while a README helps other people understand how the project is organised.

These steps improve the clarity and maintainability of a project. However, a folder structure and README alone do not guarantee full reproducibility: that also depends on documenting the analysis workflow, software dependencies and the steps needed to regenerate the results.
