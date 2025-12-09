# Further selection -------------------------------------------------------

flow[1, 3:4] <- rsdata %>%
  filter(casecontrol != "Case SwedeHF") %>%
  count(casecontrol) %>%
  pivot_wider(names_from = casecontrol, values_from = n)

rsdata <- rsdata %>%
  filter(shf_indexdtm >= ymd("2000-01-01"))

flow <- bind_rows(flow, tibble(Criteria = "Exclude posts with index date < 2000-01-01", rsdata %>% count(casecontrol) %>% pivot_wider(names_from = casecontrol, values_from = n)))

rsdata <- rsdata %>%
  filter(shf_indexdtm <= global_endcohort)

flow <- bind_rows(flow, tibble(Criteria = paste0("Exclude posts with index date > ", global_endcohort), rsdata %>% count(casecontrol) %>% pivot_wider(names_from = casecontrol, values_from = n)))

rsdata <- rsdata %>%
  filter(shf_age >= 18 & !is.na(shf_age))

flow <- bind_rows(flow, tibble(Criteria = "Exclude posts < 18 years", rsdata %>% count(casecontrol) %>% pivot_wider(names_from = casecontrol, values_from = n)))

rsdata <- anti_join(rsdata,
  grund %>% filter(AterPnr == 1 | FelSenPnr == 1) %>% select(LopNr),
  by = c("lopnr" = "LopNr")
)

flow <- bind_rows(flow, tibble(Criteria = "Exclude posts with reused or incorrect PINs", rsdata %>% count(casecontrol) %>% pivot_wider(names_from = casecontrol, values_from = n)))

rsdata <- rsdata %>%
  filter(censdtm >= shf_indexdtm) # finns XXX poster som har sos hf diagnos, migrationsdatum, dör innan de blir controller/case. delete.

flow <- bind_rows(flow, tibble(Criteria = "Exclude posts end of follow-up < index", rsdata %>% count(casecontrol) %>% pivot_wider(names_from = casecontrol, values_from = n)))

# Remove controls without cases -------------------------------------------

rsdata <- left_join(
  rsdata %>% select(lopnrcase) %>% distinct(lopnrcase),
  rsdata,
  by = "lopnrcase"
)

# no removal - done earlier
# flow <- bind_rows(flow, tibble(Criteria = "Exclude controls without cases", rsdata %>% count(casecontrol) %>% pivot_wider(names_from = casecontrol, values_from = n)))

# n controls for cases

nkontroller <- rsdata %>%
  filter(casecontrol %in% c("Control SwedeHF")) %>%
  select(lopnrcase, casecontrol, shf_indexdtm) %>%
  group_by(lopnrcase, casecontrol, shf_indexdtm) %>%
  mutate(
    ncontrols = n(),
    tmppop = str_replace(casecontrol, "Control ", "")
  ) %>%
  slice(1) %>%
  ungroup() %>%
  select(-casecontrol)

rsdata <- left_join(
  rsdata %>%
    mutate(tmppop = str_replace(casecontrol, "Control |Case ", "")),
  nkontroller,
  by = c("lopnr" = "lopnrcase", "shf_indexdtm", "tmppop")
) %>%
  mutate(
    ncontrols = replace_na(ncontrols, 0)
  )

ncontrols <- full_join(
  rsdata %>%
    filter(casecontrol %in% c("Case SwedeHF")) %>%
    group_by(casecontrol) %>%
    count(ncontrols) %>%
    ungroup(),
  rsdata %>%
    filter(casecontrol %in% c("Case SwedeHF")) %>%
    group_by(lopnr, casecontrol) %>%
    arrange(desc(ncontrols)) %>%
    slice(1) %>%
    ungroup() %>%
    group_by(casecontrol) %>%
    count(ncontrols) %>%
    ungroup(),
  by = c("ncontrols", "casecontrol")
) %>%
  mutate(
    n.y = replace_na(n.y, 0)
  )

names(ncontrols) <- c("Population", "No controls", "Posts", "Unique patients")
