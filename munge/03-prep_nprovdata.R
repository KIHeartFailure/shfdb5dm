diavars <- names(ov)[str_detect(names(ov), "HDIA|DIA\\d|op\\d|EKOD")]
ov <- ov %>%
  rename(
    lopnr = LopNr
  ) %>%
  select(-INDATUMA, -slutrapporterad, -lk, -OP_ANT, -DIA_ANT, -MDC, -DRG, -KTYP, -BED_AKUT_TIDPUNKT, -UT_AKUT_TIDPUNKT, -VERKS_AKUT) %>%
  mutate(across(all_of(diavars), ~ str_replace_all(.x, "\\[BLANKAD\\]", NA_character_)))

ov <- prep_sosdata(ov, utdatum = FALSE, opvar = "op")
