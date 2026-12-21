# CLI toolkit del Lab.
# Attenzione: run-all è pesante (fasi 4.9M, impegni 2.7M, progetti 2.3M righe).
# In sviluppo usa run/<slug>, run-light o run-batch; in CI la selettività è in pipeline.yml.
# Le fasi si rilanciano con run-raw / run-clean / run-mart: richiedono gli input del
# layer in locale (raw per clean, clean per mart).
TOOLKIT ?= toolkit
STEP ?= all

DATASETS := $(shell find datasets -name dataset.yml 2>/dev/null | sort)

# Dataset "leggeri" per iterazione locale (esclude i multi-M row)
LIGHT_DATASETS := \
	datasets/opencoesione-progetti-esteso/dataset.yml \
	datasets/opencoesione-indicatori/dataset.yml

DATASET_BATCH := .tmp/datasets.txt
LIGHT_BATCH := .tmp/light.txt

.PHONY: check run run-all run-batch run-raw run-clean run-mart run-light \
        run-dataset batch-all verify clean clean-runs registry registry-write \
        dashboard test-dashboard help FORCE

# --- Batch toolkit -----------------------------------------------------------

$(DATASET_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(DATASETS) > $@

$(LIGHT_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(LIGHT_DATASETS) > $@

# Completo (schedule/dispatch). Pesante.
run-all: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step all

run: run-all

# Fasi del batch completo: richiedono gli input del layer in locale.
run-raw: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step raw

run-clean: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step clean

run-mart: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step mart

# Batch selettivo (CI su PR merged: batch.txt dal detect; locale: make batch-all).
run-batch:
	@test -s batch.txt || (echo "batch.txt vuoto — generate con detect o make batch-all"; exit 1)
	@$(TOOLKIT) run --batch batch.txt --step $(STEP)

batch-all:
	@printf '%s\n' $(DATASETS) > batch.txt
	@echo "📦 $$(wc -l < batch.txt | tr -d ' ') dataset in batch.txt"

# Iterazione locale senza fasi/impegni (multi-M)
run-light: $(LIGHT_BATCH)
	@$(TOOLKIT) run --batch $(LIGHT_BATCH) --step $(STEP)

# Singolo dataset: make run/<slug> (es. make run/opencoesione-fasi)
run/%:
	@$(TOOLKIT) run --config datasets/$*/dataset.yml

# Compat: make run-dataset DATASET=<slug|path>
run-dataset:
	@test -n "$(DATASET)" || (echo "Usage: make run-dataset DATASET=<slug|path>"; exit 1)
	@if [ -f "$(DATASET)" ]; then \
		$(TOOLKIT) run --config "$(DATASET)"; \
	else \
		$(TOOLKIT) run --config "datasets/$(DATASET)/dataset.yml"; \
	fi

status/%:
	@$(TOOLKIT) inspect runs --config datasets/$*/dataset.yml

# --- Validazione config ------------------------------------------------------

# Preflight aggregato su tutte le config (rete): richiede toolkit con `run preflight --batch`.
check: $(DATASET_BATCH)
	@$(TOOLKIT) run preflight --batch $(DATASET_BATCH)

# --- Smoke / dashboard -------------------------------------------------------

verify:
	python3 scripts/verify_output.py --year 2026

dashboard:
	cd dashboard && streamlit run app.py

test-dashboard:
	pytest dashboard/tests/ -q

# --- Pulizia -----------------------------------------------------------------

clean:
	rm -rf out/data/_runs out/data/probe out/data/raw out/data/clean out/data/mart out/data/cross .tmp/ batch.txt

clean-runs:
	rm -rf out/data/_runs/

# --- Registry (artifact catalogo — dry-run di default) -----------------------

registry:
	$(TOOLKIT) registry build --prefix open-coesione

registry-write:
	$(TOOLKIT) registry build --prefix open-coesione --write

FORCE:

help:
	@echo "open-coesione — Makefile (toolkit)"
	@echo ""
	@echo "  make check                       preflight di tutte le config"
	@echo "  make run/<slug>                  pipeline di un dataset (es. run/opencoesione-fasi)"
	@echo "  make run-light                   batch dei dataset leggeri (STEP=all|raw|clean|mart)"
	@echo "  make run-batch                   esegue batch.txt (CI; STEP=all|raw|clean|mart)"
	@echo "  make run-all                     batch di tutti i dataset (pesante)"
	@echo "  make run-raw|run-clean|run-mart  batch di tutti i dataset su un solo layer"
	@echo "  make verify                      smoke mart post-run"
	@echo "  make clean | clean-runs          pulizia output / run record"
	@echo "  make registry | registry-write   catalogo artifact"
	@echo "  make dashboard                   dashboard Streamlit locale"
