# opencoesione-soggetti — note

## Fonte

- **Ente**: PCM — Dipartimento Politiche di Coesione / OpenCoesione
- **Portale di riferimento**: dati.gov.it (organization: pcm-opencoesione)
- **File**: `soggetti_20260430.parquet` (7.2M righe, 25 colonne)
- **Licenza**: CC BY 4.0
- **Aggiornamento**: 2026-04-30 (data dump)

## Struttura dati

### Raw layer (25 colonne)
- **Identificativi**: COD_LOCALE_PROGETTO (FK a progetti), SOGG_COD_RUOLO, SOGG_PROGR_RUOLO
- **Soggetto**: OC_CODICE_FISCALE_SOGG, OC_DENOMINAZIONE_SOGG
- **Forma giuridica**: COD_FORMA_GIURIDICA_SOGG, DESCR_FORMA_GIURIDICA_SOGG
- **Sede**: COD_COMUNE_SEDE_SOGG, INDIRIZZO_SOGG, CAP_SOGG
- **Settore**: COD_ATECO_SOGG, DESCRIZIONE_ATECO_SOGG
- **Dimensione**: COD_ADDETTI_SOGG, DESCR_ADDETTI_SOGG, COD_DIMENSIONE_SOGG, DESCR_DIMENSIONE_SOGG
- **Soggetto master**: CODICE_FISCALE_SOGGETTO, DENOMINAZIONE_SOGGETTO
- **Codici enti**: OC_COD_ENTE_BDAP, OC_COD_ENTE_IPA (per JOIN con dataset esterni)

### Clean layer (21 colonne)
Tutte le colonne tranne MIUR, SIOPE, ISTAT_S13, SSN (meno utili per analisi finanziarie).

### Mart layer
- **mart_beneficiari**: una riga per CF con:
  - Dati anagrafici (denominazione, forma giuridica, comune, attivita, dimensione)
  - Fascia addetti
  - Codici enti BDAP e IPA (per JOIN)
  - Conteggi per ruolo (totale, beneficiario, programmatore, attuatore)

## Collegamento con progetti

Ogni soggetto è collegato a un progetto tramite `COD_LOCALE_PROGETTO`. Per trovare i beneficiari di un progetto, joinare con `opencoesione_progetti` sul campo `COD_LOCALE_PROGETTO`.

## Uso nel terzo settore

Il dataset è usato da `terzo-settore-intelligence` per identificare quali ETS hanno partecipato a progetti di fondi coesione, tramite join su `OC_CODICE_FISCALE_SOGG`.

## Codici enti (BDAP/IPA)

- **BDAP** (Banca Dati Amministrazioni Pubbliche): identificativo unico dell'amministrazione
- **IPA** (Indice delle Pubbliche Amministrazioni): codice IPA dell'ente
- Utili per JOIN con dataset esterni su amministrazioni pubbliche

## Output v1

Tabella `mart_beneficiari`:
- `codice_fiscale`, `denominazione`, `forma_giuridica`, `comune_sede`
- `attivita_ateco`, `dimensione`, `fascia_addetti`
- `cod_ente_bdap`, `cod_ente_ipa`
- `n_progetti` (totale)
- `n_progetti_beneficiario`, `n_progetti_programmatore`, `n_progetti_attuatore` (per ruolo)

## Prossimi passi

- [x] Espandere clean con codici enti BDAP/IPA (v1)
- [x] Aggiornare mart con conteggi per ruolo (v1)
- [ ] Creare notebook v1 con analisi beneficiari
- [ ] Valutare JOIN con dataset esterni (BDAP, IPA)
- [ ] Valutare aggiunta campi aggregati (costo pubblico per soggetto)

## Grano e chiave (audit standard)

- Clean: 7234741 righe, 21 colonne; chiave `[COD_LOCALE_PROGETTO, OC_CODICE_FISCALE_SOGG, SOGG_COD_RUOLO, SOGG_PROGR_RUOLO]` unica; `not_null`: `[COD_LOCALE_PROGETTO, OC_CODICE_FISCALE_SOGG, SOGG_COD_RUOLO, SOGG_PROGR_RUOLO]`.
- `mart_beneficiari`: 535862 righe, 13 colonne; chiave `[codice_fiscale]`; `not_null`: `[codice_fiscale]`; null: `denominazione` 3632, `forma_giuridica` 2513, `comune_sede` 491016, `attivita_ateco` 145250, `dimensione` 515477, `fascia_addetti` 527032, `cod_ente_bdap` 515732, `cod_ente_ipa` 516741.
- `mart_soggetti_ruolo`: 298 righe, 9 colonne; chiave `[ruolo, cod_ruolo, forma_giuridica]`; `not_null`: `[ruolo, cod_ruolo, forma_giuridica]`; null: nessuno.
- `mart_beneficiari_finanziamenti`: 317737 righe, 14 colonne; chiave `[codice_fiscale]`; `not_null`: `[codice_fiscale]`; null: `denominazione` 3893, `forma_giuridica` 3024, `cod_comune_sede` 292858, `attivita_ateco` 189139, `dimensione` 308598.
- Null nel clean: `OC_DENOMINAZIONE_SOGG` 18930, `COD_FORMA_GIURIDICA_SOGG` 25223, `DESCR_FORMA_GIURIDICA_SOGG` 32530, `COD_COMUNE_SEDE_SOGG` 6021161, `INDIRIZZO_SOGG` 5805387, `CAP_SOGG` 5846697, `COD_ATECO_SOGG` 3283815, `DESCRIZIONE_ATECO_SOGG` 3284685, `COD_ADDETTI_SOGG` 7172541, `DESCR_ADDETTI_SOGG` 7172541, `COD_DIMENSIONE_SOGG` 6368088, `DESCR_DIMENSIONE_SOGG` 6368088, `CODICE_FISCALE_SOGGETTO` 101635, `DENOMINAZIONE_SOGGETTO` 19239, `OC_COD_ENTE_BDAP` 3673153, `OC_COD_ENTE_IPA` 3698686.
- 899.694 righe del clean hanno `OC_CODICE_FISCALE_SOGG = '*CODICE FISCALE*'` (segnaposto fonte): restano nel clean e in `mart_beneficiari` come unico CF con 257.915 progetti; `mart_beneficiari_finanziamenti` li esclude.
- La config attuale punta al dump `soggetti_20260831.parquet` (7.234.741 righe clean); `OC_DENOMINAZIONE_SOGG` NULL in 18.930 righe.
