# Prepare sos files -------------------------------------------------------

# dors
source(here::here("setup/setup.R"))
dors <- read_parquet(paste0("./data/parquet-data/", rawdatav, "/sos/dors.parquet"))
source("./munge/01-prep_deathdata.R")
write_parquet(dors, paste0("./data/clean-data/", rawdatav, "/prepdors.parquet"))

# sv
source(here::here("setup/setup.R"))
sv <- read_parquet(paste0("./data/parquet-data/", rawdatav, "/sos/sv.parquet"))
source("./munge/02-prep_nprsvdata.R")
write_parquet(svlink, paste0("./data/clean-data/", rawdatav, "/prepsvlink.parquet"))

# ov
source(here::here("setup/setup.R"))
ov <- read_parquet(paste0("./data/parquet-data/", rawdatav, "/sos/ov.parquet"))
source("./munge/03-prep_nprovdata.R")
write_parquet(ov, paste0("./data/clean-data/", rawdatav, "/prepov.parquet"))

# all
source(here::here("setup/setup.R"))
svlink <- read_parquet(paste0("./data/clean-data/", rawdatav, "/prepsvlink.parquet"))
ov <- read_parquet(paste0("./data/clean-data/", rawdatav, "/prepov.parquet"))
dors <- read_parquet(paste0("./data/clean-data/", rawdatav, "/prepdors.parquet"))
source("./munge/04-prep_nprdata.R")
write_parquet(patreg, paste0("./data/clean-data/", rawdatav, "/patreg.parquet"))
write_parquet(hfpop, paste0("./data/clean-data/", rawdatav, "/hfpop.parquet"))

# Prepare SwedeHF ---------------------------------------------------------

source(here::here("setup/setup.R"))

files_need <- c("rsold", "rsnew", "enheterrsold", "enheterrsnew")

list2env(
  lapply(
    setNames(
      paste0(paste0("./data/parquet-data/", rawdatav, "/rs/"), files_need, ".parquet"),
      make.names(files_need)
    ),
    read_parquet
  ),
  envir = .GlobalEnv
)

targetdose <- read.xlsx("./data/Copia di targetdoses Fede 10.09.2025_RL_0810.xlsx")

source("./munge/05-clean_missing_swedehf.R")
source("./munge/06-center_swedehf.R")
source("./munge/07-merge_swedehf.R")
source("./munge/08-clean_outliers_swedehf.R")

write_parquet(flow, paste0("./data/clean-data/", rawdatav, "/flow_rs.parquet"))
write_parquet(rsdata, paste0("./data/clean-data/", rawdatav, "/rsdata_rs.parquet"))
write_parquet(targetdose, paste0("./data/clean-data/", rawdatav, "/targetdose.parquet"))

# Prepare SCB -------------------------------------------------------------

source(here::here("setup/setup.R"))

files_need <- c("fallkontroller", "geodata", "grund", "lisa", "migrationer", "population", "saknarkontroller")

list2env(
  lapply(
    setNames(
      paste0(paste0("./data/parquet-data/", rawdatav, "/scb/"), files_need, ".parquet"),
      make.names(files_need)
    ),
    read_parquet
  ),
  envir = .GlobalEnv
)


dors <- read_parquet(paste0("./data/clean-data/", rawdatav, "/prepdors.parquet"))
rsdata <- read_parquet(paste0("./data/clean-data/", rawdatav, "/rsdata_rs.parquet"))
hfpop <- read_parquet(paste0("./data/clean-data/", rawdatav, "/hfpop.parquet"))
flow <- read_parquet(paste0("./data/clean-data/", rawdatav, "/flow_rs.parquet"))

source("./munge/09-controlscases_scb.R")
source("./munge/10-endtime.R")
source("./munge/11-selection-1.R")
# source("./munge/12-countryofbirth_child_scb.R") not recieved from SCB
source("./munge/13-lisa_scb.R")

write_parquet(flow, paste0("./data/clean-data/", rawdatav, "/flow_rs_scb.parquet"))
write_parquet(rsdata, paste0("./data/clean-data/", rawdatav, "/rsdata_rs_scb.parquet"))
write_parquet(ncontrols, paste0("./data/clean-data/", rawdatav, "/ncontrols.parquet"))

# Add on comorbs and outcomes ---------------------------------------------

source(here::here("setup/setup.R"))

rsdata <- read_parquet(paste0("./data/clean-data/", rawdatav, "/rsdata_rs_scb.parquet"))
hfpop <- read_parquet(paste0("./data/clean-data/", rawdatav, "/hfpop.parquet"))
patreg <- read_parquet(paste0("./data/clean-data/", rawdatav, "/patreg.parquet"))

source("./munge/14-outcom_sos.R")
source("./munge/15-charlsoncomorbindex_sos.R")
source("./munge/16-death_sos.R")

write_parquet(rsdata, paste0("./data/clean-data/", rawdatav, "/rsdata_rs_scb_sos.parquet"))
write_parquet(outcommeta, paste0("./data/clean-data/", rawdatav, "/outcommeta.parquet"))
write_parquet(ccimeta, paste0("./data/clean-data/", rawdatav, "/ccimeta.parquet"))
write_parquet(deathmeta, paste0("./data/clean-data/", rawdatav, "/deathmeta.parquet"))

# Final touches -----------------------------------------------------------
source(here::here("setup/setup.R"))

rsdata <- read_parquet(paste0("./data/clean-data/", rawdatav, "/rsdata_rs_scb_sos.parquet"))
patreg <- read_parquet(paste0("./data/clean-data/", rawdatav, "/patreg.parquet"))
flow <- read_parquet(paste0("./data/clean-data/", rawdatav, "/flow_rs_scb.parquet"))

source("./munge/17-recat.R")
source("./munge/18-niceties.R")
source("./munge/19-selection-2.R")
source("./munge/20-create-hfh_sos.R")
source("./munge/21-save.R")

write_parquet(rsdata, paste0("./data/clean-data/", rawdatav, "/rsdata.parquet"))
