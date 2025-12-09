# Prepare controls --------------------------------------------------------

names(fallkontroller) <- str_to_lower(names(fallkontroller))
names(saknarkontroller) <- str_to_lower(names(saknarkontroller))

control <- bind_rows(
  fallkontroller,
  saknarkontroller %>% rename(lopnr_fall = lopnr)
) %>%
  mutate(indexdtm = ymd(indexdatum)) %>%
  select(lopnr_fall, lopnr_kontroll, indexdtm)

# fix since mistake scb shf_indexdtm = DTMIN for rsold
rsdatatmp <- rsdata %>%
  select(lopnr, indexdtmcontrolstmp, shf_indexdtm, shf_age, shf_sex) %>%
  distinct(lopnr, indexdtmcontrolstmp, .keep_all = T)

control <- inner_join(control, rsdatatmp, by = c("lopnr_fall" = "lopnr", "indexdtm" = "indexdtmcontrolstmp")) %>%
  select(-indexdtm)

# n = 128 are missing controls due to above mistake (there are 2 separate registrations that are made into one)
# koll <- full_join(rsdata %>% select(lopnr, shf_indexdtm) %>% mutate(koll1 = 1),
#                  control %>% mutate(koll2 = 1), by = c("lopnr" = "lopnr_fall", "shf_indexdtm"))
# koll %>% count(koll1, koll2)

rsdata <- bind_rows(
  rsdata %>% mutate(casecontrol = 1),
  control %>%
    filter(!is.na(lopnr_kontroll)) %>%
    rename(lopnr = lopnr_kontroll) %>%
    mutate(casecontrol = 3)
) %>%
  select(-indexdtmcontrolstmp)

# Prepare NPR cases -------------------------------------------------------

# Check and fix SOS HF pop ----------------------------------------------------

names(population) <- str_to_lower(names(population))

# for the "standard" HF pop only HDIA

hfpopcase <- hfpop %>%
  mutate(
    shf_indexdtm = coalesce(UTDATUM, INDATUM),
    hf = str_detect(HDIA, global_hficd)
  ) %>%
  filter(hf) %>%
  group_by(lopnr) %>%
  arrange(shf_indexdtm) %>%
  slice(1) %>%
  ungroup() %>%
  filter(shf_indexdtm >= ymd("2000-01-01") & shf_indexdtm <= global_endcohort) %>%
  select(lopnr, shf_indexdtm)

# Add sex and age ---------------------------------------------------------

hfpopcase <- left_join(hfpopcase, grund %>% select(LopNr, Fodelsemanad, Kon), by = c("lopnr" = "LopNr")) %>%
  mutate(
    shf_age = floor(as.numeric(shf_indexdtm - ymd(paste0(Fodelsemanad, "15"))) / 365.25),
    shf_sex = if_else(Kon == 1, "Male", "Female")
  )

rsdata <- bind_rows(
  rsdata,
  hfpopcase %>%
    mutate(casecontrol = 2)
) %>%
  mutate(
    lopnrcase = coalesce(lopnr_fall, lopnr),
    casecontrol = factor(casecontrol,
      levels = 1:3,
      labels = c("Case SwedeHF", "Case NPR", "Control SwedeHF")
    ),
    shf_indexyear = year(shf_indexdtm)
  )
