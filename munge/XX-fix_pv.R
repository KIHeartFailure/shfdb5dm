# Stockholm ---------------------------------------------------------------

source(here::here("setup/setup.R"))
outpath <- paste0("./data/fst-data/", rawdatav, "/pv/")

stockholmkon <- read.fst(paste0(outpath, "stockholmkon.fst"))
stockholmovr1625 <- read.fst(paste0(outpath, "stockholmovr1625.fst"))
stockholmovr0315 <- read.fst(paste0(outpath, "stockholmovr0315.fst"))

stockholm <- bind_rows(stockholmkon, stockholmovr0315, stockholmovr1625)

# stockholms populationen (lb_lev_sthlm_pop_lopnr och SCB definition) består även av personer med ICD-10 HF 2000-2002
# (ska ej ingå då inte vet om pv eller ej) och ICD-10 HF i spec öppenvård/slutenvård (ska ej ingå). Behöver därför rensa och skapa pop utifrån de 3 filerna istället

stockholmpop <- stockholm %>%
  mutate_at(vars(dplyr::starts_with(c("DIAG"))), list(~ tidyr::replace_na(., ""))) %>%
  tidyr::unite(DIA_all, starts_with("DIAG", ignore.case = FALSE), sep = " ", remove = FALSE) %>%
  mutate(DIA_all = paste0(" ", stringr::str_squish(DIA_all)))
stockholmpop <- stockholmpop %>%
  mutate(hf = str_detect(DIA_all, " I11| I13| I25| I42| I43| I50| J81| K76| R57"))
stockholmpop <- stockholmpop %>%
  filter(hf)

write_fst(stockholmpop, paste0(outpath, "stockholm.fst"))

# i stockholm är det alla besökstyper och alla personalkategorier

# VGR ---------------------------------------------------------------------

vgrdiagnoser <- read.fst(paste0(outpath, "vgrdiagnoser.fst"))
vgrvardkontakter <- read.fst(paste0(outpath, "vgrvardkontakter.fst"))
vgr <- full_join(vgrdiagnoser, vgrvardkontakter, by = "VegaVardkontaktID")

write_fst(vgr, paste0(outpath, "vgr.fst"))
