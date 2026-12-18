# opencoesione_progetti_esteso — note

## Fonte

- PCM — Dipartimento Politiche di Coesione / OpenCoesione, file `progetti_esteso_2021-2027_20260831.parquet` (`https://opencoesione.gov.it/media/open_data/progetti_esteso_2021-2027_20260831.parquet`); solo ciclo 2021-2027.

## Struttura

- Clean: 131350 righe, 77 colonne (`COD_LOCALE_PROGETTO`, `CUP`, `OC_LINK`, `OC_TITOLO_PROGETTO`, `OC_SINTESI_PROGETTO`, `OC_COD_CICLO`, `OC_DESCR_CICLO`, `OC_COD_TEMA_SINTETICO`, `OC_TEMA_SINTETICO`, `COD_GRANDE_PROGETTO`, `DESCRIZIONE_GRANDE_PROGETTO`, `OC_COD_FONTE`, `OC_DESCR_FONTE`, `FONDO_COMUNITARIO`, `OC_CODICE_PROGRAMMA`, `OC_DESCRIZIONE_PROGRAMMA`, `COD_OB_TEMATICO`, `DESCR_OB_TEMATICO`, `COD_PRIORITA_INVEST`, `DESCR_PRIORITA_INVEST`, `OC_COD_CATEGORIA_SPESA`, `OC_DESCR_CATEGORIA_SPESA`, `OC_ARTICOLAZIONE_PROGRAMMA`, `OC_COD_ARTICOLAZ_PROGRAMMA`, `OC_DESCR_ARTICOLAZ_PROGRAMMA`, `OC_SUBARTICOLAZIONE_PROGRAMMA`, `OC_COD_SUBARTICOLAZ_PROGRAMMA`, `OC_DESCR_SUBARTICOLAZ_PROGRAMMA`, `CUP_COD_NATURA`, `CUP_DESCR_NATURA`, `CUP_COD_SETTORE`, `CUP_DESCR_SETTORE`, `CUP_COD_CATEGORIA`, `CUP_DESCR_CATEGORIA`, `OC_COD_TIPO_AIUTO`, `OC_DESCR_TIPO_AIUTO`, `COD_REGIONE`, `DEN_REGIONE`, `COD_PROVINCIA`, `DEN_PROVINCIA`, `COD_COMUNE`, `DEN_COMUNE`, `OC_MACROAREA_PROGETTO`, `COD_ATECO`, `DESCRIZIONE_ATECO`, `OC_STATO_PROGETTO`, `OC_STATO_PROCEDURALE`, `OC_STATO_FINANZIARIO`, `OC_COD_FASE_CORRENTE`, `OC_DESCR_FASE_CORRENTE`, `OC_DATA_INIZIO_PROGETTO`, `OC_DATA_FINE_PROGETTO_PREVISTA`, `OC_DATA_FINE_PROGETTO_EFFETTIVA`, `FINANZ_UE`, `FINANZ_UE_FESR`, `FINANZ_UE_FSE`, `FINANZ_STATO_FSC`, `FINANZ_REGIONE`, `FINANZ_PROVINCIA`, `FINANZ_COMUNE`, `FINANZ_PRIVATO`, `FINANZ_TOTALE_PUBBLICO`, `OC_COSTO_COESIONE`, `COSTO_REALIZZATO`, `COSTO_RENDICONTABILE_UE`, `IMPEGNI`, `OC_IMPEGNI_COESIONE`, `TOT_PAGAMENTI`, `OC_TOT_PAGAMENTI_BENEFICIARI`, `OC_TOT_PAGAMENTI_RENDICONTAB_UE`, `OC_PAGAMENTI_COESIONE`, `COD_INDICATORE_1`, `DESCR_INDICATORE_1`, `UNITA_MISURA_INDICATORE_1`, `PROGRAMMATO_INDICATORE_1`, `REALIZZATO_INDICATORE_1`, `DATA_AGGIORNAMENTO`).
- Mart: `mart_tema_ciclo` (33 righe, 14 colonne), `mart_geolocalizzazione` (389 righe, 10 colonne), `mart_programmi` (171 righe, 11 colonne), `mart_comune` (6423 righe, 13 colonne), `mart_stato_tema` (138 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[COD_LOCALE_PROGETTO]` unica nello snapshot; `not_null`: `[COD_LOCALE_PROGETTO]`.
  - `mart_tema_ciclo`: chiave `[ciclo, tema, macroarea]`, `not_null`: `[ciclo, tema]`, `min_rows`: 5.
  - `mart_geolocalizzazione`: chiave `[regione, provincia, macroarea]`, `not_null`: `[regione, provincia]`, `min_rows`: 100.
  - `mart_programmi`: chiave `[codice_programma, descrizione_programma, fondo, fonte]`, `not_null`: `[codice_programma, descrizione_programma, fonte]`, `min_rows`: 50.
  - `mart_comune`: chiave `[regione, provincia, comune, cod_comune, macroarea]`, `not_null`: `[regione, provincia, comune, cod_comune]`, `min_rows`: 100.
  - `mart_stato_tema`: chiave `[tema, stato, macroarea]`, `not_null`: `[tema, stato]`, `min_rows`: 5.

## Qualità

- Null nel clean: `OC_SINTESI_PROGETTO` 128668, `COD_GRANDE_PROGETTO` 131349, `DESCRIZIONE_GRANDE_PROGETTO` 131349, `FONDO_COMUNITARIO` 14970, `COD_OB_TEMATICO` 128721, `DESCR_OB_TEMATICO` 128721, `COD_PRIORITA_INVEST` 131342, `DESCR_PRIORITA_INVEST` 131342, `OC_COD_CATEGORIA_SPESA` 130359, `OC_DESCR_CATEGORIA_SPESA` 130359, `OC_ARTICOLAZIONE_PROGRAMMA` 30, `OC_SUBARTICOLAZIONE_PROGRAMMA` 30, `COD_PROVINCIA` 21613, `DEN_PROVINCIA` 21613, `COD_COMUNE` 23324, `DEN_COMUNE` 23324, `OC_MACROAREA_PROGETTO` 6164, `COD_ATECO` 131350, `DESCRIZIONE_ATECO` 131350, `OC_COD_FASE_CORRENTE` 71001, `OC_DESCR_FASE_CORRENTE` 71001, `OC_DATA_INIZIO_PROGETTO` 120120, `OC_DATA_FINE_PROGETTO_PREVISTA` 128721, `OC_DATA_FINE_PROGETTO_EFFETTIVA` 124285, `COSTO_REALIZZATO` 127854, `COSTO_RENDICONTABILE_UE` 15003, `COD_INDICATORE_1` 128721, `DESCR_INDICATORE_1` 128721, `UNITA_MISURA_INDICATORE_1` 128721, `PROGRAMMATO_INDICATORE_1` 128721, `REALIZZATO_INDICATORE_1` 128779.
- Null in `mart_tema_ciclo`: `macroarea` 11, `costo_realizzato` 9.
- Null in `mart_geolocalizzazione`: `macroarea` 2.
- Null in `mart_programmi`: `fondo` 97.
- Null in `mart_comune`: `macroarea` 1.
- Null in `mart_stato_tema`: `macroarea` 37, `ratio_pagamenti_costo` 15.

## Cautele

- Una riga per progetto (`[COD_LOCALE_PROGETTO]` unica): tracciato esteso 2021-2027 con geografia fine (regione/provincia/comune), programmi, articolazioni e indicatori; nell'output clean sono selezionate 77 colonne.
- Molte colonne sono opzionali: `OC_SINTESI_PROGETTO` NULL in 128.668 righe, `COD_GRANDE_PROGETTO`/descrizione NULL in 131.349, `COD_ATECO`/descrizione NULL in tutte le 131.350 righe, indicatori `*_INDICATORE_1` NULL in ~128.700, `FONDO_COMUNITARIO` NULL in 14.970. I NULL indicano dato non pubblicato, non zero.
- Geografia: `COD_PROVINCIA` NULL in 21.613 righe, `COD_COMUNE` NULL in 23.324, `OC_MACROAREA_PROGETTO` NULL in 6.164; i campi multi-valore con `:::` sono esclusi dai mart geografici (DEN_REGIONE 4.081, DEN_PROVINCIA 1.428, DEN_COMUNE 4.389 righe): il perimetro regione/provincia di `mart_geolocalizzazione` copre 105.831 progetti, quello comunale di `mart_comune` filtra anche `DEN_COMUNE` e copre 100.011 progetti.
- I mart `mart_tema_ciclo`, `mart_geolocalizzazione`, `mart_comune` e `mart_stato_tema` mantengono `macroarea` NULL dove la fonte non la pubblica (11, 2, 1 e 37 righe) e la includono nella chiave; `not_null` copre solo le dimensioni sempre valorizzate.
- `mart_programmi` ha chiave `[codice_programma, descrizione_programma, fondo, fonte]` (codice da solo non è unico: 15 gruppi duplicati, `fondo` NULL in 97 righe); i conteggi per comune/stato tema sono sui progetti del clean, non sul tracciato base storico.
