---
layout: tutorial
title:  Starting a MAgPIE run
shortID: start
image: assets/images/generic/pic05.jpg
lastUpdated: 2026-12-08
model: MAgPIE
modelVersion: 4.14.2
author:
  - emb
  - kk
level: 1
requirements:
  - GAMS & R installed
  - MAgPIE model installed
lessonsContent:
  - starting MAgPIE with default settings
  - understanding the stages of model execution
  - initial troubleshooting steps in case of an error
  - cancelling a MAgPIE run
published: true
---

# Introduction

Whereas MAgPIE’s inner core is written in GAMS, it comes with an outer
layer for data handling in R (check [renv](https://rstudio.github.io/renv/)). This also applies to the start of MAgPIE.
Moreover, this nested structure leads to some characteristics in code
execution, that should be understood to do basic troubleshooting.

If you still need to set up MAgPIE, follow the instructions in the [README.md in the MAgPIE repository](https://github.com/magpiemodel/magpie#how-to-install). If you use Windows and MacOS, you might be able to make use of an [experimental setup script](https://github.com/magpiemodel/setup-magpie) that will take care of setting up MAgPIE and all its dependencies for you.

# Start Scripts

To run the model execute within a terminal (cmd for Windows, shell for
Linux, MacOS) in the main folder of the model:

``` bash
Rscript start.R
```

or from within R

``` r
source("start.R")
```

After downloading and installing [renv](https://rstudio.github.io/renv/) the first time you run MAgPIE, or checking for renv-related updates in subsequent runs, `Rscript start.R` will give you a list of available run scripts you can choose from,
looking as follows:

``` bash

Main selection of MAgPIE start scripts
 ---------------------------------------------------------------------
 -> Scripts in this selection are actively managed and work out of  <-
 ->                             the box                             <-
 ---------------------------------------------------------------------
 1:           default | start run with default.cfg settings
 2:        check code | Checking code for consistency issues
 3:     download data | just download default.cfg input data
 4:         test runs | Test routine for standardized test runs
 5:          forestry | start run with Forestry (Endogenous)
 6: compilation check | download input and compile main.gms

Alternatively, choose a start script from another selection:
 7:             extra | Additional MAgPIE start scripts
 8:          projects | Project-specific MAgPIE start scripts
 9:        deprecated | Deprecated scripts
Choose a start script or folder:
```

To run a **single model run with settings as stated in default.cfg** you
can choose start script **`default`**, which can be done by typing `1`
and confirm via `Enter`. A new selection list to choose the way of
executing the code will show up:

``` bash
Choose submission type:
1: Direct execution
2: Background execution
3: Debug mode
Number:
```

To run a the code within your terminal you choose **`Direct execution`**
(again via `1` and `Enter`).

> **Exercise**: Start a magpie run with the `default` start scrpit as
> `Direct execution`.

## More details

  - **`check code`** will execute a test script within R, that checks
    consistence of the code.
  - **`download data`** will just execute a script that will only
    download data.
  - **`test runs`** will execute the standardized test runs that are needed
    before a high risk pull request on GitHub.
  - **`forestry`** starts a MagPIE run with the forestry calculations made endogenously with "SSP2" and "NPI" settings.
  - **`compilation check`** downloads inputs and compiles the main.gms (nice option to check if MAgPIE is good to go)


Also, you will find the following sub-folders with additional starting
scripts:

  - **`extra`** These contains currently used scripts that might require
    some manual adjustments before they are executed. Here you will also
    find the **`recalibrate default`** script (and variants of it) which will
    recalculate the yield calibration factors. Yield recalibration is only
    necessary if the input files change, and it is switched off by default
    (`cfg$recalibrate <- FALSE`). The land conversion cost calibration, in
    contrast, runs automatically if needed (`cfg$recalibrate_landconversion_cost <- "ifneeded"`).

  - **`projects`** This folder contains scripts commonly used on ongoing
    projects where the MAgPIE team takes part, and refer to specific run
    settings from individual MAgPIE developers.

  - **`deprecated`** (Currently empty) Once a script is outdated, it
    will be stored in this folder for an interim time before it is
    permanently deleted.

  - You can add your own run scripts by saving them in the folder
    `scripts/start/[specific sub-folder]/`.

Additional remarks:

  - **`Background execution`** will start the model as a job in the
    background and will keep running in case you close your terminal.
    The output will be written into \[run\_title\].log
  - **`Debug mode`** is similar to normal **`Direct execution`**.
  - If you run the code on a high performance cluster handling jobs with
    `SLURM`, you also get further options for job execution.
    **`SLURM [priority/standby/medium]`** will handle job submission to hpc.
    This is customize to PIK-cluster settings and may lead to problems
    on other hpc.

# Phases of model execution

As pointed out before the execution of the GAMS model execution is
nested in pre- and postprosessing framework written R.

## Preprocessing

Preprocessing starts with the execution of `Rscript start.R` and
includes the following steps:

| step                               | tasks:                                                                                                                  | embedded in:                                              |
| :--------------------------------- | :---------------------------------------------------------------------------------------------------------------------- | :-------------------------------------------------------- |
| 1\. renv update check             | check for R package updates and package requirements                                                                    | start.R (`piamenv`)                                       |
| 2\. job submission                 | load chosen start script, apply chosen submission type                                                                  | start.R                                                   |
| 3\. lock model folder and configurate run | create `.lock` file to stop co-execution, apply and check settings, create the run folder with its own renv (`_renv.lock`) | scripts/start\_functions.R                                |
| 4\. settings check                 | run `gms::settingsCheck()` to check the settings for consistency                                                        | scripts/start\_functions.R                                |
| 5\. input data                     | check whether data download is nessessary, download data                                                                | scripts/start\_functions.R (`download_and_update()`)      |
| 6\. npi/ndc calculation            | calculate for specific cluster and regional settings the representation of land based npi/ndc policies within the model | scripts/npi\_ndc/start\_npi\_ndc.R                        |
| 7\. code check                     | run `gms::codeCheck()` to check the code for consistency (skipped with `codeCheck = FALSE`)                             | scripts/start\_functions.R                                |
| 8\. calibration                    | yield calibration (only if `cfg$recalibrate` is set) and land conversion cost calibration (if needed) to be in line with FAO cropland and pasture data | scripts/calibration/                                      |
| \- unlock model folder -           | delete `.lock` file after the run folder is ready, so the next run can be started                                       | scripts/start\_functions.R                                |
| 9\. gams code submission           | execute gams command to final run the gams model, start post-processing after run finished                              | scripts/run\_submit/submit.R                              |

Several of these steps will generate terminal output.

> **Exercise**: Match the terminal output to steps of preprocessing.

## GAMS model execution

The GAMS code execution is started with submit.R and by default there is
no output on your terminal with regard to the optimizations process. You
can find the output in the output folder of the run:

  - `output/[run_title]/full.lst` - complitation, execution & iteration
    log and summaries
  - `output/[run_title]/full.log` - optimization log (detailed solver
    output)

| step                                                                  | more information in: |
| :-------------------------------------------------------------------- | :------------------- |
| 1\. code complilation                                                 | full.lst             |
| 2\. code execution for each time step:                                | full.lst             |
| 2.1. solve food demand model                                          | full.lst, full.log   |
| 2.2. solve magpie model                                               | full.lst, full.log   |
| 2.3. iterate food demand and magpie model till convergence is reached | full.lst             |

> **Exercise**: Open the `full.lst` and locate the different steps of
> gams model run.

## Postprocessing

Postprocessing starts after gams runs finish. If a `fulldata.gdx` was
created, the following postprocessing steps are executed:

| step                                  | tasks:                                                          | embedded in:                              |
| :------------------------------------ | :-------------------------------------------------------------- | :---------------------------------------- |
| 1\. Save run statistics               | Save run statistics (and submit them if configured)             | scripts/run\_submit/submit.R              |
| 2\. Execute configured output scripts | Run output.R for the scripts in `cfg$output`                    | output.R                                  |
| 2.1. output check                     | Check the output for known problems                             | scripts/output/output\_check.R            |
| 2.2. disaggregation                   | Disaggregate land use pattern to 0.5° grid                      | scripts/output/extra/disaggregation.R     |
| 2.3. rds report                       | Create rds and mif report with magpie4 library                  | scripts/output/rds\_report.R              |
| 2.4. (others)                         | Further scripts if added to `cfg$output`                        | scripts/output/\*.R                       |

Several of these steps will generate terminal output. More information
in the tutorial [Regional output analysis](/tutorials/t08-regionaloutputanalysis).

# First ideas for troubleshooting

Here we list some troubles and where to find them:

| step     |                                                                  | possible issues:                                                             |
| :------- | :--------------------------------------------------------------- | :--------------------------------------------------------------------------- |
| pre1.    | job submission                                                   | General R issues (missing PATH variables), lacking permissions to write in the folders                                    |
|          | \- lock model folder -                                           | `.lock` file not deleted after termination of a run                          |
| pre2.    | configurate run and code check                                   | missing libraries, failed code check (after change in the code)              |
| pre3.    | input data                                                       | no internet connection, input data not available (check spelling), missing permissions to download from repositories            |
| pre4.    | npi/ndc calculation                                              |                                                                              |
| pre5.    | land conversion costs calibration                                                | general gams issues (compilation or solver failures, missing PATH variables) |
| pre6.    | gams code submission                                             |                                                                              |
|          | \- unlock model folder -                                         |                                                                              |
| gams1.   | code complilation                                                | general gams issues (compilation or solver failures, missing PATH variables) |
| gams2.   | code execution for each time step:                               |                                                                              |
| gams2.1. | solve food demand model                                          | Infeasibilties                                                               |
| gams2.2. | solve magpie model                                               | Infeasibilties                                                               |
| gams2.3. | iterate food demand and magpie model till convergence is reached |                                                                              |
| post1.   | Save run statistics                                              | No access to repository (not critical)                                       |
| post2.   | Execute configured output scripts                                |                                                                              |
| post2.1. | output check                                                     |                                                                              |
| post2.2. | disaggregation                                                   |                                                                              |
| post2.3. | rds report                                                       | missing libraries (specially gdx2, gdxrrw, magpie4)                           |
| post2.4. | (others)                                                         | missing R packages (e.g. ncdf4)                                               |

> **Exercise**: If your run fails, try to find out with the help of
> terminal output and `full.lst`, `full.log`, what went wrong.

# Cancel a model run

  - The model can be stopped with `Crtl` + `C`.
  - If you run it in `background mode` you have to kill the job over the
    Task Manager or process handler (linux: `top`).
  - Make sure that you delete the `.lock` file, if it was not deleted
    automatically to unlock the model after a termination of a run.

> **Exercise**: Stop the magpie run with `Crtl` + `C`.
