# opencoesione_localizzazioni — note

## Fonte

- PCM — Dipartimento Politiche di Coesione / OpenCoesione, file `localizzazioni_20260831.parquet` (`https://opencoesione.gov.it/media/open_data/localizzazioni_20260831.parquet`); copertura 2007-2027.

## Struttura

- Clean: 2458097 righe, 15 colonne (`COD_LOCALE_PROGETTO`, `COD_REGIONE`, `DEN_REGIONE`, `COD_PROVINCIA`, `DEN_PROVINCIA`, `COD_COMUNE`, `DEN_COMUNE`, `COD_SLL`, `DEN_SLL`, `COD_AREA_INTERNA`, `DEN_AREA_INTERNA`, `CLASSIF_AREA_INTERNA`, `INDIRIZZO_PROG`, `CAP_PROG`, `OC_TERRITORIO_PROG`).
- Mart: `mart_territorio` (7924 righe, 10 colonne), `mart_aree_interne` (197 righe, 8 colonne), `mart_regione_provincia` (133 righe, 8 colonne), `mart_comune_finanziamenti` (7924 righe, 14 colonne).

## Grano e chiave

- Clean: chiave `[COD_LOCALE_PROGETTO, COD_REGIONE, COD_PROVINCIA, COD_COMUNE, COD_SLL, COD_AREA_INTERNA, OC_TERRITORIO_PROG]` unica nello snapshot; `not_null`: `[COD_LOCALE_PROGETTO, COD_REGIONE, COD_PROVINCIA, COD_COMUNE, OC_TERRITORIO_PROG]`.
  - `mart_territorio`: chiave `[regione, provincia, comune, cod_comune, cod_regione, cod_provincia, territorio_tipico]`, `not_null`: `[regione, provincia, comune, cod_comune, cod_regione, cod_provincia, territorio_tipico]`, `min_rows`: 1000.
  - `mart_aree_interne`: chiave `[cod_area_interna, classificazione, regione]`, `not_null`: `[cod_area_interna, classificazione, regione]`, `min_rows`: 50.
  - `mart_regione_provincia`: chiave `[regione, cod_regione, provincia, cod_provincia]`, `not_null`: `[regione, cod_regione, provincia, cod_provincia]`, `min_rows`: 50.
  - `mart_comune_finanziamenti`: chiave `[regione, provincia, comune, cod_comune, territorio_tipico]`, `not_null`: `[regione, provincia, comune, cod_comune, territorio_tipico]`, `min_rows`: 1000.

## Qualità

- Null nel clean: `COD_SLL` 184216, `DEN_SLL` 184216, `COD_AREA_INTERNA` 2310424, `DEN_AREA_INTERNA` 2310424, `CLASSIF_AREA_INTERNA` 184252, `INDIRIZZO_PROG` 762965, `CAP_PROG` 756951.
- I mart non hanno NULL nelle colonne pubblicate.

## Cautele

- Una riga per progetto × localizzazione territoriale: chiave clean `[COD_LOCALE_PROGETTO, COD_REGIONE, COD_PROVINCIA, COD_COMUNE, COD_SLL, COD_AREA_INTERNA, OC_TERRITORIO_PROG]`; `COD_SLL` e `COD_AREA_INTERNA` possono essere NULL ma la chiave resta unica (2.458.097 righe distinte).
- 2.341.493 progetti distinti: 53.045 progetti hanno più localizzazioni (multi-sede) — i conteggi nei mart usano `COUNT(DISTINCT COD_LOCALE_PROGETTO)`; non sommare importi per localizzazione senza allocation.
- `OC_TERRITORIO_PROG` distingue tipo localizzazione (C = comune 2.273.881, R = regione 136.451, P = provincia 31.258, N = nazione 13.821, E = estero 2.686).
- Valori segnaposto nella fonte: `DEN_COMUNE = 'Tutti i comuni'` (180.862 righe) e `DEN_PROVINCIA = 'TUTTE LE PROVINCE'` (149.604); i mart li escludono insieme alle stringhe multi-valore `:::`, quindi i totali dei mart sono su localizzazioni reali.
- `mart_comune_finanziamenti` (storico 4 cicli) legge anche `support.progetti.clean` e attribuisce il denaro del progetto diviso per il numero di localizzazioni filtrate (`n_localizzazioni`): i progetti assenti dallo snapshot progetti sono esclusi.
