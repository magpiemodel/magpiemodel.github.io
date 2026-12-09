---
layout: tutorial
title:  Git pull requests - feeding back
shortID: pr
image: assets/images/generic/pic11.jpg
lastUpdated: 2026-12-08
model: MAgPIE
modelVersion: 4.14.2
author: mc
level: 3
requirements:
  - Basic knowledge about _git_ and GitHub
  - A MAgPIE fork on GitHub
lessonsContent:
  - MAgPIE policy for updates of the main repository
  - Procedure to create a MAgPIE pull request
exercises:
  - task: "Produce figures depicting the current `magpiemodel:develop` branch's behaviour
           for these indicators: Land-use, emissions, food prices, Tau."
    solution: "1. Open a terminal in the main MAgPIE model folder\n
               2. Ensure that you are on the `develop` branch by running `git checkout develop`\n
               3. Run a default run with the start script (`Rscript start.R`)\n
               4. Within the main model directory, in an `R` session run `shinyresults::appResultsLocal()`\n
                  You may have to install this package on your local machine.\n
               5. Print these following plots to .pdfs:\n
                  - Resources/Land Cover/+/Cropland\n
                  - Resources/Land Cover/+/Pastures and Rangelands\n
                  - Emissions/CO2/Land\n
                  - Productivity/Landuse Intensity Indicator Tau\n
                  - Prices/Food Price Index"
  - task: "Ensure that your GAMS code compiles."
    solution: "1. Open a terminal and navigate to your main MAgPIE directory\n
               2. Ensure that you have checked out the correct branch\n
               3. Run `Rscript start.R` and select `compilation check` by typing in its number\n
               (this downloads the input data if needed and runs `gams main.gms action=c`)"
  - task: "Ensure that the documentation for MAgPIE is successful derived"
    solution: "1. Open an R session within your model's main directory\n
               2. Run `goxygen::goxygen()` (or run `make docs` in a terminal)"
categories: tutorial
published: true
---

# The "pull request" – feeding back to the main repository

MAgPIE lives through its community of developers and is based on the idea
that all research should be open, accessible and usable. While not enforced by
any contract or license, we ask all developers to feed their model developments
back to the main repository to make them more easily accessible to the whole
community. While doing so means additional effort by the developer in order
to fulfill the requirements for merging it into the main branch of the model
(explained further down below), it comes with many advantages:

* Developments get a **higher visibility** when put in the main repository compared
to keeping them in a personal or even private repository. This increases
the likelihood that the new research is taken up, further checked and finally
cited in upcoming work.

* Feeding your work back to the main repository will **encourage others** to do the
same which will grant access to cool new features one otherwise would not get.

* Feeding developments back ensures that others' future developments are **compatible**
with one's own work, and avoids the situation where one's own model becomes too difficult
to merge into the main model version.

* In publications you will be able to simply **refer to a main release** of the model
rather than needing to explain how your specific version relates to the main
line of the model.

Experience of the past years have shown us that:

1. New features in the model will be taken up by researchers and leading to new and exciting 
research and,
2. The researcher originally developing that feature will benefit from it through new 
collaborations and publications.


---

# How do pull requests (PR) work?

Whenever you update your fork from the main repository (e.g. `magpiemodel:develop`) you use the 
Git command `pull`. This attempts to merge the code from the main repository into your forked repository. A 
"pull request" operates similarly, except from the other direction. By notifying
the maintainers of the main repository that you have code that you would like to merge, you start
a dialogue wherein the code can be reviewed and tested before it is incorporated into the main repository. 
For MAgPIE, this process takes place over GitHub.com. After reviewing your code, the maintainers "pull" 
from your repository into the main repository.


---

# Steps to submitting a pull request

Below is a step-by-step guide to submitting a pull request, from committing to your own fork
to filling out the PR template itself. For the purposes of this tutorial, the PR includes a
new output script, `FSEC_environmentalPollutants.R`.

> Note: the example and the screenshots in this tutorial are from 2022. Some buttons
> on GitHub and the content of some files look different today, but the steps are the same.
> The PR template and the `CHANGELOG.md` format shown below are as in MAgPIE 4.14.2.

---

## On your local fork

### Complete and thoroughly test your code changes

When actively developing MAgPIE, you should refrain from making additions to the `master` branch.
In general one should either create branches off of your fork of `develop` branch for specific features, or 
change the fork's `develop` branch itself.

