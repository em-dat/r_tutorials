#! /usr/bin/env Rscript
renv::activate()
renv::restore()
library(ezknitr)
unlink("preview", recursive = TRUE)
ezknit(file = "r_tutorial_1_basic_operations_and_plotting.Rmd", out_dir = "preview", keep_html=FALSE)
ezknit(file = "r_tutorial_2_making_maps.Rmd", out_dir = "preview", keep_html=FALSE)