# opencoesione_pagamenti — note

## Fonte

- PCM — Dipartimento Politiche di Coesione / OpenCoesione, file `pagamenti_20260831.parquet` (`https://opencoesione.gov.it/media/open_data/pagamenti_20260831.parquet`); copertura 2007-2027 (date fonte 19900101-20260831).

## Struttura

- Clean: 5656051 righe, 9 colonne (`COD_LOCALE_PROGETTO`, `OC_DATA_PAGAMENTI`, `TOT_PAGAMENTI`, `OC_TOT_PAGAMENTI_RENDICONTAB_UE`, `OC_TOT_PAGAMENTI_FSC`, `OC_TOT_PAGAMENTI_PAC`, `CODICE_PROGRAMMA`, `OC_CODICE_PROGRAMMA`, `OC_TIPO_PAGAMENTI`).
- Mart: `mart_flusso_cassa` (27 righe, 7 colonne), `mart_pagamenti_programma` (332 righe, 8 colonne), `mart_pagamenti_avanzamento` (298 righe, 10 colonne).

## Grano e chiave

- Clean: chiave `[COD_LOCALE_PROGETTO, OC_DATA_PAGAMENTI, OC_TIPO_PAGAMENTI, TOT_PAGAMENTI, OC_CODICE_PROGRAMMA]` unica nello snapshot; `not_null`: `[COD_LOCALE_PROGETTO, OC_DATA_PAGAMENTI, OC_TIPO_PAGAMENTI, TOT_PAGAMENTI, OC_CODICE_PROGRAMMA]`.
  - `mart_flusso_cassa`: chiave `[anno]`, `not_null`: `[anno]`, `min_rows`: 10.
  - `mart_pagamenti_programma`: chiave `[codice_programma]`, `not_null`: `[codice_programma]`, `min_rows`: 100.
  - `mart_pagamenti_avanzamento`: chiave `[ciclo, stato, anno]`, `not_null`: `[ciclo, stato, anno]`, `min_rows`: 20.

## Qualità

- Null nel clean: nessuno.
- I mart non hanno NULL nelle colonne pubblicate.

## Cautele

- Una riga per movimento di cassa: `COD_LOCALE_PROGETTO` + data non basta (7.743 gruppi duplicati), nemmeno + tipo dato; la chiave unica è `[COD_LOCALE_PROGETTO, OC_DATA_PAGAMENTI, OC_TIPO_PAGAMENTI, TOT_PAGAMENTI, OC_CODICE_PROGRAMMA]`.
- `OC_DATA_PAGAMENTI` è INTEGER `YYYYMMDD`: l'anno si calcola con `CAST(OC_DATA_PAGAMENTI / 10000 AS INTEGER)` (la divisione float produrrebbe anni errati). `OC_TIPO_PAGAMENTI` è `P` (5.655.569) o `T` (482).
- `mart_flusso_cassa` e `mart_pagamenti_avanzamento` filtrano le date dal 20000101 (mart_flusso_cassa: anni 2000-2026); `mart_pagamenti_programma` espone date min/max come INTEGER `YYYYMMDD`, non DATE.
- In questo dump `OC_CODICE_PROGRAMMA` e `CODICE_PROGRAMMA` coincidono (332 programmi, 0 differenze); `mart_pagamenti_programma` ha chiave `[codice_programma]` e scarta codici null/vuoti.
- `mart_pagamenti_avanzamento` fa INNER JOIN con `support.progetti.clean` per ciclo e stato (stato vuoto → `Non determinabile`): pagamenti di progetti assenti dallo snapshot progetti non compaiono.
