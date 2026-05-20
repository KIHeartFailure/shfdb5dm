patregrsdata <- left_join(
  rsdata %>%
    filter(casecontrol == "Case SwedeHF") %>%
    select(lopnr) %>%
    distinct(lopnr),
  patreg,
  by = "lopnr"
)

write_parquet(patregrsdata, paste0("./data/clean-data/", rawdatav, "/patregrsdata.parquet"))

# fix targetdoses
targetdose <- read_parquet(paste0("./data/clean-data/", rawdatav, "/targetdose.parquet"))

koll_bbl <- rsdata %>%
  count(shf_bblsub) %>%
  mutate(med = "bbl") %>%
  rename(sub = shf_bblsub) %>%
  filter(!is.na(sub))
koll_acei <- rsdata %>%
  count(shf_aceisub) %>%
  mutate(med = "acei") %>%
  rename(sub = shf_aceisub) %>%
  filter(!is.na(sub))
koll_arb <- rsdata %>%
  count(shf_arbsub) %>%
  mutate(med = "arb") %>%
  rename(sub = shf_arbsub) %>%
  filter(!is.na(sub))
koll_arni <- rsdata %>%
  count(shf_arnidose) %>%
  mutate(med = "arni") %>%
  filter(!is.na(shf_arnidose))
koll_mra <- rsdata %>%
  count(shf_mrasub) %>%
  mutate(med = "mra") %>%
  rename(sub = shf_mrasub) %>%
  filter(!is.na(sub))

tg_all <- bind_rows(koll_bbl, koll_mra, koll_acei, koll_arb, koll_arni) %>% select(med, sub, shf_arnidose)

targetdose <- targetdose %>%
  mutate(
    shf_arnidose = if_else(med == "arni", sub, NA_character_),
    sub = if_else(med == "arni", NA_character_, sub)
  )

targetdose <- left_join(tg_all,
  targetdose %>% select(-ATC.code, -not.HF.recommended),
  by = c("med", "sub", "shf_arnidose")
)

targetdose <- bind_rows(
  targetdose %>% filter(med != "arni") %>%
    select(-shf_arnidose),
  targetdose %>% filter(med == "arni") %>%
    group_by(med, targetdose) %>%
    summarise(sub = paste0(shf_arnidose, collapse = ", "), .groups = "drop")
) %>%
  mutate(
    med = case_when(
      med == "bbl" ~ "Beta-blocker",
      med == "mra" ~ "MRA",
      med == "acei" ~ "ACEi",
      med == "arb" ~ "ARB",
      med == "arni" ~ "ARNi"
    )
  )

# For webb only

outcommeta <- read_parquet(paste0("./data/clean-data/", rawdatav, "/outcommeta.parquet"))
ccimeta <- read_parquet(paste0("./data/clean-data/", rawdatav, "/ccimeta.parquet"))
deathmeta <- read_parquet(paste0("./data/clean-data/", rawdatav, "/deathmeta.parquet"))
metalm <- read_parquet(paste0("./data/clean-data/", rawdatav, "/metalm.parquet"))
ncontrols <- read_parquet(paste0("./data/clean-data/", rawdatav, "/ncontrols.parquet"))

save(
  file = "./data/rsdata_for_webb.RData",
  list = c("rsdatafull", "flow", "ncontrols", "outcommeta", "ccimeta", "deathmeta", "metalm", "targetdose")
)

# Version number

version <- "503"

assign(paste0("rsdata", version), rsdata)
assign(paste0("rsdatafull", version), rsdatafull)

# alla hfh

assign(paste0("hfh", version), hfh)
assign(paste0("hfhfull", version), hfhfull)

dir.create(paste0("./data/v", version))

# For webb/stat report

save(
  file = paste0("./data/v", version, "/meta_statreport.RData"),
  list = c("flow", "ncontrols", "outcommeta", "ccimeta", "deathmeta", "targetdose")
)

# parquet

write_parquet(rsdata, paste0("./data/v", version, "/rsdata", version, ".parquet"))
write_parquet(rsdatafull, paste0("./data/v", version, "/rsdatafull", version, ".parquet"))

# RData

save(
  file = paste0("./data/v", version, "/rsdata", version, ".RData"),
  list = c(paste0("rsdata", version))
)
save(
  file = paste0("./data/v", version, "/rsdatafull", version, ".RData"),
  list = c(paste0("rsdatafull", version))
)

save(
  file = paste0("./data/v", version, "/hfh", version, ".RData"),
  list = c(paste0("hfh", version))
)
save(
  file = paste0("./data/v", version, "/hfhfull", version, ".RData"),
  list = c(paste0("hfhfull", version))
)

# Txt

write.table(rsdata,
  file = paste0("./data/v", version, "/rsdata", version, ".txt"),
  quote = FALSE, sep = "\t", row.names = FALSE, na = ""
)

# Stata 14

write_dta(rsdata,
  path = paste0("./data/v", version, "/rsdata", version, ".dta"),
  version = 14
)
write_dta(hfh,
  path = paste0("./data/v", version, "/hfh", version, ".dta"),
  version = 14
)
