lm <- inner_join(
  rsdata %>%
    select(lopnr, shf_indexdtm, casecontrol),
  lm %>% rename(lopnr = LopNr),
  by = "lopnr"
) %>%
  mutate(diff = as.numeric(EDATUM - shf_indexdtm)) %>%
  filter(diff >= -120 & diff <= 5)

rsdata <- create_medvar(
  atc = "^A10BK",
  medname = "sglt2i",
  cohortdata = rsdata,
  meddata = lm,
  id = c("lopnr", "shf_indexdtm", "casecontrol"),
  valsclass = "fac",
  indexdate = shf_indexdtm,
  metatime = "-120-5days"
)
rsdata <- create_medvar(
  atc = "^A10BJ",
  medname = "glp1a",
  cohortdata = rsdata,
  meddata = lm,
  id = c("lopnr", "shf_indexdtm", "casecontrol"),
  valsclass = "fac",
  indexdate = shf_indexdtm,
  metatime = "-120-5days"
)

rsdata <- rsdata %>%
  rename(
    sos_med_sglt2i = sos_lm_sglt2i,
    sos_med_glp1a = sos_lm_glp1a
  )
