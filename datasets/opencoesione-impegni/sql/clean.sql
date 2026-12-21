-- clean.sql — OpenCoesione impegni (storico)
-- Input: raw_input (impegni_20260831.parquet)
-- OC_DATA_IMPEGNI è INTEGER YYYYMMDD → CAST anno intero.

SELECT
  COD_LOCALE_PROGETTO,
  OC_DATA_IMPEGNI,
  cast_int(OC_DATA_IMPEGNI / 10000) AS anno,
  IMPEGNI,
  OC_TIPO_IMPEGNI
FROM raw_input
WHERE normalize_string(COD_LOCALE_PROGETTO) IS NOT NULL
  AND OC_DATA_IMPEGNI IS NOT NULL
  AND OC_DATA_IMPEGNI >= 19900101
