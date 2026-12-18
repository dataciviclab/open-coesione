# opencoesione_impegni — note

## Fonte

- PCM — Dipartimento Politiche di Coesione / OpenCoesione, file `impegni_20260831.parquet` (`https://opencoesione.gov.it/media/open_data/impegni_20260831.parquet`); serie storica 1990-2026 nel clean.

## Struttura

- Clean: 2751345 righe, 5 colonne (`COD_LOCALE_PROGETTO`, `OC_DATA_IMPEGNI`, `anno`, `IMPEGNI`, `OC_TIPO_IMPEGNI`).
- Mart: `mart_impegni_anno` (27 righe, 7 colonne), `mart_impegni_ciclo` (126 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[COD_LOCALE_PROGETTO, OC_DATA_IMPEGNI]` unica nello snapshot; `not_null`: `[COD_LOCALE_PROGETTO, OC_DATA_IMPEGNI]`.
  - `mart_impegni_anno`: chiave `[anno]`, `not_null`: `[anno]`, `min_rows`: 10.
  - `mart_impegni_ciclo`: chiave `[ciclo, anno]`, `not_null`: `[ciclo, anno]`, `min_rows`: 2.

## Qualità

- Null nel clean: nessuno.
- Null in `mart_impegni_ciclo`: `totale_storni` 46.

## Cautele

- Una riga per progetto × data impegno (`[COD_LOCALE_PROGETTO, OC_DATA_IMPEGNI]`); `anno = CAST(OC_DATA_IMPEGNI / 10000 AS INTEGER)`.
- `OC_TIPO_IMPEGNI`: 2.751.046 righe tipo `I` e 299 tipo `T`; 181.206 righe hanno `IMPEGNI` negativo (storni/rettifiche), non filtrate nel clean.
- `mart_impegni_anno` esclude gli anni < 2000 (da clean 1990-2026 a mart 2000-2026); `totale_storni` è la somma delle sole righe negative (valore negativo) e `totale_impegni_tipo_i` filtra tipo `I`.
- `mart_impegni_ciclo` fa INNER JOIN con `support.progetti.clean`: lo snapshot `IMPEGNI` dei progetti non combacia 1:1 con la serie storica (fonti/registrazioni diverse) e i progetti assenti dallo snapshot sono esclusi.
- Nel ciclo 2021-2027 compaiono anni dal 2005 per via dei progetti con impegni storici già registrati; non interpretare l'anno come periodo di sola programmazione del ciclo.
