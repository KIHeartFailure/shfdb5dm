# clean workspace
rm(list = ls())
gc()

source(here::here("setup/libs.R"))

source(here("setup/globals.R"))

# project specific functions
source(here("setup/ynfac.R"))
# source(here("setup/readsaswritefst.R"))
source(here("setup/readsaswriteparquet.R"))
source(here("setup/readfstmy.R"))
