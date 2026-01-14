source(here::here("setup/setup.R"))

# Import data from RS -----------------------------------------------------

path <- paste0("./data/raw-data/scb/", rawdatav, "/rs/")
outpath <- paste0("./data/parquet-data/", rawdatav, "/rs/")

rsold <- readsaswriteparquet(path = path, filename = "lb_lev_rs_bas_ej_migrerade", parquetname = paste0(outpath, "rsold.parquet"))

enheteroldrs <- read.xlsx(paste0(path, "RiksSvikt_center.xlsx"))
enheteroldrs <- clean_data(enheteroldrs)
write_parquet(enheteroldrs, paste0(outpath, "enheterrsold.parquet"))

rsnew <- readsaswriteparquet(path = path, filename = "lb_lev_rsv_export", parquetname = paste0(outpath, "rsnew.parquet"))

enheternewrs <- read_sasdata(path = path, filename = "rsv_formats")
enheternewrs <- enheternewrs %>% filter(FMTNAME == "RSV_ORG_UNIT_NAME")
write_parquet(enheternewrs, paste0(outpath, "enheterrsnew.parquet"))

# Import data from SCB ----------------------------------------------------

source(here::here("setup/setup.R"))

path <- paste0("./data/raw-data/scb/", rawdatav, "/scb/")
outpath <- paste0("./data/parquet-data/", rawdatav, "/scb/")

geodata <- readsaswriteparquet(path = path, filename = "lb_lev_geodata_individ", years = 1999:2024, parquetname = paste0(outpath, "geodata.parquet"))
lisa <- readsaswriteparquet(path = path, filename = "lb_lev_lisa", years = 1999:2024, parquetname = paste0(outpath, "lisa.parquet"))
# lisa <- read_parquet(paste0("./data/parquet-data/", rawdatav, "/scb/lisa.parquet"))
# fix duplicates
lisa <- lisa %>%
  group_by(LopNr, year) %>%
  arrange(Lan, Civil, FamTypF, Sun2000niva_old, Sun2000niva_Old, Sun2020Niva_Old, DispInk04, DispInk) %>%
  slice(1) %>%
  ungroup()
write_parquet(lisa, paste0(outpath, "lisa.parquet"))

grund <- readsaswriteparquet(path = path, filename = "lb_lev_grunduppgifter", parquetname = paste0(outpath, "grund.parquet"))
inrikesflyttar <- readsaswriteparquet(path = path, filename = "lb_lev_inrikesflyttar", parquetname = paste0(outpath, "inrikesflyttar.parquet"))
migrationer <- readsaswriteparquet(path = path, filename = "lb_lev_migrationer", parquetname = paste0(outpath, "migrationer.parquet"))
population <- readsaswriteparquet(path = path, filename = "lb_lev_population", parquetname = paste0(outpath, "population.parquet"))
saknarkontroller <- readsaswriteparquet(path = path, filename = "lb_lev_saknarkontroller", parquetname = paste0(outpath, "saknarkontroller.parquet"))
fallkontroller <- readsaswriteparquet(path = path, filename = "lb_lev_fall_kontroller", parquetname = paste0(outpath, "fallkontroller.parquet"))

# Import data from PV -----------------------------------------------------

source(here::here("setup/setup.R"))

path <- paste0("./data/raw-data/scb/", rawdatav, "/pv/")
outpath <- paste0("./data/parquet-data/", rawdatav, "/pv/")

kalmar <- readsaswriteparquet(path = path, filename = "lb_lev_region_kalmar", parquetname = paste0(outpath, "kalmar.parquet"))
uppsala <- readsaswriteparquet(path = path, filename = "lb_lev_region_uppsala", parquetname = paste0(outpath, "uppsala.parquet"))
stockholmkon <- readsaswriteparquet(path = path, filename = "lb_lev_sthlm_kon_ny", parquetname = paste0(outpath, "stockholmkon.parquet"))
stockholmovr1625 <- readsaswriteparquet(path = path, filename = "lb_lev_sthlm_ovr_2016_2025", parquetname = paste0(outpath, "stockholmovr1625.parquet"))
stockholmovr0315 <- readsaswriteparquet(path = path, filename = "lb_lev_sthlm_ovr_2003_2015", parquetname = paste0(outpath, "stockholmovr0315.parquet"))
vgrdiagnoser <- readsaswriteparquet(path = path, filename = "lb_lev_vega_diagnoser", parquetname = paste0(outpath, "vgrdiagnoser.parquet"))
vgrvardkontakter <- readsaswriteparquet(path = path, filename = "lb_lev_vega_vardkontakter", parquetname = paste0(outpath, "vgrvardkontakter.parquet"))

# Import data from SOS ----------------------------------------------------

source(here::here("setup/setup.R"))

path <- paste0("./data/raw-data/sos/", rawdatav, "/sos/")
outpath <- paste0("./data/parquet-data/", rawdatav, "/sos/")

dors <- readsaswriteparquet(path = path, filename = "ut_r_dors_72090_2024", parquetname = paste0(outpath, "dors.parquet"))
dorsavi <- readsaswriteparquet(path = path, filename = "ut_r_dors_avi_72090_2024", parquetname = paste0(outpath, "dorsavi.parquet"))

# koll <- full_join(dors %>% mutate(indors = 1), dorsavi %>% mutate(indorsavi = 1), by = "LopNr")
# koll2 <- koll %>% filter(is.na(indors)) %>% select(-contains("MORSAK"), -contains("RO"), -contains(".x"))
# only 2025 deaths in avi, use only dors

source(here::here("setup/setup.R"))

path <- paste0("./data/raw-data/sos/", rawdatav, "/sos/")
outpath <- paste0("./data/parquet-data/", rawdatav, "/sos/")

sv <- readsaswriteparquet(path = path, filename = "ut_r_par_sv_72090_2024", parquetname = paste0(outpath, "sv.parquet"))
ov <- readsaswriteparquet(path = path, filename = "ut_r_par_ov_72090_2024", parquetname = paste0(outpath, "ov.parquet"))

lm1 <- readsaswriteparquet(path = path, filename = "ut_r_lmed_72090_2024_1", parquetname = paste0(outpath, "lm1.parquet"))
lm2 <- readsaswriteparquet(path = path, filename = "ut_r_lmed_72090_2024_2", parquetname = paste0(outpath, "lm2.parquet"))
lm3 <- readsaswriteparquet(path = path, filename = "ut_r_lmed_72090_2024_3", parquetname = paste0(outpath, "lm3.parquet"))
lm4 <- readsaswriteparquet(path = path, filename = "ut_r_lmed_72090_2024_4", parquetname = paste0(outpath, "lm4.parquet"))
lm5 <- readsaswriteparquet(path = path, filename = "ut_r_lmed_72090_2024_5", parquetname = paste0(outpath, "lm5.parquet"))
lm6 <- readsaswriteparquet(path = path, filename = "ut_r_lmed_72090_2024_6", parquetname = paste0(outpath, "lm6.parquet"))
lm7 <- readsaswriteparquet(path = path, filename = "ut_r_lmed_72090_2024_7", parquetname = paste0(outpath, "lm7.parquet"))
lm8 <- readsaswriteparquet(path = path, filename = "ut_r_lmed_72090_2024_8", parquetname = paste0(outpath, "lm8.parquet"))
lm9 <- readsaswriteparquet(path = path, filename = "ut_r_lmed_72090_2024_9", parquetname = paste0(outpath, "lm9.parquet"))
lm10 <- readsaswriteparquet(path = path, filename = "ut_r_lmed_72090_2024_10", parquetname = paste0(outpath, "lm10.parquet"))
