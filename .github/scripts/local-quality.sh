#!/usr/bin/env bash
set -euo pipefail

uv lock --check
uvx ruff check server/src/
uvx ruff format --check server/src/
(cd server && uv sync --locked --extra image && uv run pytest tests/ -v)
uv sync --locked
for package in sdk presidio-extras; do
  uvx ruff check "packages/$package/src" "packages/$package/tests"
  uvx ruff format --check "packages/$package/src" "packages/$package/tests"
  (cd "packages/$package" && uv run pytest -q)
done
(cd packages/training && uv run --locked --with datasets --with transformers pytest -q)
