# opencoesione_indicatori — note

## Fonte

- PCM — Dipartimento Politiche di Coesione / OpenCoesione, file `indicatori_20260831.parquet` (`https://opencoesione.gov.it/media/open_data/indicatori_20260831.parquet`); copertura 2007-2027.

## Struttura

- Clean: 3711947 righe, 9 colonne (`COD_LOCALE_PROGETTO`, `TIPO_INDICATORE`, `COD_INDICATORE`, `DESCR_INDICATORE`, `UNITA_MISURA`, `DESCR_UNITA_MISURA`, `VALORE_PROGRAMMATO`, `VALORE_REALIZZATO`, `OC_FLAG_VISUAL_INDICATORE`).
- Mart: `mart_valutazione` (42 righe, 10 colonne), `mart_indicatori_tipo` (37 righe, 7 colonne).

## Grano e chiave

- Clean: chiave `[COD_LOCALE_PROGETTO, COD_INDICATORE]` unica nello snapshot; `not_null`: `[COD_LOCALE_PROGETTO, COD_INDICATORE]`.
  - `mart_valutazione`: chiave `[tipo, unita_misura, cod_unita_misura]`, `not_null`: `[tipo, unita_misura, cod_unita_misura]`, `min_rows`: 5.
  - `mart_indicatori_tipo`: chiave `[tipo, unita_misura]`, `not_null`: `[tipo, unita_misura]`, `min_rows`: 5.

## Qualità

- Null nel clean: `VALORE_REALIZZATO` 62015.
- Null in `mart_valutazione`: `totale_realizzato` 1, `rapporto_medio` 1.

## Cautele

- Una riga per progetto × indicatore (`[COD_LOCALE_PROGETTO, COD_INDICATORE]`); `TIPO_INDICATORE` è `COM` (3.048.680 righe) o `DPR` (663.267).
- Unità di misura eterogenee (`UNITA_MISURA` / `DESCR_UNITA_MISURA`): non sommare `totale_programmato`/`totale_realizzato` tra unità diverse; il confronto è il rapporto realizzato/programmato dentro la stessa unità.
- `VALORE_REALIZZATO` è NULL in 62.015 righe; `VALORE_PROGRAMMATO` non è mai NULL (0 righe pari a zero). `OC_FLAG_VISUAL_INDICATORE = 1` in 4.143 righe, non filtrato.
- `mart_valutazione` è per tipo × unità × codice unità e calcola la media dei rapporti riga per riga (solo dove programmato ≠ 0); `mart_indicatori_tipo` calcola il rapporto tra le medie (non la media dei rapporti), filtra entrambi i valori valorizzati e programmato > 0 e richiede almeno 10 righe per gruppo.
