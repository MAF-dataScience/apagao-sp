# APAGAO SP - Dados meteorológicos do INMET para a capital (estações automáticas
# A701 São Paulo - Mirante de Santana e A771 São Paulo - Interlagos).
# Criado em 14/12/2026. Ver bases/FICHA_INMET.md e LOG.md.
#
# Fonte: INMET, "Dados Históricos Anuais" (https://portal.inmet.gov.br/dadoshistoricos),
# um zip por ano com todas as estações automáticas do Brasil (~80-120 MB cada).
# Baixa os zips para uma pasta temporária, extrai só as duas estações de SP para
# raw/inmet/ e agrega por dia LOCAL (as horas do INMET vêm em UTC).
#
# Nota de ambiente (14/12/2026): curl do Git Bash teve a conexão derrubada pelo
# portal do INMET; Invoke-WebRequest do PowerShell (User-Agent de navegador) funcionou.
# Se download.file() falhar, baixar os zips pelo PowerShell para `zdir` e rodar de novo.
# Conferir o tamanho de cada zip: o de 2023 veio truncado na primeira tentativa.

suppressMessages({library(tidyverse); library(here)})

anos <- 2006:as.integer(format(Sys.Date(), "%Y"))
zdir <- Sys.getenv("INMET_ZIP_DIR", file.path(tempdir(), "inmet_zip"))  # 14/12/2026: usado D:/temp_inmet_zip (C: com pouco espaço)
dir.create(zdir, showWarnings = FALSE)
for (y in anos) {
  z <- file.path(zdir, paste0(y, ".zip"))
  if (!file.exists(z)) try(download.file(sprintf("https://portal.inmet.gov.br/uploads/dadoshistoricos/%d.zip", y), z,
                                         mode = "wb", headers = c("User-Agent" = "Mozilla/5.0")))
}
out <- here("raw", "inmet")
dir.create(out, showWarnings = FALSE, recursive = TRUE)
num <- function(x) { x <- as.numeric(gsub(",", ".", x)); x[x <= -9999 | x == -9999] <- NA; x }
res <- list()
for (z in list.files(zdir, "\\.zip$", full.names = TRUE)) {
  l <- unzip(z, list = TRUE)$Name
  alvo <- l[grepl("_A701_|_A771_", l)]
  cat(basename(z), ":", basename(alvo), "\n")
  unzip(z, files = alvo, exdir = out, junkpaths = TRUE)
  for (f in file.path(out, basename(alvo))) {
    x <- read_delim(f, delim = ";", skip = 8, locale = locale(encoding = "latin1"), col_types = cols(.default = "c"), show_col_types = FALSE)
    nm <- names(x)
    pick <- function(p) nm[grepl(p, nm, ignore.case = TRUE)][1]
    dcol <- nm[1]; hcol <- nm[2]
    df <- tibble(data = x[[dcol]], hora = x[[hcol]],
      prec = num(x[[pick("PRECIPITA")]]), raj = num(x[[pick("RAJADA")]]), vel = num(x[[pick("VELOCIDADE HOR")]]))
    df <- df |> mutate(data = as.Date(gsub("/", "-", data)), h = as.integer(substr(gsub("[^0-9]", "", hora), 1, 2)),
        ts = as.POSIXct(paste(data, sprintf("%02d:00", h)), tz = "UTC"), dia = as.Date(format(ts, tz = "America/Sao_Paulo"), tz = "America/Sao_Paulo"),
        est = ifelse(grepl("A701", f), "A701", "A771"))
    res[[length(res) + 1]] <- df
  }
}
h <- bind_rows(res)
dia <- h |> group_by(est, dia) |> summarise(prec = if (sum(!is.na(prec)) >= 20) sum(prec, na.rm = TRUE) else NA_real_,
  prec_max_h = suppressWarnings(max(prec, na.rm = TRUE)), raj_max = suppressWarnings(max(raj, na.rm = TRUE)), vel_max = suppressWarnings(max(vel, na.rm = TRUE)),
  horas_validas = sum(!is.na(prec)), .groups = "drop") |>
  mutate(across(c(prec_max_h, raj_max, vel_max), ~ ifelse(is.infinite(.), NA, .)))
saveRDS(dia, here("bases", "inmet_sp_diario_estacao.rds"))
print(dia |> mutate(ano = format(dia, "%Y")) |> group_by(est, ano) |> summarise(dias = n(), na_prec = sum(is.na(prec)), na_raj = sum(is.na(raj_max)), max_raj = max(raj_max, na.rm = T), .groups = "drop"), n = 30)
