readsaswriteparquet <- function(path, filename, years, checkdups = FALSE, id, clean = TRUE,
                                removeformats = TRUE, removelabels = TRUE, parquetname) {
  if (checkdups & missing(id)) {
    stop("Need id if should check for duplicates.")
  }
  if (missing(years)) {
    outdata <- haven::read_sas(paste0(path, filename, ".sas7bdat"))
    if (checkdups) {
      dups <- anyDuplicated(outdata %>% pull(!!sym(id)))
    }
  } else {
    for (y in years) {
      print(y)
      tmp <- haven::read_sas(paste0(
        path, filename, "_",
        y, ".sas7bdat"
      ))
      tmp$year <- y
      if (y == min(years)) {
        outdata <- tmp
      } else {
        outdata <- bind_rows(outdata, tmp)
      }
    }
    if (checkdups) {
      dups <- anyDuplicated((outdata %>% pull(
        !!sym(id),
        "year"
      )))
    }
  }
  if (checkdups) {
    if (dups > 0) {
      cat("Duplicates, please check")
    } else {
      cat("No duplicates")
    }
    if (any(is.na(outdata %>% pull(!!sym(id))))) {
      cat("Missing id, please check")
    } else {
      cat("No missing id")
    }
  }
  if (removeformats) {
    outdata <- haven::zap_formats(outdata)
  }
  if (removelabels) {
    outdata <- haven::zap_label(outdata)
  }
  if (clean) {
    outdata <- clean_data(outdata)
  }
  write_parquet(outdata, parquetname)
  return(outdata)
}
