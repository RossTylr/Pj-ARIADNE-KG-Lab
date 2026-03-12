PYTHON ?= python3
VENV ?= .venv

.PHONY: help setup install test test-phase1 test-all lint

help:
	@printf "Available targets:\n"
	@printf "  setup        Create %s and install pinned dependencies\n" "$(VENV)"
	@printf "  install      Install pinned dependencies into the active Python env\n"
	@printf "  test         Run pytest\n"
	@printf "  test-phase1  Execute authored Phase 1 notebooks\n"
	@printf "  test-all     Execute all authored notebooks\n"
	@printf "  lint         Run ruff against src and tests\n"
	@printf "  note         Recommended: make setup PYTHON=python3.13\n"

setup:
	$(PYTHON) -m venv $(VENV)
	. $(VENV)/bin/activate && python -m pip install --upgrade pip setuptools wheel && pip install -r requirements.txt

install:
	$(PYTHON) -m pip install --upgrade pip setuptools wheel
	$(PYTHON) -m pip install -r requirements.txt

test:
	$(PYTHON) -m pytest

test-phase1:
	@NOTEBOOKS="$$(find notebooks/phase1_foundations -type f -name '*.ipynb' -size +2c | sort)"; \
	if [ -z "$$NOTEBOOKS" ]; then \
		echo "No authored Phase 1 notebooks to execute."; \
	else \
		$(PYTHON) -m jupyter nbconvert --to notebook --execute --inplace $$NOTEBOOKS; \
	fi

test-all:
	@NOTEBOOKS="$$(find notebooks -type f -name '*.ipynb' -size +2c | sort)"; \
	if [ -z "$$NOTEBOOKS" ]; then \
		echo "No authored notebooks to execute."; \
	else \
		$(PYTHON) -m jupyter nbconvert --to notebook --execute --inplace $$NOTEBOOKS; \
	fi

lint:
	$(PYTHON) -m ruff check src tests