When developing the MAgPIE model, please following the coding etiquette available 
[here](https://rse.pik-potsdam.de/doc/magpie/4.14.2/).

This is the output script, currently on the `develop` branch of my local, forked repository 
(`mscrawford/magpiemodel:develop`), that will be included into the `magpiemodel:develop` branch:

```R
# |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
# |  authors, and contributors see CITATION.cff file. This file is part
# |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
# |  AGPL-3.0, you are granted additional permissions described in the
# |  MAgPIE License Exception, version 1.0 (see LICENSE file).
# |  Contact: magpie@pik-potsdam.de

# --------------------------------------------------------------
# description: Create FSEC environmental pollutants output dataset
# comparison script: FALSE
# ---------------------------------------------------------------

# Version 1.00 - Michael Crawford
# 1.00: first working version

library(lucode2)
library(magpie4)

message("Starting FSEC environmental pollutants output runscript")

############################# BASIC CONFIGURATION #######################################
if (!exists("source_include")) {

    title       <- NULL
    outputdir   <- NULL

    # Define arguments that can be read from command line
    readArgs("outputdir", "title")

}
#########################################################################################

message("Script started for output directory: ", outputdir)
load(file.path(outputdir, "config.Rdata"))
title <- cfg$title

message("Generating environmental pollutants output for the run: ", title)
gdx <- file.path(outputdir, "fulldata.gdx")

baseDir <- getwd()
pollutantsOutputDir <- file.path(baseDir, "output", "pollutants")
if (!dir.exists(pollutantsOutputDir)) {
    dir.create(pollutantsOutputDir)
}

out <- getReportGridPollutants(gdx = gdx, reportOutputDir = pollutantsOutputDir, magpieOutputDir = outputdir, scenario = title)
```

In particular, at this point you should **pull the most recent `magpiemodel:develop` branch 
into your repository**. This ensures that your changes are already embedded into the current 
`magpiemodel:develop` branch and will streamline the process of testing your innovations and 
later merging them.


--- 

### Modify the `CHANGELOG.md`

It's critically important that you **add your various changes to the `CHANGELOG.md`** in the base 
directory of your fork. This enables us to trace developments over time and, eventually, 
package them cleanly into release candidates. Below is a shortened example of the unreleased part
of the `CHANGELOG.md` on the MAgPIE develop branch:

```md
# Changelog

All notable changes to this project will be documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https:/semver.org/spec/v2.0.0.html).


## [Unreleased]

### changed
- **58_peatland** realization `v2` renamed to `ipcc2013`; IPCC Tier 1 emission factors in all climate zones (Tiemeyer et al. 2020 optional) and corrected Koeppen mapping.
- **inputdata** additional data updated to `additional_data_rev4.82.tgz` (peatland emission factors `f58_ipcc_wetland_ef3.cs3`)

### added
- **35_natveg** added interface `vm_natforest_conversion` (primary forest reduction plus secondary forest reduction net of its harvest), declared free
- **scripts/output/extra** `crop_rotations_validation.R` compares base-year croparea and fallow per cluster against the croparea initialisation data.

### removed
- **30_croparea** Removed the `simple_apr24` realization, the bioenergy tree (betr) target machinery including the `s30_betr_*` switches, and `i30_rotation_rules`.

### fixed
- ...
```

Note that the `CHANGELOG` separates all code changes into `changed`, `added`, `removed`, and `fixed`. If you made multiple
commits which included changes, additions, and removals, these must be broken down here. In practice, it is
better _git_ etiquette (i.e. nicer for the maintainers) to have smaller, discrete PRs that implement a singular feature or advancement, than larger PRs implementing many disconnected features simultaneously.


---

In particular I have added a single line, detailing the addition of the `FSEC_environmentalPollutants.R` 
output script.

![PR_1](../assets/images/tutorials/PR_1_CHANGELOG.png)


---

### Commit your changes to your local fork

With my added output script and corresponding update to the `CHANGELOG.md`, I need to commit my changes and push 
them to my own fork. I first _staged_ the changes (by running `git add CHANGELOG.md scripts/output/projects/FSEC_environmentalPollutants.R`
in the terminal; adding only the files you changed avoids committing unwanted files) and now _commit_ them:

![PR_2](../assets/images/tutorials/PR_2_commit.png)


---

### Push the new commit to your repository on GitHub

Unless you've heavily customized your fork, you will want to push this new commit to `origin:develop`, as below:

![PR_3](../assets/images/tutorials/PR_3_push.png)


---

## On your GitHub account

### Creating a new PR

From here we initiate the PR from `github.com`. Navigating to my own fork, we see my new commit is represented:

![PR_4](../assets/images/tutorials/PR_4_GitHub_recentCommit.png)

One can futher observe that my branch is `1 commit ahead of magpiemodel:develop`.


---

I now navigate to `Pull requests` in the top-left menu, clicking `New pull request`.

![PR_5](../assets/images/tutorials/PR_5_GitHub_createPullRequest.png)


---

Now is a key step wherein you should check a number of details before creating your new pull request.

![PR_6](../assets/images/tutorials/PR_6_GitHub_createPullRequest2.png)

1. Verify that you are merging **from** your correct, forked, branch **to** the correct branch of the `magpiemodel/magpie` 
repository (this should almost without exception be the `develop` branch).
2. Check that your changes are as expected, and fully represented. For example, if want to merge multiple commits, are 
they all there?
3. Can the two branches be automatically merged? If not, you need to pull the most recent `magpiemodel:develop` branch 
and merge these latest changes into your own branch.


> A tip: It is possible to pull from the `magpiemodel:develop` branch to your fork (likely `origin:develop`) through GitHub.com, and then you could pull from the origin to your local machine. Another potentially convenient method could be adding an `upstream` remote the your git repository on your local machine, as [here](https://gist.github.com/CristinaSolana/1885435).


---

### The PR template

The PR template is a space for you to describe the changes you've made to the MAgPIE model and provide information 
for MAgPIE's maintainers to review the code and assess the level of detail needed to safely integrate it into
the main repository. One should go through the template thoroughly and address each checkbox.

![PR_7](../assets/images/tutorials/PR_7_GitHub_PRTemplate.png)

---

#### A breakdown of the PR template

If a point does not apply to your PR, check the checkbox anyway and write "non-applicable" next to it.

1. **Label your pull request**. The amount of time invested into validating your code changes scales with the
risk in merging them. Choose one label from the [label list](https://github.com/magpiemodel/magpie/labels):
   - `low risk`: simple bugfixes (missing files, updated documentation, typos) or changes in start or output scripts.
   This is the right label for the output script in this tutorial.
   - `medium risk`: uncritical changes in the model core (e.g. moderate changes in non-default realizations).
   - `high risk`: critical changes in the model core or default settings (e.g. changing a model default or a core mechanic).
1. **Self-review your own code**. Perhaps the most important checkbox. Are you certain that your code does what you think it does? In particular:
   - No hard-coded numbers and cluster/country/region names. MAgPIE is able to run across flexible cluster, country, and
   region definitions. This flexibility stems from these definitions only entering the model through input parameters as the
   model is being started. Thus, hard-coding these definitions will lead to erroneous results.
   - The new code doesn't contain declared but unused parameters or variables.
   - The [`magpie4`](https://github.com/pik-piam/magpie4) R library, which is used to analyse the model outputs, is updated
   for any new model output and stays backwards compatible where necessary.
   - `scenario_config.csv` is updated if you changed `default.cfg`.
1. **Document your changes**. Add your changes to `CHANGELOG.md`, add in-code documentation comments where relevant,
describe changes of module interfaces in the module documentation, and run `goxygen::goxygen()` to check that the documentation works.
1. **Perform test runs**. What you need to run depends on the label:
   - `low risk`: a compilation check. Run `Rscript start.R` and select `compilation check`.
   This also downloads the input data if needed.
   - `medium risk`: a default run (`Rscript start.R`, select `default`). Check the logs for errors and warnings and fill in the performance section.
   - `high risk`: the test runs (`Rscript start.R`, select `test runs`). Check the logs, compare with a default run of the PR target branch,
   provide comparison plots of the major indicators (land-use, emissions, food prices, land-use intensity) and fill in the performance section.
1. **Reporting produces no errors and no new warnings**.
1. **Performance**. For medium and high risk changes, report the runtime of a default run with your changes. Ideally additions
to the code should not change the runtime. If they do, there must be good reasons for it.

After completing the PR template you need **two approving reviews, at least one of them from RSE**. Request reviewers from the MAgPIE maintenance team.

---

#### The review process

After recieving your PR request, both MAgPIE maintainers will independently review your changes and request 
clarifications or changes as appropriate. 

![PR_8](../assets/images/tutorials/PR_8_GitHub_PRTemplate_Reviewers.png)

The reviewers, one of whom must be from the Research and Software Engineering (RSE) department at PIK, use the above
checklist. After this interaction has been completed, they will accept the PR and it will be automatically merged 
into the `magpiemodel:develop` branch.
