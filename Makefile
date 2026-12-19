.PHONY: help test lint format-check check tree

help:
	@printf '%s\n' 'NGSForge developer commands:' \
	  '  make test          Run tests' \
	  '  make lint          Run Ruff lint checks' \
	  '  make format-check  Check Ruff formatting' \
	  '  make check         Run all lightweight checks' \
	  '  make tree          Show repository structure'

test:
	uv run --with pytest pytest -q

lint:
	uv run --with ruff ruff check src tests

format-check:
	uv run --with ruff ruff format --check src tests

check: test lint format-check

tree:
	tree -a -L 4
