# Link hospital visits ----------------------------------------------------

diavars <- names(sv)[str_detect(names(sv), "HDIA|DIA\\d|op\\d|EKOD")]
sv <- sv %>%
  select(-starts_with("opd"), -VTID, -INSATT, -UTSATT, -slutrapporterad, -lk, -OP_ANT, -DIA_ANT, -MDC, -DRG, -INDATUMA, -UTDATUMA) %>%
  rename(
    lopnr = LopNr
  ) %>%
  mutate(across(all_of(diavars), ~ str_replace_all(.x, "\\[BLANKAD\\]", NA_character_)))

sv <- prep_sosdata(sv, utdatum = FALSE, opvar = "op")

sv2 <- sv %>%
  mutate(
    ardtm = lubridate::ymd(paste0(AR, "-06-30")),
    INDATUM = coalesce(INDATUM, UTDATUM, ardtm),
    UTDATUM = coalesce(UTDATUM, INDATUM),
    UTDATUM = case_when(
      INDATUM > UTDATUM ~ INDATUM,
      TRUE ~ UTDATUM
    )
  ) %>%
  group_by(lopnr) %>%
  arrange(INDATUM, UTDATUM) %>%
  mutate(
    n = row_number(),
    link = case_when(
      INDATUM <= dplyr::lag(UTDATUM) ~ 1,
      UTDATUM >= lead(INDATUM) ~ 1
    )
  ) %>%
  ungroup() %>%
  arrange(lopnr, INDATUM, UTDATUM)

svlink <- sv2 %>%
  filter(!is.na(link)) %>%
  group_by(lopnr) %>%
  arrange(INDATUM, UTDATUM) %>%
  mutate(link2 = case_when(
    INDATUM > dplyr::lag(UTDATUM) ~ row_number(),
    row_number() == 1 ~ row_number()
  )) %>%
  ungroup() %>%
  arrange(lopnr, INDATUM, UTDATUM) %>%
  mutate(link2 = zoo::na.locf(link2))

svlink <- svlink %>%
  group_by(lopnr, link2) %>%
  summarize(
    DIA_all = paste0(" ", stringr::str_squish(str_c(DIA_all, collapse = " "))),
    OP_all = paste0(" ", stringr::str_squish(str_c(OP_all, collapse = " "))),
    ekod_all = paste0(" ", stringr::str_squish(str_c(ekod_all, collapse = " "))),
    HDIA = paste0(" ", stringr::str_squish(str_c(HDIA, collapse = " "))),
    INDATUM = min(INDATUM),
    UTDATUM = max(UTDATUM),
    PVARD = stringr::str_squish(str_c(PVARD, collapse = " ")),
    MVO = stringr::str_squish(str_c(MVO, collapse = " ")),
    .groups = "drop"
  ) %>%
  ungroup()

svlink <- bind_rows(
  sv2 %>% filter(is.na(link)) %>% mutate(sos_hosplinked = 0),
  svlink %>% mutate(sos_hosplinked = 1)
) %>%
  select(-link, -link2, -n, -sosdtm) %>%
  mutate(AR = year(UTDATUM))
