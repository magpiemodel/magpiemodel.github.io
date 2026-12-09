---
layout: tutorial
title:  Update model settings
shortID: config
image: assets/images/generic/pic06.jpg
lastUpdated:   2026-12-08
model: MAgPIE
modelVersion: 4.14.2
author: 
  - am
  - dl
level: 2
requirements:
  - GAMS installed
  - local copy of the MAgPIE model 
lessonsContent:
  - Understand MAgPIE configuration
  - Update settings
  - Run the model with updated configuration.
exercises:
  - task: "By editing the corresponding setting in the default.cfg file, change the 
           title of the model run to describe the run you want to make (e.g. \"magpieWorkshopTutorial06\")."
    solution: "1. Find the title in setting the config file by searching for `cfg$title` (line 17).\n
               2. Substitute the current title (typically `default`) by a title describing the run you want to make, e.g. `cfg$title <- \"magpieWorkshopTutorial06\"`."
  - task: "By editing the corresponding setting in the default.cfg file, change the model time steps
           to the set \"quicktest\". Additionally, find out which years are include in this set (without running the model)."
    solution: "1. Find the corresponding setting the config file by searching for `cfg$gms$c_timesteps` (line 150).\n
               2. Change the current time steps set (typically `\"coup2100\"`) to `\"quicktest\"`, i.e. 
                  `gms$c_timesteps <- \"quicktest\"`.\n
               3. Open the file **core/sets.gms** and find the definition of the set by searching 
                  for `\"quicktest\"` (line 196). The set includes the years y1995, y2010, y2025."
  - task: "By editing the corresponding setting in the default.cfg file, change the model configuration such that 
           only the output script \"output_check\" is run."
    solution: "1. Find the corresponding setting the config file by searching for `cfg$output` (line 2470).\n
               2. Change the current output scripts (typically 
                  `c(\"output_check\", \"extra/disaggregation\", \"rds_report\")`) 
                  to only include `\"output_check\"`, i.e. 
                  `cfg$output <- c(\"output_check\")`.\n"
  - task: "Start a MAgPIE run using the updated model settingsfrom exercises 1-3."
    solution: 1. See tutorial [Starting a MAgPIE run](t05_startRun) on how to start a default MAgPIE 
                 run (i.e. a MAgPIE run using the settings as defined in **default.cfg**). 
               
published: true
---

## Introduction

In computing, configuration files (or config files) are files used to
configure the parameters and initial settings for some computer
programs. In the MAgPIE context, a config file applies desired settings
to the model, e.g. specifying which module realizations or technical
model parameters to use. This file is read by MAgPIE just before starting a
model run.

The MAgPIE config file is written in R code, and can be modified using
any available text editor. In this tutorial, we will discuss how the 
MAgPIE config file is structured and how its content can be edited to 
run MAgPIE with updated settings.

Editing the config file by hand may be practical in cases where a user
is making one run at a time but more often than not, users may have to
work with a combination of different settings for the model. 
Therefore, in most cases start scripts are used, that automatically 
update MAgPIE settings before starting a model run. You will learn how to
[write your own start script](t07_startScript) in the next tutorial.

## The MAgPIE config file

### Location

It is expected that the participants of the workshop have already set-up a
MAgPIE clone \[1\] from the latest MAgPIE version available on GitHub \[2\].
The main model folder should contain the folders and files shown in the
following list (note that depending on your settings for hidden files, 
folders and files starting with `.` might not be shown):

``` bash
.devcontainer/   .github/   core/      renv/      standalone/
.githooks/       config/    modules/   scripts/

.Rbuildignore    .lintr          CITATION.cff   Makefile             main.gms
.Rprofile        .renvignore     DESCRIPTION    README.md            output.R
.codeCheck       .zenodo.json    Dockerfile     data-changelog.csv   start.R
.gitattributes   CHANGELOG.md    LICENSE        literature.bib
.gitignore                                      logo.png
```

After the first model start, the folders `input` and `output` are added.

The MAgPIE config file is called **default.cfg** and located within the 
**config folder**. To open the MAgPIE config file follow the following
procedure:

1. Navigate to the folder where you have cloned MAgPIE.
2. Look for the folder named **config**.
3. Within this **config** folder, look for the file **default.cfg**.
4. Right click on **default.cfg** file and open it with a text editor
of your choice.

The first few lines of **default.cfg** file should look like the
following (with licence text on top):

``` r
##################
#### SETTINGS ####
##################

cfg <- list()

#### Main settings ####

# short description of the actual run
cfg$title <- "default"

# path to the submodel to be used relative to main model folder
cfg$model <- "main.gms"   # def = "main.gms"

#### input settings ####

# which input data sets should be used?
cfg$input <- c(regional    = "rev4.137_h12_magpie.tgz",
               cellular    = "rev4.137_h12_1b5c3817_cellularmagpie_c200_MRI-ESM2-0-ssp245_lpjml-8e6c5eb1.tgz",
               validation  = "rev4.137_h12_92e02314_validation.tgz",
               additional  = "additional_data_rev4.78.tgz",
               calibration = "calibration_H12_FAO_30Sep26.tgz")
```

### Content of the config file

The config file includes all MAgPIE settings which are not fixed within the model.
This includes 

- metadata settings (e.g. the title of the model run)
- technical settings (e.g. the maximum number of iterations if the precision goal is not met before)
- module settings (e.g. which SSP scenario should be used for population projections)
- output and model reporting settings (e.g. which output scripts should be run)

The config file is structured into Main settings (Input data, calibration, timesteps, gdx settings, ...), Module settings (Module realization, model parameters, scenario settings) and other settings (output scripts, postprocessing, runstatistics, ...)

These settings are collected as elements of a list called `cfg`.
The module settings (`cfg$gms$*`) make up the main part of the MAgPIE config file.
As MAgPIE is modular in structure, each module has its own section in the 
config file. Here, the module realization is chosen and additional module parameters
are set, as shown in the following figure for the *technological change (13_tc)* module.

![Example of a module section in the default.cfg file](../assets/images/tutorials/t06_moduleSectionConfigFile.png)

The following table gives a description of core components from the MAgPIE config file.
Additionally, settings are also explained within the config file, by comments preceeding
the respective setting.

| Config               | Description                                                                           |
| :------------------- | :------------------------------------------------------------------------------------ |
| cfg$title            | Model run title                                                                       |
| cfg$model            | Path to the submodel (relative to main model folder)                                  |
| cfg$input            | Input data source                                                                     |
| cfg$repositories     | Repositories containing input data                                                    |
| cfg$force\_download  | Should data be downloaded even if inputs didn’t change?                               |
| cfg$force\_replace   | Should existing output folder be replaced if a new run with the same name is started? |
| cfg$recalibrate_landconversion_cost | Should land conversion costs be recalibrated?                          |
| cfg$calib\_accuracy  | Accuracy for yield calibration                                                        |
| cfg$calib\_maxiter   | Max. iterations if precision goal is not met                                          |
| cfg$damping\_factor  | Factor determining new calibration factor’s influences on result                      |
| cfg$calib\_cropland  | Switch for cropland calibration                                                       |
| cfg$recalc\_npi\_ndc | Settings for NPI/NDC recalculation                                                    |
| cfg$policyregions    | National or Sub-national mapping                                                      |
| cfg$gms              | List of module settings                                                               |
| cfg$sequential       | Whether the runs should be run sequentially or in parallel                            |
| cfg$logoption        | Log information                                                                       |
| cfg$output           | Output scripts that should be used                                                    |
| cfg$results\_folder  | Results folder name                                                                   |
| cfg$files2export     | Files copied to output folder                                                         |
| cfg$runstatistics    | Folder run statistics location                                                        |
| cfg$model\_name      | Name of the overall model                                                             |
| cfg$developer\_mode  | Developer mode                                                                        |
| cfg$debug            | Debugging mode                                                                        |


## Updating MAgPIE settings

Starting the MAgPIE model using the default start script as done in
the [previous tutorial](t05_startRun) will run the model using
the settings defined in the **default.cfg** file.

As suggested by the file name, in general all settings in the config 
file are set to default values. Typically, the **default.cfg** file is
not directly edited, but settings are changed using a start script, which
will be explained in the [next tutorial](t07_startScript). 
However, one can also update the MAgPIE config file by hand to start a
specific MAgPIE run.

In this tutorial we will change three settings (the title, the time steps
that are used, and the outputs that are generated), before running the
model with the updated settings.

### Changing the title

Let us try to see what the default title of MAgPIE runs is. This can be
seen by looking for the following text in the default.cfg file (line 17):

``` r
cfg$title
```

As you can see, the model is titled *default* for obvious reasons. You can 
now easily change the title of the model run by exchanging "default" (line 17) 
by a title of your choice:

``` r
cfg$title <- "titleOfYourChoice"
```

Usually the **title** setting helps in creating the name of the
**results** folder inside the **output** folder of the model. You can
see this setting by searching for `cfg$results_folder` in default.cfg file
(line 2475):

``` r
cfg$results_folder <- "output/:title::date:"
```

This tells us that the results from a MAgPIE run are
stored within the **output** folder where another sub-folder is created
automatically for each run. The name of this *results folder* is a
combination of **model title** and the **current date**. Usually you can
use any character string for the results folder name but it is important
to remember that if a result folder by the same name already exists,
the model execution stops (if `cfg$force_replace <- FALSE`) or earlier 
model outputs are replaced (if `cfg$force_replace <- TRUE`).

> Exercise 1: By editing the corresponding setting in the default.cfg file, change the 
  title of the model run to describe the run you want to make (e.g. \"magpieWorkshopTutorial06\").
  

### Changing the time steps

MAgPIE, being a recursive dynamic model, can run with various levels of
time steps. These time steps are usually in five year time intervals but you can
also run MAgPIE with ten year time steps (or a combination thereof).


Current time step setting can be found by looking for the following text
in the default.cfg file (line 150):

``` r
cfg$gms$c_timesteps
```

The default set of time steps is called “*coup2100*” and refers to time steps 
y1995, y2000, y2005, y2010, y2015, y2020, y2025, y2030, y2035, y2040, y2045, 
y2050, y2055, y2060, y2070, y2080, y2090 and y2100.

The full set of possible **time step settings** can be found in the core sets
defined in the model code under **core/sets.gms** (lines 184--217).

Similar to how we updated the title, you can simply delete the default 
set “coup2100” from the line containing

``` r
cfg$gms$c_timesteps <- "coup2100"
```

and set it to any other time steps option defined in **core/sets.gms**, e.g.

``` r
cfg$gms$c_timesteps <- "quicktest"
```

> Exercise 2: By editing the corresponding setting in the default.cfg file,
change the model time steps to the set \"quicktest\".
  
> Question: If you start a MAgPIE run with `"quicktest"` as time steps 
setting, which years would be included?

### Changing the outputs generated

MAgPIE is also capable of generating some stylized outputs which can be
created automatically once the model run is finished. To see the current
output generation settings, look for the following text in the
default.cfg file (line 2470):

``` r
cfg$output
```

These outputs can be based on **single** run of the model or can
also be **comparative** in nature where the comparison is made between
two or more runs.

The default MAgPIE configuration runs the following scripts after a model
run is finished:

- **output\_check** (check a MAgPIE output gdx file for known problems)
- **extra/disaggregation** (interpolates land pools to a finer resolution) 
- **rds\_report** (to be used in appResults for visualization of results)

All available output R scripts can be found in the MAgPIE model folder 
under **scripts/output**.

While results of a MAgPIE run can be viewed interactively using the `shinyresults` library 
(see [Regional Output Analysis](t08_regionalOutputAnalysis)), sometimes it can be
helpful to also have an overview of validation plots available as pdf. Such a pdf can be
generated by running the output script **validation\_short**. As the creation of the 
validation pdf takes quite some time, generating a pdf file of about 1500 pages, 
it is no longer included in the default output scripts to be run. 

To change which output scripts should or should not be run, you can simply add or 
remove the corresponding script name to the setting, e.g.

``` r
cfg$output <- c("output_check", "rds_report", "extra/disaggregation", "validation_short")
```
> Exercise 3: By editing the corresponding setting in the default.cfg file, 
  change the model configuration such that only the output script \"output_check\"
  is run.

## Running the model with updated configuration

So far, we have successfully changed:

1. Title of MAgPIE runs
2. Time steps of simulation
3. Outputs desired

Now, lets try to run the model with this updated configuration.

To do so, open a terminal (Terminal in codespaces, cmd or PowerShell for Windows, shell for Linux, MacOS) 
in the main folder of your MAgPIE clone, and execute the following command:

``` r
Rscript start.R
```

You will now see a bunch of R scripts on your command prompt, based on
which the model can be run.

In order to start the run, select option 1 (***default***) to tell the
model that we want to make a default settings run (using the updated
default.cfg) and then option 1 again (***Direct execution***).

This will start the model run on your local machine (if you want to stop
the model run, use **crtl + c**).

> Exercise 4: Start a MAgPIE run using the updated model settings from
  exercises 1-3.
  
## Workshop Material
You can find the slides used in the workshop [here](../assets/pdf/UpdateModelSettings.pdf).

--------------------------------------------------------------

1.  **Cloning a repository**: <https://help.github.com/en/articles/cloning-a-repository>
2.  **MAgPIE repo**: <https://github.com/magpiemodel/magpie>
