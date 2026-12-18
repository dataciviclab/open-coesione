# opencoesione_fasi — note

## Fonte

- PCM — Dipartimento Politiche di Coesione / OpenCoesione, file `fasi_20260831.parquet` (`https://opencoesione.gov.it/media/open_data/fasi_20260831.parquet`); licenza CC BY 4.0. Copertura 2000-2027.

## Struttura

- Clean: 4922602 righe, 9 colonne (`COD_LOCALE_PROGETTO`, `OC_COD_FASE`, `OC_DESCR_FASE`, `data_inizio_prevista`, `data_inizio_effettiva`, `data_fine_prevista`, `data_fine_effettiva`, `ritardo_giorni_fine`, `ritardo_giorni_inizio`).
- Mart: `mart_ritardo_fase` (88 righe, 12 colonne), `mart_ritardo_ciclo` (4 righe, 12 colonne).

## Grano e chiave

- Clean: chiave `[COD_LOCALE_PROGETTO, OC_COD_FASE]` unica nello snapshot; `not_null`: `[COD_LOCALE_PROGETTO, OC_COD_FASE]`.
  - `mart_ritardo_fase`: chiave `[fase, cod_fase, ciclo]`, `not_null`: `[fase, cod_fase, ciclo]`, `min_rows`: 5.
  - `mart_ritardo_ciclo`: chiave `[ciclo]`, `not_null`: `[ciclo]`, `min_rows`: 2.

## Qualità

- Null nel clean: `data_inizio_prevista` 234516, `data_inizio_effettiva` 317345, `data_fine_prevista` 231774, `data_fine_effettiva` 730491, `ritardo_giorni_fine` 797608, `ritardo_giorni_inizio` 530376.
- Null in `mart_ritardo_fase`: `ritardo_medio_giorni` 17, `ritardo_mediano_giorni` 17, `ritardo_p90_giorni` 17, `finanz_ue_progetti_in_ritardo` 19.

## Cautele

- Una riga per progetto × fase procedurale (23 codici `OC_COD_FASE` mappati su 12 descrizioni `OC_DESCR_FASE`): la chiave del clean è `[COD_LOCALE_PROGETTO, OC_COD_FASE]`.
- Date in fonte INTEGER `YYYYMMDD`, convertite in DATE con `strptime`; `ritardo_giorni_fine`/`ritardo_giorni_inizio` sono `DATE_DIFF` in giorni tra effettiva e prevista (positivo = ritardo).
- Il ritardo è procedurale (date di fase), non ritardo sul budget; molti progetti non hanno entrambe le date (null riportati in Qualità).
- Il ciclo 2021-2027 ha poche fasi con date: nel mart la media del ritardo può risultare negativa (−53 giorni) perché le date effettive disponibili sono in anticipo sulla scadenza.
- I mart leggono il ciclo/stato da `support.progetti.clean` (INNER JOIN su `COD_LOCALE_PROGETTO`): fasi di progetti assenti dallo snapshot progetti non compaiono; `mart_ritardo_fase` conta fasi (n_fasi), `mart_ritardo_ciclo` solo progetti con almeno un ritardo valorizzato.
